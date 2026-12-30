use crate::status::{OnboardingDisplay, Status, SyncSummaryDisplay};
use tracing::info;

pub struct NoopStatus;

impl NoopStatus {
    pub fn new() -> Self {
        Self {}
    }
}

impl Status for NoopStatus {
    fn show_onboarding(&mut self, onboarding: &OnboardingDisplay) -> anyhow::Result<()> {
        info!(
            line1 = %onboarding.line1,
            line2 = ?onboarding.line2,
            "onboarding display"
        );
        Ok(())
    }

    fn show_sync_summary(&mut self, summary: &SyncSummaryDisplay) -> anyhow::Result<()> {
        match summary {
            SyncSummaryDisplay::Empty => info!("sync summary display: no stations"),
            SyncSummaryDisplay::Station(s) => info!(
                station = %s.title,
                measurements = %s.measurements,
                waterings = %s.waterings,
                last_watered = %s.last_watered,
                drift = %s.drift,
                last_sync = %s.last_sync,
                battery = ?s.battery_pct,
                page = ?s.page,
                "sync summary display"
            ),
        }
        Ok(())
    }
}
