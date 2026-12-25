#!/usr/bin/env bash
set -euo pipefail

find_default_profile() {
  local base rel
  for base in \
    "$HOME/.mozilla/firefox" \
    "$HOME/.config/mozilla/firefox" \
    "$HOME/.var/app/org.mozilla.firefox/.mozilla/firefox" \
    "$HOME/.var/app/org.mozilla.firefox/config/mozilla/firefox"
  do
    if [[ -f "$base/installs.ini" ]]; then
      rel="$(awk -F= '/^Default=/{print $2; exit}' "$base/installs.ini" 2>/dev/null || true)"
      if [[ -n "$rel" && -d "$base/$rel" ]]; then
        echo "$base/$rel"
        return 0
      fi
    fi
    if [[ -f "$base/profiles.ini" ]]; then
      rel="$(awk -F= '
        /^\[Profile/ { path=""; is_def=0 }
        /^Path=/ { path=$2 }
        /^Default=1$/ { is_def=1 }
        is_def && path != "" { print path; exit }
      ' "$base/profiles.ini" 2>/dev/null || true)"
      if [[ -n "$rel" && -d "$base/$rel" ]]; then
        echo "$base/$rel"
        return 0
      fi
    fi
  done
  return 1
}

PROFILE="${1:-$(find_default_profile || true)}"
if [[ -z "$PROFILE" || ! -d "$PROFILE" ]]; then
  echo "Could not detect a Firefox profile." >&2
  echo "Usage: $0 /path/to/firefox-profile" >&2
  exit 1
fi

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CSS_SRC="$DIR/chrome/userChrome.css"
CSS_MODULE="$PROFILE/chrome/barefox.css"
CSS_MAIN="$PROFILE/chrome/userChrome.css"
CSS_BACKUP="$CSS_MAIN.barefox.bak"
CSS_BEGIN="/* BEGIN barefox */"
CSS_END="/* END barefox */"

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

if [[ -L "$CSS_MODULE" ]]; then
  rm -f "$CSS_MODULE"
fi

if [[ -L "$CSS_MAIN" ]] && [[ "$(readlink -f "$CSS_MAIN" 2>/dev/null || true)" == "$(readlink -f "$CSS_SRC")" ]]; then
  rm -f "$CSS_MAIN"
  if [[ -e "$CSS_BACKUP" ]]; then
    mv "$CSS_BACKUP" "$CSS_MAIN"
    echo "Restored previous userChrome.css from backup."
  fi
elif [[ -f "$CSS_MAIN" ]]; then
  TMP_CSS="$TMP_DIR/userChrome.css"
  awk -v b="$CSS_BEGIN" -v e="$CSS_END" '
    $0 == b { skip=1; next }
    $0 == e { skip=0; next }
    !skip { print }
  ' "$CSS_MAIN" > "$TMP_CSS"
  if grep -q '[^[:space:]]' "$TMP_CSS"; then
    mv "$TMP_CSS" "$CSS_MAIN"
  else
    rm -f "$CSS_MAIN"
  fi
fi

USER_JS="$PROFILE/user.js"
BEGIN_MARK="// BEGIN barefox"
END_MARK="// END barefox"
if [[ -f "$USER_JS" ]]; then
  TMP_JS="$TMP_DIR/user.js"
  awk -v b="$BEGIN_MARK" -v e="$END_MARK" '
    $0 == b { skip=1; next }
    $0 == e { skip=0; next }
    !skip { print }
  ' "$USER_JS" > "$TMP_JS"
  if grep -q '[^[:space:]]' "$TMP_JS"; then
    mv "$TMP_JS" "$USER_JS"
  else
    rm -f "$USER_JS"
  fi
fi

echo "Uninstalled barefox from: $PROFILE"
echo "Restart Firefox to apply."
