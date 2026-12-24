#!/usr/bin/env bash
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROFILE="${FIREFOX_PROFILE:-$HOME/.config/mozilla/firefox/<profile>}"

if [[ ! -d "$PROFILE" ]]; then
  echo "Firefox profile not found: $PROFILE" >&2
  echo "Set FIREFOX_PROFILE=/path/to/profile and retry." >&2
  exit 1
fi

mkdir -p "$PROFILE/chrome"
cp -a "$REPO/chrome/." "$PROFILE/chrome/"
cp -a "$REPO/user.js" "$PROFILE/user.js"
echo "Installed chrome/ and user.js -> $PROFILE"

install_system() {
  local src="$1" dst="$2"
  if [[ -f "$dst" ]] && cmp -s "$src" "$dst"; then
    echo "Unchanged: $dst"
    return
  fi
  if [[ -w "$dst" || -w "$(dirname "$dst")" ]]; then
    install -Dm644 "$src" "$dst"
  else
    sudo install -Dm644 "$src" "$dst"
  fi
  echo "Installed: $dst"
}

install_system "$REPO/system/firefox/config.js" /usr/lib/firefox/config.js
install_system "$REPO/system/firefox/defaults/pref/config-prefs.js" /usr/lib/firefox/defaults/pref/config-prefs.js

echo "Done. Restart Firefox to apply."
