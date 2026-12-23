# SPDX-License-Identifier: GPL-2.0-only

PART_NAME=firmware
REQUIRE_IMAGE_METADATA=1

# On RouterBOOT NAND devices the kernel is an ELF file inside a yaffs
# partition rather than a raw image, so it has to be written with yafut. The
# root filesystem is handled by UBI as usual.
# (platform_do_upgrade_mikrotik_nand is the qualcommax/ipq60xx one.)
RAMFS_COPY_BIN="$RAMFS_COPY_BIN yafut"

platform_check_image() {
	case "$(board_name)" in
	mikrotik,hap-be-lite)
		nand_do_platform_check "$(board_name)" "$1"
		return $?
		;;
	esac
	echo "Unsupported board."
	return 1
}

platform_do_upgrade_mikrotik_nand() {
	local fw_mtd board_dir

	CI_KERNPART=none

	fw_mtd=$(find_mtd_part kernel)
	fw_mtd="${fw_mtd/block/}"
	[ -n "$fw_mtd" ] || return 1

	board_dir=$(tar tf "$1" | grep -m 1 '^sysupgrade-.*/$')
	board_dir=${board_dir%/}
	[ -n "$board_dir" ] || return 1

	# Erase the yaffs partition first: yaffs only frees the old blocks after
	# the write, so a full partition could run out of space halfway through.
	# A fully erased partition is a valid empty yaffs. RouterBOOT lives in a
	# separate SPI-NOR flash that is not touched here.
	mtd erase kernel || return 1

	# The hAP be lite's RouterOS/RouterBOOT yaffs keeps its tags inband
	# (2048-byte chunks, no OOB tags), although the SPI-NAND reports free OOB
	# bytes: force inband tags (-T). -E -P -S as in Build/yaffs-filesystem.
	tar xf "$1" "${board_dir}/kernel" -O | \
		yafut -d "$fw_mtd" -w -i - -o kernel -m 0755 -T -E -P -S || return 1

	nand_do_upgrade "$1"
}

# The NPU forwards Wi-Fi traffic by itself until the mt7996 driver stops
# it, and sysupgrade leaves the driver loaded while it writes the image.
# The reboot after that hung on other AN7563 boards; with the driver
# unloaded first it does not. (Same as the an7563 subtarget.)
platform_pre_upgrade() {
	rmmod mt7996e 2>/dev/null
	return 0
}

platform_do_upgrade() {
	case "$(board_name)" in
	mikrotik,hap-be-lite)
		platform_do_upgrade_mikrotik_nand "$1"
		;;
	*)
		default_do_upgrade "$1"
		;;
	esac
}
