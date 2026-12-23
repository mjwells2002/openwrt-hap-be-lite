# OpenWrt for MikroTik hAP be lite (A42G-HbeP)

Openwrt + pabragin's AN7563 / Xiaomi BE5000 patch series
([be5000-openwrt-20261213](https://github.com/pabragin/xiaomi-be5000-openwrt/releases/tag/be5000-openwrt-20261213)),
with changes to port to MikroTik hAP be lite

## Build

Write `feeds.conf`:

```
src-git packages https://github.com/openwrt/packages.git^fe956a7c23844d6bff3f3aa268651d854322d2fa
src-git luci https://github.com/openwrt/luci.git^0fb532950cc6750ba6a434c0e92b21f3e383a2dc
```

Update the feeds and apply the LuCI feed patches (for pabragin's mlo changes):

```
./scripts/feeds update -a
./scripts/feeds install -a

(cd feeds-patches/luci && for p in $(find . -name '*.patch' | sort); do
  patch -d ../../feeds/luci/$(dirname $(dirname $p)) -p1 --no-backup-if-mismatch < $p
done)
```

Write `.config`:

```
CONFIG_TARGET_airoha=y
CONFIG_TARGET_airoha_mikrotik=y
CONFIG_TARGET_airoha_mikrotik_DEVICE_mikrotik_hap-be-lite=y
CONFIG_DEVEL=y
CONFIG_BPF_TOOLCHAIN_HOST=y
CONFIG_BPF_TOOLCHAIN_HOST_PATH="/usr"
CONFIG_PACKAGE_luci=y
CONFIG_PACKAGE_tc-full=y
CONFIG_TARGET_INITRAMFS_COMPRESSION_XZ=y
```

Build:

```
make defconfig
make -j$(nproc)
```

Output in `bin/targets/airoha/mikrotik/`:

- `*-initramfs-kernel.bin`: RouterBOOT netboot ELF boot via bootp/tftp on ether1
- `*-squashfs-sysupgrade.bin`: NAND image for `sysupgrade`
