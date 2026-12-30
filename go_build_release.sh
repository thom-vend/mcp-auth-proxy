#!/usr/bin/env bash
set -euxo pipefail

rm -rf release
mkdir -p release

# build for all common arch and platforms
for supported_os in darwin linux windows
do
    for supported_arch in amd64 arm64
    do
        file_ext=""
        if [[ "$supported_os" == "windows" ]]; then
            file_ext=".exe"
        fi
        output_name="mcp-auth-proxy-${supported_os}-${supported_arch}${file_ext}"
        CGO_ENABLED=0 GOOS="$supported_os" GOARCH="$supported_arch" \
            go build -trimpath -ldflags "-w -s" -o "release/$output_name" .
    done
done

pushd release
sha256sum mcp-auth-proxy-* | tee mcp-auth-proxy.sha256sums
gpg --armor --output mcp-auth-proxy.sha256sums.asc --detach-sign mcp-auth-proxy.sha256sums
gpg --verify mcp-auth-proxy.sha256sums.asc mcp-auth-proxy.sha256sums
popd
