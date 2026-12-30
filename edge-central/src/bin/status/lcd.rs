//! Waveshare 1.8" LCD module (ST7735S, 128x160, SPI), used in landscape.

use std::ops::Range;

use anyhow::{Context, Result};
use embedded_graphics_core::pixelcolor::{raw::RawU16, Rgb565};
use linux_embedded_hal::gpio_cdev::{Chip, LineRequestFlags};
use linux_embedded_hal::spidev::{SpiModeFlags, SpidevOptions};
use linux_embedded_hal::{CdevPin, Delay, SpidevDevice};
use mipidsi::interface::SpiInterface;
use mipidsi::models::ST7735s;
use mipidsi::options::{ColorInversion, ColorOrder, Orientation, Rotation};
use mipidsi::{Builder, Display};
use slint::platform::software_renderer::Rgb565Pixel;
use embedded_hal::digital::OutputPin;

use crate::cfg::{LcdConfig, LcdPins};
use crate::status::ui::{LineSink, HEIGHT, WIDTH};

type Lcd = Display<SpiInterface<'static, SpidevDevice, CdevPin>, ST7735s, CdevPin>;

pub struct LcdSink {
    display: Lcd,
    // Held so the backlight line stays requested (and on).
    _backlight: CdevPin,
}

impl LcdSink {
    pub fn open(cfg: &LcdConfig, pins: LcdPins) -> Result<Self> {
        let mut spi = SpidevDevice::open(&cfg.spi_path)
            .with_context(|| format!("unable to open {}", cfg.spi_path))?;
        spi.configure(
            &SpidevOptions::new()
                .bits_per_word(8)
                .max_speed_hz(cfg.spi_hz)
                .mode(SpiModeFlags::SPI_MODE_0)
                .build(),
        )
        .context("unable to configure SPI")?;

        let mut chip = Chip::new(&cfg.gpiochip)
            .with_context(|| format!("unable to open {}", cfg.gpiochip))?;
        let mut output = |line: u32, name: &str, initial: u8| -> Result<CdevPin> {
            let handle = chip
                .get_line(line)
                .and_then(|l| l.request(LineRequestFlags::OUTPUT, initial, "edge-central-lcd"))
                .with_context(|| format!("unable to request GPIO line {line} ({name})"))?;
            CdevPin::new(handle).with_context(|| format!("unable to use GPIO line {line} ({name})"))
        };
        let dc = output(pins.dc, "dc", 0)?;
        let rst = output(pins.rst, "rst", 1)?;
        let mut backlight = output(pins.bl, "bl", 0)?;

        // The interface keeps a borrow of its transfer buffer for the display's lifetime;
        // the sink is created once per process, so leaking it is fine.
        let buffer: &'static mut [u8] = Box::leak(vec![0u8; 4096].into_boxed_slice());
        let di = SpiInterface::new(spi, dc, buffer);

        let rotation = if cfg.rotate_180 { Rotation::Deg270 } else { Rotation::Deg90 };
        let mut display = Builder::new(ST7735s, di)
            .reset_pin(rst)
            // Panel is 128x160 inside the controller's 132x162 framebuffer.
            .display_size(128, 160)
            .display_offset(cfg.offset_x, cfg.offset_y)
            .orientation(Orientation::new().rotate(rotation))
            .color_order(if cfg.bgr { ColorOrder::Bgr } else { ColorOrder::Rgb })
            .invert_colors(if cfg.invert { ColorInversion::Inverted } else { ColorInversion::Normal })
            .init(&mut Delay)
            .map_err(|err| anyhow::anyhow!("unable to init LCD: {err:?}"))?;

        // Clear before the backlight comes on so the panel never flashes garbage.
        let black = std::iter::repeat_n(Rgb565::from(RawU16::new(0)), (WIDTH * HEIGHT) as usize);
        display
            .set_pixels(0, 0, WIDTH as u16 - 1, HEIGHT as u16 - 1, black)
            .map_err(|err| anyhow::anyhow!("unable to clear LCD: {err:?}"))?;
        backlight
            .set_high()
            .map_err(|err| anyhow::anyhow!("unable to enable backlight: {err:?}"))?;

        Ok(Self {
            display,
            _backlight: backlight,
        })
    }
}

impl LineSink for LcdSink {
    fn write_line(&mut self, y: usize, x: Range<usize>, pixels: &[Rgb565Pixel]) -> Result<()> {
        if x.is_empty() {
            return Ok(());
        }
        let colors = pixels.iter().map(|p| Rgb565::from(RawU16::new(p.0)));
        self.display
            .set_pixels(x.start as u16, y as u16, x.end as u16 - 1, y as u16, colors)
            .map_err(|err| anyhow::anyhow!("LCD write failed: {err:?}"))
    }
}
