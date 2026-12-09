#!/usr/bin/env bash

set -Eeuo pipefail

# 用法：bash push_k8s_base_images.sh [离线包路径]
# 目标仓库通过 TARGET_REGISTRY 指定，默认与源仓库一致（此时无需重新 tag）
SOURCE_REGISTRY="sealos.hub:5000"
PACKAGE_FILE="${1:-${PACKAGE_FILE:-$PWD/k8s-base-images.tar.gz}}"
TARGET_REGISTRY="${TARGET_REGISTRY:-sealos.hub:5000}"
TLS_VERIFY="${TLS_VERIFY:-false}" # 私有 HTTP 仓库默认关闭；受信 HTTPS 仓库可设为 true
RETRIES="${RETRIES:-3}"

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
[[ "$RETRIES" =~ ^[1-9][0-9]*$ ]] || fail "RETRIES 必须是正整数"
[[ "$TLS_VERIFY" == "true" || "$TLS_VERIFY" == "false" ]] || fail "TLS_VERIFY 只能为 true 或 false"
[[ -f "$PACKAGE_FILE" ]] || fail "离线包不存在：${PACKAGE_FILE}"
[[ "$PACKAGE_FILE" == *.tar.gz || "$PACKAGE_FILE" == *.tar ]] || fail "离线包必须是 .tar 或 .tar.gz 文件"

if [[ -n "${TARGET_REGISTRY_USERNAME:-}" || -n "${TARGET_REGISTRY_PASSWORD:-}" ]]; then
  [[ -n "${TARGET_REGISTRY_USERNAME:-}" && -n "${TARGET_REGISTRY_PASSWORD:-}" ]] || \
    fail "TARGET_REGISTRY_USERNAME 和 TARGET_REGISTRY_PASSWORD 必须同时设置"

  LOGIN_ARGS=(login --username "$TARGET_REGISTRY_USERNAME" --password "$TARGET_REGISTRY_PASSWORD")
  [[ "$TLS_VERIFY" == "false" ]] && LOGIN_ARGS+=(--tls-verify=false)
  LOGIN_ARGS+=("$TARGET_REGISTRY")
  log "登录目标镜像仓库 ${TARGET_REGISTRY}"
  run_with_retry sealos "${LOGIN_ARGS[@]}" || fail "目标镜像仓库登录失败"
fi

WORK_DIR="$(mktemp -d "${TMPDIR:-/tmp}/k8s-base-images-push.XXXXXX")"
cleanup() {
  if [[ -n "$WORK_DIR" && -d "$WORK_DIR" ]]; then
    rm -rf -- "$WORK_DIR"
  fi
  return 0
}
trap cleanup EXIT

# 1. 解压离线包（gzip 压缩的 tar 先还原为 tar）
IMAGE_ARCHIVE="${WORK_DIR}/images.tar"
if [[ "$PACKAGE_FILE" == *.tar.gz ]]; then
  log "解压离线包 ${PACKAGE_FILE}"
  gzip -dc "$PACKAGE_FILE" > "$IMAGE_ARCHIVE"
else
  cp "$PACKAGE_FILE" "$IMAGE_ARCHIVE"
fi

# 2. 一次性导入合并归档中的所有镜像
log "导入镜像归档"
run_with_retry sealos load -i "$IMAGE_ARCHIVE" || fail "导入镜像归档失败"

# 3. 确定镜像列表：优先使用离线包旁的清单文件，否则从本地镜像中筛选源仓库镜像
IMAGE_LIST_FILE="${PACKAGE_FILE%.tar.gz}.txt"
IMAGES=()
if [[ "$IMAGE_LIST_FILE" != "$PACKAGE_FILE" && -f "$IMAGE_LIST_FILE" ]]; then
  log "使用镜像清单 ${IMAGE_LIST_FILE}"
  while IFS= read -r line; do
    [[ -n "$line" ]] && IMAGES+=("$line")
  done < "$IMAGE_LIST_FILE"
else
  log "未找到镜像清单，从本地镜像中筛选 ${SOURCE_REGISTRY} 前缀的镜像"
  while IFS= read -r line; do
    [[ -n "$line" ]] && IMAGES+=("$line")
  done < <(sealos images | awk 'NR>1 {print $1":"$2}' | grep "^${SOURCE_REGISTRY}/" || true)
fi
((${#IMAGES[@]} > 0)) || fail "未找到需要推送的镜像"
log "共 ${#IMAGES[@]} 个镜像待推送到 ${TARGET_REGISTRY}"

# 4. 按需重新 tag 并推送
PUSH_ARGS=(push)
[[ "$TLS_VERIFY" == "false" ]] && PUSH_ARGS+=(--tls-verify=false)

index=0
for image in "${IMAGES[@]}"; do
  index=$((index + 1))
  push_image="$image"

  if [[ "$TARGET_REGISTRY" != "$SOURCE_REGISTRY" ]]; then
    push_image="${TARGET_REGISTRY}/${image#"${SOURCE_REGISTRY}/"}"
    log "[${index}/${#IMAGES[@]}] 重新标记 ${image} -> ${push_image}"
    run_with_retry sealos tag "$image" "$push_image" || fail "重新标记镜像失败：${image}"
  fi

  log "[${index}/${#IMAGES[@]}] 推送 ${push_image}"
  run_with_retry sealos "${PUSH_ARGS[@]}" "$push_image" || fail "推送镜像失败：${push_image}"
done

log "推送完成，共 ${#IMAGES[@]} 个镜像已推送到 ${TARGET_REGISTRY}"
