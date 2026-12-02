#!/bin/bash

set -eu


show_help() {
cat << EOF
Usage: $(basename "$0") <options>

    -h, --help                    Display help
    -t, --type                    Operation type
                                    1) upgrade version
                                    2) generate release note
    -cv, --cloud-version          KubeBlocks Cloud Version
    -kv, --kubeblocks-version     KubeBlocks Version
    -gv, --gemini-version         Gemini Version
    -ov, --oteld-version          Oteld Version
    -iv, --installer-version      Offline Installer Version
    -dv, --dms-version            Dms Version
    -amv, --apecloud-mcp-version  Apecloud-MCP Version
    -mf, --manifests-file         Cloud Manifests File Path
EOF
}

parse_command_line() {
    while :; do
        case "${1:-}" in
            -h|--help)
                show_help
                exit
                ;;
            -t|--type)
                if [[ -n "${2:-}" ]]; then
                    TYPE="$2"
                    shift
                fi
                ;;
            -cv|--cloud-version)
                if [[ -n "${2:-}" ]]; then
                    CLOUD_VERSION="$2"
                    shift
                fi
                ;;
            -kv|--kubeblocks-version)
                if [[ -n "${2:-}" ]]; then
                    KUBEBLOCKS_VERSIONS="$2"
                    shift
                fi
                ;;
            -gv|--gemini-version)
                if [[ -n "${2:-}" ]]; then
                    GEMINI_VERSION="$2"
                    shift
                fi
                ;;
            -ov|--oteld-version)
                if [[ -n "${2:-}" ]]; then
                    OTELD_VERSION="$2"
                    shift
                fi
                ;;
            -iv|--installer-version)
                if [[ -n "${2:-}" ]]; then
                    OFFLINE_INSTALLER_VERSION="$2"
                    shift
                fi
                ;;
            -dv|--dms-version)
                if [[ -n "${2:-}" ]]; then
                    DMS_VERSION="$2"
                    shift
                fi
                ;;
            -amv|--apecloud-mcp-version)
                if [[ -n "${2:-}" ]]; then
                    APECLOUD_MCP_VERSION="$2"
                    shift
                fi
                ;;
            -mf|--manifests-file)
                if [[ -n "${2:-}" ]]; then
                    MANIFESTS_FILE="$2"
                    shift
                fi
                ;;
            *)
                break
                ;;
        esac

        shift
    done
}

change_cloud_version() {
    echo "$(tput -T xterm setaf 3)change kubeblocks-cloud image version:${CLOUD_VERSION}$(tput -T xterm sgr0)"
    imageFiles=("kubeblocks-cloud.txt" "kubeblocks-enterprise.txt" "kubeblocks-enterprise-patch.txt")
    for imageFile in "${imageFiles[@]}"; do
        echo "change ${imageFile} images tag"
        image_file_path=.github/images/${imageFile}
        HEAD_CLOUD_VERSION="${CLOUD_VERSION%%.*}"
        if [[ "$UNAME" == "Darwin" ]]; then
            sed -i '' "s/^# kubeblocks-enterprise .*/# kubeblocks-enterprise ${CLOUD_VERSION}/" $image_file_path
            sed -i '' "s/^# kubeblocks-enterprise-patch .*/# kubeblocks-enterprise-patch ${CLOUD_VERSION}/" $image_file_path
            sed -i '' "s/^# KubeBlocks-Cloud .*/# KubeBlocks-Cloud ${CLOUD_VERSION}/" $image_file_path
            sed -i '' "s/^docker.io\/apecloud\/openconsole:.*[0-9]/docker.io\/apecloud\/openconsole:${CLOUD_VERSION}/" $image_file_path
            sed -i '' "s/^docker.io\/apecloud\/apiserver:.*/docker.io\/apecloud\/apiserver:${CLOUD_VERSION}/" $image_file_path
            sed -i '' "s/^docker.io\/apecloud\/task-manager:.*/docker.io\/apecloud\/task-manager:${CLOUD_VERSION}/" $image_file_path
            sed -i '' "s/^docker.io\/apecloud\/cubetran-front:.*/docker.io\/apecloud\/cubetran-front:${CLOUD_VERSION}/" $image_file_path
            sed -i '' "s/^docker.io\/apecloud\/cr4w:.*/docker.io\/apecloud\/cr4w:${CLOUD_VERSION}/" $image_file_path
            sed -i '' "s/^docker.io\/apecloud\/kubeblocks-console:.*[0-9]/docker.io\/apecloud\/kubeblocks-console:${CLOUD_VERSION}/" $image_file_path
            sed -i '' "s/^docker.io\/apecloud\/relay:.*/docker.io\/apecloud\/relay:${CLOUD_VERSION}/" $image_file_path
            sed -i '' "s/^docker.io\/apecloud\/sentry:.*/docker.io\/apecloud\/sentry:${CLOUD_VERSION}/" $image_file_path
            sed -i '' "s/^docker.io\/apecloud\/sentry-init:.*/docker.io\/apecloud\/sentry-init:${CLOUD_VERSION}/" $image_file_path
            sed -i '' "s/^docker.io\/apecloud\/kb-cloud-installer:.*/docker.io\/apecloud\/kb-cloud-installer:${CLOUD_VERSION}/" $image_file_path
            sed -i '' "s/^docker.io\/apecloud\/kb-cloud-hook:.*/docker.io\/apecloud\/kb-cloud-hook:${CLOUD_VERSION}/" $image_file_path
            sed -i '' "s/^docker.io\/apecloud\/kb-cloud-docs:.*/docker.io\/apecloud\/kb-cloud-docs:${CLOUD_VERSION}/" $image_file_path
        else
            sed -i "s/^# kubeblocks-enterprise .*/# kubeblocks-enterprise ${CLOUD_VERSION}/" $image_file_path
            sed -i "s/^# kubeblocks-enterprise-patch .*/# kubeblocks-enterprise-patch ${CLOUD_VERSION}/" $image_file_path
            sed -i "s/^# KubeBlocks-Cloud .*/# KubeBlocks-Cloud ${CLOUD_VERSION}/" $image_file_path
            sed -i "s/^docker.io\/apecloud\/openconsole:.*[0-9]/docker.io\/apecloud\/openconsole:${CLOUD_VERSION}/" $image_file_path
            sed -i "s/^docker.io\/apecloud\/apiserver:.*/docker.io\/apecloud\/apiserver:${CLOUD_VERSION}/" $image_file_path
            sed -i "s/^docker.io\/apecloud\/task-manager:.*/docker.io\/apecloud\/task-manager:${CLOUD_VERSION}/" $image_file_path
            sed -i "s/^docker.io\/apecloud\/cubetran-front:.*/docker.io\/apecloud\/cubetran-front:${CLOUD_VERSION}/" $image_file_path
            sed -i "s/^docker.io\/apecloud\/cr4w:.*/docker.io\/apecloud\/cr4w:${CLOUD_VERSION}/" $image_file_path
            sed -i "s/^docker.io\/apecloud\/kubeblocks-console:.*[0-9]/docker.io\/apecloud\/kubeblocks-console:${CLOUD_VERSION}/" $image_file_path
            sed -i "s/^docker.io\/apecloud\/relay:.*/docker.io\/apecloud\/relay:${CLOUD_VERSION}/" $image_file_path
            sed -i "s/^docker.io\/apecloud\/sentry:.*/docker.io\/apecloud\/sentry:${CLOUD_VERSION}/" $image_file_path
            sed -i "s/^docker.io\/apecloud\/sentry-init:.*/docker.io\/apecloud\/sentry-init:${CLOUD_VERSION}/" $image_file_path
            sed -i "s/^docker.io\/apecloud\/kb-cloud-installer:.*/docker.io\/apecloud\/kb-cloud-installer:${CLOUD_VERSION}/" $image_file_path
            sed -i "s/^docker.io\/apecloud\/kb-cloud-hook:.*/docker.io\/apecloud\/kb-cloud-hook:${CLOUD_VERSION}/" $image_file_path
            sed -i "s/^docker.io\/apecloud\/kb-cloud-docs:.*/docker.io\/apecloud\/kb-cloud-docs:${CLOUD_VERSION}/" $image_file_path
        fi
    done
    echo "$(tput -T xterm setaf 3)change kubeblocks-cloud chart version:${CLOUD_VERSION}$(tput -T xterm sgr0)"
    chartFiles=("kubeblocks-cloud.txt" "kubeblocks-enterprise.txt")
    for chartFile in "${chartFiles[@]}"; do
        echo "change ${chartFile} chart version"
        chart_file_path=.github/charts/${chartFile}
        CLOUD_VERSION_TEMP=${CLOUD_VERSION}
        if [[ "${CLOUD_VERSION}" == "v"* ]]; then
            CLOUD_VERSION_TEMP="${CLOUD_VERSION/v/}"
        fi
        if [[ "$UNAME" == "Darwin" ]]; then
            sed -i '' "s/^kubeblocks-cloud:.*/kubeblocks-cloud:${CLOUD_VERSION}/" $chart_file_path
            sed -i '' "s/^kb-cloud-installer:.*/kb-cloud-installer:${CLOUD_VERSION_TEMP}/" $chart_file_path
        else
            sed -i "s/^kubeblocks-cloud:.*/kubeblocks-cloud:${CLOUD_VERSION}/" $chart_file_path
            sed -i "s/^kb-cloud-installer:.*/kb-cloud-installer:${CLOUD_VERSION_TEMP}/" $chart_file_path
        fi
    done
}

change_kubeblocks_versions() {
    echo "$(tput -T xterm setaf 3)change kubeblocks image version:${KUBEBLOCKS_VERSIONS}$(tput -T xterm sgr0)"
    for KUBEBLOCKS_VERSION in $(echo "${KUBEBLOCKS_VERSIONS}" | sed 's/|/ /g'); do
        IFS='.' read -r major_v minor_v rest_v <<< "${KUBEBLOCKS_VERSION}"
        KUBEBLOCKS_VERSION_HEAD="$major_v.$minor_v."

        imageFiles=("kubeblocks.txt" "kubeblocks-enterprise.txt" "kubeblocks-enterprise-patch.txt" "gemini.txt")
        for imageFile in "${imageFiles[@]}"; do
            echo "change ${imageFile} images tag"
            image_file_path=.github/images/${imageFile}
            if [[ "$UNAME" == "Darwin" ]]; then
                sed -i '' "s/^# KubeBlocks v${KUBEBLOCKS_VERSION_HEAD}.*/# KubeBlocks v${KUBEBLOCKS_VERSION}/" $image_file_path
                sed -i '' "s/^docker.io\/apecloud\/kubeblocks:${KUBEBLOCKS_VERSION_HEAD}.*/docker.io\/apecloud\/kubeblocks:${KUBEBLOCKS_VERSION}/" $image_file_path
                sed -i '' "s/^docker.io\/apecloud\/kubeblocks-dataprotection:${KUBEBLOCKS_VERSION_HEAD}.*/docker.io\/apecloud\/kubeblocks-dataprotection:${KUBEBLOCKS_VERSION}/" $image_file_path
                sed -i '' "s/^docker.io\/apecloud\/kubeblocks-datascript:${KUBEBLOCKS_VERSION_HEAD}.*/docker.io\/apecloud\/kubeblocks-datascript:${KUBEBLOCKS_VERSION}/" $image_file_path
                sed -i '' "s/^docker.io\/apecloud\/kubeblocks-tools:${KUBEBLOCKS_VERSION_HEAD}.*/docker.io\/apecloud\/kubeblocks-tools:${KUBEBLOCKS_VERSION}/" $image_file_path
                sed -i '' "s/^docker.io\/apecloud\/kubeblocks-charts:${KUBEBLOCKS_VERSION_HEAD}.*/docker.io\/apecloud\/kubeblocks-charts:${KUBEBLOCKS_VERSION}/" $image_file_path
            else
                sed -i "s/^# KubeBlocks v${KUBEBLOCKS_VERSION_HEAD}.*/# KubeBlocks v${KUBEBLOCKS_VERSION}/" $image_file_path
                sed -i "s/^docker.io\/apecloud\/kubeblocks:${KUBEBLOCKS_VERSION_HEAD}.*/docker.io\/apecloud\/kubeblocks:${KUBEBLOCKS_VERSION}/" $image_file_path
                sed -i "s/^docker.io\/apecloud\/kubeblocks-dataprotection:${KUBEBLOCKS_VERSION_HEAD}.*/docker.io\/apecloud\/kubeblocks-dataprotection:${KUBEBLOCKS_VERSION}/" $image_file_path
                sed -i "s/^docker.io\/apecloud\/kubeblocks-datascript:${KUBEBLOCKS_VERSION_HEAD}.*/docker.io\/apecloud\/kubeblocks-datascript:${KUBEBLOCKS_VERSION}/" $image_file_path
                sed -i "s/^docker.io\/apecloud\/kubeblocks-tools:${KUBEBLOCKS_VERSION_HEAD}.*/docker.io\/apecloud\/kubeblocks-tools:${KUBEBLOCKS_VERSION}/" $image_file_path
                sed -i "s/^docker.io\/apecloud\/kubeblocks-charts:${KUBEBLOCKS_VERSION_HEAD}.*/docker.io\/apecloud\/kubeblocks-charts:${KUBEBLOCKS_VERSION}/" $image_file_path
            fi
        done

        echo "$(tput -T xterm setaf 3)change kubeblocks chart version:${KUBEBLOCKS_VERSION}$(tput -T xterm sgr0)"
        chartFiles=("kubeblocks.txt" "kubeblocks-enterprise.txt")
        for chartFile in "${chartFiles[@]}"; do
            echo "change ${chartFile} chart version"
            chart_file_path=.github/charts/${chartFile}
            if [[ "$UNAME" == "Darwin" ]]; then
                sed -i '' "s/^kubeblocks:${KUBEBLOCKS_VERSION_HEAD}.*/kubeblocks:${KUBEBLOCKS_VERSION}/" $chart_file_path
            else
                sed -i "s/^kubeblocks:${KUBEBLOCKS_VERSION_HEAD}.*/kubeblocks:${KUBEBLOCKS_VERSION}/" $chart_file_path
            fi
        done
    done
}

change_gemini_version() {
    echo "$(tput -T xterm setaf 3)change gemini image version:${GEMINI_VERSION}$(tput -T xterm sgr0)"
    imageFiles=("gemini.txt" "kubeblocks-enterprise.txt" "kubeblocks-enterprise-patch.txt")
    for imageFile in "${imageFiles[@]}"; do
        echo "change ${imageFile} images tag"
        image_file_path=.github/images/${imageFile}
        if [[ "$UNAME" == "Darwin" ]]; then
            sed -i '' "s/^# Gemini .*/# Gemini v${GEMINI_VERSION}/" $image_file_path
            sed -i '' "s/^docker.io\/apecloud\/gemini:.*/docker.io\/apecloud\/gemini:${GEMINI_VERSION}/" $image_file_path
            sed -i '' "s/^docker.io\/apecloud\/gemini-tools:.*/docker.io\/apecloud\/gemini-tools:${GEMINI_VERSION}/" $image_file_path
            sed -i '' "s/^docker.io\/apecloud\/easymetrics:.*/docker.io\/apecloud\/easymetrics:${GEMINI_VERSION}/" $image_file_path
            sed -i '' "s/^docker.io\/apecloud\/sla:.*/docker.io\/apecloud\/sla:${GEMINI_VERSION}/" $image_file_path
        else
            sed -i "s/^# Gemini .*/# Gemini v${GEMINI_VERSION}/" $image_file_path
            sed -i "s/^docker.io\/apecloud\/gemini:.*/docker.io\/apecloud\/gemini:${GEMINI_VERSION}/" $image_file_path
            sed -i "s/^docker.io\/apecloud\/gemini-tools:.*/docker.io\/apecloud\/gemini-tools:${GEMINI_VERSION}/" $image_file_path
            sed -i "s/^docker.io\/apecloud\/easymetrics:.*/docker.io\/apecloud\/easymetrics:${GEMINI_VERSION}/" $image_file_path
            sed -i "s/^docker.io\/apecloud\/sla:.*/docker.io\/apecloud\/sla:${GEMINI_VERSION}/" $image_file_path
        fi
    done

    echo "$(tput -T xterm setaf 3)change gemini chart version:${GEMINI_VERSION}$(tput -T xterm sgr0)"
    chartFiles=("gemini.txt" "kubeblocks-enterprise.txt")
    for chartFile in "${chartFiles[@]}"; do
        echo "change ${chartFile} chart version"
        chart_file_path=.github/charts/${chartFile}
        if [[ "$UNAME" == "Darwin" ]]; then
            sed -i '' "s/^gemini:.*/gemini:${GEMINI_VERSION}/" $chart_file_path
            sed -i '' "s/^gemini-monitor:.*/gemini-monitor:${GEMINI_VERSION}/" $chart_file_path
        else
            sed -i "s/^gemini:.*/gemini:${GEMINI_VERSION}/" $chart_file_path
            sed -i "s/^gemini-monitor:.*/gemini-monitor:${GEMINI_VERSION}/" $chart_file_path
        fi
    done
}

change_oteld_version() {
    echo "$(tput -T xterm setaf 3)change oteld image version:${OTELD_VERSION}$(tput -T xterm sgr0)"
    imageFiles=("gemini.txt" "kubeblocks-enterprise.txt" "kubeblocks-enterprise-patch.txt")
    for imageFile in "${imageFiles[@]}"; do
        echo "change ${imageFile} images tag"
        image_file_path=.github/images/${imageFile}
        if [[ "$UNAME" == "Darwin" ]]; then
            sed -i '' "s/^docker.io\/apecloud\/oteld:0.5.2-k8s21/#docker.io\/apecloud\/oteld:0.5.2-k8s21/" $image_file_path
            sed -i '' "s/^docker.io\/apecloud\/oteld:.*/docker.io\/apecloud\/oteld:${OTELD_VERSION}/" $image_file_path
            sed -i '' "s/^#docker.io\/apecloud\/oteld:0.5.2-k8s21/docker.io\/apecloud\/oteld:0.5.2-k8s21/" $image_file_path
        else
            sed -i "s/^docker.io\/apecloud\/oteld:0.5.2-k8s21/#docker.io\/apecloud\/oteld:0.5.2-k8s21/" $image_file_path
            sed -i "s/^docker.io\/apecloud\/oteld:.*/docker.io\/apecloud\/oteld:${OTELD_VERSION}/" $image_file_path
            sed -i "s/^#docker.io\/apecloud\/oteld:0.5.2-k8s21/docker.io\/apecloud\/oteld:0.5.2-k8s21/" $image_file_path
        fi
    done
}

change_offline_installer_version() {
    echo "$(tput -T xterm setaf 3)change offline installer image version:${OFFLINE_INSTALLER_VERSION}$(tput -T xterm sgr0)"
    imageFiles=("kubeblocks-cloud.txt" "kubeblocks-enterprise.txt" "kubeblocks-enterprise-patch.txt")
    for imageFile in "${imageFiles[@]}"; do
        echo "change ${imageFile} images tag"
        image_file_path=.github/images/${imageFile}
        if [[ "$UNAME" == "Darwin" ]]; then
            sed -i '' "s/^docker.io\/apecloud\/kubeblocks-installer:.*/docker.io\/apecloud\/kubeblocks-installer:${OFFLINE_INSTALLER_VERSION}/" $image_file_path
        else
            sed -i "s/^docker.io\/apecloud\/kubeblocks-installer:.*/docker.io\/apecloud\/kubeblocks-installer:${OFFLINE_INSTALLER_VERSION}/" $image_file_path
        fi
    done
}

change_dms_version() {
    echo "$(tput -T xterm setaf 3)change dms image version:${DMS_VERSION}$(tput -T xterm sgr0)"
    imageFiles=("kubeblocks-cloud.txt" "kubeblocks-enterprise.txt" "kubeblocks-enterprise-patch.txt")
    for imageFile in "${imageFiles[@]}"; do
        echo "change ${imageFile} images tag"
        image_file_path=.github/images/${imageFile}
        if [[ "$UNAME" == "Darwin" ]]; then
            sed -i '' "s/^docker.io\/apecloud\/dms:.*/docker.io\/apecloud\/dms:${DMS_VERSION}/" $image_file_path
        else
            sed -i "s/^docker.io\/apecloud\/dms:.*/docker.io\/apecloud\/dms:${DMS_VERSION}/" $image_file_path
        fi
    done
}

change_apecloud_mcp_version() {
    echo "$(tput -T xterm setaf 3)change apecloud-mcp image version:${APECLOUD_MCP_VERSION}$(tput -T xterm sgr0)"
    imageFiles=("kubeblocks-cloud.txt" "kubeblocks-enterprise.txt" "kubeblocks-enterprise-patch.txt")
    for imageFile in "${imageFiles[@]}"; do
        echo "change ${imageFile} images tag"
        image_file_path=.github/images/${imageFile}
        if [[ "$UNAME" == "Darwin" ]]; then
            sed -i '' "s/^docker.io\/apecloud\/apecloud-mcp:.*/docker.io\/apecloud\/apecloud-mcp:${APECLOUD_MCP_VERSION}/" $image_file_path
        else
            sed -i "s/^docker.io\/apecloud\/apecloud-mcp:.*/docker.io\/apecloud\/apecloud-mcp:${APECLOUD_MCP_VERSION}/" $image_file_path
        fi
    done
}

change_ob_grpc_server_version() {
    echo "$(tput -T xterm setaf 3)change ob-grpc-server image version:${OB_GRPC_SERVER_VERSION}$(tput -T xterm sgr0)"
    imageFiles=("kubeblocks-cloud.txt" "kubeblocks-enterprise.txt" "kubeblocks-enterprise-patch.txt")
    for imageFile in "${imageFiles[@]}"; do
        echo "change ${imageFile} images tag"
        image_file_path=.github/images/${imageFile}
        if [[ "$UNAME" == "Darwin" ]]; then
            sed -i '' "s/^docker.io\/apecloud\/ob-grpc-server:.*/docker.io\/apecloud\/ob-grpc-server:${OB_GRPC_SERVER_VERSION}/" $image_file_path
        else
            sed -i "s/^docker.io\/apecloud\/ob-grpc-server:.*/docker.io\/apecloud\/ob-grpc-server:${OB_GRPC_SERVER_VERSION}/" $image_file_path
        fi
    done
}

change_ape_local_csi_drive_version() {
    echo "$(tput -T xterm setaf 3)change ape-local-csi-driver image version:${APE_LOCAL_CSI_DRIVER_VERSION}$(tput -T xterm sgr0)"
    imageFiles=("ape-local-csi-driver.txt")
    for imageFile in "${imageFiles[@]}"; do
        echo "change ${imageFile} images tag"
        image_file_path=.github/images/${imageFile}
        if [[ "$UNAME" == "Darwin" ]]; then
            sed -i '' "s/^# ape-local-csi-driver .*/# ape-local-csi-driver v${APE_LOCAL_CSI_DRIVER_VERSION}/" $image_file_path
            sed -i '' "s/^docker.io\/apecloud\/ape-local:.*/docker.io\/apecloud\/ape-local:${APE_LOCAL_CSI_DRIVER_VERSION}/" $image_file_path
        else
            sed -i "s/^# ape-local-csi-driver .*/# ape-local-csi-driver v${APE_LOCAL_CSI_DRIVER_VERSION}/" $image_file_path
            sed -i "s/^docker.io\/apecloud\/ape-local:.*/docker.io\/apecloud\/ape-local:${APE_LOCAL_CSI_DRIVER_VERSION}/" $image_file_path
        fi
    done

    echo "$(tput -T xterm setaf 3)change ape-local-csi-driver chart version:${APE_LOCAL_CSI_DRIVER_VERSION}$(tput -T xterm sgr0)"
    chartFiles=("kubeblocks-enterprise.txt")
    for chartFile in "${chartFiles[@]}"; do
        echo "change ${chartFile} chart version"
        chart_file_path=.github/charts/${chartFile}
        if [[ "$UNAME" == "Darwin" ]]; then
            sed -i '' "s/^ape-local-csi-driver:.*/ape-local-csi-driver:${APE_LOCAL_CSI_DRIVER_VERSION}/" $chart_file_path
        else
            sed -i "s/^ape-local-csi-driver:.*/ape-local-csi-driver:${APE_LOCAL_CSI_DRIVER_VERSION}/" $chart_file_path
        fi
    done
}

change_cloud_ape_dts_version() {
    echo "$(tput -T xterm setaf 3)change cloud ape-dts image version:${CLOUD_APE_DTS_VERSION}$(tput -T xterm sgr0)"
    imageFiles=("kubeblocks-cloud.txt" "kubeblocks-enterprise.txt")
    for imageFile in "${imageFiles[@]}"; do
        echo "change ${imageFile} images tag"
        image_file_path=.github/images/${imageFile}
        if [[ "${imageFile}" == "kubeblocks-enterprise.txt" ]]; then
            cloud_line=$(grep -n "apecloud/ape-dts" $image_file_path | head -1 | cut -d: -f1)
            if [[ "$UNAME" == "Darwin" ]]; then
                sed -i '' "${cloud_line}s/^docker.io\/apecloud\/ape-dts:.*/docker.io\/apecloud\/ape-dts:${CLOUD_APE_DTS_VERSION}/" $image_file_path
            else
                sed -i "${cloud_line}s/^docker.io\/apecloud\/ape-dts:.*/docker.io\/apecloud\/ape-dts:${CLOUD_APE_DTS_VERSION}/" $image_file_path
            fi
        else
            if [[ "$UNAME" == "Darwin" ]]; then
                sed -i '' "s/^docker.io\/apecloud\/ape-dts:.*/docker.io\/apecloud\/ape-dts:${CLOUD_APE_DTS_VERSION}/" $image_file_path
            else
                sed -i "s/^docker.io\/apecloud\/ape-dts:.*/docker.io\/apecloud\/ape-dts:${CLOUD_APE_DTS_VERSION}/" $image_file_path
            fi
        fi
    done
}

change_gemini_ape_dts_version() {
    echo "$(tput -T xterm setaf 3)change gemini ape-dts image version:${GEMINI_APE_DTS_VERSION}$(tput -T xterm sgr0)"
    imageFiles=("gemini.txt" "kubeblocks-enterprise.txt")
    for imageFile in "${imageFiles[@]}"; do
        echo "change ${imageFile} images tag"
        image_file_path=.github/images/${imageFile}
        if [[ "${imageFile}" == "kubeblocks-enterprise.txt" ]]; then
            gemini_line=$(grep -n "apecloud/ape-dts" $image_file_path | sed -n '2p' | cut -d: -f1)
            if [[ "$UNAME" == "Darwin" ]]; then
                sed -i '' "${gemini_line}s/^docker.io\/apecloud\/ape-dts:.*/docker.io\/apecloud\/ape-dts:${GEMINI_APE_DTS_VERSION}/" $image_file_path
            else
                sed -i "${gemini_line}s/^docker.io\/apecloud\/ape-dts:.*/docker.io\/apecloud\/ape-dts:${GEMINI_APE_DTS_VERSION}/" $image_file_path
            fi
        else
            if [[ "$UNAME" == "Darwin" ]]; then
                sed -i '' "s/^docker.io\/apecloud\/ape-dts:.*/docker.io\/apecloud\/ape-dts:${GEMINI_APE_DTS_VERSION}/" $image_file_path
            else
                sed -i "s/^docker.io\/apecloud\/ape-dts:.*/docker.io\/apecloud\/ape-dts:${GEMINI_APE_DTS_VERSION}/" $image_file_path
            fi
        fi
    done
}

change_cubetran_platform_version() {
    echo "$(tput -T xterm setaf 3)change cubetran-platform image version:${CUBETRAN_PLATFORM_VERSION}$(tput -T xterm sgr0)"
    imageFiles=("gemini.txt" "kubeblocks-enterprise.txt")
    for imageFile in "${imageFiles[@]}"; do
        echo "change ${imageFile} images tag"
        image_file_path=.github/images/${imageFile}
        if [[ "$UNAME" == "Darwin" ]]; then
            sed -i '' "s/^docker.io\/apecloud\/cubetran-platform:.*/docker.io\/apecloud\/cubetran-platform:${CUBETRAN_PLATFORM_VERSION}/" $image_file_path
        else
            sed -i "s/^docker.io\/apecloud\/cubetran-platform:.*/docker.io\/apecloud\/cubetran-platform:${CUBETRAN_PLATFORM_VERSION}/" $image_file_path
        fi
    done
}

change_kubebench_version() {
    echo "$(tput -T xterm setaf 3)change kubebench image version:${KUBEBENCH_VERSION}$(tput -T xterm sgr0)"
    imageFiles=("kubebench.txt" "kubeblocks-enterprise.txt" "kubeblocks-cloud.txt")
    for imageFile in "${imageFiles[@]}"; do
        echo "change ${imageFile} images tag"
        image_file_path=.github/images/${imageFile}
        if [[ "$UNAME" == "Darwin" ]]; then
            sed -i '' "s/^# kubebench .*/# kubebench v${KUBEBENCH_VERSION}/" $image_file_path
            sed -i '' "s/^docker.io\/apecloud\/kubebench:.*/docker.io\/apecloud\/kubebench:${KUBEBENCH_VERSION}/" $image_file_path
        else
            sed -i "s/^# kubebench .*/# kubebench v${KUBEBENCH_VERSION}/" $image_file_path
            sed -i "s/^docker.io\/apecloud\/kubebench:.*/docker.io\/apecloud\/kubebench:${KUBEBENCH_VERSION}/" $image_file_path
        fi
    done

    echo "$(tput -T xterm setaf 3)change kubebench chart version:${KUBEBENCH_VERSION}$(tput -T xterm sgr0)"
    chartFiles=("kubeblocks-enterprise.txt")
    for chartFile in "${chartFiles[@]}"; do
        echo "change ${chartFile} chart version"
        chart_file_path=.github/charts/${chartFile}
        if [[ "$UNAME" == "Darwin" ]]; then
            sed -i '' "s/^kubebench:.*/kubebench:${KUBEBENCH_VERSION}/" $chart_file_path
        else
            sed -i "s/^kubebench:.*/kubebench:${KUBEBENCH_VERSION}/" $chart_file_path
        fi
    done
}

change_casdoor_version() {
    echo "$(tput -T xterm setaf 3)change casdoor image version:${CASDOOR_VERSION}$(tput -T xterm sgr0)"
    imageFiles=("kubeblocks-enterprise.txt" "kubeblocks-cloud.txt")
    for imageFile in "${imageFiles[@]}"; do
        echo "change ${imageFile} images tag"
        image_file_path=.github/images/${imageFile}
        if [[ "$UNAME" == "Darwin" ]]; then
            sed -i '' "s/^# casdoor .*/# casdoor ${CASDOOR_VERSION}/" $image_file_path
            sed -i '' "s|^docker.io/apecloud/casdoor:.*|docker.io/apecloud/casdoor:${CASDOOR_VERSION}|" $image_file_path
        else
            sed -i "s/^# casdoor .*/# casdoor ${CASDOOR_VERSION}/" $image_file_path
            sed -i "s|^docker.io/apecloud/casdoor:.*|docker.io/apecloud/casdoor:${CASDOOR_VERSION}|" $image_file_path
        fi
    done

    echo "$(tput -T xterm setaf 3)change casdoor chart version:${CASDOOR_VERSION}$(tput -T xterm sgr0)"
    chartFiles=("kubeblocks-enterprise.txt")
    for chartFile in "${chartFiles[@]}"; do
        echo "change ${chartFile} chart version"
        chart_file_path=.github/charts/${chartFile}
        if [[ "$UNAME" == "Darwin" ]]; then
            sed -i '' "s/^casdoor-helm-charts:.*/casdoor-helm-charts:${CASDOOR_VERSION}/" $chart_file_path
        else
            sed -i "s/^casdoor-helm-charts:.*/casdoor-helm-charts:${CASDOOR_VERSION}/" $chart_file_path
        fi
    done
}

change_servicemirror_version() {
    echo "$(tput -T xterm setaf 3)change servicemirror image version:${SERVICEMIRROR_VERSION}$(tput -T xterm sgr0)"
    imageFiles=("kubeblocks-enterprise.txt" "kubeblocks-cloud.txt")
    for imageFile in "${imageFiles[@]}"; do
        echo "change ${imageFile} images tag"
        image_file_path=.github/images/${imageFile}
        if [[ "$UNAME" == "Darwin" ]]; then
            sed -i '' "s/^docker.io\/apecloud\/servicemirror:0.4.*/docker.io\/apecloud\/servicemirror:${SERVICEMIRROR_VERSION}/" $image_file_path
        else
            sed -i "s/^docker.io\/apecloud\/servicemirror:0.4.*/docker.io\/apecloud\/servicemirror:${SERVICEMIRROR_VERSION}/" $image_file_path
        fi
    done
}

update_addon_images_from_manifest() {
    local addon_name="$1"
    
    # Extract all versions for this addon from deploy-manifests.yaml
    mapfile -t versions < <(yq e ".${addon_name}[].version" ${MANIFESTS_FILE} 2>/dev/null || true)
    
    if [[ ${#versions[@]} -eq 0 ]]; then
        echo "  No versions found for ${addon_name} in manifest"
        return
    fi
    
    echo "$(tput -T xterm setaf 3)Updating ${addon_name} images from manifest (${#versions[@]} versions)$(tput -T xterm sgr0)"
    
    # Determine if this addon has ARM-specific files and special handling
    local has_arm_files=0
    local arm_only=0  # For damengdb: only update arm file, skip regular file
    case "$addon_name" in
        damengdb)
            has_arm_files=1
            arm_only=1  # Only update arm file
            ;;
        elasticsearch|mysql|oceanbase|dolphindb)
            has_arm_files=1
            ;;
    esac
    
    # Process each version
    for i in "${!versions[@]}"; do
        local version="${versions[$i]}"
        local major_minor="${version%%.*}"
        local target_dir=""
        
        # Determine target directory based on version prefix
        if [[ "$version" == 0.9.* ]]; then
            target_dir=".github/images/0.9"
        elif [[ "$version" == 1.0.* ]]; then
            target_dir=".github/images/1.0"
        else
            echo "  WARNING: Unknown version prefix for ${addon_name} v${version}, skipping"
            continue
        fi
        
        # List of files to update (regular file and optionally ARM file)
        local files_to_update=()
        
        # For damengdb, only update arm file
        if [[ $arm_only -eq 1 ]]; then
            files_to_update=("${target_dir}/${addon_name}-arm.txt")
        else
            # For other addons, update regular file
            files_to_update=("${target_dir}/${addon_name}.txt")
            # And also arm file if applicable
            if [[ $has_arm_files -eq 1 ]]; then
                files_to_update+=("${target_dir}/${addon_name}-arm.txt")
            fi
        fi
        
        # Process each file (regular and ARM)
        for txt_file in "${files_to_update[@]}"; do
            if [[ ! -f "$txt_file" ]]; then
                echo "  WARNING: File not found: ${txt_file}, skipping"
                continue
            fi
            
            echo "  Processing ${addon_name} v${version} -> ${txt_file}"
            
            # Extract images for this specific version from manifest
            mapfile -t manifest_images < <(yq e ".${addon_name}[${i}].images[]" ${MANIFESTS_FILE} 2>/dev/null || true)
            
            if [[ ${#manifest_images[@]} -eq 0 ]]; then
                echo "    WARNING: No images found for ${addon_name} v${version}"
                continue
            fi
            
            # Apply special filtering rules for ARM-specific files + airgap chart image scheme
            # Per updated scheme: manifest disperses apecloud-addon-charts (with Cloud suffix)
            # under each isAddon:true && type:engine entry; but airgap txts for addons (0.9/1.0)
            # MUST NOT include chart images. All apecloud-addon-charts* are centrally maintained
            # in kubeblocks-enterprise.txt ONLY. upgrade_version.sh, build scripts, consistency
            # checks (airgap_charts_image_check.sh) use enterprise.txt as authoritative source.
            # resolve-addon-chart-images.sh only appends Cloud suffix to normal tags.
            local filtered_images=()
            for img in "${manifest_images[@]}"; do
                local should_include=1
                
                # Filter for new airgap scheme: skip chart images from addon txt files
                if [[ "$img" == *"apecloud-addon-charts"* ]]; then
                    should_include=0
                    echo "    [AIRGAP-SCHEME] Skipping chart image from ${addon_name} txt: $img (centralized in kubeblocks-enterprise.txt)"
                fi
                
                # Check if this is an ARM-specific file
                if [[ "$txt_file" == *"-arm.txt" ]]; then
                    # elasticsearch-arm: exclude versions without arm64 support (6.x, 7.7.x)
                    if [[ "$addon_name" == "elasticsearch" ]]; then
                        if [[ "$img" == *"elasticsearch:6.8.23"* ]] || [[ "$img" == *"kibana:6.8.23"* ]] || \
                           [[ "$img" == *"elasticsearch:7.7.1"* ]] || [[ "$img" == *"kibana:7.7.1"* ]]; then
                            should_include=0
                        fi
                    fi
                    
                    # mysql-arm: exclude 5.7.44 and xtrabackup 2.4
                    if [[ "$addon_name" == "mysql" ]]; then
                        if [[ "$img" == *"mysql:5.7.44"* ]] || \
                           [[ "$img" == *"mysql_audit_log:5.7.44"* ]] || \
                           [[ "$img" == *"percona-xtrabackup:2.4"* ]] || \
                           [[ "$img" == *"xtrabackup:2.4"* ]]; then
                            should_include=0
                        fi
                    fi
                    
                    # oceanbase-arm: exclude ocp suffix
                    if [[ "$addon_name" == "oceanbase" ]]; then
                        if [[ "$img" == *"-ocp"* ]]; then
                            should_include=0
                        fi
                    fi
                    # damengdb-arm: exclude known amd64-only images
                    if [[ "$addon_name" == "damengdb" ]]; then
                        if [[ "$img" == *"dm:8.1.4-20260202"* ]] || \
                           [[ "$img" == *"dm:8.1.4.200"* ]] || \
                           [[ "$img" == *"dm:8.1.5.60"* ]] || \
                           [[ "$img" == *"dmdb-tool:8.1.4-x86"* ]] || \
                           [[ "$img" == *"dmdb-tool:8.1.5-x86"* ]]; then
                            should_include=0
                        fi
                    fi
                    # dolphindb-arm: exclude versions without arm64 support (v3.00.6.4 and v3.00.5.QRT)
                    if [[ "$addon_name" == "dolphindb" ]]; then
                        if [[ "$img" == *"dolphindb:v3.00.6.4"* ]] || [[ "$img" == *"dolphindb:v3.00.5.QRT"* ]]; then
                            should_include=0
                        fi
                    fi
                else
                    # For non-ARM files, apply oceanbase filtering (exclude arm64 suffix)
                    if [[ "$addon_name" == "oceanbase" ]]; then
                        if [[ "$img" == *"-arm64"* ]]; then
                            should_include=0
                        fi
                    fi
                fi
                
                if [[ $should_include -eq 1 ]]; then
                    filtered_images+=("$img")
                fi
            done
            
            # Use filtered images
            manifest_images=("${filtered_images[@]}")
        
        # Read the original file and find where the first comment section ends
        # We need to preserve everything after the first block of images (including other # comments)
        local first_comment_line=1
        local first_image_block_end=0
        local line_num=0
        local found_first_image=0
        
        while IFS= read -r line; do
            line_num=$((line_num + 1))
            
            # Skip empty lines at the beginning
            if [[ $line_num -eq 1 && -z "$line" ]]; then
                continue
            fi
            
            # First line should be the version comment
            if [[ $line_num -eq 1 && "$line" == \#* ]]; then
                first_comment_line=1
                continue
            fi
            
            # Check if this is an image line (starts with docker.io or contains /)
            if [[ "$line" == docker.io/* || "$line" == *"/"* ]] && [[ "$line" != \#* ]]; then
                if [[ $found_first_image -eq 0 ]]; then
                    found_first_image=1
                fi
                first_image_block_end=$line_num
            elif [[ "$line" == \#* ]] && [[ $found_first_image -eq 1 ]]; then
                # Found a new comment section after images, this is where first block ends
                break
            elif [[ -z "$line" ]] && [[ $found_first_image -eq 1 ]]; then
                # Empty line after images might be end of first block
                # Check if next non-empty line is a comment
                local next_line_num=$((line_num + 1))
                local next_line=$(sed -n "${next_line_num}p" "$txt_file")
                if [[ "$next_line" == \#* ]]; then
                    first_image_block_end=$line_num
                    break
                fi
            fi
        done < "$txt_file"
        
        # If we didn't find a clear boundary, assume all content after first comment is first block
        if [[ $first_image_block_end -eq 0 ]]; then
            first_image_block_end=$(wc -l < "$txt_file")
        fi
        
        # Extract content to preserve (everything after first image block)
        local preserved_content=""
        if [[ $first_image_block_end -lt $(wc -l < "$txt_file") ]]; then
            preserved_content=$(tail -n +$((first_image_block_end + 1)) "$txt_file")
        fi
        
        # Create temporary file with new content
        local tmp_file="${txt_file}.tmp"
        
        # Write version comment
        echo "# ${addon_name} v${version}" > "$tmp_file"
        
        # Write images from manifest (add docker.io/ prefix if needed)
        for img in "${manifest_images[@]}"; do
            # Ensure proper prefix
            if [[ "$img" != docker.io/* ]]; then
                echo "docker.io/${img}" >> "$tmp_file"
            else
                echo "$img" >> "$tmp_file"
            fi
        done
        
        # Append preserved content if exists
        if [[ -n "$preserved_content" ]]; then
            # Remove trailing blank lines from preserved content before appending
            local cleaned_content=$(echo "$preserved_content" | sed -e :a -e '/^\n*$/{$d;N;ba' -e '}')
            if [[ -n "$cleaned_content" ]]; then
                echo "$cleaned_content" >> "$tmp_file"
            fi
        fi
        
        # Ensure exactly one trailing newline
        # Simple and reliable approach: use perl to remove all trailing newlines, then add one
        if command -v perl &> /dev/null; then
            perl -pi -e 'chomp if eof' "$tmp_file"  # Remove trailing newlines
            echo "" >> "$tmp_file"  # Add exactly one
        else
            # Fallback: use python if available
            if command -v python3 &> /dev/null; then
                python3 -c "
import sys
with open('$tmp_file', 'r') as f:
    content = f.read()
content = content.rstrip('\\n') + '\\n'
with open('$tmp_file', 'w') as f:
    f.write(content)
"
            else
                # Last resort: manual approach with sed
                # Remove all trailing empty lines
                while [[ $(tail -c 1 "$tmp_file" | wc -l) -eq 1 ]] && [[ -s "$tmp_file" ]]; do
                    if [[ "$UNAME" == "Darwin" ]]; then
                        sed -i '' -e '${/^$/d;}' "$tmp_file"
                    else
                        sed -i -e '${/^$/d;}' "$tmp_file"
                    fi
                done
                echo "" >> "$tmp_file"
            fi
        fi
        
        # Replace original file
        mv "$tmp_file" "$txt_file"
        
        echo "    Updated ${#manifest_images[@]} images for ${addon_name} v${version}"
        done  # End of for txt_file loop
    done  # End of for i loop
}

update_addon_chart_versions_from_manifest() {
    local charts_file=".github/charts/kubeblocks-enterprise.txt"
    
    if [[ ! -f "$charts_file" ]]; then
        echo "Charts file not found: $charts_file"
        return
    fi
    
    echo "$(tput -T xterm setaf 3)Updating addon chart versions in kubeblocks-enterprise.txt$(tput -T xterm sgr0)"
    
    # Debug: Show file state before deduplication
    echo "  DEBUG: File state before deduplication:"
    grep -E "^(mssql|loki):" "$charts_file" | cat -n
    
    # First, deduplicate the entire file to start with a clean state
    echo "  DEBUG: Deduplicating charts file before processing..."
    local lines_before=$(wc -l < "$charts_file")
    local tmp_dedup=$(mktemp)
    awk '!seen[$0]++' "$charts_file" > "$tmp_dedup"
    mv "$tmp_dedup" "$charts_file"
    local lines_after=$(wc -l < "$charts_file")
    echo "  DEBUG: Deduplication complete: ${lines_before} -> ${lines_after} lines"
    
    # Debug: Show file state after deduplication
    echo "  DEBUG: File state after deduplication:"
    grep -E "^(mssql|loki):" "$charts_file" | cat -n
    
    # Dynamically extract all engine addons from manifest
    mapfile -t engine_addons < <(yq e 'with_entries(select(.value[0].type == "engine" and .value[0].isAddon == true)) | keys | .[]' "${MANIFESTS_FILE}" 2>/dev/null || true)
    
    for addon_name in "${engine_addons[@]}"; do
        # Get versions from manifest
        mapfile -t manifest_versions < <(yq e ".${addon_name}[].version" ${MANIFESTS_FILE} 2>/dev/null || true)
        
        if [[ ${#manifest_versions[@]} -eq 0 ]]; then
            # No versions in manifest, skip
            continue
        fi
        
        echo "  Processing ${addon_name}: ${#manifest_versions[@]} version(s) in manifest"
        
        # Get existing versions from charts file
        mapfile -t existing_lines < <(grep "^${addon_name}:" "$charts_file" || true)
        
        echo "    DEBUG: Found ${#existing_lines[@]} existing line(s): ${existing_lines[*]}"
        
        # Build arrays of existing and manifest versions for comparison
        local existing_versions=()
        for line in "${existing_lines[@]}"; do
            if [[ -n "$line" ]]; then
                local ver="${line#*:}"
                existing_versions+=("$ver")
            fi
        done
        
        echo "    DEBUG: Existing versions: ${existing_versions[*]}"
        echo "    DEBUG: Manifest versions: ${manifest_versions[*]}"
        
        # Find versions to add (in manifest but not in existing)
        local versions_to_add=()
        for manifest_ver in "${manifest_versions[@]}"; do
            local found=0
            for existing_ver in "${existing_versions[@]}"; do
                if [[ "$manifest_ver" == "$existing_ver" ]]; then
                    found=1
                    break
                fi
            done
            if [[ $found -eq 0 ]]; then
                echo "    DEBUG: Will add ${addon_name}:${manifest_ver} (not found in existing: ${existing_versions[*]})"
                versions_to_add+=("$manifest_ver")
            else
                echo "    DEBUG: ${addon_name}:${manifest_ver} already exists, skip adding"
            fi
        done
        
        # Find versions to remove (in existing but not in manifest)
        local versions_to_remove=()
        for existing_ver in "${existing_versions[@]}"; do
            local found=0
            for manifest_ver in "${manifest_versions[@]}"; do
                if [[ "$existing_ver" == "$manifest_ver" ]]; then
                    found=1
                    break
                fi
            done
            if [[ $found -eq 0 ]]; then
                versions_to_remove+=("$existing_ver")
            fi
        done
        
        # Update existing versions (match by position) - only update positions that exist in both arrays
        local existing_count=${#existing_lines[@]}
        local manifest_count=${#manifest_versions[@]}
        local min_count=$((existing_count < manifest_count ? existing_count : manifest_count))
        
        for ((idx=0; idx<min_count; idx++)); do
            local manifest_ver="${manifest_versions[$idx]}"
            local existing_line="${existing_lines[$idx]}"
            local existing_ver="${existing_line#*:}"
            
            if [[ "$manifest_ver" != "$existing_ver" ]]; then
                echo "    Updating ${addon_name}:${existing_ver} -> ${addon_name}:${manifest_ver}"
                # Use fixed string replacement instead of regex to avoid escaping issues
                if [[ "$UNAME" == "Darwin" ]]; then
                    local tmp_charts=$(mktemp)
                    awk -v old="$existing_line" -v new="${addon_name}:${manifest_ver}" '{if ($0 == old) print new; else print}' "$charts_file" > "$tmp_charts"
                    mv "$tmp_charts" "$charts_file"
                else
                    local tmp_charts=$(mktemp)
                    awk -v old="$existing_line" -v new="${addon_name}:${manifest_ver}" '{if ($0 == old) print new; else print}' "$charts_file" > "$tmp_charts"
                    mv "$tmp_charts" "$charts_file"
                fi
            fi
        done
        
        # Add new versions (only if manifest has more versions than existing)
        if [[ $manifest_count -gt $existing_count ]]; then
            echo "    DEBUG: versions_to_add count: ${#versions_to_add[@]}, content: ${versions_to_add[*]}"
            for ver in "${versions_to_add[@]}"; do
                echo "    Adding ${addon_name}:${ver}"
                echo "${addon_name}:${ver}" >> "$charts_file"
            done
        else
            echo "    DEBUG: No new versions to add (manifest_count=$manifest_count, existing_count=$existing_count)"
        fi
        
        # Remove obsolete versions (only if existing has more versions than manifest)
        if [[ $existing_count -gt $manifest_count ]]; then
            for ver in "${versions_to_remove[@]}"; do
                echo "    Removing ${addon_name}:${ver}"
                if [[ "$UNAME" == "Darwin" ]]; then
                    sed -i '' "/^${addon_name}:${ver}$/d" "$charts_file"
                else
                    sed -i "/^${addon_name}:${ver}$/d" "$charts_file"
                fi
            done
        fi
    done
    
    echo "$(tput -T xterm setaf 2)Addon chart versions updated successfully$(tput -T xterm sgr0)"
}

update_addon_image_chart_versions_from_manifest() {
    local images_files=(".github/images/kubeblocks-enterprise.txt" ".github/images/kubeblocks-cloud.txt")
    local charts_file=".github/charts/kubeblocks-enterprise.txt"
    local deploy_values_file="$(dirname "${MANIFESTS_FILE}")/deploy-values.yaml"

    echo "$(tput -T xterm setaf 3)Updating addon image chart versions in kubeblocks-enterprise.txt and kubeblocks-cloud.txt$(tput -T xterm sgr0)"

    # Dynamically extract all engine addons from manifest
    mapfile -t engine_addons < <(yq e 'with_entries(select(.value[0].type == "engine" and .value[0].isAddon == true)) | keys | .[]' "${MANIFESTS_FILE}" 2>/dev/null || true)

    for images_file in "${images_files[@]}"; do
        if [[ ! -f "$images_file" ]]; then
            echo "  WARNING: Images file not found: $images_file, skipping"
            continue
        fi

        echo "  Processing file: $images_file"

        for addon_name in "${engine_addons[@]}"; do
            # Skip addons disabled in deploy-values.yaml (e.g. oceanbase-proxy, goldendb, tdsql),
            # consistent with the enable:false exclusion in manifests_charts_image_check.sh.
            # Stale entries for disabled addons are also removed so the txt files self-heal —
            # otherwise the disabled addon's chart image (which is never published) would be
            # pulled by save_images.sh and fail with "manifest unknown".
            if [[ -f "${deploy_values_file}" ]]; then
                enable_val=$(yq e ".${addon_name}.enable" "${deploy_values_file}" 2>/dev/null || echo "true")
                if [[ "${enable_val}" == "false" ]]; then
                    if grep -q "docker.io/apecloud/apecloud-addon-charts:${addon_name}-" "$images_file" 2>/dev/null; then
                        echo "  Removing disabled addon ${addon_name} chart images from $images_file"
                        if [[ "$UNAME" == "Darwin" ]]; then
                            sed -i '' "/docker.io\/apecloud\/apecloud-addon-charts:${addon_name}-/d" "$images_file"
                        else
                            sed -i "/docker.io\/apecloud\/apecloud-addon-charts:${addon_name}-/d" "$images_file"
                        fi
                    else
                        echo "  Skip ${addon_name} chart images, enable is false in deploy-values.yaml"
                    fi
                    continue
                fi
            fi

            # Get versions from manifest
            mapfile -t manifest_versions < <(yq e ".${addon_name}[].version" ${MANIFESTS_FILE} 2>/dev/null || true)
            
            if [[ ${#manifest_versions[@]} -eq 0 ]]; then
                # No versions in manifest, skip
                continue
            fi
            
            # Determine Cloud suffix for new manifest structure (e.g. -v2.3.73)
            # This fixes the bug where chart images in kubeblocks-enterprise.txt were not getting the Cloud suffix
            # New manifest puts full suffixed tag in per-addon images[]; we append here for enterprise.txt
            # Old manifests (no suffix) remain unchanged for compatibility
            local cloud_suffix=""
            if [[ -n "${CLOUD_VERSION:-}" ]]; then
                local cv="${CLOUD_VERSION#v}"
                cloud_suffix="-v${cv}"
                echo "    [CLOUD-SUFFIX] Using cloud suffix '${cloud_suffix}' for ${addon_name} chart images"
            fi
            
            # Check if this addon exists in charts file
            if [[ -f "$charts_file" ]]; then
                local charts_lines=$(grep "^${addon_name}:" "$charts_file" || true)
                if [[ -z "$charts_lines" ]]; then
                    # Addon not in charts file, skip
                    continue
                fi
            fi
            
            # Get existing image chart lines from images file
            # Use word boundary or end-of-pattern matching to avoid matching similar addon names (e.g., oceanbase vs oceanbase-proxy)
            mapfile -t existing_lines < <(grep "docker.io/apecloud/apecloud-addon-charts:${addon_name}-[0-9]" "$images_file" || true)
            
            # Build arrays of existing and manifest versions for comparison
            local existing_versions=()
            for line in "${existing_lines[@]}"; do
                if [[ -n "$line" ]]; then
                    # Extract version from line like docker.io/apecloud/apecloud-addon-charts:addon_name-version
                    # Strip Cloud suffix for comparison (so old no-suffix lines get updated to new suffixed version)
                    local ver="${line#*${addon_name}-}"
                    ver="${ver%% *}"  # Remove any trailing spaces
                    ver="${ver%%-v*}"  # NEW: normalize suffix for base version comparison
                    existing_versions+=("$ver")
                fi
            done
            
            # Find versions to add (in manifest but not in existing)
            local versions_to_add=()
            for manifest_ver in "${manifest_versions[@]}"; do
                local found=0
                for existing_ver in "${existing_versions[@]}"; do
                    if [[ "$manifest_ver" == "$existing_ver" ]]; then
                        found=1
                        break
                    fi
                done
                if [[ $found -eq 0 ]]; then
                    versions_to_add+=("$manifest_ver")
                fi
            done
            
            # Find versions to remove (in existing but not in manifest)
            local versions_to_remove=()
            for existing_ver in "${existing_versions[@]}"; do
                local found=0
                for manifest_ver in "${manifest_versions[@]}"; do
                    if [[ "$existing_ver" == "$manifest_ver" ]]; then
                        found=1
                        break
                    fi
                done
                if [[ $found -eq 0 ]]; then
                    versions_to_remove+=("$existing_ver")
                fi
            done
            
            # Update existing image chart versions (match by position) - only update positions that exist in both arrays
            local existing_count=${#existing_lines[@]}
            local manifest_count=${#manifest_versions[@]}
            local min_count=$((existing_count < manifest_count ? existing_count : manifest_count))
            
            for ((idx=0; idx<min_count; idx++)); do
                local manifest_ver="${manifest_versions[$idx]}"
                local existing_line="${existing_lines[$idx]}"
                local existing_ver="${existing_line#*${addon_name}-}"
                existing_ver="${existing_ver%% *}"  # Extract version
                
                local new_tag="${addon_name}-${manifest_ver}${cloud_suffix}"
                if [[ "$manifest_ver" != "$existing_ver" ]] || [[ -n "$cloud_suffix" && "$existing_line" != *"${cloud_suffix}"* ]]; then
                    echo "    Updating ${existing_line} -> docker.io/apecloud/apecloud-addon-charts:${new_tag}"
                    # Use fixed string replacement instead of regex to avoid escaping issues
                    if [[ "$UNAME" == "Darwin" ]]; then
                        local tmp_images=$(mktemp)
                        awk -v old="$existing_line" -v new="docker.io/apecloud/apecloud-addon-charts:${new_tag}" '{if ($0 == old) print new; else print}' "$images_file" > "$tmp_images"
                        mv "$tmp_images" "$images_file"
                    else
                        local tmp_images=$(mktemp)
                        awk -v old="$existing_line" -v new="docker.io/apecloud/apecloud-addon-charts:${new_tag}" '{if ($0 == old) print new; else print}' "$images_file" > "$tmp_images"
                        mv "$tmp_images" "$images_file"
                    fi
                fi
            done
            
            # Add new image chart versions (only if manifest has more versions than existing)
            if [[ $manifest_count -gt $existing_count ]]; then
                for ver in "${versions_to_add[@]}"; do
                    local new_tag="${addon_name}-${ver}${cloud_suffix}"
                    echo "    Adding docker.io/apecloud/apecloud-addon-charts:${new_tag}"
                    
                    # Find the insertion point: before the first comment line that's not a version comment at the beginning
                    # We want to insert before lines like "# casdoor", "# KubeBlocks", etc.
                    local insert_line=""
                    
                    # Find all comment lines
                    while IFS=: read -r line_num line_content; do
                        # Skip comments at the very beginning of file (lines 1-5)
                        if [[ $line_num -le 5 ]]; then
                            continue
                        fi
                        # This is a good insertion point (before this comment)
                        insert_line=$((line_num - 1))
                        break
                    done < <(grep -n "^# " "$images_file")
                    
                    if [[ -z "$insert_line" ]]; then
                        # If no suitable comment found, append to end
                        echo "docker.io/apecloud/apecloud-addon-charts:${new_tag}" >> "$images_file"
                    else
                        # Insert before the comment line
                        local tmp_images=$(mktemp)
                        head -n "$insert_line" "$images_file" > "$tmp_images"
                        echo "docker.io/apecloud/apecloud-addon-charts:${new_tag}" >> "$tmp_images"
                        tail -n +$((insert_line + 1)) "$images_file" >> "$tmp_images"
                        mv "$tmp_images" "$images_file"
                    fi
                done
            fi
            
            # Remove obsolete image chart versions (only if existing has more versions than manifest)
            if [[ $existing_count -gt $manifest_count ]]; then
                for ver in "${versions_to_remove[@]}"; do
                    echo "    Removing docker.io/apecloud/apecloud-addon-charts:${addon_name}-${ver}*"
                    # Broader pattern to match both old (no suffix) and new (with Cloud suffix) lines
                    if [[ "$UNAME" == "Darwin" ]]; then
                        sed -i '' "/docker.io\/apecloud\/apecloud-addon-charts:${addon_name}-${ver}/d" "$images_file"
                    else
                        sed -i "/docker.io\/apecloud\/apecloud-addon-charts:${addon_name}-${ver}/d" "$images_file"
                    fi
                done
            fi
        done
    done
    
    echo "$(tput -T xterm setaf 2)Addon image chart versions updated successfully$(tput -T xterm sgr0)"
}

update_kubeblocks_enterprise_sections_from_manifest() {
    local enterprise_txt=".github/images/kubeblocks-enterprise.txt"
    
    if [[ ! -f "$enterprise_txt" ]]; then
        echo "  WARNING: kubeblocks-enterprise.txt not found, skipping"
        return
    fi
    
    echo "$(tput -T xterm setaf 3)Checking and updating kubeblocks-enterprise.txt target sections$(tput -T xterm sgr0)"
    
    # Define the 5 target sections and their corresponding charts in manifests
    declare -A section_charts
    section_charts=(
        ["KubeBlocks-Cloud"]="kubeblocks-cloud kb-cloud-installer"
        ["KubeBlocks v"]="kubeblocks"
        ["Gemini v"]="gemini gemini-monitor"
        ["Minio"]="minio"
        ["Loki"]="loki"
    )
    
    # Images to skip (as defined in airgap_charts_image_check.sh)
    local skip_images=(
        "apecloud/postgres-exporter:v0.13.2"
        "apecloud/kubeblocks-tools:1.0.0"
    )
    
    for section_keyword in "${!section_charts[@]}"; do
        echo "  Processing section: ${section_keyword}"
        
        # Find the line number where this section starts in txt file
        local section_start_line=0
        local line_num=0
        while IFS= read -r line; do
            line_num=$((line_num + 1))
            if [[ "$line" == \#*"${section_keyword}"* ]]; then
                section_start_line=$line_num
                break
            fi
        done < "$enterprise_txt"
        
        if [[ $section_start_line -eq 0 ]]; then
            echo "    WARNING: Section '${section_keyword}' not found in txt file"
            continue
        fi
        
        # Find the end of this section (next comment line or EOF)
        local section_end_line=0
        line_num=0
        while IFS= read -r line; do
            line_num=$((line_num + 1))
            if [[ $line_num -le $section_start_line ]]; then
                continue
            fi
            if [[ "$line" == \#* ]]; then
                section_end_line=$((line_num - 1))
                break
            fi
        done < "$enterprise_txt"
        
        # If no next comment found, section goes to end of file
        if [[ $section_end_line -eq 0 ]]; then
            section_end_line=$(wc -l < "$enterprise_txt")
        fi
        
        # Collect images from manifests for this section
        declare -A manifest_images_map
        local charts="${section_charts[$section_keyword]}"
        
        for chart in $charts; do
            # Extract target version from txt comment (e.g., "# KubeBlocks v1.0.3-beta.5")
            local target_version=""
            local ver_line=$(sed -n "${section_start_line}p" "$enterprise_txt")
            if [[ "$ver_line" == \#* ]]; then
                target_version=$(echo "$ver_line" | sed -n 's/.*[vV]\([0-9][^ ]*\).*/\1/p')
            fi
            
            # For charts with multiple versions (kubeblocks, minio, loki), filter by version
            if [[ -n "$target_version" && ("$chart" == "kubeblocks" || "$chart" == "minio" || "$chart" == "loki") ]]; then
                # Get all versions for this chart
                local all_versions=$(yq e '[.'${chart}'[].version] | .[]' ${MANIFESTS_FILE} 2>/dev/null)
                local matched_version=""
                for ver in $all_versions; do
                    local ver_clean=${ver#v}
                    local target_clean=${target_version#v}
                    if [[ "$ver_clean" == "$target_clean" ]]; then
                        matched_version="$ver"
                        break
                    fi
                done
                
                if [[ -n "$matched_version" ]]; then
                    # Only get images for matched version
                    local chart_images=$(yq e '.'${chart}'[] | select(.version == "'${matched_version}'") | .images[]' ${MANIFESTS_FILE} 2>/dev/null)
                    if [[ -n "$chart_images" ]]; then
                        while IFS= read -r img; do
                            if [[ -n "$img" ]]; then
                                # Remove docker.io/ prefix to match txt format
                                local normalized_img=$(echo "$img" | sed 's|^docker.io/||')
                                
                                # Skip images that are already handled by other update functions:
                                # 1. apecloud-addon-charts: handled by update_addon_image_chart_versions_from_manifest()
                                # 2. openconsole and other cloud components: handled by sed commands at the beginning
                                # 3. kubeblocks core images: handled by sed commands with KUBEBLOCKS_VERSIONS
                                # 4. gemini images: handled by sed commands with GEMINI_VERSION
                                # 5. Other specific images: handled by their respective version variables
                                case "$normalized_img" in
                                    apecloud/apecloud-addon-charts:*) continue ;;
                                    apecloud/openconsole:*) continue ;;
                                    apecloud/apiserver:*) continue ;;
                                    apecloud/task-manager:*) continue ;;
                                    apecloud/cubetran-front:*) continue ;;
                                    apecloud/cr4w:*) continue ;;
                                    apecloud/kubeblocks-console:*) continue ;;
                                    apecloud/relay:*) continue ;;
                                    apecloud/sentry:*) continue ;;
                                    apecloud/sentry-init:*) continue ;;
                                    apecloud/kb-cloud-installer:*) continue ;;
                                    apecloud/kb-cloud-hook:*) continue ;;
                                    apecloud/kb-cloud-docs:*) continue ;;
                                    apecloud/kubeblocks-dataprotection:*) continue ;;
                                    apecloud/kubeblocks-datascript:*) continue ;;
                                    apecloud/kubeblocks-tools:*) continue ;;
                                    apecloud/kubeblocks-charts:*) continue ;;
                                    apecloud/gemini-tools:*) continue ;;
                                    apecloud/easymetrics:*) continue ;;
                                    apecloud/sla:*) continue ;;
                                    apecloud/oteld:*) continue ;;
                                    apecloud/kubeblocks-installer:*) continue ;;
                                    apecloud/dms:*) continue ;;
                                    apecloud/apecloud-mcp:*) continue ;;
                                    apecloud/ob-grpc-server:*) continue ;;
                                    apecloud/ape-local:*) continue ;;
                                    apecloud/ape-dts:*) continue ;;
                                    apecloud/cubetran-platform:*) continue ;;
                                    apecloud/kubebench:*) continue ;;
                                esac
                                
                                # Check if image should be skipped
                                local should_skip=0
                                for skip_img in "${skip_images[@]}"; do
                                    if [[ "$normalized_img" == "$skip_img" ]]; then
                                        should_skip=1
                                        break
                                    fi
                                done
                                if [[ $should_skip -eq 0 ]]; then
                                    manifest_images_map["$normalized_img"]=1
                                fi
                            fi
                        done <<< "$chart_images"
                    fi
                else
                    echo "    WARNING: No matching version found for ${chart} in manifests (looking for ${target_version})"
                fi
            else
                # For charts without version filtering (kubeblocks-cloud, gemini, etc.), get all images
                local chart_images=$(yq e '.'${chart}'[].images[]' ${MANIFESTS_FILE} 2>/dev/null)
                if [[ -n "$chart_images" ]]; then
                    while IFS= read -r img; do
                        if [[ -n "$img" ]]; then
                            # Remove docker.io/ prefix to match txt format
                            local normalized_img=$(echo "$img" | sed 's|^docker.io/||')
                            
                            # Skip images that are already handled by other update functions (same list as above)
                            case "$normalized_img" in
                                apecloud/apecloud-addon-charts:*) continue ;;
                                apecloud/openconsole:*) continue ;;
                                apecloud/apiserver:*) continue ;;
                                apecloud/task-manager:*) continue ;;
                                apecloud/cubetran-front:*) continue ;;
                                apecloud/cr4w:*) continue ;;
                                apecloud/kubeblocks-console:*) continue ;;
                                apecloud/relay:*) continue ;;
                                apecloud/sentry:*) continue ;;
                                apecloud/sentry-init:*) continue ;;
                                apecloud/kb-cloud-installer:*) continue ;;
                                apecloud/kb-cloud-hook:*) continue ;;
                                apecloud/kb-cloud-docs:*) continue ;;
                                apecloud/kubeblocks-dataprotection:*) continue ;;
                                apecloud/kubeblocks-datascript:*) continue ;;
                                apecloud/kubeblocks-tools:*) continue ;;
                                apecloud/kubeblocks-charts:*) continue ;;
                                apecloud/gemini-tools:*) continue ;;
                                apecloud/easymetrics:*) continue ;;
                                apecloud/sla:*) continue ;;
                                apecloud/oteld:*) continue ;;
                                apecloud/kubeblocks-installer:*) continue ;;
                                apecloud/dms:*) continue ;;
                                apecloud/apecloud-mcp:*) continue ;;
                                apecloud/ob-grpc-server:*) continue ;;
                                apecloud/ape-local:*) continue ;;
                                apecloud/ape-dts:*) continue ;;
                                apecloud/cubetran-platform:*) continue ;;
                                apecloud/kubebench:*) continue ;;
                            esac
                            
                            # Check if image should be skipped
                            local should_skip=0
                            for skip_img in "${skip_images[@]}"; do
                                if [[ "$normalized_img" == "$skip_img" ]]; then
                                    should_skip=1
                                    break
                                fi
                            done
                            if [[ $should_skip -eq 0 ]]; then
                                manifest_images_map["$normalized_img"]=1
                            fi
                        fi
                    done <<< "$chart_images"
                fi
            fi
        done
        
        # Now check and fix issues one by one
        local fixed_count=0
        
        for manifest_image in "${!manifest_images_map[@]}"; do
            local manifest_img_name=$(echo "$manifest_image" | cut -d':' -f1)
            local manifest_img_tag=$(echo "$manifest_image" | rev | cut -d':' -f1 | rev)
            
            # Search for this image name in current section
            local found_in_section=0
            local line_to_update=0
            
            line_num=$section_start_line
            while IFS= read -r line; do
                line_num=$((line_num + 1))
                if [[ $line_num -gt $section_end_line ]]; then
                    break
                fi
                
                if [[ -n "$line" && "$line" != \#* ]]; then
                    # Normalize the line to match manifest format (remove docker.io/ prefix)
                    local normalized_line=$(echo "$line" | sed 's|^docker.io/||')
                    local existing_img_name=$(echo "$normalized_line" | cut -d':' -f1)
                    local existing_img_tag=$(echo "$normalized_line" | rev | cut -d':' -f1 | rev)
                    
                    # Special handling for images where tag distinguishes different components:
                    # 1. apecloud-addon-charts (tag contains addon name)
                    # 2. openconsole (multiple variants with different tags)
                    if [[ "$existing_img_name" == "apecloud/apecloud-addon-charts" || 
                          "$manifest_img_name" == "apecloud/apecloud-addon-charts" ||
                          "$existing_img_name" == "apecloud/openconsole" || 
                          "$manifest_img_name" == "apecloud/openconsole" ]]; then
                        # For these images, compare the entire image string
                        if [[ "$normalized_line" == "$manifest_image" ]]; then
                            found_in_section=1
                            # Exact match, no update needed
                            break
                        fi
                    elif [[ "$existing_img_name" == "$manifest_img_name" ]]; then
                        # For other images, compare by name and check tag
                        found_in_section=1
                        # Check if tag needs update
                        if [[ "$existing_img_tag" != "$manifest_img_tag" ]]; then
                            # Fix: update tag in-place, keep original format (with or without docker.io/)
                            if [[ "$UNAME" == "Darwin" ]]; then
                                sed -i '' "${line_num}s|^.*$|${line%%:*}:${manifest_img_tag}|" "$enterprise_txt"
                            else
                                sed -i "${line_num}s|^.*$|${line%%:*}:${manifest_img_tag}|" "$enterprise_txt"
                            fi
                            echo "    Fixed tag: ${line} -> ${line%%:*}:${manifest_img_tag}"
                            fixed_count=$((fixed_count + 1))
                        fi
                        break
                    fi
                fi
            done < <(sed -n "$((section_start_line + 1)),${section_end_line}p" "$enterprise_txt")
            
            # If not found, add to end of section
            if [[ $found_in_section -eq 0 ]]; then
                # Ensure docker.io/ prefix is present
                local img_to_add="$manifest_image"
                if [[ "$manifest_image" != docker.io/* ]]; then
                    img_to_add="docker.io/$manifest_image"
                fi
                
                # Use a temporary file approach for more reliable line insertion
                local tmp_file=$(mktemp)
                local current_line=0
                while IFS= read -r txt_line; do
                    current_line=$((current_line + 1))
                    echo "$txt_line" >> "$tmp_file"
                    # After writing the section_end_line, add the new image
                    if [[ $current_line -eq $section_end_line ]]; then
                        echo "$img_to_add" >> "$tmp_file"
                    fi
                done < "$enterprise_txt"
                mv "$tmp_file" "$enterprise_txt"
                
                echo "    Added missing: ${img_to_add}"
                fixed_count=$((fixed_count + 1))
                section_end_line=$((section_end_line + 1))
            fi
        done
        
        if [[ $fixed_count -eq 0 ]]; then
            echo "    No changes needed"
        else
            echo "    Fixed ${fixed_count} issue(s)"
        fi
        
        unset manifest_images_map
    done
    
    echo "$(tput -T xterm setaf 2)kubeblocks-enterprise.txt target sections updated successfully$(tput -T xterm sgr0)"
}

update_kubebench_images_from_manifest() {
    local kubebench_txt=".github/images/kubebench.txt"

    if [[ ! -f "$kubebench_txt" ]]; then
        echo "  WARNING: kubebench.txt not found, skipping"
        return
    fi

    echo "$(tput -T xterm setaf 3)Updating kubebench images from manifest$(tput -T xterm sgr0)"

    # Extract version from manifest
    local version=$(yq e ".kubebench[0].version" ${MANIFESTS_FILE} 2>/dev/null || true)
    if [[ -z "$version" ]]; then
        echo "  No version found for kubebench in manifest"
        return
    fi

    # Extract images from manifest
    mapfile -t manifest_images < <(yq e ".kubebench[0].images[]" ${MANIFESTS_FILE} 2>/dev/null || true)

    if [[ ${#manifest_images[@]} -eq 0 ]]; then
        echo "  WARNING: No images found for kubebench"
        return
    fi

    # Create temporary file with new content
    local tmp_file="${kubebench_txt}.tmp"

    # Write version comment
    echo "# kubebench v${version}" > "$tmp_file"

    # Write images from manifest (add docker.io/ prefix if needed)
    for img in "${manifest_images[@]}"; do
        if [[ "$img" != docker.io/* ]]; then
            echo "docker.io/${img}" >> "$tmp_file"
        else
            echo "$img" >> "$tmp_file"
        fi
    done

    # Ensure exactly one trailing newline
    if command -v perl &> /dev/null; then
        perl -pi -e 'chomp if eof' "$tmp_file"
        echo "" >> "$tmp_file"
    else
        echo "" >> "$tmp_file"
    fi

    # Replace original file
    mv "$tmp_file" "$kubebench_txt"

    echo "    Updated ${#manifest_images[@]} images for kubebench v${version}"
}

generate_release_note() {
    release_note_dir="./docs/release-notes"
    if [[ ! -d "${release_note_dir}" ]]; then
        mkdir -p ${release_note_dir}
    fi
    release_note_file="./docs/release-notes/${CLOUD_VERSION}.md"
    kubeblocks_enterprise_txt="./.github/images/kubeblocks-enterprise.txt"
    cp -r "$kubeblocks_enterprise_txt" "$release_note_file"
    
    # add apps images to release note
    imageFiles=("ape-local-csi-driver" "kubebench")
    for imageFile in "${imageFiles[@]}"; do
        echo "add ${imageFile} to release note "
        image_file_path=.github/images/${imageFile}.txt
        if [[ -f "${image_file_path}" ]]; then
            cat ${image_file_path} >> "$release_note_file"
        fi
    done

    # add addons images to release note
    mapfile -t addon_files < <(yq e 'with_entries(select(.value[0].type == "engine" and .value[0].isAddon == true)) | keys | .[]' "${MANIFESTS_FILE}" 2>/dev/null || true)
    for addon_name in "${addon_files[@]}"; do
        # 0.9 directory: damengdb uses -arm variant
        if [[ "${addon_name}" == "damengdb" ]]; then
            image_file_path=".github/images/0.9/${addon_name}-arm.txt"
        else
            image_file_path=".github/images/0.9/${addon_name}.txt"
        fi
        if [[ -f "${image_file_path}" ]]; then
            echo "add ${addon_name} (0.9) to release note"
            cat ${image_file_path} >> "$release_note_file"
        fi

        # 1.0 directory: oceanbase and dolphindb use -arm variant
        if [[ "${addon_name}" == "oceanbase" || "${addon_name}" == "dolphindb" ]]; then
            image_file_path=".github/images/1.0/${addon_name}-arm.txt"
        else
            image_file_path=".github/images/1.0/${addon_name}.txt"
        fi
        if [[ -f "${image_file_path}" ]]; then
            echo "add ${addon_name} (1.0) to release note"
            cat ${image_file_path} >> "$release_note_file"
        fi
    done
    git add "$release_note_file"
}

main() {
    local TYPE=""
    local UNAME=`uname -s`
    local CLOUD_VERSION=""
    local KUBEBLOCKS_VERSIONS=""
    local GEMINI_VERSION=""
    local OTELD_VERSION=""
    local OFFLINE_INSTALLER_VERSION=""
    local DMS_VERSION=""
    local MANIFESTS_FILE=""
    local APE_LOCAL_CSI_DRIVER_VERSION=""
    local CLOUD_APE_DTS_VERSION=""
    local GEMINI_APE_DTS_VERSION=""
    local CUBETRAN_PLATFORM_VERSION=""
    local KUBEBENCH_VERSION=""
    local SERVICEMIRROR_VERSION=""
    local OB_GRPC_SERVER_VERSION=""
    local APECLOUD_MCP_VERSION=""
    local CASDOOR_VERSION=""

    parse_command_line "$@"

    echo "CLOUD_VERSION:"${CLOUD_VERSION}
    echo "KUBEBLOCKS_VERSIONS:"${KUBEBLOCKS_VERSIONS}
    echo "GEMINI_VERSION:"${GEMINI_VERSION}
    echo "OTELD_VERSION:"${OTELD_VERSION}
    echo "OFFLINE_INSTALLER_VERSION:"${OFFLINE_INSTALLER_VERSION}
    echo "DMS_VERSION:"${DMS_VERSION}

    case $TYPE in
        1)
            if [[ -n "$MANIFESTS_FILE" && -f "${MANIFESTS_FILE}" ]]; then
                CLOUD_VERSION=$(yq e ".kubeblocks-cloud[0].version"  ${MANIFESTS_FILE})
                KUBEBLOCKS_VERSIONS=$(yq e '[.kubeblocks[].version] | join("|")' ${MANIFESTS_FILE})
                GEMINI_VERSION=$(yq e ".gemini[0].version"  ${MANIFESTS_FILE})
                APE_LOCAL_CSI_DRIVER_VERSION=$(yq e ".ape-local-csi-driver[0].version"  ${MANIFESTS_FILE})
                CASDOOR_VERSION=$(yq e ".casdoor-helm-charts[0].version"  ${MANIFESTS_FILE})

                OTELD_IMAGE=$(yq e ".gemini-monitor[0].images[]"  ${MANIFESTS_FILE} | (grep "apecloud/oteld:" || true))
                if [[ -n "$OTELD_IMAGE" ]]; then
                    OTELD_VERSION="${OTELD_IMAGE#*:}"
                fi

                OFFLINE_INSTALLER_IMAGE=$(yq e ".kubeblocks-cloud[0].images[]"  ${MANIFESTS_FILE} | (grep "apecloud/kubeblocks-installer:" || true))
                if [[ -n "$OFFLINE_INSTALLER_IMAGE" ]]; then
                    OFFLINE_INSTALLER_VERSION="${OFFLINE_INSTALLER_IMAGE#*:}"
                fi

                DMS_IMAGE=$(yq e ".kubeblocks-cloud[0].images[]"  ${MANIFESTS_FILE} | (grep "apecloud/dms:" || true))
                DMS_IMAGE="${DMS_IMAGE%%$'\n'*}"
                if [[ -n "$DMS_IMAGE" ]]; then
                    DMS_VERSION="${DMS_IMAGE#*:}"
                fi

                APECLOUD_MCP_IMAGE=$(yq e ".kubeblocks-cloud[0].images[]"  ${MANIFESTS_FILE} | (grep "apecloud/apecloud-mcp:" || true))
                if [[ -n "$APECLOUD_MCP_IMAGE" ]]; then
                    APECLOUD_MCP_VERSION="${APECLOUD_MCP_IMAGE#*:}"
                fi

                OB_GRPC_SERVER_IMAGE=$(yq e ".kubeblocks-cloud[0].images[]"  ${MANIFESTS_FILE} | (grep "apecloud/ob-grpc-server:" || true))
                if [[ -n "$OB_GRPC_SERVER_IMAGE" ]]; then
                    OB_GRPC_SERVER_VERSION="${OB_GRPC_SERVER_IMAGE#*:}"
                fi

                CLOUD_APE_DTS_IMAGE=$(yq e ".kubeblocks-cloud[0].images[]"  ${MANIFESTS_FILE} | (grep "apecloud/ape-dts:" || true))
                if [[ -n "$CLOUD_APE_DTS_IMAGE" ]]; then
                    CLOUD_APE_DTS_VERSION="${CLOUD_APE_DTS_IMAGE#*:}"
                fi

                GEMINI_APE_DTS_IMAGE=$(yq e ".gemini[0].images[]"  ${MANIFESTS_FILE} | (grep "apecloud/ape-dts:" || true))
                if [[ -n "$GEMINI_APE_DTS_IMAGE" ]]; then
                    GEMINI_APE_DTS_VERSION="${GEMINI_APE_DTS_IMAGE#*:}"
                fi

                CUBETRAN_PLATFORM_IMAGE=$(yq e ".gemini[0].images[]"  ${MANIFESTS_FILE} | (grep "apecloud/cubetran-platform:" || true))
                if [[ -n "$CUBETRAN_PLATFORM_IMAGE" ]]; then
                    CUBETRAN_PLATFORM_VERSION="${CUBETRAN_PLATFORM_IMAGE#*:}"
                fi

                KUBEBENCH_VERSION=$(yq e ".kubebench[0].version"  ${MANIFESTS_FILE})
                if [[ "${KUBEBENCH_VERSION}" == "v"* ]]; then
                    KUBEBENCH_VERSION="${KUBEBENCH_VERSION/v/}"
                fi

                echo "MANIFESTS CLOUD_VERSION:"${CLOUD_VERSION}
                echo "MANIFESTS KUBEBLOCKS_VERSIONS:"${KUBEBLOCKS_VERSIONS}
                echo "MANIFESTS GEMINI_VERSION:"${GEMINI_VERSION}
                echo "MANIFESTS OTELD_VERSION:"${OTELD_VERSION}
                echo "MANIFESTS OFFLINE_INSTALLER_VERSION:"${OFFLINE_INSTALLER_VERSION}
                echo "MANIFESTS DMS_VERSION:"${DMS_VERSION}
                echo "MANIFESTS APECLOUD_MCP_VERSION:"${APECLOUD_MCP_VERSION}
                echo "MANIFESTS OB_GRPC_SERVER_VERSION:${OB_GRPC_SERVER_VERSION}"
                echo "MANIFESTS APE_LOCAL_CSI_DRIVER_VERSION:${APE_LOCAL_CSI_DRIVER_VERSION}"
                echo "MANIFESTS CLOUD_APE_DTS_VERSION:${CLOUD_APE_DTS_VERSION}"
                echo "MANIFESTS GEMINI_APE_DTS_VERSION:${GEMINI_APE_DTS_VERSION}"
                echo "MANIFESTS CUBETRAN_PLATFORM_VERSION:${CUBETRAN_PLATFORM_VERSION}"
                echo "MANIFESTS KUBEBENCH_VERSION:${KUBEBENCH_VERSION}"
                echo "MANIFESTS CASDOOR_VERSION:${CASDOOR_VERSION}"
            fi


            if [[ -n "$CLOUD_VERSION" ]]; then
                if [[ "${CLOUD_VERSION}" != "v"* ]]; then
                    CLOUD_VERSION="v${CLOUD_VERSION}"
                fi
                change_cloud_version
            fi

            if [[ -n "$KUBEBLOCKS_VERSIONS" ]]; then
                if [[ "${KUBEBLOCKS_VERSIONS}" == "v"* ]]; then
                    KUBEBLOCKS_VERSIONS="${KUBEBLOCKS_VERSIONS//v/}"
                fi
                change_kubeblocks_versions
            fi

            if [[ -n "$GEMINI_VERSION" ]]; then
                if [[ "${GEMINI_VERSION}" == "v"* ]]; then
                    GEMINI_VERSION="${GEMINI_VERSION/v/}"
                fi
                change_gemini_version
            fi

            if [[ -n "$OTELD_VERSION" ]]; then
                if [[ "${OTELD_VERSION}" == "v"* ]]; then
                    OTELD_VERSION="${OTELD_VERSION/v/}"
                fi
                change_oteld_version
            fi

            if [[ -n "$OFFLINE_INSTALLER_VERSION" ]]; then
                if [[ "${OFFLINE_INSTALLER_VERSION}" != *"-offline" ]]; then
                    OFFLINE_INSTALLER_VERSION="${OFFLINE_INSTALLER_VERSION}-offline"
                fi
                change_offline_installer_version
            fi

            if [[ -n "$DMS_VERSION" ]]; then
                if [[ "${DMS_VERSION}" == "v"* ]]; then
                    $DMS_VERSION="${DMS_VERSION/v/}"
                fi
                change_dms_version
            fi

            if [[ -n "$APECLOUD_MCP_VERSION" ]]; then
                if [[ "${APECLOUD_MCP_VERSION}" == "v"* ]]; then
                    APECLOUD_MCP_VERSION="${APECLOUD_MCP_VERSION/v/}"
                fi
                change_apecloud_mcp_version
            fi

            if [[ -n "$OB_GRPC_SERVER_VERSION" ]]; then
                if [[ "${OB_GRPC_SERVER_VERSION}" == "v"* ]]; then
                    OB_GRPC_SERVER_VERSION="${OB_GRPC_SERVER_VERSION/v/}"
                fi
                change_ob_grpc_server_version
            fi

            if [[ -n "$APE_LOCAL_CSI_DRIVER_VERSION" ]]; then
                change_ape_local_csi_drive_version
            fi

            if [[ -n "$CLOUD_APE_DTS_VERSION" ]]; then
                change_cloud_ape_dts_version
            fi

            if [[ -n "$GEMINI_APE_DTS_VERSION" ]]; then
                change_gemini_ape_dts_version
            fi

            if [[ -n "$CUBETRAN_PLATFORM_VERSION" ]]; then
                change_cubetran_platform_version
            fi

            if [[ -n "$KUBEBENCH_VERSION" ]]; then
                change_kubebench_version
            fi

            if [[ -n "$SERVICEMIRROR_VERSION" ]]; then
                change_servicemirror_version
            fi

            if [[ -n "$CASDOOR_VERSION" ]]; then
                change_casdoor_version
            fi

            # Update addon images from deploy-manifests.yaml
            if [[ -n "$MANIFESTS_FILE" && -f "${MANIFESTS_FILE}" ]]; then
                echo "$(tput -T xterm setaf 3)Updating addon images from manifest$(tput -T xterm sgr0)"
                # Dynamically extract all engine addons from manifest
                mapfile -t engine_addons < <(yq e 'with_entries(select(.value[0].type == "engine" and .value[0].isAddon == true)) | keys | .[]' "${MANIFESTS_FILE}" 2>/dev/null || true)

                for addon_name in "${engine_addons[@]}"; do
                    update_addon_images_from_manifest "$addon_name"
                done
                
                # Update addon chart versions in kubeblocks-enterprise.txt
                update_addon_chart_versions_from_manifest
                
                # Update addon image chart versions in kubeblocks-enterprise.txt
                update_addon_image_chart_versions_from_manifest
                
                # Update kubeblocks-enterprise.txt target sections (5 key sections)
                update_kubeblocks_enterprise_sections_from_manifest

                # Update kubebench images from manifest
                update_kubebench_images_from_manifest
            fi
        ;;
        2)
            if [[ -n "$CLOUD_VERSION" ]]; then
                if [[ "${CLOUD_VERSION}" != "v"* ]]; then
                    CLOUD_VERSION="v${CLOUD_VERSION}"
                fi
                generate_release_note
            fi
        ;;
        *)
            show_help
        ;;
    esac
}

main "$@"
