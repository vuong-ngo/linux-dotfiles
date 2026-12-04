#!/usr/bin/env bash
set -euo pipefail
DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
printf -v backend '%q' "$DIR/clipboard.py"
exec rofi -show History -modi "History:python3 $backend history,Pinned:python3 $backend pinned" \
    -theme "$DIR/clipboard-launcher.rasi"
