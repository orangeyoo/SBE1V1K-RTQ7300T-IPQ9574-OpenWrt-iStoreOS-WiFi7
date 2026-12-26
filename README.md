<p align="center">
  <img src="docs/images/wiro-logo.png" width="260" alt="Wiro SBE1V1K 刷机">
</p>

<h1 align="center">SBE1V1K 刷机 · 免拆机免 TTL 一键刷 OpenWrt / iStoreOS</h1>

<p align="center">
  <b>Spectrum SBE1V1K（Askey RTQ7300T）Wi-Fi 7 路由器 · 高通 IPQ9574 + 3× QCN9224</b><br>
  不拆壳、不接线、不敲命令，按两次 Reset，10～15 分钟刷好 Wiro iStoreOS 固件
</p>

<p align="center">
  <a href="https://loopedu.com/card/"><img src="docs/badges/buy-zh.svg" alt="购买刷机密钥"></a>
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
  <a href="#wiro-验机到手先测硬件再刷机">一键验机</a> ·
  <a href="#一键刷机">一键刷机</a> ·
  <a href="#三步刷好">三步刷好</a> ·
  <a href="#最新版本wiro-242026-12-26">2.4 更新</a> ·
  <a href="#固件亮点">固件亮点</a> ·
  <a href="#实测速度">实测速度</a> ·
  <a href="#常见问题">常见问题</a> ·
  <a href="../../releases/latest">下载</a> ·
  <a href="https://orangeyoo.github.io/sbe1v1k/">官网介绍</a> ·
  <a href="https://orangeyoo.github.io/compare/">三款机型对比</a> ·
  <a href="README-EN.md">English</a>
</p>

---

## Wiro 验机（到手先测硬件，再刷机）

近期大家在买机和刷固件的过程中陆续遇到过不少暗病机和排查痛点：比如个别机器物理网口损坏或掉速、内置蓝牙 5.3 芯片（EFR32MG21）未激活或虚焊无响应、三频射频/天线异常、eMMC 闪存老化，或者机器事先已被刷过第三方分区导致原厂恢复流程异常。

围绕这些实际遇到的问题，我们专门开发了 **Wiro 验机（`Wiro验机.exe`）** 一键硬件体检程序，**直接放在 Releases 中开放下载（无需刷机密钥）**，供大家在买回机器后、刷机之前先自行检测整机各项硬件是否正常。

- **全程只读、零写入闪存**：验机系统仅加载到路由器内存运行，不写 eMMC、不动原厂分区、无需拆壳，测完断电重启即恢复原封不动的原厂状态，不影响退换货。

<p align="center">
  <img src="docs/images/diag-main.png" width="760" alt="Wiro 验机主界面">
</p>

### 检测项目一览
| 检测项 | 检测内容与判断参考 |
|---|---|
| **原厂 ART 校准与分区状态** | 核验 1 MiB 原厂射频校准完整性、SN 序列号、MAC 地址，以及当前是原厂分区还是已刷过第三方固件 |
| **内存（2GB）与 eMMC 闪存（8GB）** | 核验物理内存容量、eMMC 闪存型号与官方健康度寿命码，排查异常磨损盘 |
| **内置蓝牙 5.3（EFR32MG21）** | 串口硬件级探测芯片应答（自动区分：正常应用态 / 未激活出厂 Bootloader 态 / 0 字节无响应硬件故障） |
| **三频 Wi-Fi 7 射频（2.4G / 5G / 6G）** | 检查三颗 QCN9224 射频初始化与周边信号扫描，排查断天线、射频虚焊或单频段失效 |
| **4 个有线网口（10G / 2.5G / 双 1G）** | 自动识别全部 4 个物理网口，体检完成后支持逐口插拔网线实时记录每口最高协商速率 |
| **温控散热与状态灯** | 读取 13 路片上温度传感器、触发 PWM 散热风扇自检与面板 RGB 指示灯闪烁检查 |

### 使用教程（约 2 分钟完成）
1. **下载运行**：前往 **[Releases 最新版](../../releases/latest)** 下载 `Wiro-Diag-SBE1V1K-1.0.zip`，解压后以管理员身份运行 `Wiro验机.exe`。
2. **连接 LAN3**：用网线直连电脑和路由器的 **LAN3（1G 口，不要接 2.5G / 10G 口）**，先拔掉路由器电源；在软件左侧选中有线网口，点击 **「开始一键验机」**。
3. **按 Reset 进内存体检**：按界面提示 **按住路由器 Reset 键不放再插上电源**，听到「哔——」声或看到屏幕闪烁绿色大字提示立刻松手。等待约 1 分钟，右侧会自动列出全部 6 项体检结果。
4. **逐口插拔实测 4 个网口**：体检完成后路由器仍保持在线，可直接把网线依次改插到 **10G WAN / 2.5G LAN1 / 1G LAN2 / 1G LAN3**，点击「刷新网口状态」确认 4 个口都能正常协商速率。
5. **导出报告 & 恢复原厂**：点击右下角 **「导出体检报告 (.txt)」** 留存记录（如测出硬件异常可直接作为退换货依据），最后点击 **「结束并恢复电脑网络」** 并给路由器断电重启即可。

> **结果小贴士**：若蓝牙项提示「处于出厂 Bootloader 态（收到应答）」，说明蓝牙芯片硬件完好，只是原厂未激活，后续刷入 Wiro 2.4 后会自动刷活；只有提示 **「0 字节无响应」** 才需要警惕主板芯片未焊/虚焊或串口故障。
---

> **30 秒参数速览（Spectrum SBE1V1K / Askey RTQ7300T · 最新版 Wiro 2.2 · 2026-12-19）**：美版 Charter Spectrum 定制万兆三频 Wi-Fi 7 路由器（亚旭代工型号 **Askey RTQ7300T**，四核 **Qualcomm IPQ9574（42,240 DMIPS）+ 3× QCN9224 + 2GB DDR4 + 8GB eMMC + 内置 Silicon Labs EFR32MG21 蓝牙 5.3**，配备 **1×10G LAN + 1×2.5G WAN + 2×1G LAN** 及温控风扇）。使用 **Wiro 一键自动刷机 2.0** 无需拆机、无需接 TTL，一根网线按两次 Reset 即可在 10～15 分钟刷入 **Wiro 2.2（高通 QSDK 14 / OpenWrt 24.10 / Linux 6.6 / 开源 ath12k + iStoreOS）**，自动备份原厂引导与独有射频校准救砖包；NSS 硬件加速下 10G 口实测 **7.72 Gbps**，6GHz 320MHz 无线 Mesh 回程实测 **1.17 Gbps**；**Wiro 2.2** 全网首发盘活 **主板内置蓝牙 5.3 智能家居中枢（免买小米中枢与 HomePod，全本地接入小米 Mesh 2.0、苹果「家庭」Siri 与 Home Assistant，多机 AiMesh 自动组网，支持会员群离线包免梯子本地上传部署）**，同时内置 **高通 PPE 硬件 QoS 游戏低延迟、Docker `overlay2` 护盘、eMMC 健康度监测、6GHz Mesh 一键向导、802.11k/v/r 无线漫游、终端设备管理**，搭配统一单包 `sbe1v1k-2.2-wiro.bin` 与开源 **Wiro U-Boot `webfix2.0`**。

### 最新版本：Wiro 2.4（2026-12-26）
- **Wi-Fi 7 (802.11be) / WPA3-SAE 自动重连修复**：修复部分 Wi-Fi 7 手机（如 Realme GT 8 Pro 等）在 5GHz/6GHz 重启或重载后因旧 PMKID 缓存黏滞导致无法自动回连的问题。
- **内置蓝牙 5.3（EFR32MG21）未激活新机全自动刷活 & 密钥失配自愈**：内置官方 `efr32-rcp-blehci.gbl`，未激活新机开机自动 XMODEM 刷活并完成 ECDH 绑定；还原老备份导致 `binding.key` 失配时自动重绑；彻底消除旧版同步等待阻塞重启/升级的隐患。
- **智能家居中枢升级**：向导清晰区分「单台独立使用」与「多台全屋组网」；子路由内置 18 MB 蓝牙代理镜像 6 秒纯离线免上传一键部署，并直接显示上级主中枢地址；保留配置升级自动复用本地 Home Assistant 镜像，免重传 854 MB 离线包；新增「重置中枢」两档弹窗；全面适配 Argon 主题。
- **LuCI 网页升级超时修复**：`rpcd` 超时提升至 180 秒并移除冗余备份项，解决装有 Home Assistant / OpenClash 大配置时网页升级静默中断的问题。
- **配套工具全面升级**：推出纯 Rust 原生 **一键刷机 3.0**（4.1 MB、刷机环境防呆检查、全程百分比进度、即时停止还原网口）、**一键救砖 3.0**（11 MB 原厂小包一键还原原厂系统）与 **免费一键验机 1.0**。

### Wiro 2.2（2026-12-19）
- **全网首发盘活主板内置蓝牙 5.3（Silicon Labs EFR32MG21）**：完整打通主板闲置蓝牙协处理器（CPC 协议栈 + `hci0` + BlueZ），三机各自独立硬件 MAC，右上角带 Apple iOS 风格总开关（不用可一键关闭，零内存/CPU 占用）。
- **智能家居中枢（小米蓝牙 Mesh 2.0 + 苹果「家庭」直扫 + 全屋 AiMesh 组网）**：
  - **免买小米中枢、免买 HomePod**：把小米蓝牙 Mesh 2.0 灯控/开关/传感器全本地接入苹果「家庭」与 Siri，断外网照样毫秒级控制；
  - **全离线包流式本地上传**：会员群提供全离线扩展包（`wiro-smarthome-offline-v2.2.wiro`）与 6 页 Wiro 官方图文配置指南，后台流式直写 eMMC（零 `/tmp` 内存压力），全程免梯子 2 分钟部署完成；子路由选「蓝牙扩展节点」仅占 24 MB 内存，主中枢自动拉入全屋蓝牙网；
  - **苹果家庭深度优化**：HomeKit 二维码直接渲染在路由器页面上（无需进 HA 找通知铃铛）、配对点「识别」自动闪灯（1 秒复原）、Wiro 智能归类去重引擎（告别苹果 150 设备上限）、锁定纯 IPv4 广播防跨节点未响应。
- **Docker 默认切换 `overlay2` 存储引擎**：数据目录迁移至 `/overlay/docker` + 内置 eMMC 护盘与 `homeassistant.local` 局域网解析，彻底告别 `vfs` 写放大。

### Wiro 2.1（2026-12-18）
- **新增「游戏低延迟（高通 PPE 硬件 QoS）」**：基于高通原生 `kmod-qca-nss-ppe-qdisc` + `wiro-ppe-qos` 硬件队列，零 CPU 占用、不破坏 ECM 硬件加速、与 OpenClash 零冲突，绝不限制万兆内网；支持上传防缓冲膨胀限速、游戏/语音小包最高优先与 VIP 游戏设备勾选。
- **LuCI 状态概览页实时显示「硬件转发 (高通 PPE/ECM)」**：直观展示 PPE-DS 无线直通状态、PPE 硬件流数、SFE 加速流数及总追踪连接数。
- **防火墙显性「IPv6 地址伪装（NAT66）」开关**：从高级设置提到常规设置页，方便校园网与单 `/64` 宽带用户。
- **一键刷机 2.0 升级**：内置第三方非标 GPT 分区表自动无损修复、ART 串码读取修复与旧版 MAC 密钥兼容、Windows 防火墙与代理残留自愈。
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

### 赞助开发与会员权益

- **[点这里赞助开发并获取一键刷机密钥](https://loopedu.com/card/)**：一个密钥绑定一台设备，可以在这台设备上刷 **2 次**，中途失败不计次数
- 赞助后加入**会员群 1061612207**：作者与群友**及时解答刷机与使用问题**，并抢先获取**领先开源仓库 2 个版本**的第一手固件更新
- **为什么采用赞助开发**：Wi-Fi 7 与 NSS 硬件加速的底层移植、排错和持续迭代消耗了大量的真机与 AI 研发 Token 成本；赞助收入全部用于保障固件更长久地更新维护。**不想赞助也完全可以免费使用本仓库的开源固件与手动刷机方案**

## 三步刷好

1. **下载**：到 [Releases](../../releases/latest) 下载 `Wiro-AutoFlash` 压缩包，完整解压（固件已经附带）
2. **连接**：网线接设备的 **LAN3 口（1G 口）**，右键程序「以管理员身份运行」，输入密钥，点「开始刷机」
3. **按提示按两次 Reset**：剩下的全自动，完成后浏览器打开 `192.168.30.1`

图文教程：[SBE1V1K 刷机与救砖教程（PDF）](docs/SBE1V1K-Flashing-Guide-ZH.pdf)

**救砖包自动保存**：刷原厂机时，原厂引导区和射频校准数据会备份到 `Wiro自动刷机\Backups\`。射频校准每台机器独一无二，请复制一份到 U 盘或网盘。

<p align="center"><img src="docs/images/autoflash-done-backups.png" width="620" alt="刷机完成，显示救砖包保存位置"></p>

## Wiro 2.1 更新亮点

**最新版 [Wiro 2.1](../../releases/tag/v2.1)**（2026-12-16 发布，统一单包 `sbe1v1k-2.1-wiro.bin`，配套开源 **Wiro U-Boot `webfix2.0`**）：

- **新增 4 套 Argon 原生可视化管理页（v2.1）**：
  - **系统 → eMMC 健康度**：内核原生 sysfs 读取（零写入开销），直观展示 8GB 颗粒厂商/型号/生产日期、备用块与磨损度进度条、Overlay 可用空间与内存日志防磨损状态；
  - **网络 → 6GHz Mesh 组网**：主路由 / 子路由 / 单机模式一键切换，子路由自动关闭 DHCP/IPv6 RA、错开 2.4G/5G 信道并联动 `sbe-mesh-accel` 硬件加速；
  - **网络 → 无线漫游配置**：提供智能均衡（802.11k+v）、极速无缝切换（802.11k+v+r）与关闭三档一键切换，默认开启 **2.4G 智能家居保护**（不对 2.4G 开 802.11r 与弱信号踢除），附实时终端信号看板与弹窗中文改名；
  - **网络 → 终端设备管理 + 40,465 条离线 OUI 中文品牌库 + 全屋 Mesh 同步**：支持断网/限速/无线访问控制与中文备注改名（独立存 `/etc/config/wiro_devices`，保留配置升级不丢失）；Mesh 子路由每分钟自动从主路由同步全屋设备真实名称、IP 与中文备注，首页「设备管理」、终端设备管理、无线漫游配置与状态概览全部同步显示。
- **彻底修复 Wi-Fi 7 全 EHT 模式广播/组播丢包（v2.02）**：在 mac80211 802.3 硬件加密路径实现组播转单播（802.3 M2U），覆盖 EHT20/40/80/160/320，彻底解决 AirPrint / Mopria 打印机搜不到、ARP/mDNS 丢包问题，完整保留 PPE-DS 硬件加速。
- **修复 2.5G WAN 口无网线亮灯（v2.01）**：内核补齐 QCA8081 设备树低电平有效 LED 极性，无网线彻底熄灭。
- **底层稳定性与极致瘦身（v2.0+）**：根因修复 `qca-nss-ppe` IPv4/IPv6 流删除竞态与 `ath12k` debugfs 崩溃；NSS 热路径瘦身 5,351 处（驱动内存 -26.5%）；精简 26 个无硬件驱动；内置 `luci-app-ledfancontrol` 温控风扇与灯光管理；保留配置升级自动重建 `opkg` 数据库。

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

**问：以后怎么升级？下载哪个固件文件？**
答：v2.0 起全平台统一为单一固件 **`sbe1v1k-2.2-wiro.bin`**（一键刷机 2.0、Wiro U-Boot `webfix2.0` Web 恢复页、Wiro `2.0+` 后台「系统 → 备份/升级」全部使用这同一个文件，支持保留配置及中文设备名）。旧版 Wiro `1.x` 用户请先用一键刷机 2.0 或在恢复页刷入 `wiro-uboot-webfix2.0-sbe1v1k-chainloader.itb` 升级 U-Boot 后再刷入 `sbe1v1k-2.2-wiro.bin`。

**问：国内手机用不了 6GHz，SBE1V1K 的第三颗无线芯片是不是浪费了？**
答：完全不浪费。两台或三台 SBE1V1K 可通过内置「网络 → 6GHz Mesh 组网」向导，将 6GHz 频段设为 **320MHz 专属无线回程**（实测 1.17 Gbps），不占用 5GHz 手机上网带宽；单机用户也可按当地无线电规范关闭 6GHz。

**问：为什么我刷完原生 OpenWrt 手机搜不到 AirPrint/Mopria 打印机，Wiro 2.1 解决了吗？**
答：已彻底解决。v2.02 起在 mac80211 802.3 硬件加密路径实现了全 EHT 模式（EHT20/40/80/160/320）的 802.3 M2U，实测 5G Wi-Fi 7 终端跨频段搜索 2.4G 打印机秒搜秒打，ARP 0% 丢包。

**问：密钥能给别的设备用吗？**
答：不能。一个密钥绑定一台设备，可刷 2 次。多台设备需要分别赞助获取，也可免费使用本仓库的开源版本手动刷机。

**问：Askey RTQ7300T 和 Spectrum SBE1V1K 是同一台路由器吗？**
答：是的。Spectrum SBE1V1K 由亚旭（Askey）代工，硬件型号即为 **Askey RTQ7300T**（IPQ9574 + 3× QCN9224），本固件与一键刷机、救砖工具完全通用。

**问：SBE1V1K、XG2010G 万兆光猫和 XR1710G 怎么选？**
答：需要免拆机直刷的**高通三频 Wi-Fi 7（6GHz 320MHz）万兆主路由 / Mesh** 选本机 **SBE1V1K**；需要光纤直插、替代高发热猫棒的 **10G PON 万兆光猫路由一体机（0% CPU 跑 9.0Gbps）** 选 **[Gemtek XG2010G](https://github.com/orangeyoo/XG2010G-AN7581-OpenWrt-iStoreOS-10G-PON)**；已有 **Gemtek XR1710G** 可看 **[XR1710G 社区固件](https://github.com/orangeyoo/XR1710G-OpenWrt-iStoreOS-Community)**。详细参数横评见 **[Wiro 万兆路由器与光猫选型指南](https://orangeyoo.github.io/compare/)**。

## 下载

| 文件 | 用途 |
|---|---|
| `Wiro-Diag-SBE1V1K-1.0.zip` | **Wiro 验机 1.0（免密钥直接用）**：买机到手先自测整机硬件（蓝牙 / 三频 Wi-Fi 7 / 4 口插拔 / 内存闪存 / 温控风扇），纯内存只读不影响退换货 |
| `sbe1v1k-2.4-wiro.bin` | **Wiro 2.4 唯一统一固件**：一键刷机 3.0、Wiro U-Boot `webfix2.0` 恢复页、Wiro `2.0+` 后台升级均用这一个文件（第三方 U-Boot 拒刷） |
| `Wiro-AutoFlash-SBE1V1K-3.0.zip` | **一键刷机工具 3.0**（内置 `webfix2.0` U-Boot 及图文教程；在软件里选择 `sbe1v1k-2.4-wiro.bin`） |
| `Wiro-Rescue-SBE1V1K-3.0.zip` | **一键救砖工具 3.0**（用 11 MB 原厂小包备份一键恢复完整原厂系统） |
| `Wiro-2.4-SmartHome-Guide-ZH.pdf` | Wiro 2.4 智能家居中枢配置指南（单台 / 多台全屋组网） |
| `wiro-uboot-webfix2.0-sbe1v1k-chainloader.itb` | **Wiro U-Boot `webfix2.0` 升级包**：第三方固件转刷或已装旧版 `webfix1.9x` 升级用 |
| `SHA256SUMS.txt` | 以上所有文件的 SHA-256 校验值 |

→ **[前往 Releases 下载](../../releases/latest)** · **[赞助会员获取密钥](https://loopedu.com/card/)**

## 同系列万兆硬件固件（Wiro 产品矩阵）

| 机型 | 硬件平台与形态 | 核心亮点 | 入口 |
|---|---|---|---|
| **Spectrum SBE1V1K（Askey RTQ7300T）** | 高通 IPQ9574 + 3×QCN9224 · 三频 Wi-Fi 7 路由 | **免拆机免 TTL 一键刷** · 6GHz 320MHz Mesh · 10G 实测 **7.72 Gbps** | 当前仓库 · [官网专页](https://orangeyoo.github.io/sbe1v1k/) |
| **Gemtek XG2010G 万兆光猫** | 达发 Airoha AN7581 · 10G PON 光猫路由一体机 | **免拆机零按键全自动刷** · XG-PON 真实 OLT 通过 · 双 10G 实测 **9.0 Gbps（CPU 0%）** | [GitHub 仓库](https://github.com/orangeyoo/XG2010G-AN7581-OpenWrt-iStoreOS-10G-PON) · [官网专页](https://orangeyoo.github.io/xg2010g/) |
| **Gemtek XR1710G** | 达发 AN7581 + MT7996 · 双 10G 三频 Wi-Fi 7 路由 | 双 10G 电口 + 6GHz 802.11s 专线 Mesh · PPE 实测最高 **9.835 Gbps** | [GitHub 仓库](https://github.com/orangeyoo/XR1710G-OpenWrt-iStoreOS-Community) · [官网专页](https://orangeyoo.github.io/xr1710g/) |

→ 不确定自家网络选哪台？查看 **[三款万兆机型深度对比与组网方案](https://orangeyoo.github.io/compare/)**

## 开源与致谢

固件和 Wiro U-Boot 按 GPL 免费开源：固件源码见分支 [`source-1.0`](../../tree/source-1.0)，U-Boot `webfix2.0` 源码见分支 [`uboot-2.0`](../../tree/uboot-2.0)；不想赞助或动手能力强的用户可以直接免费使用开源版本并参考 [手动刷机说明](FLASHING-GUIDE.md)。一键刷机、救砖工具为**赞助开发配套工具**（分摊持续研发与 AI Token 成本，赞助会员可进群获及时答疑并抢先体验领先开源 2 个版本的一手固件）。许可证详见 [ATTRIBUTION.md](ATTRIBUTION.md)。

固件和 U-Boot 由 **Orangeyoo** 移植和维护。特别感谢智能家居与小米蓝牙网关生态的上游开源作者：
- **[elvin-li/esphome-xiaomi-mesh](https://github.com/elvin-li/esphome-xiaomi-mesh)**（小米蓝牙 Mesh 2.0 双向本地控制与 ESPHome 蓝牙代理）
- **[XiaoMi/ha_xiaomi_home](https://github.com/XiaoMi/ha_xiaomi_home)**（小米官方 Home Assistant 米家集成）
- **[Home Assistant](https://github.com/home-assistant/core)**（开源本地智能家居中枢与 Apple HomeKit 桥接）
- **[Silicon Labs CPCd](https://github.com/SiliconLabs/cpc-daemon)**（EFR32MG21 蓝牙 5.3 协处理器协议栈）

同时感谢 [YYH2913](https://github.com/YYH2913)、所有上游开源项目（OpenWrt、Qualcomm QSDK、Linux / ath12k、U-Boot、iStoreOS 等）的作者，以及 AI 助手 GPT、Claude、GLM。

## 会员群

作者 **Orangeyoo** · QQ **50848** · 会员群 **1061612207**（[赞助开发获取密钥](https://loopedu.com/card/)后可加入）

本项目为非官方社区固件，与 Spectrum、Charter、Askey、Qualcomm 无关。刷机有风险，因刷机造成的损坏由使用者自行承担。

<sub>SBE1V1K 刷机 · SBE1V1K Wiro 2.2 · SBE1V1K 蓝牙网关 · SBE1V1K 小米 Mesh 2.0 · SBE1V1K Home Assistant · SBE1V1K 苹果家庭 HomeKit · SBE1V1K webfix2.0 · SBE1V1K OpenWrt · SBE1V1K iStoreOS · Spectrum SBE1V1K firmware · Spectrum Wi-Fi 7 router OpenWrt · Askey RTQ7300T 刷机 · RTQ7300T OpenWrt · IPQ9574 OpenWrt · QCN9224 ath12k · EFR32MG21 蓝牙 5.3 · SBE1V1K 6GHz Mesh 组网 · SBE1V1K 802.11k/v/r 无线漫游 · Wi-Fi 7 路由器刷机 · 免拆机刷机 · 免 TTL 刷机 · 一键刷机 · 一键救砖</sub>
