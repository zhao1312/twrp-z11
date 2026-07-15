#!/bin/bash
# extract_kernel.sh - Extract kernel and DTB from recovery.img
# Usage: bash extract_kernel.sh <device_path> <recovery.img_path>
# This runs during the TWRP build to get the prebuilt kernel

set -e

DEVICE_PATH="${1:-device/XTC/monaco}"
RECOVERY_IMG="${2:-recovery.img}"

echo "=== Extracting kernel from recovery.img ==="
echo "Device path: $DEVICE_PATH"
echo "Recovery image: $RECOVERY_IMG"

if [ ! -f "$RECOVERY_IMG" ]; then
    echo "ERROR: recovery.img not found at $RECOVERY_IMG"
    echo "Please upload your device's recovery.img to the repo root"
    exit 1
fi

# Create prebuilt directory
mkdir -p "$DEVICE_PATH/prebuilt"

# Export for Python
export EXTRACT_RECOVERY_IMG="$RECOVERY_IMG"
export EXTRACT_DEVICE_PATH="$DEVICE_PATH"

# Use Python to parse Android boot image and extract kernel + DTB
python3 << 'PYTHON_SCRIPT'
import struct
import os

recovery_path = os.environ["EXTRACT_RECOVERY_IMG"]
device_path = os.environ["EXTRACT_DEVICE_PATH"]

with open(recovery_path, 'rb') as f:
    data = f.read()

# Parse boot image header
magic = data[0:8]
assert magic == b'ANDROID!', f"Not a boot image! magic={magic}"

kernel_size = struct.unpack('<I', data[8:12])[0]
ramdisk_size = struct.unpack('<I', data[16:20])[0]
second_size = struct.unpack('<I', data[24:28])[0]
page_size = struct.unpack('<I', data[36:40])[0]
header_version = struct.unpack('<I', data[40:44])[0]

print(f"Boot image: kernel={kernel_size}, ramdisk={ramdisk_size}, "
      f"second={second_size}, page_size={page_size}, version={header_version}")

# Calculate offsets
kernel_offset = page_size
ramdisk_offset = kernel_offset + ((kernel_size + page_size - 1) // page_size) * page_size
second_offset = ramdisk_offset + ((ramdisk_size + page_size - 1) // page_size) * page_size
dtbo_offset = second_offset + ((second_size + page_size - 1) // page_size) * page_size

# Extract kernel
kernel_data = data[kernel_offset:kernel_offset + kernel_size]
kernel_path = os.path.join(device_path, "prebuilt", "kernel")
with open(kernel_path, 'wb') as f:
    f.write(kernel_data)
print(f"Kernel saved: {kernel_path} ({len(kernel_data)} bytes)")

# Extract DTB (everything after ramdisk + second stage)
total_size = len(data)
dtb_start = second_offset + ((second_size + page_size - 1) // page_size) * page_size
if second_size == 0:
    dtb_start = second_offset  # No second stage

if dtb_start < total_size:
    dtb_data = data[dtb_start:]
    dtb_path = os.path.join(device_path, "prebuilt", "dtb")
    with open(dtb_path, 'wb') as f:
        f.write(dtb_data)
    print(f"DTB saved: {dtb_path} ({len(dtb_data)} bytes)")

    # Also save as dtbo.img (some builds need this name)
    dtbo_path = os.path.join(device_path, "prebuilt", "dtbo.img")
    with open(dtbo_path, 'wb') as f:
        f.write(dtb_data)
    print(f"DTBO saved: {dtbo_path}")
else:
    print("No DTB data found after ramdisk")

print("=== Kernel extraction complete ===")
PYTHON_SCRIPT

echo "=== Done ==="
