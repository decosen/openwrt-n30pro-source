# Netcore N30 Pro support for OpenWrt 25.12.5

This source archive contains the board support patch, build configuration,
and first-boot overrides for the Netcore N30 Pro (MediaTek MT7981).
It is based on OpenWrt v25.12.5 at
[f0a60eee](https://github.com/openwrt/openwrt/commit/f0a60eee2fe051741c643ea6118718aae1ef17fb).

## Prepare a build

Install the [OpenWrt build prerequisites](https://openwrt.org/docs/guide-developer/toolchain/install-buildsystem)
on a Linux host. Run these commands from this repository as an unprivileged user.

~~~sh
git clone --depth 1 --branch v25.12.5 https://github.com/openwrt/openwrt.git openwrt
./prepare.sh ./openwrt
cd openwrt
./scripts/feeds update -a
./scripts/feeds install -a
make defconfig
make download
make -j"$(nproc)"
~~~

The resulting images are written to bin/targets/mediatek/filogic/.
The setup script imports pinned OpenClash and Argon sources from their
upstream repositories, keeping their license notices. The archived build
configuration selects OpenClash. To run it, install a suitable core
separately using its normal setup process. Images built from this source
archive can differ from the earlier private build.

The OpenWrt patch follows the upstream license in COPYING. Other projects
retain their own licenses.
