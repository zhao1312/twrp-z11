# device.mk for XTC Z11 (monaco)

# Init scripts
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/recovery/root/init.recovery.qcom.rc:$(TARGET_RECOVERY_ROOT_OUT)/init.recovery.qcom.rc \
    $(LOCAL_PATH)/recovery/root/init.recovery.sensors.rc:$(TARGET_RECOVERY_ROOT_OUT)/init.recovery.sensors.rc \
    $(LOCAL_PATH)/recovery/root/fstab.qcom:$(TARGET_RECOVERY_ROOT_OUT)/fstab.qcom

# Firmware
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/recovery/root/init.recovery.qcom.sh:$(TARGET_RECOVERY_ROOT_OUT)/init.recovery.qcom.sh

# Properties
PRODUCT_PROPERTY_OVERRIDES += \
    ro.sf.lcd_density=416 \
    ro.product.device=monaco \
    ro.product.name=Z11 \
    ro.product.brand=XTC \
    ro.product.manufacturer=XTC \
    ro.product.board=monaco \
    ro.board.platform=monaco

# TWRP additional properties
PRODUCT_PROPERTY_OVERRIDES += \
    twrp.vendor.device=monaco \
    twrp.vendor.product=Z11
