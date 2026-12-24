#!/usr/bin/env bash
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

detect_profile() {
  local ini root path
  for ini in "${XDG_CONFIG_HOME:-$HOME/.config}/mozilla/firefox/profiles.ini" \
             "$HOME/.mozilla/firefox/profiles.ini"; do
    [[ -f "$ini" ]] || continue
    root="$(dirname "$ini")"
    # Prefer the [Install...] Default= entry, then [ProfileN] Default=1.
    path=$(awk -F= '
      /^\[Install/{in_install=1; next}
      /^\[/{in_install=0}
      in_install && $1=="Default" {print $2; exit}
    ' "$ini")
    if [[ -z "$path" ]]; then
      path=$(awk -F= '
        /^\[Profile[0-9]+\]/{ in_profile=1; is_default=0; p=""; next }
        /^\[/{ if (in_profile && is_default == "1" && p != "") { print p; exit } in_profile=0; next }
        in_profile && $1=="Path" { p=$2 }
        in_profile && $1=="Default" { is_default=$2 }
        END { if (in_profile && is_default == "1" && p != "") print p }
      ' "$ini")
    fi
    if [[ -z "$path" ]]; then
      path=$(awk -F= '
        /^\[Profile[0-9]+\]/{in_profile=1; next}
        /^\[/{in_profile=0}
        in_profile && $1=="Path" {print $2; exit}
      ' "$ini")
    fi
    if [[ -n "$path" ]]; then
      if [[ "$path" = /* ]]; then
        printf '%s\n' "$path"
      else
        printf '%s\n' "$root/$path"
      fi
      return 0
    fi
  done
  return 1
}

PROFILE="${FIREFOX_PROFILE:-}"
if [[ -z "$PROFILE" ]]; then
  PROFILE="$(detect_profile || true)"
fi
if [[ -z "$PROFILE" || ! -d "$PROFILE" ]]; then
  echo "Firefox profile not found." >&2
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
