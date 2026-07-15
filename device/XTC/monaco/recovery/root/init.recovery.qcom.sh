#!/system/bin/sh
# init.recovery.qcom.sh - TWRP initialization for XTC Z11
# Handles dynamic partitions, crypto, and touch screen setup

echo "[TWRP] Starting XTC Z11 recovery initialization..."

# Mount essential filesystems
mount -t proc proc /proc 2>/dev/null
mount -t sysfs sys /sys 2>/dev/null
mount -t devtmpfs dev /dev 2>/dev/null
mkdir -p /dev/pts
mount -t devpts devpts /dev/pts 2>/dev/null

# Set up bootdevice symlink
if [ ! -e /dev/block/bootdevice ]; then
    for dev in /dev/block/mmcblk0 /dev/block/sda; do
        if [ -e "$dev" ]; then
            ln -sf "$dev" /dev/block/bootdevice
            break
        fi
    done
fi

# Create by-name symlinks if missing
if [ ! -e /dev/block/by-name ]; then
    mkdir -p /dev/block/by-name
    # Qualcomm uses ueventd to create by-name links
    # Try to trigger uevent
    echo "change" > /sys/block/mmcblk0/uevent 2>/dev/null
    echo "change" > /sys/block/sda/uevent 2>/dev/null
fi

# Initialize dynamic partitions
echo "[TWRP] Setting up dynamic partitions..."
if [ -e /dev/block/by-name/super ]; then
    # Try to update dynamic partitions
    if command -v lpunpack >/dev/null 2>&1; then
        echo "[TWRP] Unpacking super partition..."
        lpunpack --slot=0 /dev/block/by-name/super /tmp/ 2>/dev/null
    fi
fi

# Set up touch screen
echo "[TWRP] Initializing touch screen..."
# Qualcomm monaco typically uses Focaltech or Goodix touch
# Try to enable touch devices
for input in /sys/class/input/input*; do
    if [ -f "$input/enabled" ]; then
        echo 1 > "$input/enabled" 2>/dev/null
    fi
done

# Set up display
echo "[TWRP] Setting up display..."
# Set framebuffer
if [ -e /dev/fb0 ]; then
    chmod 0666 /dev/fb0
fi
if [ -e /dev/graphics/fb0 ]; then
    chmod 0666 /dev/graphics/fb0
fi

# Set initial brightness
for bl in /sys/class/leds/lcd-backlight/brightness \
          /sys/class/backlight/panel0-backlight/brightness; do
    if [ -e "$bl" ]; then
        echo 128 > "$bl" 2>/dev/null
        chmod 0666 "$bl"
        break
    fi
done

# Set up USB ADB
echo "[TWRP] Setting up USB ADB..."
echo 0 > /sys/class/android_usb/android0/enable 2>/dev/null
echo 18D1 > /sys/class/android_usb/android0/idVendor 2>/dev/null
echo D001 > /sys/class/android_usb/android0/idProduct 2>/dev/null
echo adb > /sys/class/android_usb/android0/functions 2>/dev/null
echo 1 > /sys/class/android_usb/android0/enable 2>/dev/null

# Start adbd
if [ -x /sbin/adbd ]; then
    echo "[TWRP] Starting adbd..."
    /sbin/adbd &
fi

# Set up vibrator for haptic feedback
for vib in /sys/class/leds/vibrator/duration /sys/class/timed_output/vibrator/enable; do
    if [ -e "$vib" ]; then
        chmod 0666 "$vib"
        break
    fi
done

# Mount persist partition for TWRP settings
if [ -e /dev/block/by-name/persist ]; then
    mkdir -p /persist
    mount -t ext4 /dev/block/by-name/persist /persist 2>/dev/null
fi

# Mount metadata for FBE decryption
if [ -e /dev/block/by-name/metadata ]; then
    mkdir -p /metadata
    mount -t ext4 /dev/block/by-name/metadata /metadata 2>/dev/null
fi

echo "[TWRP] XTC Z11 recovery initialization complete."
