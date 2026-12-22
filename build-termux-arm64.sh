#!/usr/bin/env bash
# Builds a self-contained linux-arm64 UndertaleModCli that runs in Ubuntu under proot on Android (Termux).
# Run this inside the proot Ubuntu, or on any other machine with the .NET 10 SDK (it cross-compiles).
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"

name=UTMT_CLI-linux-arm64-proot
out="bin/$name"

if ! command -v dotnet >/dev/null || ! dotnet_major=$(DOTNET_GCHeapHardLimit=1C0000000 dotnet --version | cut -d. -f1) || [ "$dotnet_major" -lt 10 ]; then
    echo "The .NET 10 SDK is required. On Ubuntu 24.04 or later: apt update && apt install -y git dotnet-sdk-10.0" >&2
    exit 1
fi

# Without this, the SDK itself fails under proot with "GC heap initialization failed with error 0x8007000E"
export DOTNET_GCHeapHardLimit="${DOTNET_GCHeapHardLimit:-1C0000000}"

if [ ! -f Underanalyzer/Underanalyzer/Underanalyzer.csproj ]; then
    git submodule update --init Underanalyzer
fi

rm -rf "$out" "bin/$name.tar.gz"
# Build servers would linger in the background and keep the proot session alive
dotnet publish UndertaleModCli -c Release -r linux-arm64 --self-contained true \
    -p:PublishSingleFile=false -p:ProotCompatible=true --disable-build-servers --output "$out"

cp README.md SCRIPTS.md LICENSE.txt "$out/"
cp -r UndertaleModTool/Scripts "$out/Scripts"
chmod +x "$out/UndertaleModCli"
tar -C bin -czf "bin/$name.tar.gz" "$name"

echo
echo "Built:   $out/UndertaleModCli"
echo "Archive: bin/$name.tar.gz"
