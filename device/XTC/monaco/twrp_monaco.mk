# TWRP Product Makefile for XTC Z11 (monaco)
# Device: XTC Z11 / Qualcomm monaco (Wear 4100+)

# Inherit TWRP common
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/aosp_base.mk)

# Device identifiers
PRODUCT_DEVICE := monaco
PRODUCT_NAME := twrp_monaco
PRODUCT_BRAND := XTC
PRODUCT_MODEL := Z11
PRODUCT_MANUFACTURER := XTC
PRODUCT_RELEASE_NAME := Z11

# TWRP
PRODUCT_PACKAGES += \
    twrp \
    busybox \
    su \
    simg2img \
    img2simg \
    e2fsdroid \
    mke2fs \
    tune2fs \
    resize2fs

# Recovery
PRODUCT_PACKAGES += \
    init.recovery.qcom.rc

# Properties
PRODUCT_PROPERTY_OVERRIDES += \
    ro.sf.lcd_density=416

# Copy TWRP resources
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/twres/ui.xml:$(TARGET_RECOVERY_ROOT_OUT)/twres/ui.xml

# Include device config
$(call inherit-product, $(LOCAL_PATH)/device.mk)
