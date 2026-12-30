//! Slint UI running on its own thread, rendered line by line into a [`LineSink`].
//!
//! Slint objects are `!Send`, so the window, the component and the display all
//! live on the UI thread. [`UiHandle`] is the `Send` side: it only forwards
//! messages over a channel.

use std::ops::Range;
use std::rc::Rc;
use std::sync::mpsc::{self, Receiver, RecvTimeoutError, Sender};
use std::thread;
use std::time::{Duration, Instant};

use anyhow::{anyhow, Result};
use slint::platform::software_renderer::{
    LineBufferProvider, MinimalSoftwareWindow, RepaintBufferType, Rgb565Pixel,
};
use slint::platform::{Platform, WindowAdapter};
use slint::{ComponentHandle, PhysicalSize, PlatformError};
use tracing::{error, warn};

use crate::status::{OnboardingDisplay, Status, SyncSummaryDisplay};

slint::include_modules!();

pub const WIDTH: u32 = 160;
pub const HEIGHT: u32 = 128;

/// Receives rendered pixels: `pixels` covers columns `x` on row `y`.
pub trait LineSink {
    fn write_line(&mut self, y: usize, x: Range<usize>, pixels: &[Rgb565Pixel]) -> Result<()>;
}

#[derive(Debug, Clone)]
pub enum UiMsg {
    Onboarding(OnboardingDisplay),
    Summary(SyncSummaryDisplay),
}

#[derive(Clone)]
pub struct UiHandle {
    tx: Sender<UiMsg>,
}

impl UiHandle {
    /// Start the UI thread. `open` runs on that thread and creates the sink;
    /// its error is returned here so a missing display is reported at startup.
    pub fn spawn<S, F>(open: F) -> Result<Self>
    where
        S: LineSink + 'static,
        F: FnOnce() -> Result<S> + Send + 'static,
    {
        let (tx, rx) = mpsc::channel();
        let (ready_tx, ready_rx) = mpsc::channel::<Result<()>>();

        thread::Builder::new()
            .name("status-ui".into())
            .spawn(move || {
                let ui = open().and_then(|sink| Ui::new(sink).map(|ui| (ui, rx)));
                match ui {
                    Ok((ui, rx)) => {
                        let _ = ready_tx.send(Ok(()));
                        ui.run(rx);
                    }
                    Err(err) => {
                        let _ = ready_tx.send(Err(err));
                    }
                }
            })?;

        ready_rx
            .recv()
            .map_err(|_| anyhow!("status UI thread exited during startup"))??;
        Ok(Self { tx })
    }

    fn send(&self, msg: UiMsg) -> Result<()> {
        self.tx
            .send(msg)
            .map_err(|_| anyhow!("status UI thread is not running"))
    }
}

impl Status for UiHandle {
    fn show_onboarding(&mut self, display: &OnboardingDisplay) -> Result<()> {
        self.send(UiMsg::Onboarding(display.clone()))
    }

    fn show_sync_summary(&mut self, display: &SyncSummaryDisplay) -> Result<()> {
        self.send(UiMsg::Summary(display.clone()))
    }
}

struct UiPlatform {
    window: Rc<MinimalSoftwareWindow>,
    start: Instant,
}

impl Platform for UiPlatform {
    fn create_window_adapter(&self) -> Result<Rc<dyn WindowAdapter>, PlatformError> {
        Ok(self.window.clone())
    }

    fn duration_since_start(&self) -> Duration {
        self.start.elapsed()
    }
}

pub struct Ui<S: LineSink> {
    window: Rc<MinimalSoftwareWindow>,
    component: StatusWindow,
    sink: S,
}

impl<S: LineSink> Ui<S> {
    /// Must be called at most once per thread (Slint's platform is per thread).
    pub fn new(sink: S) -> Result<Self> {
        let window = MinimalSoftwareWindow::new(RepaintBufferType::ReusedBuffer);
        window.set_size(PhysicalSize::new(WIDTH, HEIGHT));
        slint::platform::set_platform(Box::new(UiPlatform {
            window: window.clone(),
            start: Instant::now(),
        }))
        .map_err(|err| anyhow!("unable to set Slint platform: {err}"))?;

        let component = StatusWindow::new().map_err(|err| anyhow!("unable to create UI: {err}"))?;
        component
            .show()
            .map_err(|err| anyhow!("unable to show UI: {err}"))?;

        Ok(Self {
            window,
            component,
            sink,
        })
    }

    pub fn apply(&self, msg: &UiMsg) {
        let c = &self.component;
        match msg {
            UiMsg::Onboarding(display) => {
                c.set_onboarding_title(display.line1.as_str().into());
                c.set_onboarding_subtitle(display.line2.clone().unwrap_or_default().into());
                c.set_screen(Screen::Onboarding);
            }
            UiMsg::Summary(SyncSummaryDisplay::Empty) => c.set_screen(Screen::Empty),
            UiMsg::Summary(SyncSummaryDisplay::Station(station)) => {
                c.set_station_title(station.title.as_str().into());
                c.set_measurements(station.measurements.as_str().into());
                c.set_waterings(station.waterings.as_str().into());
                c.set_last_watered(station.last_watered.as_str().into());
                c.set_drift(station.drift.as_str().into());
                c.set_last_sync(station.last_sync.as_str().into());
                c.set_battery(station.battery_pct.map_or(-1, i32::from));
                let (page, count) = station.page.unwrap_or((1, 1));
                c.set_page(page as i32);
                c.set_page_count(count as i32);
                c.set_screen(Screen::Station);
            }
        }
    }

    /// Render whatever changed since the last call.
    pub fn render(&mut self) -> Result<()> {
        slint::platform::update_timers_and_animations();
        let mut result = Ok(());
        let sink = &mut self.sink;
        self.window.draw_if_needed(|renderer| {
            renderer.render_by_line(Lines {
                sink,
                result: &mut result,
                buffer: [Rgb565Pixel(0); WIDTH as usize],
            });
        });
        result
    }

    pub fn sink(&self) -> &S {
        &self.sink
    }

    fn run(mut self, rx: Receiver<UiMsg>) {
        loop {
            match rx.recv_timeout(Duration::from_millis(50)) {
                Ok(msg) => self.apply(&msg),
                Err(RecvTimeoutError::Timeout) => {}
                Err(RecvTimeoutError::Disconnected) => break,
            }
            if let Err(err) = self.render() {
                warn!(?err, "failed to render status display");
            }
        }
        error!("status UI thread stopped");
    }
}

struct Lines<'a, S> {
    sink: &'a mut S,
    result: &'a mut Result<()>,
    buffer: [Rgb565Pixel; WIDTH as usize],
}

impl<S: LineSink> LineBufferProvider for Lines<'_, S> {
    type TargetPixel = Rgb565Pixel;

    fn process_line(
        &mut self,
        line: usize,
        range: Range<usize>,
        render_fn: impl FnOnce(&mut [Self::TargetPixel]),
    ) {
        if self.result.is_err() {
            return;
        }
        let pixels = &mut self.buffer[range.clone()];
        render_fn(pixels);
        *self.result = self.sink.write_line(line, range, pixels);
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::status::StationDisplay;

    /// Collects the rendered frame in memory.
    struct Frame(Vec<u16>);

    impl LineSink for Frame {
        fn write_line(&mut self, y: usize, x: Range<usize>, pixels: &[Rgb565Pixel]) -> Result<()> {
            let row = y * WIDTH as usize;
            for (dst, src) in self.0[row + x.start..row + x.end].iter_mut().zip(pixels) {
                *dst = src.0;
            }
            Ok(())
        }
    }

    fn station(page: Option<(usize, usize)>, battery_pct: Option<u8>) -> SyncSummaryDisplay {
        SyncSummaryDisplay::Station(StationDisplay {
            title: "40:F5:20:B7:85:40".into(),
            measurements: "1,284".into(),
            waterings: "5".into(),
            last_watered: "14:05".into(),
            drift: "-3 s".into(),
            last_sync: "14:32".into(),
            battery_pct,
            page,
        })
    }

    fn screens() -> Vec<(&'static str, UiMsg)> {
        vec![
            (
                "onboarding",
                UiMsg::Onboarding(OnboardingDisplay {
                    line1: "Authorize hub".into(),
                    line2: Some("ABCD-EFGH".into()),
                }),
            ),
            ("empty", UiMsg::Summary(SyncSummaryDisplay::Empty)),
            ("station", UiMsg::Summary(station(None, Some(72)))),
            ("station-paged", UiMsg::Summary(station(Some((2, 3)), Some(18)))),
            ("station-many", UiMsg::Summary(station(Some((7, 12)), None))),
        ]
    }

    /// Renders every screen. With `STATUS_SNAPSHOT_DIR` set, also writes PNGs
    /// there to review the layout without hardware.
    #[test]
    fn renders_all_screens() {
        let mut ui = Ui::new(Frame(vec![0; (WIDTH * HEIGHT) as usize])).unwrap();
        let out = std::env::var_os("STATUS_SNAPSHOT_DIR").map(std::path::PathBuf::from);

        for (name, msg) in screens() {
            ui.apply(&msg);
            ui.render().unwrap();
            let frame = &ui.sink().0;
            let background = frame[0];
            assert!(
                frame.iter().any(|&p| p != background),
                "screen {name} rendered nothing"
            );
            if let Some(dir) = &out {
                write_png(&dir.join(format!("{name}.png")), frame);
            }
        }
    }

    fn write_png(path: &std::path::Path, frame: &[u16]) {
        let rgb: Vec<u8> = frame
            .iter()
            .flat_map(|&p| {
                let r = ((p >> 11) & 0x1f) as u8;
                let g = ((p >> 5) & 0x3f) as u8;
                let b = (p & 0x1f) as u8;
                [r << 3 | r >> 2, g << 2 | g >> 4, b << 3 | b >> 2]
            })
            .collect();
        std::fs::create_dir_all(path.parent().unwrap()).unwrap();
        let file = std::io::BufWriter::new(std::fs::File::create(path).unwrap());
        let mut encoder = png::Encoder::new(file, WIDTH, HEIGHT);
        encoder.set_color(png::ColorType::Rgb);
        encoder.set_depth(png::BitDepth::Eight);
        encoder.write_header().unwrap().write_image_data(&rgb).unwrap();
    }
}
