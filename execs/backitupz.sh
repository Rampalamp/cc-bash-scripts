#!/usr/bin/env bash

set -Eeuo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# load up .env with paths as necessary
set -a
source "$SCRIPT_DIR/.env"
set +a

# LIB_DIR pulled from .env
source "$LIB_DIR/logging.sh"
# Set log file
LOG_FILE="$HOME/BackItUpz.log"

trap 'logtf_error "Command failed (exit status $?) at line $LINENO: $BASH_COMMAND"' ERR

logtf "========================================================"
logtf "========================================================"
logtf "$(date '+%Y-%m-%d %H:%M:%S') - BackItUpz started"
logtf "========================================================"
logtf "========================================================"

for drive in "${BackUpDrives[@]}"; do
    mkdir -p "$drive/BackItUpz"
done

for cur_dir in "${BackUpDirs[@]}"; do
    logtf "$(date '+%Y-%m-%d %H:%M:%S') - Backing up $cur_dir"
    for drive in "${BackUpDrives[@]}"; do
        cp -ru "$cur_dir" "$drive/BackItUpz/"
    done
done

logtf "========================================================"
logtf "========================================================"
logtf "$(date '+%Y-%m-%d %H:%M:%S') - BackItUpz finished"
logtf "========================================================"
logtf "========================================================"

