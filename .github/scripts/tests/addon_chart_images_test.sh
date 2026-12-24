#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../addon_chart_images.sh"

work=$(mktemp -d)
trap 'rm -rf "${work:?}"' EXIT
cd "$work"
mkdir -p .github/{charts,images} manifests
manifest=manifests/deploy-manifests.yaml
values=manifests/deploy-values.yaml
charts=.github/charts/kubeblocks-enterprise.txt
images=(.github/images/kubeblocks-{cloud,enterprise}.txt)
repo=docker.io/apecloud/apecloud-addon-charts
for name in oceanbase oceanbase-proxy goldendb tdsql; do
    echo "$name: [{type: engine, isAddon: true, version: 1.0.1}]" >> "$manifest"
    echo "$name:1.0.0" >> "$charts"
    for list in "${images[@]}"; do
        echo "$repo:$name-1.0.0-v2.2.145" >> "$list"
    done
done
printf '%s: {enable: false}\n' oceanbase-proxy goldendb tdsql > "$values"
for version in v2.2.146 2.2.146; do
    update_addon_charts_from_manifest "$manifest" "$version"
    diff -u <(echo oceanbase:1.0.1) "$charts"
    for list in "${images[@]}"; do
        diff -u <(echo "$repo:oceanbase-1.0.1-v2.2.146") "$list"
    done
done

# Explicit re-enablement must restore a previously removed addon.
echo 'oceanbase-proxy: {enable: true}' > "$values"
printf '%s: {enable: false}\n' goldendb tdsql >> "$values"
update_addon_charts_from_manifest "$manifest" v2.2.147
diff -u <(printf '%s:1.0.1\n' oceanbase oceanbase-proxy) "$charts"
for list in "${images[@]}"; do
    diff -u <(printf "$repo:%s-1.0.1-v2.2.147\n" oceanbase oceanbase-proxy) "$list"
done

# Legacy manifests can lack both a values file and a cloud suffix.
cp "$manifest" deploy-manifests.yaml
update_addon_charts_from_manifest deploy-manifests.yaml
for list in "${images[@]}"; do
    diff -u <(printf "$repo:%s-1.0.1\n" oceanbase oceanbase-proxy goldendb tdsql) "$list"
done
