#!/usr/bin/env bash

# Keep the Helm chart list and both image lists in sync across release and save jobs.
update_addon_charts_from_manifest() {
    local manifest="$1" cloud_version="${2:-}" cloud_suffix=""
    local values_file="$(dirname "$manifest")/deploy-values.yaml"
    local charts_file=".github/charts/kubeblocks-enterprise.txt"
    local addon versions disabled="" engines file
    if [[ -n "$cloud_version" ]]; then
        cloud_suffix="-v${cloud_version#v}"
    fi
    if [[ -f "$values_file" ]]; then
        disabled=$(yq e 'with_entries(select(.value.enable == false)) | keys | .[]' "$values_file")
    fi
    engines=$(yq e 'with_entries(select(.value[0].type == "engine" and .value[0].isAddon == true)) | keys | .[]' "$manifest")

    for addon in $engines; do
        # An empty desired list also removes stale tags from previous releases.
        if grep -Fxq -- "$addon" <<< "$disabled"; then
            versions=""
            echo "Excluding disabled addon $addon from chart and image lists"
        else
            versions=$(yq e "[.${addon}[].version] | join(\" \")" "$manifest")
            [[ -n "$versions" ]] || continue
        fi
        reconcile_addon_entries "$charts_file" "${addon}:" "$versions" "" chart
        for file in .github/images/kubeblocks-{enterprise,cloud}.txt; do
            reconcile_addon_entries "$file" "docker.io/apecloud/apecloud-addon-charts:${addon}-" "$versions" "$cloud_suffix" image
        done
    done
}

reconcile_addon_entries() {
    local file="$1" prefix="$2" versions="$3" suffix="$4" kind="$5"
    local existing=0 tmp
    [[ -f "$file" ]] || return 0
    # Only new images need insertion before the next section header.
    if [[ "$kind" == image ]] && grep -q "^${prefix}[0-9]" "$file"; then
        existing=1
    fi
    tmp=$(mktemp)
    awk -v prefix="$prefix" -v desired="$versions" -v suffix="$suffix" -v kind="$kind" -v existing="$existing" '
        function emit(    i) {
            if (written) return
            for (i = 1; i <= count; i++) print prefix versions[i] suffix
            written = 1
        }
        BEGIN { count = desired == "" ? 0 : split(desired, versions, " ") }
        # Require a digit after the image prefix so oceanbase never matches oceanbase-proxy.
        index($0, prefix) == 1 && (kind == "chart" || substr($0, length(prefix) + 1, 1) ~ /[0-9]/) {
            emit()
            next
        }
        kind == "image" && !existing && NR > 5 && /^# / { emit() }
        { print }
        END { emit() }
    ' "$file" > "$tmp"
    mv "$tmp" "$file"
}
