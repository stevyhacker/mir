#!/usr/bin/env bash

if [ -z "${SBUILD_PROXY_URL:-}" ]; then
    return 0
fi

# shellcheck disable=SC1091
. /etc/os-release

case "${ID}" in
    debian|ubuntu)
        if ! command -v update-ca-certificates > /dev/null; then
            apt-get update
            apt-get install --yes --no-install-recommends ca-certificates
        fi
        proxy_ca_directory=/usr/local/share/ca-certificates
        proxy_update_ca=update-ca-certificates
        ;;
    fedora)
        if ! command -v update-ca-trust > /dev/null; then
            dnf install ca-certificates
        fi
        proxy_ca_directory=/etc/pki/ca-trust/source/anchors
        proxy_update_ca=update-ca-trust
        ;;
    alpine)
        if ! command -v update-ca-certificates > /dev/null; then
            apk add ca-certificates
        fi
        proxy_ca_directory=/usr/local/share/ca-certificates
        proxy_update_ca=update-ca-certificates
        ;;
    *)
        printf 'Unsupported proxy CA setup for distribution: %s\n' "${ID}" >&2
        return 1
        ;;
esac

install -d "${proxy_ca_directory}"
printf '%s' "${SBUILD_PROXY_CA}" | base64 -d \
    > "${proxy_ca_directory}/mir-sbuild-proxy.crt"
export http_proxy="${SBUILD_PROXY_URL}" https_proxy="${SBUILD_PROXY_URL}"
export no_proxy=localhost,127.0.0.1,::1
unset NO_PROXY
"${proxy_update_ca}"
