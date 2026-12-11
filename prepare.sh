#!/usr/bin/env bash
set -euo pipefail

if [[ $# != 1 ]]; then
    echo "Usage: $0 /path/to/clean-openwrt-checkout" >&2
    exit 2
fi

archive=$(cd "$(dirname "$0")" && pwd)
openwrt=$(cd "$1" && pwd)
base=f0a60eee2fe051741c643ea6118718aae1ef17fb
if [[ $(git -C "$openwrt" rev-parse --show-toplevel) != "$openwrt" ||
      $(git -C "$openwrt" rev-parse HEAD) != "$base" ||
      -n $(git -C "$openwrt" status --porcelain) ]]; then
    echo "Use a clean OpenWrt v25.12.5 checkout." >&2
    exit 2
fi

for entry in .config feeds.conf files package/luci-app-openclash package/luci-theme-argon; do
    if [[ -e $openwrt/$entry || -L $openwrt/$entry ]]; then
        echo "Existing checkout entry: $entry" >&2
        exit 2
    fi
done
cmp "$archive/feeds.conf.default" "$openwrt/feeds.conf.default"
git -C "$openwrt" apply --check "$archive/netcore-n30pro.patch"

scratch=$(mktemp -d)
trap 'if [[ -n $scratch ]]; then rm -rf -- "$scratch"; fi' EXIT
fetch_snapshot() {
    local repo=$1 commit=$2 destination=$3
    git init -q "$destination"
    git -C "$destination" fetch -q --depth=1 "$repo" "$commit"
    [[ $(git -C "$destination" rev-parse FETCH_HEAD) == "$commit" ]]
}

openclash=e553e82e01c697aefbe1555261a503f425e00ccd
argon=7b77b44b8324ba4939144760ed3f09c1a1d1e833
fetch_snapshot https://github.com/vernesong/OpenClash.git "$openclash" "$scratch/openclash"
fetch_snapshot https://github.com/jerrykuku/luci-theme-argon.git "$argon" "$scratch/argon"
mkdir -p "$scratch/packages/luci-theme-argon"
git -C "$scratch/openclash" archive "$openclash" luci-app-openclash | tar -x -C "$scratch/packages"
git -C "$scratch/openclash" show "$openclash:LICENSE" > "$scratch/packages/luci-app-openclash/LICENSE"
git -C "$scratch/argon" archive "$argon" | tar -x -C "$scratch/packages/luci-theme-argon"

git -C "$openwrt" apply "$archive/netcore-n30pro.patch"
cp -a -- "$scratch/packages/." "$openwrt/package/"
cp -a -- "$archive/overlay" "$openwrt/files"
cp -- "$archive/netcore-n30pro.config" "$openwrt/.config"
