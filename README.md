# ImmortalWrt x86_64 旁路由云编译仓库（支持编译前自由选插件）

基于 **ImmortalWrt `v25.12.2`**，通过 **GitHub Actions** 自动编译适用于 `x86_64` 软路由的旁路由固件。

## 亮点功能

1. **云端预置丰富插件池**：
   - 包含 ImmortalWrt 官方全量中文插件生态（HomeProxy、Docker、Samba4、Alist、Aria2、qBittorrent、SmartDNS、DDNS-Go、ZeroTier、Tailscale、Frp、TTYD、DiskMan 等）
   - 额外预拉取精选第三方热门插件：**OpenClash**、**Nikki**、**PassWall 1 & 2**、**Lucky（大吉）**、**MosDNS v5**，以及 **Argon / Proton2025 / KuCat** 高颜值皮肤
2. **编译前两种自选插件方式（任选其一或叠加）**：
   - **可视化菜单自选（推荐，默认开启）**：在 `Run workflow` 保持 `interactive_menuconfig = true`，云端会自动开启一个网页/SSH 终端（`tmate`），连进去执行 `cd openwrt && make menuconfig`，像本地一样自由勾选/取消任何插件和皮肤，保存退出后自动继续编译；编译完还会把你勾选的配置导出为 `diffconfig.txt`。
   - **免终端快捷勾选**：关闭 `interactive_menuconfig`，直接在 `Run workflow` 页面勾选快捷开关（Docker、Lucky、PassWall、Tailscale）或在 `extra_packages` 框填入任意包名（空格分隔，如 `luci-theme-proton2025 luci-app-nikki luci-app-mosdns`）。
3. **开箱即用旁路由预设**：
   - 后台管理 IP：`192.168.2.3`，默认主路由网关：`192.168.2.1`（触发时可改）
   - 自动关闭 LAN DHCPv4/DHCPv6/RA、开启 LAN 区域 IP 动态伪装（`masq=1`）
   - 默认中文界面 + Argon 皮肤 + 自动预置最新版 Mihomo（Clash Meta）兼容版内核

---

## 快速开始

### 第 1 步：在 GitHub 新建空仓库并推送
1. 浏览器打开 [https://github.com/new](https://github.com/new)，输入仓库名（例如 `immortalwrt-x86-bypass`），**不要勾选** Initialize README，点击 **Create repository**。
2. 在本目录执行（把地址替换成你刚建的仓库地址）：
   ```powershell
   git remote add origin https://github.com/<你的用户名>/<你的仓库名>.git
   git push -u origin main
   ```

### 第 2 步：确认 Actions 写入权限（仅首次）
进入 GitHub 仓库：**Settings → Actions → General → Workflow permissions**，勾选 **Read and write permissions** 并保存。

### 第 3 步：触发编译并在编译前自选插件
1. 点击仓库顶部的 **Actions → Build ImmortalWrt x86_64 (Bypass Router) → Run workflow**。
2. 按需核对参数（`gateway_ip` 改成你主路由的 IP，默认 `192.168.2.1`），点击绿色 **Run workflow**。
3. 如果开启了 **`interactive_menuconfig`**：
   - 等待几分钟后，点开运行中的日志，在 **Interactive plugin selection** 步骤里会看到一个 `web session` 网页链接（点开就能在浏览器里直接操作，无需装 SSH 客户端）。
   - 在终端中输入：
     ```bash
     cd openwrt && make menuconfig
     ```
   - 进 `LuCI → 3. Applications` 勾选想要的插件，进 `LuCI → 4. Themes` 勾选想要的皮肤（空格键切换 `[*]` 选中 / `[ ]` 取消）。
   - 按 `Tab` 选 `<Save>` 保存，再选 `<Exit>` 退出菜单。
   - 输入 `touch /tmp/continue`（或直接 `exit`）后，云端就会立刻开始编译！

### 第 4 步：下载固件并写盘
编译完成后（约 60～90 分钟），在仓库右侧 **Releases** 下载：
- **UEFI 启动（推荐）**：`*-generic-squashfs-combined-efi.img.gz`
- **传统 Legacy BIOS**：`*-generic-squashfs-combined.img.gz`

用 **Rufus** 或 **balenaEtcher** 写盘，启动后访问 `http://192.168.2.3` 即可。
