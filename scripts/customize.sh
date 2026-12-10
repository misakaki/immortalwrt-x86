#!/usr/bin/env bash
set -euo pipefail

# 工作目录为 ImmortalWrt 源码根目录
OPENWRT_DIR="${1:-$(pwd)}"
REPO_DIR="${2:-$(cd "$(dirname "$0")/.." && pwd)}"
LAN_IP="${LAN_IP:-192.168.2.3}"
GATEWAY_IP="${GATEWAY_IP:-192.168.2.1}"
PREINSTALL_META_CORE="${PREINSTALL_META_CORE:-true}"

CUSTOM_DIR="${OPENWRT_DIR}/package/custom"
rm -rf "${CUSTOM_DIR}"
mkdir -p "${CUSTOM_DIR}"

clone_repo() {
    local url="$1"
    local dest="$2"
    local branch="${3:-}"
    echo "  -> 拉取 ${url}"
    if [ -n "${branch}" ]; then
        git clone --depth 1 --branch "${branch}" "${url}" "${dest}" || echo "::warning::拉取失败，跳过 ${url}"
    else
        git clone --depth 1 "${url}" "${dest}" || echo "::warning::拉取失败，跳过 ${url}"
    fi
}

echo ">>> [1/4] 拉取精选第三方插件池到 package/custom/ (供 menuconfig 或快捷开关自由勾选)..."

# 1. OpenClash (稀疏检出，仅拉取插件目录)
echo "  -> 拉取 OpenClash (luci-app-openclash)"
mkdir -p "${CUSTOM_DIR}/luci-app-openclash"
pushd "${CUSTOM_DIR}/luci-app-openclash" >/dev/null
git init -q
git remote add origin https://github.com/vernesong/OpenClash.git
git config core.sparsecheckout true
echo "luci-app-openclash" >> .git/info/sparse-checkout
git pull --depth 1 origin master || echo "::warning::OpenClash 拉取失败"
popd >/dev/null

# 2. Nikki (新一代原生 nftables Mihomo 透明代理插件)
clone_repo "https://github.com/nikkinikki-org/OpenWrt-nikki.git" "${CUSTOM_DIR}/OpenWrt-nikki"

# 3. PassWall 1 & PassWall 2 (依赖包 + 插件界面)
clone_repo "https://github.com/Openwrt-Passwall/openwrt-passwall-packages.git" "${CUSTOM_DIR}/passwall-packages"
clone_repo "https://github.com/Openwrt-Passwall/openwrt-passwall.git" "${CUSTOM_DIR}/luci-app-passwall"
clone_repo "https://github.com/Openwrt-Passwall/openwrt-passwall2.git" "${CUSTOM_DIR}/luci-app-passwall2"

# 4. Lucky (大吉：反代 / DDNS / SSL / STUN 内网穿透 / WoL)
clone_repo "https://github.com/gdy666/luci-app-lucky.git" "${CUSTOM_DIR}/luci-app-lucky"

# 5. MosDNS v5 (分流 DNS)
clone_repo "https://github.com/sbwml/luci-app-mosdns.git" "${CUSTOM_DIR}/luci-app-mosdns" "v5"

# 6. 更多高颜值皮肤 (Proton2025 + KuCat)
clone_repo "https://github.com/ChesterGoodiny/luci-theme-proton2025.git" "${CUSTOM_DIR}/luci-theme-proton2025"
clone_repo "https://github.com/sirpdboy/luci-theme-kucat.git" "${CUSTOM_DIR}/luci-theme-kucat"
clone_repo "https://github.com/sirpdboy/luci-app-kucat-config.git" "${CUSTOM_DIR}/luci-app-kucat-config"

# 避免 passwall-packages 中与官方 feeds 重复的核心包引发冲突（保留官方新版）
for dup in xray-core sing-box v2ray-geodata chinadns-ng; do
    if [ -d "${OPENWRT_DIR}/feeds/packages/net/${dup}" ] && [ -d "${CUSTOM_DIR}/passwall-packages/${dup}" ]; then
        rm -rf "${CUSTOM_DIR}/passwall-packages/${dup}"
    fi
done

echo ">>> [2/4] 准备自定义 files/ (旁路由 IP=${LAN_IP}, 网关=${GATEWAY_IP})..."
rm -rf "${OPENWRT_DIR}/files"
cp -a "${REPO_DIR}/files" "${OPENWRT_DIR}/files"

find "${OPENWRT_DIR}/files/etc/uci-defaults" -type f -exec sed -i 's/\r$//' {} +
sed -i "s|__LAN_IP__|${LAN_IP}|g" "${OPENWRT_DIR}/files/etc/uci-defaults/99-custom-bypass-router"
sed -i "s|__GATEWAY_IP__|${GATEWAY_IP}|g" "${OPENWRT_DIR}/files/etc/uci-defaults/99-custom-bypass-router"
chmod +x "${OPENWRT_DIR}/files/etc/uci-defaults/99-custom-bypass-router"

echo ">>> [3/4] 预置 Mihomo (Clash Meta) 内核..."
if [ "${PREINSTALL_META_CORE}" = "true" ]; then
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
else
    echo "  -> 已跳过预置 Mihomo 内核"
fi

echo ">>> [4/4] 自定义插件池准备完成！"
