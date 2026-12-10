# ImmortalWrt x86_64 旁路由云编译仓库

基于 **ImmortalWrt `v25.12.2`**，通过 **GitHub Actions** 自动编译适用于 `x86_64` 软路由的纯净旁路由固件。

## 固件特性

- **纯净稳定**：基于 ImmortalWrt `v25.12.2` 官方软件源，仅额外集成 **OpenClash**（并自动预置最新 Mihomo 兼容版内核）
- **默认皮肤**：Argon（`luci-theme-argon` + `luci-app-argon-config`）+ 简体中文
- **内置常用套件**：
  - 基础增强：TTYD 网页终端、DiskMan 磁盘分区管理、Intel/Realtek 2.5G 网卡与虚拟化网卡驱动
  - 文件共享与存储：Samba4、LuCI 文件管理、USB 3.0 及 ext4/exFAT/NTFS 支持
  - 常用网络工具：DDNS（含 Cloudflare / DNSPod）、UPnP、网络唤醒 WoL、SQM 流量整形
  - 科学上网：OpenClash（已适配 25.12 `dnsmasq-full` + `nftables/fw4`）
- **开箱即用旁路由预设**：
  - 管理 IP：`192.168.2.3`，默认主路由网关：`192.168.2.1`（触发编译时可修改）
  - 自动关闭 LAN DHCPv4/DHCPv6/RA，自动开启 LAN 区域 IP 动态伪装（`masq=1`）

## 使用步骤

1. **确认 Actions 写入权限（仅首次）**
   打开仓库 **Settings → Actions → General → Workflow permissions**，勾选 **Read and write permissions** 并保存。
2. **触发云编译**
   打开仓库 **Actions → Build ImmortalWrt x86_64 (Bypass Router) → Run workflow**，核对 `gateway_ip` 后直接点绿色按钮运行即可（如需在编译前用 `make menuconfig` 手动增减官方源插件，勾选 `interactive_menuconfig` 即可）。
3. **下载写盘**
   编译完成后在仓库右侧 **Releases** 下载：
   - UEFI 启动（推荐）：`*-generic-squashfs-combined-efi.img.gz`
   - 传统 BIOS 启动：`*-generic-squashfs-combined.img.gz`
   写盘启动后访问 `http://192.168.2.3` 即可使用。
