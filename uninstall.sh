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

CSS_DST="$PROFILE/chrome/userChrome.css"
BACKUP="$CSS_DST.barefox.bak"

if [[ -L "$CSS_DST" ]]; then
  rm -f "$CSS_DST"
fi
if [[ -e "$BACKUP" ]]; then
  mv "$BACKUP" "$CSS_DST"
  echo "Restored previous userChrome.css from backup."
fi

USER_JS="$PROFILE/user.js"
BEGIN_MARK="// BEGIN barefox"
END_MARK="// END barefox"
if [[ -f "$USER_JS" ]]; then
  TMP_JS="$(mktemp)"
  trap 'rm -f "$TMP_JS"' EXIT
  awk -v b="$BEGIN_MARK" -v e="$END_MARK" '
    $0 == b { skip=1; next }
    $0 == e { skip=0; next }
    !skip { print }
  ' "$USER_JS" > "$TMP_JS"
  if [[ -s "$TMP_JS" ]]; then
    mv "$TMP_JS" "$USER_JS"
  else
    rm -f "$USER_JS" "$TMP_JS"
  fi
fi

echo "Uninstalled barefox from: $PROFILE"
echo "Restart Firefox to apply."
