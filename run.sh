#!/usr/bin/env bash
set -euo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
mkdir -p "$DIR/profile/chrome"
ln -sfn "$DIR/user.js" "$DIR/profile/user.js"
ln -sfn "$DIR/chrome/userChrome.css" "$DIR/profile/chrome/userChrome.css"
rm -f "$DIR/profile/chrome/userContent.css" "$DIR/profile/chrome/omarchy-colors.css"
URL="${1:-https://example.com}"
exec firefox --no-remote --profile "$DIR/profile" "$URL"
