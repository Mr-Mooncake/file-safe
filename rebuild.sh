#!/usr/bin/env bash
# Rebuilds filesafe.exe for Windows.
#
# Usage:
#   ./rebuild.sh           check the code, then build filesafe.exe in the project folder
#   ./rebuild.sh copy      also copy it to your Windows home folder (C:\Users\<you>)
#   ./rebuild.sh arm64     build for ARM Windows laptops instead of Intel/AMD
#
# Options can be combined: ./rebuild.sh arm64 copy
set -euo pipefail

cd "$(dirname "$0")"

ARCH="amd64"
COPY=false
for arg in "$@"; do
  case "$arg" in
    copy)  COPY=true ;;
    arm64) ARCH="arm64" ;;
    *) echo "usage: $0 [copy] [arm64]" >&2; exit 2 ;;
  esac
done

echo "Checking code (go vet)..."
go vet ./...

echo "Building filesafe.exe for windows/$ARCH..."
GOOS=windows GOARCH="$ARCH" go build -o filesafe.exe ./cmd/filesafe
echo "Built $(pwd)/filesafe.exe ($(du -h filesafe.exe | cut -f1))"

if $COPY; then
  # Ask Windows for the user's home folder, then turn it into a WSL path.
  WIN_HOME="$(cmd.exe /c 'echo %USERPROFILE%' 2>/dev/null | tr -d '\r')"
  DEST="$(wslpath "$WIN_HOME")"
  cp filesafe.exe "$DEST/"
  echo "Copied to $WIN_HOME\\filesafe.exe"
fi
