#!/usr/bin/env bash
set -euo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
mkdir -p "$DIR/profile"
"$DIR/install.sh" "$DIR/profile"
URL="${1:-https://example.com}"
exec firefox --no-remote --profile "$DIR/profile" "$URL"
