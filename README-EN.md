<p align="center">
  <img src="docs/images/wiro-logo.png" width="260" alt="Wiro SBE1V1K">
</p>

<h1 align="center">SBE1V1K Flashing · OpenWrt / iStoreOS in one click, no disassembly, no TTL</h1>

<p align="center">
  <b>Spectrum SBE1V1K (Askey RTQ7300T) Wi-Fi 7 router · Qualcomm IPQ9574 + 3× QCN9224</b><br>
  No case opening, no cables, no commands to type — press Reset twice and the Wiro iStoreOS firmware is flashed in 10–15 minutes
</p>

<p align="center">
  <a href="https://wzyp.cn/shop/155QK568"><img src="docs/badges/buy-en.svg" alt="Buy a flashing key"></a>
  <a href="../../releases/latest"><img src="docs/badges/download-en.svg" alt="Download the AutoFlash tool"></a>
</p>

<p align="center">
  <a href="../../releases/latest"><img src="docs/badges/release-en.svg" alt="Latest release"></a>
  <a href="../../releases"><img src="docs/badges/downloads-en.svg" alt="Downloads"></a>
  <a href="#community"><img src="docs/badges/group-en.svg" alt="Member group"></a>
  <img src="docs/badges/wifi7-en.svg" alt="Wi-Fi 7">
  <img src="docs/badges/soc-en.svg" alt="SoC">
  <img src="docs/badges/qsdk-en.svg" alt="QSDK 14">
  <img src="docs/badges/kernel-en.svg" alt="kernel">
  <img src="docs/badges/10g-en.svg" alt="10G">
  <img src="docs/badges/istoreos-en.svg" alt="iStoreOS">
  <a href="ATTRIBUTION.md"><img src="docs/badges/license-en.svg" alt="License"></a>
</p>

<p align="center">
  <a href="#one-click-flashing">One-click flashing</a> ·
  <a href="#three-steps">Three steps</a> ·
  <a href="#whats-new-in-wiro-22">Wiro 2.2</a> ·
  <a href="#firmware-highlights">Highlights</a> ·
  <a href="#measured-results">Measured results</a> ·
  <a href="#faq">FAQ</a> ·
  <a href="../../releases/latest">Download</a> ·
  <a href="https://orangeyoo.github.io/en/sbe1v1k/">Website</a> ·
  <a href="https://orangeyoo.github.io/en/compare/">Compare Models</a> ·
  <a href="README.md">简体中文</a>
</p>

---

> **30-Second Summary (Spectrum SBE1V1K / Askey RTQ7300T · Latest Wiro 2.2 · 2026-12-19)**: Unlock the carrier-locked Charter Spectrum Wi-Fi 7 router (OEM model **Askey RTQ7300T**, quad-core **Qualcomm IPQ9574 + 3× QCN9224 + 2GB RAM + 8GB eMMC + onboard Silicon Labs EFR32MG21 Bluetooth 5.3**, **1× 10GbE LAN + 1× 2.5GbE WAN + 2× 1GbE LAN**, PWM fan) with **Wiro AutoFlash 2.0** in 10–15 minutes over one Ethernet cable — **no case disassembly, no soldering, no UART/TTL adapter**. Runs **Wiro 2.2** (full **Qualcomm QSDK 14 / OpenWrt 24.10 / Linux 6.6 / open-source ath12k + iStoreOS**) with NSS hardware offload (**7.72 Gbps** measured on 10GbE, **1.17 Gbps** over 6GHz 320 MHz 802.11s mesh), **onboard Bluetooth 5.3 Smart Home Hub (Xiaomi BLE Mesh 2.0 + Apple HomeKit direct QR & flash-to-identify + multi-node BLE Mesh + offline `.wiro` pack streaming upload)**, **Qualcomm PPE hardware QoS gaming low-latency**, **Docker `overlay2`**, **eMMC health**, **802.11k/v/r roaming**, and paired **Wiro U-Boot `webfix2.0`**.

### What's new in Wiro 2.2 (2026-12-19)
- **Onboard Bluetooth 5.3 Unlocked (Silicon Labs EFR32MG21)**: full CPC + `hci0` + BlueZ stack with per-unit hardware MAC and a top-right iOS-style master toggle (zero RAM/CPU overhead when disabled).
- **Local Smart Home Hub (Xiaomi BLE Mesh 2.0 + Apple HomeKit + Multi-Node Auto-Mesh)**: bridge Xiaomi BLE Mesh 2.0 lights/switches/sensors locally into Apple Home (Siri) and Home Assistant without buying a Xiaomi Hub or HomePod; supports streaming offline `.wiro` pack upload straight to eMMC (available in the member group), direct HomeKit QR display in LuCI, real physical light blink on Apple Home "Identify", and automatic entity deduplication under Apple's 150-accessory limit.
- **Docker `overlay2` default & eMMC protection**: moved Docker storage root to `/overlay/docker`, added local `homeassistant.local` DNS, and inherited all **Wiro 2.1** features (Qualcomm PPE hardware QoS gaming low-latency, live PPE/ECM flow stats, NAT66).

## One-click flashing

<p align="center"><img src="docs/images/autoflash-main.png" width="760" alt="SBE1V1K one-click flashing tool Wiro AutoFlash"></p>

The stock SBE1V1K system is locked down tight. Flashing OpenWrt the traditional way means opening the case, soldering or clipping onto a TTL serial port, setting up TFTP and typing U-Boot commands line by line — one mistake can brick the device.

**Wiro AutoFlash** automates all of it:

| | Traditional TTL flashing | **Wiro one-click flashing** |
|---|---|---|
| Disassembly | Open the case, find the serial port | **Not needed** |
| Equipment | USB-TTL adapter, dupont wires, TFTP software | **One network cable** |
| Procedure | Change IPs, type a dozen commands | **Press Reset twice**, release on the beep |
| Time | 1–2 hours | **10–15 minutes** |
| Factory backup | Manual download, ~1.5 hours | **Automatic backup** of the boot area and RF calibration into a rescue package |
| If it goes wrong | Open the case again, attach TTL | **Wiro Rescue** restores in one click |
| Support | On your own | **Member group** Q&A + future firmware updates |

| Reset presses are guided by beeps | Firmware is written automatically |
|---|---|
| <img src="docs/images/autoflash-reset.png" width="400" alt="Reset with audio prompts"> | <img src="docs/images/autoflash-writing.png" width="400" alt="Automatic firmware write"> |

### Purchase & membership

- **[Buy a flashing key here](https://wzyp.cn/shop/155QK568)**: one key is bound to one device and covers **2 flashes** on it; failed attempts don't count
- Buyers join the **member group 1061612207**: flashing help and early access to future firmware updates
- Why it costs money: it saves you the disassembly, wiring and debugging; the income keeps this firmware improving — porting and debugging Wi-Fi 7 and the NSS hardware offload burned a lot of AI compute credits

## Three steps

1. **Download**: get the `Wiro-AutoFlash` archive from [Releases](../../releases/latest) and extract it fully (the firmware is included)
2. **Connect**: plug the network cable into the **LAN3 port (1 GbE)**, run the program as administrator, enter your key and click "Start"
3. **Press Reset twice as prompted**: everything else is automatic; when it finishes, open `192.168.30.1` in a browser

Illustrated guide: [SBE1V1K Flashing & Rescue Guide (PDF, Chinese)](docs/SBE1V1K-Flashing-Guide-ZH.pdf)

**The rescue package is saved automatically**: when flashing a stock unit, the factory boot area and RF calibration data are backed up to `Wiro AutoFlash\Backups\`. RF calibration is unique to each unit — copy it to a USB stick or cloud storage.

<p align="center"><img src="docs/images/autoflash-done-backups.png" width="620" alt="Flashing done, showing where the rescue package is saved"></p>

## What's new in Wiro 2.02

**Latest release [Wiro 2.02](../../releases/tag/v2.02)** (2026-12-06, paired with **Wiro U-Boot `webfix2.0`**):

- **PPE & Wi-Fi stability root-cause fixes**: fixed `qca-nss-ppe` IPv4/IPv6 flow-delete race crashes (lifecycle bounds & bijection checks + 15 read-site guards); fixed `ath12k` `en_vdev_stats_ol` debugfs type-confusion crash and NULL checks
- **NSS hot-path optimization**: removed **5,351** hot-path trace/info call sites across `qca-nss-ppe`, `sfe`, and `ecm` under `CONFIG_DYNAMIC_DEBUG` (**-25.7%** `.text`, **-26.5%** driver RAM)
- **26 zero-hardware kmods trimmed**: removed `ath11k`, Bluetooth, HID, AHCI, ALSA, MACsec, AQR PHY, PPE DSA — loaded modules reduced from 384 to **358** (18.61 MB → 16.10 MB)
- **Wiro U-Boot `webfix2.0` & container format**: new 512-byte `WIRO-SBE1V1K` container (`sbe1v1k-2.02-wiro.bin`) accepted by `webfix2.0` and Wiro 2.02+ LuCI, rejected by third-party U-Boots to prevent partition-layout mismatches
- **UI & system refinements**: added `luci-app-ledfancontrol` (LED & thermal fan control UI), `hostapd` Wi-Fi 7 MSCS duplicate-flow fix, automatic `opkg` DB rebuild after config-preserving upgrades, ECM load-average fix, and full 13-zone `tsens` thermal support

## Firmware highlights

Wiro firmware moves the SBE1V1K from the stock Linux 5.4 + closed drivers to a full **Qualcomm QSDK 14 port (OpenWrt 24.10 / Linux 6.6 / open-source ath12k)**:

| | |
|---|---|
| **Wi-Fi 7 tri-band** | 2.4 GHz EHT40 · 5 GHz EHT160 · 6 GHz **EHT320**; OWE transition so older clients can still connect |
| **Two-unit mesh** | dedicated 6 GHz 320 MHz backhaul, measured 1.17 Gbps |
| **10 GbE port** | measured **7.72 Gbps**; works with switches / NAS / PCs |
| **NSS hardware offload** | ECM + PPE forwarding, Wi-Fi PPE-DS direct path |
| **More resilient radios** | WBE.1.4 WLAN firmware: a crashed radio recovers in place in ~8 s — no reboot, other bands unaffected |
| **iStoreOS** | iStore app store (offline feed, works out of the box), QuickStart wizard |
| **Bundled plugins** | OpenClash, PassWall (Xray / sing-box), Docker, AdBlock, WireGuard, OpenVPN, file sharing |
| **PPPoE tuning** | stale sessions cleaned at boot, dial-up records survive upgrades |
| **Full hardware support** | temperature-controlled fan, CPU DVFS, status LEDs, factory MAC on every port |

## Measured results

Measured 2026-11-17 on two SBE1V1K units in daily use (main router + mesh node) with other household clients attached. iperf3 3.22; PC NICs: HPE 10G + Qualcomm FastConnect 7800 Wi-Fi 7; Wi-Fi tests bind to the WLAN address.

| Test | Result |
|---|---|
| 10G port, PC → router | **7.72 Gbps** (4 streams) · 4.70 Gbps (1 stream) |
| 10G port, router → PC | **6.96 Gbps** (8 streams) · 4.15 Gbps (4 streams) |
| 10G port to a switch | works; the main router's 10G port serves a switch with 3 devices in daily use |
| 6 GHz mesh backhaul (320 MHz 802.11s) | main → node **1.17 Gbps** · node → main 0.96 Gbps (8 streams) |
| 5 GHz 160 MHz (PC on the node, 2882 Mbps link, -47 dBm) | up **0.82 Gbps** · down 0.61 Gbps, node also carrying the mesh and other clients |
| Radio crash recovery | injected 6 GHz firmware assert: that radio recovers in **~8 s**, mesh rejoins in 35 s, no reboot |
| Uptime | both units 21 h+, PPPoE never dropped (21.5 GB in / 10.7 GB out), zero radio crashes |
| Thermal | ~54–59 °C, fan ~2150 rpm, temperature-controlled |

Notes: each band is its own single-link MLD (no cross-band aggregation); crypto uses the Qualcomm QCE engine, no NSS EIP IPsec offload; 2.5G WAN full-speed test over PPPoE still to be added.

## FAQ

**Q: Can the SBE1V1K run OpenWrt? Do I need to open it and attach a TTL?**
A: Yes it can. With Wiro one-click flashing there is no disassembly and no TTL — one network cable is enough.

**Q: What if it gets bricked?**
A: The companion Wiro Rescue tool can reinstall U-Boot and restore the factory boot area and RF calibration data. If a flash fails midway, re-flash with the same key — it doesn't count against your attempts.

<p align="center"><img src="docs/images/rescue-main.png" width="620" alt="Wiro Rescue tool"></p>

**Q: Can I go back to the stock firmware?**
A: Flashing a stock unit automatically produces a rescue package containing all the factory-critical data; Wiro Rescue can write it back.

**Q: How do I log in after flashing?**
A: Open `http://192.168.30.1` in a browser, user `root`, initial password `password`. The 2.5G port is WAN — connect it to your modem.

**Q: How do I upgrade later? Which firmware file should I download?**
A: Since Wiro 2.0, there is only one unified firmware file: **`sbe1v1k-2.2-wiro.bin`** (used for AutoFlash 2.0, Wiro U-Boot `webfix2.0` web recovery, and LuCI "System → Backup / Flash Firmware" upgrades on Wiro `2.0+`, preserving settings and device names). Users on legacy Wiro `1.x` should upgrade via AutoFlash 2.0 or flash `wiro-uboot-webfix2.0-sbe1v1k-chainloader.itb` first.

**Q: Can one key be used on another device?**
A: No. One key is bound to one device and covers 2 flashes. Additional devices need their own keys.

**Q: Are the Spectrum SBE1V1K and Askey RTQ7300T the exact same hardware?**
A: Yes. Askey manufactures the SBE1V1K for Charter Spectrum under OEM model **RTQ7300T** (Qualcomm IPQ9574 + 3× QCN9224). Both Wiro AutoFlash and this OpenWrt / iStoreOS firmware apply directly.

**Q: How does SBE1V1K compare with Gemtek XG2010G (10G PON ONT) and XR1710G?**
A: Pick **SBE1V1K** for a one-click no-TTL **Qualcomm tri-band Wi-Fi 7 (6GHz 320 MHz) router**; pick **[Gemtek XG2010G](https://github.com/orangeyoo/XG2010G-AN7581-OpenWrt-iStoreOS-10G-PON)** if you want an all-in-one **10G PON fiber ONT + dual-10GbE router** (9.0 Gbps at 0% CPU, replaces hot SFP+ PON sticks, zero-Reset one-click flash); or check **[Gemtek XR1710G](https://github.com/orangeyoo/XR1710G-OpenWrt-iStoreOS-Community)** for dual-10GbE MT7996 Wi-Fi 7. Full benchmark matrix: **[3-Model Comparison Guide](https://orangeyoo.github.io/en/compare/)**.

## Downloads

| File | Purpose |
|---|---|
| `sbe1v1k-2.2-wiro.bin` | **Wiro 2.2 unified firmware**: for AutoFlash 2.0, Wiro U-Boot `webfix2.0` web recovery, and Wiro `2.0+` LuCI upgrades (rejected by third-party U-Boots) |
| `wiro-uboot-webfix2.0-sbe1v1k-chainloader.itb` | **Wiro U-Boot `webfix2.0` upgrade**: upload in U-Boot web recovery "Bootloader" tab on existing `webfix1.9x` units |
| `Wiro-AutoFlash-SBE1V1K-2.0.zip` | **One-click flashing tool 2.0** (requires a key; select `sbe1v1k-2.2-wiro.bin` in the app) |
| `Wiro-Rescue-SBE1V1K-2.0.zip` | Rescue tool |
| `SBE1V1K-Flashing-Guide-ZH.pdf` | Illustrated flashing & rescue guide (Chinese) |
| `SHA256SUMS.txt` | Checksums |

→ **[Go to Releases](../../releases/latest)** · **[Buy a flashing key](https://wzyp.cn/shop/155QK568)**

## Wiro 10GbE Router & ONT Firmware Lineup

| Model | Platform & Form Factor | Key Highlights | Links |
|---|---|---|---|
| **Spectrum SBE1V1K (Askey RTQ7300T)** | Qualcomm IPQ9574 + 3× QCN9224 · Tri-Band Wi-Fi 7 | **No-TTL one-click flash** · 6GHz 320 MHz mesh · **7.72 Gbps** 10GbE | This Repo · [Overview](https://orangeyoo.github.io/en/sbe1v1k/) |
| **Gemtek XG2010G 10G PON ONT** | Airoha AN7581 · Fiber XG-PON/GPON ONT + 10G Router | **Zero-Reset no-TTL flash** · Live-OLT XG-PON · **9.0 Gbps at 0% CPU** | [GitHub Repo](https://github.com/orangeyoo/XG2010G-AN7581-OpenWrt-iStoreOS-10G-PON) · [Overview](https://orangeyoo.github.io/en/xg2010g/) |
| **Gemtek XR1710G** | Airoha AN7581 + MT7996 · Dual-10GbE Tri-Band Wi-Fi 7 | Dual 10GbE + 6GHz 802.11s mesh · Up to **9.835 Gbps** PPE offload | [GitHub Repo](https://github.com/orangeyoo/XR1710G-OpenWrt-iStoreOS-Community) · [Overview](https://orangeyoo.github.io/en/xr1710g/) |

→ Compare specs and network topologies in the **[Wiro 10G Wi-Fi 7 & ONT Buying Guide](https://orangeyoo.github.io/en/compare/)**.

## Open source & credits

The firmware and Wiro U-Boot are 100% free and open source under the GPL: firmware sources on branch [`source-1.0`](../../tree/source-1.0), U-Boot `webfix2.0` sources on branch [`uboot-2.0`](../../tree/uboot-2.0); see the [manual flashing guide](FLASHING-GUIDE-EN.md) if you prefer flashing for free by hand. The one-click flashing and rescue tools are sponsor-supported companion tools (helping cover ongoing development and AI token costs, while giving sponsors timely group Q&A and early-access firmware 2 versions ahead of the public repo). For licenses see [ATTRIBUTION.md](ATTRIBUTION.md).

The firmware and U-Boot are ported and maintained by **Orangeyoo**. Special thanks to the upstream authors powering the smart-home & Xiaomi Bluetooth Mesh gateway ecosystem:
- **[elvin-li/esphome-xiaomi-mesh](https://github.com/elvin-li/esphome-xiaomi-mesh)** (Xiaomi BLE Mesh 2.0 local bidirectional control & ESPHome BLE proxy)
- **[XiaoMi/ha_xiaomi_home](https://github.com/XiaoMi/ha_xiaomi_home)** (Official Xiaomi Home integration for Home Assistant)
- **[Home Assistant](https://github.com/home-assistant/core)** (Open-source local smart-home hub & Apple HomeKit bridge)
- **[Silicon Labs CPCd](https://github.com/SiliconLabs/cpc-daemon)** (EFR32MG21 Bluetooth 5.3 co-processor protocol stack)

Thanks also to [YYH2913](https://github.com/YYH2913), to the authors of all upstream projects (OpenWrt, Qualcomm QSDK, Linux / ath12k, U-Boot, iStoreOS, …), and to the AI assistants GPT, Claude and GLM.

## Community

Author **Orangeyoo** · QQ **50848** · member group **1061612207** (join after [buying a flashing key](https://wzyp.cn/shop/155QK568))

This is an unofficial community firmware, not affiliated with Spectrum, Charter, Askey or Qualcomm. Flash at your own risk; damage caused by flashing is the user's responsibility.

<sub>SBE1V1K flash · SBE1V1K Wiro 2.2 · SBE1V1K Bluetooth 5.3 · SBE1V1K Xiaomi Mesh 2.0 · SBE1V1K Home Assistant · SBE1V1K Apple HomeKit · SBE1V1K webfix2.0 · SBE1V1K OpenWrt · SBE1V1K iStoreOS · Spectrum SBE1V1K firmware · Spectrum Wi-Fi 7 router OpenWrt · Askey RTQ7300T flashing · RTQ7300T OpenWrt · IPQ9574 OpenWrt · QCN9224 ath12k · EFR32MG21 Bluetooth · Wi-Fi 7 router firmware · flash without disassembly · no-TTL flashing · one-click flash · unbrick</sub>
