# OrangeFox Recovery (`fox_12.1`) — Acer One 8 T4-82L (`t482l`)

OrangeFox `fox_12.1` recovery device tree for the **Acer One 8 T4-82L** (`AcerOne8T4-82L`, MediaTek MT8766 / MT6761, `tb8766p1_64_bsp`, Android 13 A/B Virtual A/B).

## Hardware & Kernel
- **SoC:** MediaTek MT8766 / MT6761 (Quad-core ARM Cortex-A53)
- **Display:** 800×1280 DSI (`jd9365_dy080018_iwxim31a_a1_wxga_boe8`, `/dev/graphics/fb0`, `RGBX_8888`)
- **Touchscreen:** Silead `GSLX68X` (`G863_8` at I2C0 `0x40`)
- **Kernel:** OSS `4.19.191-astryx-beta` from [`aLpHa-Git-69/kernel_acer_t482l`](https://github.com/aLpHa-Git-69/kernel_acer_t482l)
- **Boot Layout:** Header v2, Recovery-as-Boot (`boot_a`/`boot_b`), Virtual A/B (`super` group `main`)

## Build
Triggered automatically via GitHub Actions (`.github/workflows/build.yml`). Produces:
- `boot.img` (ready-to-flash bootable OrangeFox recovery image)
- `OrangeFox-*.zip` (flashable installer for A/B Recovery-as-Boot)
