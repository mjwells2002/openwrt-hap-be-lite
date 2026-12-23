define Device/mikrotik_nand
  DEVICE_VENDOR := MikroTik
  KERNEL_NAME := vmlinux
  KERNEL := kernel-bin | append-dtb-elf
  KERNEL_INITRAMFS := kernel-bin | append-dtb-elf
  KERNEL_LOADADDR := 0x80088000
  BLOCKSIZE := 128k
  PAGESIZE := 2048
  IMAGES := sysupgrade.bin
  IMAGE/sysupgrade.bin := sysupgrade-tar | append-metadata
  DEVICE_PACKAGES := nand-utils yafut
endef

define Device/mikrotik_hap-be-lite
  $(Device/mikrotik_nand)
  DEVICE_MODEL := hAP be lite
  DEVICE_ALT0_VENDOR := MikroTik
  DEVICE_ALT0_MODEL := A42G-HbeP
  DEVICE_DTS := an7563-mikrotik-hap-be-lite
  DEVICE_PACKAGES += an7552-npu-firmware kmod-phy-airoha-en8811h \
	kmod-mt7996e kmod-mt7992-23-firmware wpad-basic-mbedtls iw \
	luci-app-an7552-npu luci-app-be5000-temp bridger
endef
TARGET_DEVICES += mikrotik_hap-be-lite
