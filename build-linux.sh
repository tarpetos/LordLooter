#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT_DIR"

BANNERLORD_DIR="${BANNERLORD_DIR:-}"
if [ -z "$BANNERLORD_DIR" ]; then
  echo "Error: BANNERLORD_DIR environment variable is not set." >&2
  echo "Usage: BANNERLORD_DIR=\"/path/to/game\" ./build-linux.sh" >&2
  exit 1
fi

HARMONY_VERSION="2.2.2"
HARMONY_DIR="$ROOT_DIR/.build-tools/harmony"
HARMONY_DLL="$HARMONY_DIR/0Harmony.dll"

if [ ! -f "$HARMONY_DLL" ]; then
  echo "Downloading Harmony v$HARMONY_VERSION for build..."
  mkdir -p "$HARMONY_DIR"
  curl -sSL -o "$HARMONY_DIR/harmony.zip" "https://www.nuget.org/api/v2/package/Lib.Harmony/$HARMONY_VERSION"
  unzip -q -o "$HARMONY_DIR/harmony.zip" "lib/net472/0Harmony.dll" -d "$HARMONY_DIR"
  mv "$HARMONY_DIR/lib/net472/0Harmony.dll" "$HARMONY_DLL"
  rm -rf "$HARMONY_DIR/lib" "$HARMONY_DIR/harmony.zip"
fi

LORDCAPTOR_DIR="$ROOT_DIR/.build-tools/lordcaptor"
LORDCAPTOR_DLL="$LORDCAPTOR_DIR/LordCaptor.dll"

if [ ! -f "$LORDCAPTOR_DLL" ]; then
  echo "Downloading and building LordCaptor from GitHub..."
  mkdir -p "$LORDCAPTOR_DIR"
  TMP_REPO="/tmp/lordcaptor_src_$$"
  git clone "https://github.com/tarpetos/LordCaptor.git" "$TMP_REPO"
  
  pushd "$TMP_REPO" > /dev/null
  chmod +x build-linux.sh
  BANNERLORD_DIR="$BANNERLORD_DIR" ./build-linux.sh
  popd > /dev/null
  
  cp "$TMP_REPO/dist/LordCaptor/bin/Win64_Shipping_Client/LordCaptor.dll" "$LORDCAPTOR_DLL"
  rm -rf "$TMP_REPO"
fi

BUILD_TOOL="msbuild"
if ! command -v msbuild &> /dev/null; then
    BUILD_TOOL="xbuild"
fi

$BUILD_TOOL LordLooter.csproj /t:Rebuild /p:Configuration=Release "/p:BannerlordInstallDir=$BANNERLORD_DIR"

rm -rf dist
mkdir -p dist/LordLooter/bin/Win64_Shipping_Client dist/LordLooter/ModuleData
cp "bin/Release/LordLooter.dll" "dist/LordLooter/bin/Win64_Shipping_Client/"

cp SubModule.xml dist/LordLooter/
cp -R ModuleData/. dist/LordLooter/ModuleData/ 2>/dev/null || true

echo "Built self-contained dist/LordLooter"
