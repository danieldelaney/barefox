#!/usr/bin/env bash
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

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

mkdir -p "$PROFILE/chrome"

CSS_SRC="$DIR/chrome/userChrome.css"
CSS_DST="$PROFILE/chrome/userChrome.css"
if [[ -e "$CSS_DST" && ! -L "$CSS_DST" ]]; then
  BACKUP="$CSS_DST.barefox.bak"
  if [[ ! -e "$BACKUP" ]]; then
    cp -a "$CSS_DST" "$BACKUP"
    echo "Backed up existing userChrome.css to: $BACKUP"
  fi
fi
ln -sfn "$CSS_SRC" "$CSS_DST"

USER_JS="$PROFILE/user.js"
BEGIN_MARK="// BEGIN barefox"
END_MARK="// END barefox"
TMP_JS="$(mktemp)"
trap 'rm -f "$TMP_JS"' EXIT

if [[ -f "$USER_JS" ]]; then
  awk -v b="$BEGIN_MARK" -v e="$END_MARK" '
    $0 == b { skip=1; next }
    $0 == e { skip=0; next }
    !skip { print }
  ' "$USER_JS" > "$TMP_JS"
fi

{
  cat "$TMP_JS"
  echo "$BEGIN_MARK"
  cat "$DIR/user.js"
  echo "$END_MARK"
} > "$USER_JS"

echo "Installed barefox into: $PROFILE"
echo "Restart Firefox to apply."
