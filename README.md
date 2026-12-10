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
3. **下载并导入 PVE**
   编译完成后在仓库右侧 **Releases** 下载 `*-generic-squashfs-combined-efi.qcow2`（若 PVE 虚拟机用默认 SeaBIOS 则下 `*-generic-squashfs-combined.qcow2`）：
   - 在 PVE 新建虚拟机（不挂光盘、删除默认硬盘、网卡选 **VirtIO**、选项里勾选 **QEMU Guest Agent**；如果选 OVMF/UEFI 记得关掉 Secure Boot）。
   - 把镜像上传到 PVE 宿主机后执行（把 `100` 换成你的 VMID，`local-lvm` 换成你的存储池名）：
     ```bash
     qm importdisk 100 immortalwrt-*-generic-squashfs-combined-efi.qcow2 local-lvm
     ```
   - 在 PVE 虚拟机「硬件」里双击新导入的未挂载磁盘添加为 **VirtIO Block / SCSI**，并在「选项 → 引导顺序」中勾选该盘为第一启动项。
   - 开机后访问 `http://192.168.2.3` 即可使用。
