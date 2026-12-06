<p align="center">
  <img src="docs/images/wiro-logo.png" width="260" alt="Wiro SBE1V1K 刷机">
</p>

<h1 align="center">SBE1V1K 刷机 · 免拆机免 TTL 一键刷 OpenWrt / iStoreOS</h1>

<p align="center">
  <b>Spectrum SBE1V1K（Askey RTQ7300T）Wi-Fi 7 路由器 · 高通 IPQ9574 + 3× QCN9224</b><br>
  不拆壳、不接线、不敲命令，按两次 Reset，10～15 分钟刷好 Wiro iStoreOS 固件
</p>

<p align="center">
  <a href="https://wzyp.cn/shop/155QK568"><img src="docs/badges/buy-zh.svg" alt="购买刷机密钥"></a>
  <a href="../../releases/latest"><img src="docs/badges/download-zh.svg" alt="下载一键刷机工具"></a>
</p>

<p align="center">
  <a href="../../releases/latest"><img src="docs/badges/release-zh.svg" alt="最新版"></a>
  <a href="../../releases"><img src="docs/badges/downloads-zh.svg" alt="下载量"></a>
  <a href="#会员群"><img src="docs/badges/group-zh.svg" alt="会员群"></a>
  <img src="docs/badges/wifi7-zh.svg" alt="Wi-Fi 7">
  <img src="docs/badges/soc-zh.svg" alt="SoC">
  <img src="docs/badges/qsdk-zh.svg" alt="QSDK 14">
  <img src="docs/badges/kernel-zh.svg" alt="kernel">
  <img src="docs/badges/10g-zh.svg" alt="10G">
  <img src="docs/badges/istoreos-zh.svg" alt="iStoreOS">
  <a href="ATTRIBUTION.md"><img src="docs/badges/license-zh.svg" alt="许可证"></a>
</p>

<p align="center">
  <a href="#一键刷机">一键刷机</a> ·
  <a href="#三步刷好">三步刷好</a> ·
  <a href="#wiro-20-更新亮点">2.0 更新</a> ·
  <a href="#固件亮点">固件亮点</a> ·
  <a href="#实测速度">实测速度</a> ·
  <a href="#常见问题">常见问题</a> ·
  <a href="../../releases/latest">下载</a> ·
  <a href="https://orangeyoo.github.io/sbe1v1k/">官网介绍</a> ·
  <a href="https://orangeyoo.github.io/compare/">三款机型对比</a> ·
  <a href="README-EN.md">English</a>
</p>

---

> **30 秒参数速览（Spectrum SBE1V1K / Askey RTQ7300T · 最新版 Wiro 2.01）**：美版 Charter Spectrum 定制万兆三频 Wi-Fi 7 路由器（亚旭代工型号 **Askey RTQ7300T**，四核 **Qualcomm IPQ9574 + 3× QCN9224**，配备 **1×10G LAN + 1×2.5G WAN + 千兆 LAN 口**及温控风扇）。使用 **Wiro 一键自动刷机**无需拆机、无需接 TTL，一根网线按两次 Reset 即可在 10～15 分钟刷入 **Wiro 2.01（高通 QSDK 14 / OpenWrt 24.10 / Linux 6.6 / 开源 ath12k + iStoreOS）**，自动提取备份原厂引导与独有射频校准救砖包；NSS 硬件加速下 10G 口实测 **7.72 Gbps**，两台 6GHz 320MHz 无线 Mesh 回程实测 **1.17 Gbps**；Wiro 2.01 根因修复 PPE/ath12k 崩溃、NSS 驱动内存再降 26.5%，并推出配套 **Wiro U-Boot `webfix2.0`**。

## 一键刷机

<p align="center"><img src="docs/images/autoflash-main.png" width="760" alt="SBE1V1K 一键刷机工具 Wiro 自动刷机"></p>

SBE1V1K 原厂系统锁得很死，常规刷 OpenWrt 要拆壳、焊/夹 TTL、配 TFTP、在 U-Boot 里一行行敲命令，一步出错就可能变砖。

**Wiro 自动刷机**把这些全部自动化了：

| | 传统 TTL 刷机 | **Wiro 一键刷机** |
|---|---|---|
| 拆机 | 要拆壳找串口 | **不用拆** |
| 工具 | USB-TTL 模块、杜邦线、TFTP 软件 | **一根网线** |
| 操作 | 改 IP、敲十几条命令 | **按两次 Reset**，听到「哔」声松手 |
| 时间 | 1～2 小时 | **10～15 分钟** |
| 原厂备份 | 手动下载，约 1.5 小时 | **自动备份**引导区和射频校准数据，生成救砖包 |
| 刷坏了 | 只能再拆机接 TTL | **Wiro 救砖**一键恢复 |
| 售后 | 自己琢磨 | **会员群**答疑 + 后续固件更新 |

| 按 Reset 时有声音提示 | 全自动写入固件 |
|---|---|
| <img src="docs/images/autoflash-reset.png" width="400" alt="按 Reset 提示"> | <img src="docs/images/autoflash-writing.png" width="400" alt="自动写入固件"> |

### 购买与会员

- **[点这里购买刷机密钥](https://wzyp.cn/shop/155QK568)**：一个密钥绑定一台设备，可以在这台设备上刷 **2 次**，中途失败的不计次数
- 购买后加入**会员群 1061612207**：刷机答疑、后续固件更新优先获取
- 为什么收费：帮你省下拆机、接线、调试的时间；收入用于继续优化这个固件——Wi-Fi 7 和 NSS 硬件加速的移植调试烧掉了大量 AI 算力费用

## 三步刷好

1. **下载**：到 [Releases](../../releases/latest) 下载 `Wiro-AutoFlash` 压缩包，完整解压（固件已经附带）
2. **连接**：网线接设备的 **LAN3 口（1G 口）**，右键程序「以管理员身份运行」，输入密钥，点「开始刷机」
3. **按提示按两次 Reset**：剩下的全自动，完成后浏览器打开 `192.168.30.1`

图文教程：[SBE1V1K 刷机与救砖教程（PDF）](docs/SBE1V1K-Flashing-Guide-ZH.pdf)

**救砖包自动保存**：刷原厂机时，原厂引导区和射频校准数据会备份到 `Wiro自动刷机\Backups\`。射频校准每台机器独一无二，请复制一份到 U 盘或网盘。

<p align="center"><img src="docs/images/autoflash-done-backups.png" width="620" alt="刷机完成，显示救砖包保存位置"></p>

## Wiro 2.01 更新亮点

**最新版 [Wiro 2.01](../../releases/tag/v2.01)**（2026-12-06 发布，配套 **Wiro U-Boot `webfix2.0`**）：

- **PPE / Wi-Fi 稳定性根因修复**：彻底修复 `qca-nss-ppe` IPv4/IPv6 流删除竞态导致的内核崩溃（全生命周期边界与双向映射校验 + 15 处读点防护）；修复 `ath12k` `en_vdev_stats_ol` debugfs 类型混淆崩溃与空指针防护
- **NSS 热路径深度瘦身**：消除 `qca-nss-ppe` / `sfe` / `ecm` 共 **5,351 处**热路径冗余调试埋点，驱动代码段体积缩减 **25.7%**，运行内存占用降低 **26.5%**
- **精简 26 个无硬件冗余驱动**：移除 `ath11k`、蓝牙、HID、AHCI、声卡、MACsec 等模块，开机加载模块从 384 个降至 **358 个**（内存 18.61 MB → 16.10 MB）
- **Wiro U-Boot `webfix2.0` 与专用格式校验**：推出 512 字节 `WIRO-SBE1V1K` 封装格式（`sbe1v1k-2.01-wiro.bin`），仅 Wiro U-Boot `webfix2.0` 与 Wiro `2.0+` 后台可刷入，第三方 U-Boot 直接拒刷，避免分区布局不匹配引发异常
- **新增实用功能**：新增 `luci-app-ledfancontrol` 灯光与风扇控制页、Wi-Fi 7 MSCS 重复流修复、保留配置升级自动重建 `opkg` 数据库、修复 ECM 导致系统负载虚高与 13 温区调速

## 固件亮点

Wiro 固件把 SBE1V1K 从原厂 Linux 5.4 + 闭源驱动，完整移植到 **高通 QSDK 14（OpenWrt 24.10 / Linux 6.6 / 开源 ath12k）**：

| | |
|---|---|
| **Wi-Fi 7 三频** | 2.4 GHz EHT40 · 5 GHz EHT160 · 6 GHz **EHT320**；OWE 过渡，老设备也能连 |
| **两台 Mesh 组网** | 6 GHz 320 MHz 专用回程，实测 1.17 Gbps |
| **10G 万兆口** | 实测 **7.72 Gbps**，接交换机 / NAS / 电脑都正常 |
| **NSS 硬件加速** | ECM + PPE 硬件转发，Wi-Fi PPE-DS 直通 |
| **更稳的无线** | WBE.1.4 无线固件：单个芯片出错约 8 秒原地恢复，不重启、不影响其它频段 |
| **iStoreOS** | iStore 应用商店（离线源，开箱可装）、QuickStart 首页向导 |
| **常用插件** | OpenClash、PassWall（Xray / sing-box）、Docker、AdBlock、WireGuard、OpenVPN、文件共享 |
| **PPPoE 优化** | 开机自动清理残留会话，升级不丢拨号记录 |
| **硬件全适配** | 风扇按温度调速、CPU 动态调压调频、状态灯、各网口原厂 MAC |

## 实测速度

2026-11-17 实测，两台 SBE1V1K 组网日常使用中（主路由 + Mesh 节点），iperf3 3.22，电脑为 HPE 10G 网卡 + Qualcomm FastConnect 7800 Wi-Fi 7 网卡。

| 项目 | 结果 |
|---|---|
| 10G 口 电脑 → 路由 | **7.72 Gbps**（4 线程）· 4.70 Gbps（单线程） |
| 10G 口 路由 → 电脑 | **6.96 Gbps**（8 线程）· 4.15 Gbps（4 线程） |
| 10G 口 接交换机 | 正常；主路由 10G 口日常下带一台交换机、3 台设备 |
| 6 GHz Mesh 回程 | 主 → 节点 **1.17 Gbps** · 节点 → 主 0.96 Gbps（320 MHz 802.11s，8 线程） |
| 5 GHz 160 MHz | 上传 **0.82 Gbps** · 下载 0.61 Gbps（协商 2882 Mbps，-47 dBm，节点同时承载 Mesh 和其它终端） |
| 无线崩溃恢复 | 注入 6 GHz 固件断言：该频段约 **8 秒**原地恢复，35 秒重回 Mesh，不重启 |
| 连续运行 | 两台均 21 小时以上不重启，PPPoE 不掉线（21.5 GB 入 / 10.7 GB 出），无线零崩溃 |
| 温度 | 日常 54～59 °C，风扇约 2150 rpm，温控调速 |

注：各频段均为单链路 MLD（无跨频聚合）；加密使用高通 QCE 引擎，无 NSS EIP IPsec 卸载；2.5G WAN 满速 PPPoE 测试待补。

## 常见问题

**问：SBE1V1K 能刷 OpenWrt 吗？需要拆机接 TTL 吗？**
答：能。用 Wiro 一键刷机不需要拆机，也不需要 TTL，一根网线即可。

**问：刷坏了怎么办？**
答：用配套的 Wiro 救砖可以重装 U-Boot、还原原厂引导区和射频校准数据。刷机中途失败，用同一个密钥重新刷，不计次数。

<p align="center"><img src="docs/images/rescue-main.png" width="620" alt="Wiro 救砖工具"></p>

**问：还能刷回原厂吗？**
答：刷原厂机时会自动生成救砖包，原厂关键数据都在里面，可以用 Wiro 救砖写回。

**问：刷完怎么登录？**
答：浏览器打开 `http://192.168.30.1`，账号 `root`，初始密码 `password`。2.5G 口是 WAN 口，接光猫。

**问：以后怎么升级？`sbe1v1k-2.01-wiro.bin` 和 `sbe1v1k-2.01-sysupgrade.bin` 选哪个？**
答：在管理页面「系统 → 备份/升级」直接上传固件即可，不用再按 Reset。已在运行 Wiro `1.1.x` 的老用户后台升级（或搭配 AutoFlash 1.2.2 一键刷机）请选 `sbe1v1k-2.01-sysupgrade.bin`；已升级到 Wiro U-Boot `webfix2.0` 恢复页或 Wiro `2.0+` 后台升级请选 `sbe1v1k-2.01-wiro.bin`（第三方 U-Boot 无法刷入）。会员群会第一时间发布新版。

**问：密钥能给别的设备用吗？**
答：不能。一个密钥绑定一台设备，可刷 2 次。多台设备需要分别购买。

**问：Askey RTQ7300T 和 Spectrum SBE1V1K 是同一台路由器吗？**
答：是的。Spectrum SBE1V1K 由亚旭（Askey）代工，硬件型号即为 **Askey RTQ7300T**（IPQ9574 + 3× QCN9224），本固件与一键刷机、救砖工具完全通用。

**问：SBE1V1K、XG2010G 万兆光猫和 XR1710G 怎么选？**
答：需要免拆机直刷的**高通三频 Wi-Fi 7（6GHz 320MHz）万兆主路由 / Mesh** 选本机 **SBE1V1K**；需要光纤直插、替代高发热猫棒的 **10G PON 万兆光猫路由一体机（0% CPU 跑 9.0Gbps）** 选 **[Gemtek XG2010G](https://github.com/orangeyoo/XG2010G-AN7581-OpenWrt-iStoreOS-10G-PON)**；已有 **Gemtek XR1710G** 可看 **[XR1710G 社区固件](https://github.com/orangeyoo/XR1710G-OpenWrt-iStoreOS-Community)**。详细参数横评见 **[Wiro 万兆路由器与光猫选型指南](https://orangeyoo.github.io/compare/)**。

## 下载

| 文件 | 用途 |
|---|---|
| `sbe1v1k-2.01-wiro.bin` | **Wiro 2.01 专用格式固件（推荐）**：供 Wiro U-Boot `webfix2.0` 恢复页 & Wiro `2.0+` 后台升级（第三方 U-Boot 拒刷） |
| `sbe1v1k-2.01-sysupgrade.bin` | **Wiro 1.1.x 老用户过渡升级 / AutoFlash 1.2.2 使用**：已装 Wiro `1.1.x` 后台升级或搭配下方一键刷机 1.2.2 时选择 |
| `wiro-uboot-webfix2.0-sbe1v1k-chainloader.itb` | **Wiro U-Boot `webfix2.0` 升级包**：已装 `webfix1.9x` 的设备在恢复页「引导」页上传即可升级 |
| `Wiro-AutoFlash-SBE1V1K-1.2.2.zip` | **一键刷机工具**（需要密钥；在软件里选择 `sbe1v1k-2.01-sysupgrade.bin`） |
| `Wiro-Rescue-SBE1V1K-1.2.2.zip` | 救砖工具 |
| `SBE1V1K-Flashing-Guide-ZH.pdf` | 刷机与救砖图文教程 |
| `SHA256SUMS.txt` | 校验值 |

→ **[前往 Releases 下载](../../releases/latest)** · **[购买刷机密钥](https://wzyp.cn/shop/155QK568)**

## 同系列万兆硬件固件（Wiro 产品矩阵）

| 机型 | 硬件平台与形态 | 核心亮点 | 入口 |
|---|---|---|---|
| **Spectrum SBE1V1K（Askey RTQ7300T）** | 高通 IPQ9574 + 3×QCN9224 · 三频 Wi-Fi 7 路由 | **免拆机免 TTL 一键刷** · 6GHz 320MHz Mesh · 10G 实测 **7.72 Gbps** | 当前仓库 · [官网专页](https://orangeyoo.github.io/sbe1v1k/) |
| **Gemtek XG2010G 万兆光猫** | 达发 Airoha AN7581 · 10G PON 光猫路由一体机 | **免拆机零按键全自动刷** · XG-PON 真实 OLT 通过 · 双 10G 实测 **9.0 Gbps（CPU 0%）** | [GitHub 仓库](https://github.com/orangeyoo/XG2010G-AN7581-OpenWrt-iStoreOS-10G-PON) · [官网专页](https://orangeyoo.github.io/xg2010g/) |
| **Gemtek XR1710G** | 达发 AN7581 + MT7996 · 双 10G 三频 Wi-Fi 7 路由 | 双 10G 电口 + 6GHz 802.11s 专线 Mesh · PPE 实测最高 **9.835 Gbps** | [GitHub 仓库](https://github.com/orangeyoo/XR1710G-OpenWrt-iStoreOS-Community) · [官网专页](https://orangeyoo.github.io/xr1710g/) |

→ 不确定自家网络选哪台？查看 **[三款万兆机型深度对比与组网方案](https://orangeyoo.github.io/compare/)**

## 开源与致谢

固件和 Wiro U-Boot 按 GPL 开源：固件源码见分支 [`source-1.0`](../../tree/source-1.0)，U-Boot 源码见分支 [`uboot-1.9c`](../../tree/uboot-1.9c)；动手能力强的用户也可以参考 [手动刷机说明](FLASHING-GUIDE.md)。一键刷机、救砖工具为闭源收费软件。许可证详见 [ATTRIBUTION.md](ATTRIBUTION.md)。

固件和 U-Boot 由 **Orangeyoo** 移植和维护。感谢 [YYH2913](https://github.com/YYH2913)、所有上游开源项目（OpenWrt、Qualcomm QSDK、Linux / ath12k、U-Boot、iStoreOS 等）的作者，以及 AI 助手 GPT、Claude、GLM。

## 会员群

作者 **Orangeyoo** · QQ **50848** · 会员群 **1061612207**（[购买刷机密钥](https://wzyp.cn/shop/155QK568)后可加入）

本项目为非官方社区固件，与 Spectrum、Charter、Askey、Qualcomm 无关。刷机有风险，因刷机造成的损坏由使用者自行承担。

<sub>SBE1V1K 刷机 · SBE1V1K Wiro 2.01 · SBE1V1K webfix2.0 · sbe1v1k-2.01-wiro.bin · SBE1V1K OpenWrt · SBE1V1K iStoreOS · Spectrum SBE1V1K firmware · Spectrum Wi-Fi 7 router OpenWrt · Askey RTQ7300T 刷机 · RTQ7300T OpenWrt · IPQ9574 OpenWrt · QCN9224 ath12k · Wi-Fi 7 路由器刷机 · 免拆机刷机 · 免 TTL 刷机 · 一键刷机 · 救砖</sub>
