
#!/usr/bin/env bash

#exec >> "$HOME/hxi-wrapper.log" 2>&1
# Enable command tracing.
#set -x
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# load up .env with paths as necessary
set -a
source "$SCRIPT_DIR/.env"
set +a

# LIB_DIR pulled from .env
source "$LIB_DIR/logging.sh"

# Change default log file
LOG_FILE="$HOME/hxi-wrapper.log"

logtf "=================================="
logtf "HorizonXI wrapper started"
logtf "=================================="
logtf "User: $USER"
logtf "Home: $HOME"
logtf "STEAM_COMPAT_DATA_PATH: ${STEAM_COMPAT_DATA_PATH:-NOT SET}"
logtf "Arguments received:"
logtf " \n" "$@"

PREFIX="${STEAM_COMPAT_DATA_PATH:?Steam did not supply compatibility path}/pfx"

logtf "Prefix: $PREFIX"

# Location of our replacement DLL.
DLL_SOURCE="$HXI_DLL_SOURCE/d3d8.dll"

# Proton's 32-bit Windows DLL directory.
DLL_DEST="$PREFIX/$HXI_DLL_DEST/d3d8.dll"

# Tell Proton/Wine to prefer our native DLL.
export WINEDLLOVERRIDES="d3d8=n,b${WINEDLLOVERRIDES:+;$WINEDLLOVERRIDES}"

# Launch the original Steam-supplied Proton command.
"$@" &
LAUNCH_PID=$!

# Wait until the HorizonXI launcher window is visible.
if window_id=$(timeout 60 xdotool search --sync --onlyvisible --limit 1 --name 'HorizonXI' 2>/dev/null); then
    logtf "HorizonXI launcher window detected: $window_id"
else
    logtf "HorizonXI launcher window not detected within 60 seconds."
    wait "$LAUNCH_PID"
    exit $?
fi

logtf "Launcher detected. waiting 5 seconds..."
sleep 5

# Replace Proton's builtin Direct3D 8 DLL.
if [[ ! -f "$DLL_SOURCE" ]]; then
    logtf "ERROR: Replacement d3d8.dll not found."
    wait "$LAUNCH_PID"
    exit 1
fi

cp -f "$DLL_SOURCE" "$DLL_DEST"

logtf "Installed d3d8to9 into Proton prefix."

# Keep the wrapper alive until the launcher/game exits.
wait "$LAUNCH_PID"

