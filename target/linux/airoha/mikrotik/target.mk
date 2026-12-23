ARCH:=arm
SUBTARGET:=mikrotik
BOARDNAME:=MikroTik AN7563
CPU_TYPE:=cortex-a7
# RouterBOOT boots the ARM decompressor ELF (arch/arm/boot/compressed/vmlinux)
# with the DTB in its .appended_dtb section, as on ipq40xx/mikrotik
KERNELNAME:=zImage dtbs
KERNEL_IMAGES:=vmlinux
IMAGES_DIR:=compressed
FEATURES+=source-only

define Target/Description
	Build firmware images for MikroTik RouterBOOT boards based on the
	Airoha AN7563 (ARMv8 Cortex-A53 running in AArch32 mode).
endef
