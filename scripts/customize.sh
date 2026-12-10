#!/usr/bin/env bash
set -euo pipefail

# 工作目录为 ImmortalWrt 源码根目录
OPENWRT_DIR="${1:-$(pwd)}"
REPO_DIR="${2:-$(cd "$(dirname "$0")/.." && pwd)}"
LAN_IP="${LAN_IP:-192.168.2.3}"
GATEWAY_IP="${GATEWAY_IP:-192.168.2.1}"

echo ">>> [1/3] 拉取 luci-app-openclash 源码..."
rm -rf "${OPENWRT_DIR}/package/luci-app-openclash"
mkdir -p "${OPENWRT_DIR}/package/luci-app-openclash"
pushd "${OPENWRT_DIR}/package/luci-app-openclash" >/dev/null
git init -q
git remote add origin https://github.com/vernesong/OpenClash.git
git config core.sparsecheckout true
echo "luci-app-openclash" >> .git/info/sparse-checkout
git pull --depth 1 origin master
popd >/dev/null

echo ">>> [2/3] 准备自定义 files/ (旁路由 IP=${LAN_IP}, 网关=${GATEWAY_IP})..."
rm -rf "${OPENWRT_DIR}/files"
cp -a "${REPO_DIR}/files" "${OPENWRT_DIR}/files"

find "${OPENWRT_DIR}/files/etc/uci-defaults" -type f -exec sed -i 's/\r$//' {} +
sed -i "s|__LAN_IP__|${LAN_IP}|g" "${OPENWRT_DIR}/files/etc/uci-defaults/99-custom-bypass-router"
sed -i "s|__GATEWAY_IP__|${GATEWAY_IP}|g" "${OPENWRT_DIR}/files/etc/uci-defaults/99-custom-bypass-router"
chmod +x "${OPENWRT_DIR}/files/etc/uci-defaults/99-custom-bypass-router"

echo ">>> [3/3] 预置最新 Mihomo (Clash Meta) x86_64 兼容版内核..."
mkdir -p "${OPENWRT_DIR}/files/etc/openclash/core"

META_URL=$(curl -fsSL https://api.github.com/repos/MetaCubeX/mihomo/releases/latest \
    | jq -r '.assets[] | select(.name | test("^mihomo-linux-amd64-compatible-v[0-9.]+\\.gz$")) | .browser_download_url' \
    | head -n 1)

if [ -n "${META_URL}" ] && [ "${META_URL}" != "null" ]; then
    echo "  -> 下载内核: ${META_URL}"
    curl -fL --retry 3 "${META_URL}" -o /tmp/clash_meta.gz
    gzip -dc /tmp/clash_meta.gz > "${OPENWRT_DIR}/files/etc/openclash/core/clash_meta"
    chmod +x "${OPENWRT_DIR}/files/etc/openclash/core/clash_meta"
    rm -f /tmp/clash_meta.gz
    echo "  -> Mihomo 内核已预置到 files/etc/openclash/core/clash_meta"
else
    echo "::warning::未能自动解析 Mihomo 最新内核下载地址，跳过预置（刷机后可在 OpenClash 界面一键下载）"
fi
