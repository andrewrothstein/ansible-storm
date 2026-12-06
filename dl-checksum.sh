#!/usr/bin/env sh
set -e
MIRROR=https://downloads.apache.org/storm
# superseded releases are only kept here
ARCHIVE=https://archive.apache.org/dist/storm

fetch() {
    curl -fsSL --proto '=https' --tlsv1.2 "$1"
}

dl_ver() {
    local ver=$1
    local file="apache-storm-${ver}.tar.gz"
    local url="${MIRROR}/apache-storm-${ver}/${file}.sha512"
    local sums
    if ! sums=$(fetch "$url" 2>/dev/null); then
        url="${ARCHIVE}/apache-storm-${ver}/${file}.sha512"
        if ! sums=$(fetch "$url"); then
            echo "ERROR: no checksum file for ${file} in ${MIRROR} or ${ARCHIVE}" >&2
            exit 1
        fi
    fi
    local hash
    hash=$(printf '%s\n' "$sums" | awk -v f="$file" '$2 == f || $2 == "*" f { print tolower($1) }')
    if ! printf '%s' "$hash" | grep -Eq '^[0-9a-f]{128}$'; then
        echo "ERROR: no valid sha512 for ${file} at ${url}" >&2
        exit 1
    fi
    printf "  # %s\n" "$url"
    printf "  '%s': sha512:%s\n" "$ver" "$hash"
}

for v in "${@:-3.2.0}"; do
    dl_ver "$v"
done
