#!/bin/bash
# Installs Gellius, the private knowledge base for your Mac.
#
#   curl -fsSL https://raw.githubusercontent.com/KadenDevAi/gellius-releases/main/install.sh | bash
#
# What it does, so you can check before running it:
#   1. Downloads Gellius-<version>.zip from this repository's GitHub release.
#   2. Checks the download against the SHA-256 checksum written below; stops if it differs.
#   3. Puts Gellius.app in /Applications (or ~/Applications if /Applications isn't writable),
#      replacing an older Gellius.app (or Cortive.app, its name before 0.2.5), and opens it.
# It needs no password and changes nothing else on your Mac.
set -euo pipefail

VERSION="0.2.12"
SHA256="fb4746dae73e0583b9ac949690b9f8686389cfa8a47eb1f1175b1e69b4ed3443"
URL="https://github.com/KadenDevAi/gellius-releases/releases/download/v${VERSION}/Gellius-${VERSION}.zip"

say() { printf '\033[1m%s\033[0m\n' "$*"; }
fail() { printf '\033[31m%s\033[0m\n' "$*" >&2; exit 1; }

[ "$(uname -s)" = "Darwin" ] || fail "Gellius is for macOS."
[ "$(uname -m)" = "arm64" ] || fail "Gellius needs an Apple silicon Mac (M1 or later)."
MAJOR="$(sw_vers -productVersion | cut -d. -f1)"
[ "$MAJOR" -ge 14 ] || fail "Gellius needs macOS 14 Sonoma or later (this Mac has $(sw_vers -productVersion))."

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

say "Downloading Gellius $VERSION…"
curl -fL --progress-bar -o "$TMP/Gellius.zip" "$URL" || fail "Download failed. Check your connection and try again."

say "Checking the download…"
echo "$SHA256  $TMP/Gellius.zip" | shasum -a 256 -c --status || fail "The download doesn't match its checksum, so it wasn't installed. Try again; if it keeps happening, report it at https://github.com/KadenDevAi/gellius-releases/issues"

ditto -x -k "$TMP/Gellius.zip" "$TMP/unzipped"
[ -d "$TMP/unzipped/Gellius.app" ] || fail "The download didn't contain Gellius.app."

DEST="${CORTIVE_INSTALL_DIR:-/Applications}"
[ -w "$DEST" ] || { DEST="$HOME/Applications"; mkdir -p "$DEST"; }

# Gellius was called Cortive before 0.2.5; an older copy may still be running or installed
# under that name. It is replaced, and the library it used carries over.
for NAME in Gellius Cortive; do
  if pgrep -f "$NAME.app/Contents/MacOS/" >/dev/null 2>&1; then
    say "Quitting the running $NAME…"
    osascript -e "tell application \"$NAME\" to quit" >/dev/null 2>&1 || true
    sleep 2
  fi
done

say "Installing to $DEST…"
rm -rf "$DEST/Gellius.app" "$DEST/Cortive.app"
ditto "$TMP/unzipped/Gellius.app" "$DEST/Gellius.app"

say "Done. Opening Gellius."
[ -n "${CORTIVE_NO_OPEN:-}" ] || open "$DEST/Gellius.app"
cat <<'EOF'

First run: Gellius downloads its on-device search files (about 1.3 GB) and asks for
Screen Recording, which it needs for screenshot captures. Your library stays on this Mac.

Using Hermes Agent? Give it Gellius as its memory:
  hermes plugins install KadenDevAi/hermes-gellius
  hermes config set memory.provider gellius
EOF
