# ImmortalWrt x86_64 PVE 旁路由云打包仓库

基于 **ImmortalWrt 官方 ImageBuilder**，通过 **GitHub Actions** 极速打包（约 7 分钟）适用于 **PVE（Proxmox VE）** 的 `x86_64` 旁路由固件，并支持**每周全自动跟进上游更新**。

---

## 核心特性

* **每周自动同步上游**：每周日凌晨 `04:00`（北京时间）自动触发，动态追踪：
  * **ImmortalWrt 最新正式版**（默认 `latest`，如 `25.12.2` 及后续新版本，也可手动指定）
  * **官方最新软件包与安全更新**
  * **最新版 OpenClash（`.apk` 适配 25.12+）** 与 **最新版 Mihomo (`amd64-compatible`) 内核**
* **开箱即用的满血旁路由预设**（按 OpenClash 官方 `openclash-user-guide` 最佳实践调校）：
  * 默认后台地址：`http://192.168.2.5`，默认主路由网关：`192.168.2.1`（手动触发时可自定义）
  * 自动关闭 LAN 口 DHCPv4 / DHCPv6 / RA 与 `odhcpd`，移除多余 ULA IPv6 前缀
  * 关闭与 OpenClash 冲突的 `flow_offloading` / `flow_offloading_hw` 与内网 `syn_flood`，开启 LAN 动态伪装（`masq=1`）与 MSS 钳制
  * 保持内核默认 `cubic` 拥塞控制，连接跟踪上限提升至 `131072`，关闭 `dnsmasq` 重绑定保护并将缓存提升至 `4096`
  * 预设 OpenClash 使用 Meta 内核、`Fake-IP` 模式、`enable_redirect_dns=2`（防火墙 DNS 重定向）、`bypass_gateway_compatible=1`、`china_ip_route=1`、`store_fakeip=1`、TCP 并发与统一延迟测速，并每周自动更新 GeoIP / GeoSite / 大陆 IP 列表
* **内置实用套件与 PVE 优化**：
  * **界面与中文**：Argon 磨砂主题（`luci-theme-argon` + `luci-app-argon-config`）+ 简体中文 + HTTPS 支持
  * **PVE 专属**：预装 `qemu-ga`（QEMU Guest Agent），直接输出现成 `.qcow2` 与 `.img.gz` 镜像
  * **系统与文件**：TTYD 网页终端、DiskMan 磁盘管理、Samba4、LuCI 文件管理、USB 3.0 及 ext4 / exFAT / NTFS 支持
  * **常用网络**：DDNS（Cloudflare / DNSPod）、UPnP、网络唤醒 WoL、SQM 流量整形

---

## 使用方式

### 1. 自动 / 手动云打包
* **自动运行**：每周日凌晨 `04:00`（北京时间）自动构建并发布到仓库 **Releases**（注：GitHub 规定公开仓库超过 60 天无提交会自动暂停定时任务，届时在 Actions 点一下 **Enable workflow** 即可恢复）。
* **手动触发**：进入仓库 **Actions → Build ImmortalWrt x86_64 (Bypass Router) → Run workflow**，可按需修改 `immortalwrt_version`（默认 `latest`）、`lan_ip`、`gateway_ip`、`rootfs_size_mb`（默认 `512`）。

### 2. 首次部署到 PVE（推荐 SeaBIOS + `sata0`）
1. 在仓库右侧 **Releases** 下载 `*-generic-squashfs-combined.qcow2`（如需 UEFI/OVMF 则下 `*-combined-efi.qcow2` 并关闭 Secure Boot）。
2. 上传到 PVE 宿主机 `/tmp/` 后执行（示例 VMID 为 `101`，存储池 `local-lvm`，网桥 `vmbr0`）：
   ```bash
   qm create 101 --name ImmortalWrt --ostype l26 --cpu host --cores 2 --memory 1024 \
     --net0 virtio,bridge=vmbr0 --agent enabled=1 --onboot 1
   qm importdisk 101 /tmp/immortalwrt-*-generic-squashfs-combined.qcow2 local-lvm
   qm set 101 --sata0 local-lvm:vm-101-disk-0 --boot order=sata0
   qm start 101
   ```
3. 启动后浏览器打开 `http://192.168.2.5`（账号 `root`，默认无密码，请首次登录后尽快在 **系统 → 管理权** 设置密码），并在 **服务 → OpenClash** 中填入你的订阅即可使用。

### 3. 后续每周无痛热升级（无需重建 PVE 虚拟机）
1. 在仓库最新 **Releases** 中下载 `*-generic-squashfs-combined.img.gz`。
2. 打开 OpenWrt 后台 **系统 → 备份与升级 → 刷写新的固件**，上传该 `.img.gz` 文件并勾选 **保留配置**，等待约 1 分钟自动重启即完成升级。
