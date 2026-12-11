#!/usr/bin/env bash
# Builds testdata/sample, a folder of test files for file-safe.
#
# Usage:
#   ./samples.sh           rebuild testdata/sample from scratch (always the same content)
#   ./samples.sh change    make a known set of changes, then print what scan should report
#   ./samples.sh locked    also add a file you can't read, to test permission errors (Linux/WSL only)
#
# Typical loop:
#   ./samples.sh && go run ./cmd/filesafe init testdata/sample
#   ./samples.sh change && go run ./cmd/filesafe scan
set -euo pipefail

cd "$(dirname "$0")"
ROOT="testdata/sample"

build() {
  # A locked folder from a previous run can't be deleted until it's readable again.
  [ -d "$ROOT/locked" ] && chmod -R u+rwx "$ROOT/locked"
  rm -rf "$ROOT"
  mkdir -p "$ROOT"

  # --- Basics ---
  # "hello" with no newline. Its SHA-256 is well known, handy for your first hash test:
  # 2cf24dba5fb0a30e26e83b2ac5b9e29e1b161e5c1fa7425e73043362938b9824
  printf 'hello' > "$ROOT/hello.txt"
  printf 'Plan for the week:\n- write the scanner\n- write tests\n' > "$ROOT/Plan.txt"
  : > "$ROOT/empty.txt"                     # zero bytes: hashing must still work
  printf 'hidden settings\n' > "$ROOT/.hidden"

  # --- Nesting ---
  mkdir -p "$ROOT/subfolder" "$ROOT/deep/a/b/c" "$ROOT/empty-dir"
  printf 'hello again\n' > "$ROOT/subfolder/hello2.txt"
  printf 'five levels down\n' > "$ROOT/deep/a/b/c/deep.txt"

  # --- Awkward names (all are legal on Windows too) ---
  printf 'name with spaces\n' > "$ROOT/subfolder/my notes.txt"
  printf 'unicode name\n' > "$ROOT/subfolder/résumé.txt"
  printf 'mixed case\n' > "$ROOT/subfolder/MixedCase.TXT"

  # --- Binary and large files ---
  # 256 bytes, 0x00 through 0xFF.
  for i in $(seq 0 255); do printf "\\$(printf '%03o' "$i")"; done > "$ROOT/bytes.bin"
  # About 5 MB, to check that hashing streams instead of loading whole files.
  yes 'file-safe test line' | head -c 5000000 > "$ROOT/big.dat" || true

  # --- Noise your ignore list should filter later ---
  mkdir -p "$ROOT/logs" "$ROOT/cache" "$ROOT/node_modules/left-pad"
  printf '2026-12-11 10:00:00 INFO started\n' > "$ROOT/logs/app.log"
  printf 'temporary\n' > "$ROOT/cache/session.tmp"
  printf 'module.exports = () => {}\n' > "$ROOT/node_modules/left-pad/index.js"

  # --- Fake Windows hot spots, to rehearse --system without touching the real ones ---
  mkdir -p "$ROOT/system/drivers/etc" "$ROOT/system/Startup" "$ROOT/system/Tasks"
  printf '# Copyright (c) Microsoft Corp.\n127.0.0.1       localhost\n::1             localhost\n' > "$ROOT/system/drivers/etc/hosts"
  printf '@echo off\necho legit startup script\n' > "$ROOT/system/Startup/sync.bat"
  printf '<?xml version="1.0"?>\n<Task><Actions><Exec><Command>updater.exe</Command></Exec></Actions></Task>\n' > "$ROOT/system/Tasks/Updater"

  # The same timestamp on every file, so runs are repeatable.
  find "$ROOT" -exec touch -d '2026-01-01 12:00:00' {} +

  echo "Built $ROOT: $(find "$ROOT" -type f | wc -l) files, $(find "$ROOT" -type d | wc -l) folders."
}

change() {
  [ -d "$ROOT" ] || { echo "No $ROOT yet. Run ./samples.sh first." >&2; exit 1; }

  printf 'hello, changed\n' >> "$ROOT/hello.txt"                       # modified
  rm "$ROOT/Plan.txt"                                                   # removed
  printf 'I am new\n' > "$ROOT/subfolder/new.txt"                       # added
  mv "$ROOT/deep/a/b/c/deep.txt" "$ROOT/deep/a/b/c/renamed.txt"         # renamed
  printf '127.0.0.1       bank.example.com\n' >> "$ROOT/system/drivers/etc/hosts"   # "DNS hijack"
  printf '@echo off\nstart evil.exe\n' > "$ROOT/system/Startup/evil.bat"            # "persistence"
  printf 'ignore me\n' >> "$ROOT/logs/app.log"                          # noise (ignore list)
  touch "$ROOT/subfolder/hello2.txt"                                    # new modified time, same content
  printf '\x00' | dd of="$ROOT/big.dat" bs=1 seek=2500000 conv=notrunc status=none  # one byte, mid-file

  cat <<'EOF'
Changes made. A correct scan reports:

ADDED
  deep/a/b/c/renamed.txt
  subfolder/new.txt
  system/Startup/evil.bat
REMOVED
  Plan.txt
  deep/a/b/c/deep.txt
MODIFIED
  big.dat                     (one byte flipped in the middle)
  hello.txt
  logs/app.log                (until your ignore list skips logs/)
  system/drivers/etc/hosts

NOT reported:
  subfolder/hello2.txt        (only its modified time changed; content is the same)
EOF
}

locked() {
  [ -d "$ROOT" ] || build
  mkdir -p "$ROOT/locked"
  printf 'secret\n' > "$ROOT/locked/secret.txt"
  chmod 000 "$ROOT/locked/secret.txt"
  echo "Added $ROOT/locked/secret.txt with no read permission. Scan should warn and keep going."
  echo "Note: this doesn't work as root, and won't copy to Windows. Run ./samples.sh to remove it."
}

case "${1:-build}" in
  build)  build ;;
  change) change ;;
  locked) locked ;;
  *) echo "usage: $0 [build|change|locked]" >&2; exit 2 ;;
esac
