edge-central
---

### Builing Linux AARCH64

Since we use an Orange Pi Zero 2W we need to build for an AARCH64 processor. Also we installed DietPi on it, so to speed up the dev cycle have the following installed

```
brew tap messense/macos-cross-toolchains
brew reinstall aarch64-unknown-linux-musl
```

`bluer` and `btleplug` depend on D-Bus. For `aarch64-unknown-linux-musl` cross-builds, `edge-central` enables the `dbus` crate's `vendored` feature so libdbus is compiled and linked statically — you do not need Homebrew `dbus` or `PKG_CONFIG_*` overrides for cross-compilation.

To run an the build:

```
cargo build --target aarch64-unknown-linux-musl
```

or

```
just central-build-dietpi
```

or

```
just central-run-local
```

and to roll-out on the diet / orange pi directly

```
just central-build-roll
```


### Orange Pi Zero 2W
To run edge-central on a OrangePi you can use the `DietPi_OrangePiZero2W-ARMv8-Trixie` distribution

### Status display: Waveshare 1.8" LCD

The hub shows onboarding progress and per-station sync summaries on a [Waveshare 1.8inch LCD Module](https://www.waveshare.com/wiki/1.8inch_LCD_Module) (ST7735S, 128x160, 65K colours, SPI), used in landscape. The `casing-hub` model is sized for this module.

Wire it to SPI1 on the Orange Pi Zero 2W 40-pin header:

| LCD | Orange Pi Zero 2W |
| --- | --- |
| VCC | 3.3V (pin 1) |
| GND | GND (pin 6) |
| DIN | SPI1 MOSI (pin 19) |
| CLK | SPI1 CLK (pin 23) |
| CS  | SPI1 CS0 (pin 24) |
| DC  | any free GPIO |
| RST | any free GPIO |
| BL  | any free GPIO |

Check the pin numbers against the Orange Pi Zero 2W pinout before you power it.

Enable spidev on DietPi by adding these lines to `/boot/dietpiEnv.txt` and rebooting:

```
overlays=spi-spidev
param_spidev_spi_bus=1
```

`/dev/spidev1.0` should now exist. Then set the GPIO line offsets for DC, RST and BL (`APP.LCD.DC_PIN`, `APP.LCD.RST_PIN`, `APP.LCD.BL_PIN`). On the H618 a line offset is `bank * 32 + pin`, with A = 0, so PH2 is `7 * 32 + 2 = 226`. `gpioinfo` (package `gpiod`) lists the lines. The LCD stays off and the status is only logged until all three are set. See `.env.sample` for the rotation, colour order and offset settings to use if the image looks wrong.

The UI lives in `ui/status.slint` and is built with [Slint](https://slint.dev) in its MCU mode: software renderer, no system fonts, and glyphs from the bundled Inter font pre-rendered at build time. Use the Slint VS Code extension for a live preview, or render PNG snapshots of every screen:

```
STATUS_SNAPSHOT_DIR=target/status-snapshots cargo test renders_all_screens
```

**License note:** Slint's royalty-free license does not cover embedded devices, so the `edge-central` binary uses Slint under GPLv3. The Apache-2.0 sources stay Apache-2.0, but a distributed hub binary is GPLv3.

### BLE onboarding WiFi

By default (`APP.WIFI_PROVISIONER=noop`) the hub accepts WiFi credentials over BLE but does not change system networking — configure WiFi on the Orange Pi separately (e.g. DietPi). Set `APP.WIFI_PROVISIONER=system` to join via `wpa_cli` or `nmcli` on the hub.
