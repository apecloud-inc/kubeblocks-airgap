#!/usr/bin/env bash

set -Eeuo pipefail

# 用法：bash save_k8s_base_images.sh [K8S_VERSION]
# 位置参数优先于环境变量，例如：bash save_k8s_base_images.sh v1.32.5
REGISTRY="sealos.hub:5000"
K8S_VERSION="${1:-${K8S_VERSION:-v1.33.6}}"
TLS_VERIFY="${TLS_VERIFY:-false}" # 私有 HTTP 仓库默认关闭；受信 HTTPS 仓库可设为 true
RETRIES="${RETRIES:-3}"
OUTPUT_DIR="${OUTPUT_DIR:-$PWD/output}"
PACKAGE_NAME="${PACKAGE_NAME:-k8s-base-images.tar.gz}"

IMAGES=(
  # calico
  "${REGISTRY}/calico/cni:v3.28.0"
  "${REGISTRY}/calico/kube-controllers:v3.28.0"
  "${REGISTRY}/calico/node:v3.28.0"
  # coredns
  "${REGISTRY}/coredns/coredns:v1.12.0"
  # etcd
  "${REGISTRY}/etcd:3.5.24-0"
  # pause
  "${REGISTRY}/pause:3.9"
  # kubernetes
  "${REGISTRY}/kube-apiserver:${K8S_VERSION}"
  "${REGISTRY}/kube-controller-manager:${K8S_VERSION}"
  "${REGISTRY}/kube-proxy:${K8S_VERSION}"
  "${REGISTRY}/kube-scheduler:${K8S_VERSION}"
  # metrics-server
  "${REGISTRY}/metrics-server/metrics-server:v0.7.1"
)

log() {
  printf '[%s] %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$*"
}

fail() {
  printf '错误：%s\n' "$*" >&2
  exit 1
}

run_with_retry() {
  local attempt
  for ((attempt = 1; attempt <= RETRIES; attempt++)); do
    if "$@"; then
      return 0
    fi
    if ((attempt < RETRIES)); then
      log "命令执行失败，5 秒后重试（${attempt}/${RETRIES}）"
      sleep 5
    fi
  done
  return 1
}

command -v sealos >/dev/null 2>&1 || fail "未找到 sealos，请先安装并配置好 sealos"
command -v gzip >/dev/null 2>&1 || fail "未找到 gzip"
[[ "$RETRIES" =~ ^[1-9][0-9]*$ ]] || fail "RETRIES 必须是正整数"
[[ "$TLS_VERIFY" == "true" || "$TLS_VERIFY" == "false" ]] || fail "TLS_VERIFY 只能为 true 或 false"
[[ "$PACKAGE_NAME" == *.tar.gz ]] || fail "PACKAGE_NAME 必须以 .tar.gz 结尾"
[[ "$PACKAGE_NAME" != */* ]] || fail "PACKAGE_NAME 只能包含文件名，输出目录请使用 OUTPUT_DIR"

if [[ -n "${REGISTRY_USERNAME:-}" || -n "${REGISTRY_PASSWORD:-}" ]]; then
  [[ -n "${REGISTRY_USERNAME:-}" && -n "${REGISTRY_PASSWORD:-}" ]] || \
    fail "REGISTRY_USERNAME 和 REGISTRY_PASSWORD 必须同时设置"

  LOGIN_ARGS=(login --username "$REGISTRY_USERNAME" --password "$REGISTRY_PASSWORD")
  [[ "$TLS_VERIFY" == "false" ]] && LOGIN_ARGS+=(--tls-verify=false)
  LOGIN_ARGS+=("$REGISTRY")
  log "登录镜像仓库 ${REGISTRY}"
  run_with_retry sealos "${LOGIN_ARGS[@]}" || fail "镜像仓库登录失败"
fi

mkdir -p "$OUTPUT_DIR"
OUTPUT_DIR="$(cd "$OUTPUT_DIR" && pwd)"
OUTPUT_FILE="${OUTPUT_DIR}/${PACKAGE_NAME}"
WORK_DIR="$(mktemp -d "${TMPDIR:-/tmp}/k8s-base-images.XXXXXX")"
TEMP_OUTPUT=""

cleanup() {
  if [[ -n "$WORK_DIR" && -d "$WORK_DIR" ]]; then
    rm -rf -- "$WORK_DIR"
  fi
  if [[ -n "$TEMP_OUTPUT" && -f "$TEMP_OUTPUT" ]]; then
    rm -f -- "$TEMP_OUTPUT"
  fi
  return 0
}
trap cleanup EXIT

PULL_ARGS=(pull)
[[ "$TLS_VERIFY" == "false" ]] && PULL_ARGS+=(--tls-verify=false)

for i in "${!IMAGES[@]}"; do
  image="${IMAGES[$i]}"
  index=$((i + 1))
  log "[${index}/${#IMAGES[@]}] 拉取 ${image}"

  if [[ "$image" == "${REGISTRY}/pause:3.9" ]]; then
    # pause 支持版本回退：优先 3.9，拉取失败则改用 3.10，并同步更新合并保存列表
    if ! run_with_retry sealos "${PULL_ARGS[@]}" "$image"; then
      image="${REGISTRY}/pause:3.10"
      log "pause:3.9 拉取失败，回退到 ${image}"
      run_with_retry sealos "${PULL_ARGS[@]}" "$image" || fail "拉取镜像失败：pause:3.9 和 pause:3.10 均不可用"
      IMAGES[i]="$image"
    fi
  elif [[ "$image" == "${REGISTRY}/metrics-server/metrics-server:"* ]]; then
    # metrics-server 为可选组件：拉取失败时从列表移除，不影响最终打包
    if ! run_with_retry sealos "${PULL_ARGS[@]}" "$image"; then
      log "警告：${image} 拉取失败，将从离线包中跳过（metrics-server 为可选组件）"
      unset 'IMAGES[i]'
    fi
  else
    run_with_retry sealos "${PULL_ARGS[@]}" "$image" || fail "拉取镜像失败：${image}"
  fi
done

# 移除跳过的可选镜像后重新整理数组下标，避免空位影响合并保存
IMAGES=("${IMAGES[@]}")
((${#IMAGES[@]} > 0)) || fail "没有可打包的镜像"

# PACKAGE_NAME 已强制以 .tar.gz 结尾，因此去掉 .gz 后就是 tar 文件名。
# sealos 合并多个镜像时必须使用 -m/--multi-image-archive，且仅支持 docker-archive。
IMAGE_ARCHIVE="${WORK_DIR}/${PACKAGE_NAME%.gz}"
log "将 ${#IMAGES[@]} 个镜像合并保存为一个 docker-archive tar 归档"
run_with_retry sealos save --format docker-archive -m -o "$IMAGE_ARCHIVE" "${IMAGES[@]}" || fail "合并保存镜像失败"

TEMP_OUTPUT="$(mktemp "${OUTPUT_DIR}/.${PACKAGE_NAME}.tmp.XXXXXX")"
log "压缩生成离线包 ${OUTPUT_FILE}"
gzip -c "$IMAGE_ARCHIVE" > "$TEMP_OUTPUT"
mv -f -- "$TEMP_OUTPUT" "$OUTPUT_FILE"
TEMP_OUTPUT=""

# 同时输出镜像清单，便于核对离线包内容。
IMAGE_LIST_FILE="${OUTPUT_DIR}/${PACKAGE_NAME%.tar.gz}.txt"
printf '%s\n' "${IMAGES[@]}" > "$IMAGE_LIST_FILE"

if command -v md5sum >/dev/null 2>&1; then
  (cd "$OUTPUT_DIR" && md5sum "$PACKAGE_NAME" > "${PACKAGE_NAME}.md5")
elif command -v md5 >/dev/null 2>&1; then
  (cd "$OUTPUT_DIR" && md5 -r "$PACKAGE_NAME" > "${PACKAGE_NAME}.md5")
fi

log "打包完成：${OUTPUT_FILE}"
log "镜像清单：${IMAGE_LIST_FILE}"
du -h "$OUTPUT_FILE"
