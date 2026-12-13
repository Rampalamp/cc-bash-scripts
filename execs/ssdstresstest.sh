
#!/usr/bin/env bash
#ssdstresstest /mnt/{YOUR_DRIVE}
#requires - sudo apt install fio
set -u

# ==========================================
# Configuration
# ==========================================

TEST_SIZE="150G"
TOTAL_IO="500G"
RESERVE_GIB=20

TEST_BYTES=$((150 * 1024 * 1024 * 1024))
RESERVE_BYTES=$((RESERVE_GIB * 1024 * 1024 * 1024))

TEST_DIR=""

# ==========================================
# Cleanup handler
# ==========================================

cleanup() {
    local status=$?

    trap - EXIT

    if [[ -n "$TEST_DIR" && -d "$TEST_DIR" ]]; then
        echo
        echo "========== CLEANUP =========="

        if rm -rf -- "$TEST_DIR"; then
            echo "Temporary test data removed."
        else
            echo "WARNING: Failed to remove $TEST_DIR" >&2
            [[ $status -ne 0 ]] || status=1
        fi
    fi

    exit "$status"
}

trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
trap 'exit 129' HUP

# ==========================================
# Argument validation
# ==========================================

if [[ $# -ne 1 ]]; then
    echo "Usage: $0 <mount-point>" >&2
    exit 1
fi

TARGET=$1

if [[ ! -d "$TARGET" ]]; then
    echo "Error: Target directory does not exist." >&2
    exit 1
fi

TARGET=$(realpath -e -- "$TARGET")

if [[ "$TARGET" == "/" ]]; then
    echo "Error: Refusing to test the root filesystem." >&2
    exit 1
fi

if ! mountpoint -q -- "$TARGET"; then
    echo "Error: Target must be a mounted filesystem." >&2
    exit 1
fi

if [[ ! -w "$TARGET" ]]; then
    echo "Error: Target is not writable." >&2
    exit 1
fi

# ==========================================
# Dependency checks
# ==========================================

for cmd in fio df mktemp mountpoint realpath; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "Error: Missing dependency: $cmd" >&2
        exit 1
    fi
done

# ==========================================
# Filesystem information
# ==========================================

AVAILABLE=$(df -B1 --output=avail -- "$TARGET" |
    tail -n 1 | tr -d ' ')

if [[ ! "$AVAILABLE" =~ ^[0-9]+$ ]]; then
    echo "Error: Unable to determine available space." >&2
    exit 1
fi

REQUIRED_BYTES=$((TEST_BYTES + RESERVE_BYTES))

if (( AVAILABLE < REQUIRED_BYTES )); then
    echo "Error: Insufficient free space."
    echo "Required: $((REQUIRED_BYTES / 1024 / 1024 / 1024)) GiB"
    echo "Available: $((AVAILABLE / 1024 / 1024 / 1024)) GiB"
    exit 1
fi

# ==========================================
# Create temporary test directory
# ==========================================

TEST_DIR=$(mktemp -d -- "$TARGET/.nvme-stress.XXXXXX") || {
    echo "Error: Could not create temporary directory." >&2
    exit 1
}

TEST_FILE="$TEST_DIR/testfile"

# ==========================================
# Display test information
# ==========================================

echo
echo "========== NVME STRESS TEST =========="
echo
echo "Target:           $TARGET"
echo "Test directory:   $TEST_DIR"
echo "Test region:      $TEST_SIZE"
echo "Total writes:     $TOTAL_IO"
echo "Free space:       $((AVAILABLE / 1024 / 1024 / 1024)) GiB"
echo "Reserved space:   ${RESERVE_GIB} GiB"
echo
echo "Workload: Sequential writes"
echo "Verification: CRC32C"
echo "I/O engine: libaio"
echo "Direct I/O: Enabled"
echo
echo "Starting test..."
echo

# ==========================================
# Execute fio
# ==========================================

fio \
    --name=nvme-stress \
    --filename="$TEST_FILE" \
    --size="$TEST_SIZE" \
    --io_size="$TOTAL_IO" \
    --rw=write \
    --bs=1M \
    --ioengine=libaio \
    --iodepth=16 \
    --direct=1 \
    --end_fsync=1 \
    --verify=crc32c \
    --do_verify=1 \
    --verify_fatal=1 \
    --group_reporting

STATUS=$?

# ==========================================
# Report results
# ==========================================

echo

if (( STATUS != 0 )); then
    echo "========== TEST FAILED =========="
    echo "fio exit code: $STATUS"
    exit "$STATUS"
fi

echo "========== TEST COMPLETED =========="
echo "Write workload and verification succeeded."
echo

