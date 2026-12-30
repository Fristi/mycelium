pub mod display_loop;
pub mod format;
#[cfg(all(target_os = "linux", target_arch = "aarch64"))]
pub mod lcd;
pub mod noop;
pub mod ui;

use std::sync::Mutex;

use anyhow::Result;
use tracing::warn;

use crate::cfg::LcdConfig;

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct OnboardingDisplay {
    pub line1: String,
    pub line2: Option<String>,
}

/// One station page, with every value already formatted for display.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct StationDisplay {
    pub title: String,
    pub measurements: String,
    pub waterings: String,
    pub last_watered: String,
    pub drift: String,
    pub last_sync: String,
    /// Lowest battery level seen in the sync sessions, if any station reported one.
    pub battery_pct: Option<u8>,
    /// `(current, total)`, 1-based; `None` when there is a single station.
    pub page: Option<(usize, usize)>,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum SyncSummaryDisplay {
    Empty,
    Station(StationDisplay),
}

pub trait Status: Send {
    fn show_onboarding(&mut self, display: &OnboardingDisplay) -> Result<()> {
        let _ = display;
        Ok(())
    }

    fn show_sync_summary(&mut self, display: &SyncSummaryDisplay) -> Result<()> {
        let _ = display;
        Ok(())
    }
}

/// The UI thread owns the display hardware, so it is started once and every
/// `make_status` call (onboarding, sync summary loop) gets a handle to it.
static UI: Mutex<Option<ui::UiHandle>> = Mutex::new(None);

pub fn make_status(lcd: &LcdConfig) -> Result<Box<dyn Status>> {
    let mut ui = UI.lock().map_err(|_| anyhow::anyhow!("status lock poisoned"))?;
    if let Some(handle) = ui.as_ref() {
        return Ok(Box::new(handle.clone()));
    }

    match start_ui(lcd) {
        Ok(Some(handle)) => {
            *ui = Some(handle.clone());
            Ok(Box::new(handle))
        }
        Ok(None) => Ok(Box::new(noop::NoopStatus::new())),
        Err(err) => {
            warn!(?err, "status display unavailable, logging status instead");
            Ok(Box::new(noop::NoopStatus::new()))
        }
    }
}

#[cfg(all(target_os = "linux", target_arch = "aarch64"))]
fn start_ui(lcd: &LcdConfig) -> Result<Option<ui::UiHandle>> {
    let Some(pins) = lcd.pins() else {
        warn!("APP.LCD.DC_PIN / RST_PIN / BL_PIN not set, LCD disabled");
        return Ok(None);
    };
    let lcd = lcd.clone();
    ui::UiHandle::spawn(move || lcd::LcdSink::open(&lcd, pins)).map(Some)
}

#[cfg(not(all(target_os = "linux", target_arch = "aarch64")))]
fn start_ui(_lcd: &LcdConfig) -> Result<Option<ui::UiHandle>> {
    Ok(None)
}
