#!/usr/bin/env bash

#exec >> "$HOME/default.log" 2>&1
# Enable command tracing.
#set -x
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# load up .env with paths as necessary
set -a
source "$SCRIPT_DIR/.env"
set +a

ssh $USER@$DEBIIP