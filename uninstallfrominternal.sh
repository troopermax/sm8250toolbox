#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0
# Copyright (C) 2024-present ROCKNIX (https://github.com/ROCKNIX)
#
# This script will revert the internal ROCKNIX installation by:
# 1. Deleting the ROCKNIX and STORAGE partitions.
# 2. Resizing the Android userdata partition back to full size.
# 3. Reformatting the userdata partition.

set -euo pipefail

DEVICE=/dev/sda

# Helper: report a device's size in GiB
get_gb() {
  local dev=$1 bytes
  if bytes=$(blockdev --getsize64 "$dev" 2>/dev/null); then
    echo $(( bytes / 1024**3 ))
  else
    echo "N/A"
  fi
}

# Helper: Convert raw bytes to GiB
bytes_to_gb() {
  local bytes=$1
  echo $(( bytes / 1024**3 ))
}

echo "--- ROCKNIX Internal Installation Revert Script ---"

# 1) Check for required partitions (ROCKNIX, STORAGE)
echo "Inspecting partition layout on $DEVICE..."
mapfile -t part_lines < <(parted -m -s "$DEVICE" unit B print | tail -n +2)

# Check if ROCKNIX and STORAGE exist and find their numbers
UD_NUM=""
RK_NUM=""
ST_NUM=""
UD_END_ORIGINAL="" # We need the final byte end of the original userdata space

for line in "${part_lines[@]}"; do
  IFS=':' read -r NUM START END SIZE FSTYPE NAME FLAGS <<< "$line"

  case "$NAME" in
    userdata)
      UD_NUM="$NUM"
      ;;
    ROCKNIX)
      RK_NUM="$NUM"
      ;;
    STORAGE)
      ST_NUM="$NUM"
      UD_END_ORIGINAL="${END%B}" # Get end byte of the STORAGE partition
      ;;
  esac
done

if [[ -z "$UD_NUM" || -z "$RK_NUM" || -z "$ST_NUM" ]]; then
  echo "ERROR: Could not find all required partitions (userdata, ROCKNIX, STORAGE)."
  echo "The device may not have been installed with the original script. Aborting."
  exit 1
fi

# Calculate sizes for display
UD_SZ_GB=$(get_gb "${DEVICE}${UD_NUM}") # <--- NEW: Get size of current userdata
RK_SZ_GB=$(get_gb "${DEVICE}${RK_NUM}")
ST_SZ_GB=$(get_gb "${DEVICE}${ST_NUM}")
ORIG_END_GB=$(bytes_to_gb "$UD_END_ORIGINAL")

echo "Found partitions:"
echo "  userdata: ${DEVICE}${UD_NUM} (${UD_SZ_GB} GB)" # <--- MODIFIED: Display size
echo "  ROCKNIX : ${DEVICE}${RK_NUM} (${RK_SZ_GB} GB)"
echo "  STORAGE : ${DEVICE}${ST_NUM} (${ST_SZ_GB} GB) (Original total end: ${ORIG_END_GB} GB)"

# 2) Warn user and confirm
read -rp "WARNING: This will delete ROCKNIX/STORAGE and WIPE all data in userdata. Proceed? [y/N]: " confirm
if [[ ! $confirm =~ ^[Yy]$ ]]; then
  echo "Aborted by user."
  exit 0
fi

# 3) Unmount partitions
echo "Attempting to unmount all partitions to be modified..."
for num in "$UD_NUM" "$RK_NUM" "$ST_NUM"; do
  DEV_PART="${DEVICE}${num}"
  if mount | grep -q "^$DEV_PART "; then
    echo "Unmounting $DEV_PART..."
    umount -f "$DEV_PART" || true # Try force unmount
  fi
done

# 4) Delete ROCKNIX and STORAGE partitions
echo "Deleting STORAGE partition #$ST_NUM..."
parted -s "$DEVICE" rm "$ST_NUM"
echo "Deleting ROCKNIX partition #$RK_NUM..."
parted -s "$DEVICE" rm "$RK_NUM"

# 5) Resize and recreate the Android userdata partition to its original size
UD_START_MB=$(parted -m -s "$DEVICE" unit B print | grep ":userdata:" | cut -d: -f2 | cut -d'B' -f1)
UD_START_MB=$(( (UD_START_MB + 1048575) / 1048576 )) # round up to MiB

if [[ -z "$UD_START_MB" ]]; then
  echo "FATAL ERROR: Could not determine userdata start in MiB. Manual intervention required."
  exit 1
fi

echo "Deleting current userdata partition #$UD_NUM..."
parted -s "$DEVICE" rm "$UD_NUM"

echo "Recreating Android userdata partition #$UD_NUM from ${UD_START_MB}MiB to ${ORIG_END_GB}GB..."
parted -a optimal -s "$DEVICE" \
  mkpart primary ext4 "${UD_START_MB}MiB" "${UD_END_ORIGINAL}B"

# 6) Set the partition name back to 'userdata'
echo "Renaming partition #$UD_NUM to userdata..."
parted -s "$DEVICE" name "$UD_NUM" userdata

# 7) Format the new, full-size userdata partition
DEV_PART="${DEVICE}${UD_NUM}"
echo "Formatting new userdata partition $DEV_PART as ext4..."
mkfs.ext4 -F -q -L userdata -T ext4 -m 0 "$DEV_PART"

# 8) Final sync
echo "Syncing final data to disk..."
sync

# 9) Final summary with sizes
ud_sz=$(get_gb "$DEV_PART")

echo "--- Revert Successful ---"
echo "New partition layout:"
echo "  Android userdata: $DEV_PART (${ud_sz} GB)"
echo
echo "The device has been restored to a single, full-size Android userdata partition."
echo "You may now reboot."