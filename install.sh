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
CSS_MODULE="$PROFILE/chrome/barefox.css"
CSS_MAIN="$PROFILE/chrome/userChrome.css"
CSS_BACKUP="$CSS_MAIN.barefox.bak"
CSS_BEGIN="/* BEGIN barefox */"
CSS_END="/* END barefox */"

# Migrate legacy barefox symlink installs back to a regular userChrome.css
if [[ -L "$CSS_MAIN" ]] && [[ "$(readlink -f "$CSS_MAIN" 2>/dev/null || true)" == "$(readlink -f "$CSS_SRC")" ]]; then
  rm -f "$CSS_MAIN"
  if [[ -e "$CSS_BACKUP" ]]; then
    mv "$CSS_BACKUP" "$CSS_MAIN"
    echo "Restored previous userChrome.css from backup before adding @import."
  fi
fi

ln -sfn "$CSS_SRC" "$CSS_MODULE"

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

TMP_CSS_REST="$TMP_DIR/userChrome.rest.css"
TMP_CSS_OUT="$TMP_DIR/userChrome.out.css"
: > "$TMP_CSS_REST"

if [[ -f "$CSS_MAIN" ]]; then
  awk -v b="$CSS_BEGIN" -v e="$CSS_END" '
    $0 == b { skip=1; next }
    $0 == e { skip=0; next }
    !skip { print }
  ' "$CSS_MAIN" > "$TMP_CSS_REST"
fi

# Place @import after any leading @charset line, and before all other rules
{
  if head -n 1 "$TMP_CSS_REST" | grep -qE '^@charset[[:space:]]'; then
    head -n 1 "$TMP_CSS_REST"
    printf '%s\n@import "barefox.css";\n%s\n' "$CSS_BEGIN" "$CSS_END"
    tail -n +2 "$TMP_CSS_REST"
  else
    printf '%s\n@import "barefox.css";\n%s\n' "$CSS_BEGIN" "$CSS_END"
    cat "$TMP_CSS_REST"
  fi
} > "$TMP_CSS_OUT"
mv "$TMP_CSS_OUT" "$CSS_MAIN"

USER_JS="$PROFILE/user.js"
BEGIN_MARK="// BEGIN barefox"
END_MARK="// END barefox"
TMP_JS_REST="$TMP_DIR/user.rest.js"
TMP_JS_OUT="$TMP_DIR/user.out.js"
: > "$TMP_JS_REST"

if [[ -f "$USER_JS" ]]; then
  awk -v b="$BEGIN_MARK" -v e="$END_MARK" '
    $0 == b { skip=1; next }
    $0 == e { skip=0; next }
    !skip { print }
  ' "$USER_JS" > "$TMP_JS_REST"
fi

{
  cat "$TMP_JS_REST"
  echo "$BEGIN_MARK"
  cat "$DIR/user.js"
  echo "$END_MARK"
} > "$TMP_JS_OUT"
mv "$TMP_JS_OUT" "$USER_JS"

echo "Installed barefox into: $PROFILE"
echo "Restart Firefox to apply."
