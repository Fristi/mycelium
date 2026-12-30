use chrono::{DateTime, Local, Utc};

use crate::data::types::StationSyncSummary;
use crate::status::{StationDisplay, SyncSummaryDisplay};

pub fn empty_sync_summary_display() -> SyncSummaryDisplay {
    SyncSummaryDisplay::Empty
}

pub fn format_sync_summary_display(
    summary: &StationSyncSummary,
    page: Option<(usize, usize)>,
) -> SyncSummaryDisplay {
    SyncSummaryDisplay::Station(StationDisplay {
        title: summary.mac.to_uppercase(),
        measurements: format_count(summary.measurement_count),
        waterings: format_count(summary.watering_count),
        last_watered: summary
            .max_watered_at
            .map(format_time)
            .unwrap_or_else(|| "never".to_string()),
        drift: format_drift(summary.avg_time_drift_secs),
        last_sync: format_time(summary.max_synced_at),
        battery_pct: summary.min_battery.map(|b| b.clamp(0, 100) as u8),
        page,
    })
}

/// Local wall-clock time; the date is added when it is not today.
fn format_time(dt: DateTime<Utc>) -> String {
    let local = dt.with_timezone(&Local);
    if local.date_naive() == Local::now().date_naive() {
        local.format("%H:%M").to_string()
    } else {
        local.format("%d %b %H:%M").to_string()
    }
}

fn format_drift(secs: i64) -> String {
    match secs.abs() {
        0 => "0 s".to_string(),
        abs if abs < 120 => format!("{secs:+} s"),
        abs if abs < 7200 => format!("{:+} min", secs / 60),
        _ => format!("{:+} h", secs / 3600),
    }
}

/// Thousands separator so large counts stay readable: `12,345`.
fn format_count(n: i64) -> String {
    let digits = n.unsigned_abs().to_string();
    let mut out = String::with_capacity(digits.len() + digits.len() / 3 + 1);
    if n < 0 {
        out.push('-');
    }
    for (i, c) in digits.chars().enumerate() {
        if i > 0 && (digits.len() - i) % 3 == 0 {
            out.push(',');
        }
        out.push(c);
    }
    out
}

#[cfg(test)]
mod tests {
    use super::*;

    fn sample_summary() -> StationSyncSummary {
        StationSyncSummary {
            station_id: "550e8400-e29b-41d4-a716-446655440000".to_string(),
            mac: "40:f5:20:b7:85:40".to_string(),
            measurement_count: 1284,
            watering_count: 5,
            min_battery: Some(72),
            avg_time_drift_secs: -3,
            max_watered_at: Some(Utc::now()),
            max_synced_at: Utc::now(),
        }
    }

    fn station(display: SyncSummaryDisplay) -> StationDisplay {
        match display {
            SyncSummaryDisplay::Station(station) => station,
            SyncSummaryDisplay::Empty => panic!("expected a station page"),
        }
    }

    #[test]
    fn formats_summary() {
        let summary = sample_summary();
        let display = station(format_sync_summary_display(&summary, None));
        let today = |dt: DateTime<Utc>| dt.with_timezone(&Local).format("%H:%M").to_string();

        assert_eq!(display.title, "40:F5:20:B7:85:40");
        assert_eq!(display.measurements, "1,284");
        assert_eq!(display.waterings, "5");
        assert_eq!(display.last_watered, today(summary.max_watered_at.unwrap()));
        assert_eq!(display.drift, "-3 s");
        assert_eq!(display.last_sync, today(summary.max_synced_at));
        assert_eq!(display.battery_pct, Some(72));
        assert!(display.page.is_none());
    }

    #[test]
    fn includes_page_when_multiple_stations() {
        let display = station(format_sync_summary_display(&sample_summary(), Some((2, 3))));
        assert_eq!(display.page, Some((2, 3)));
    }

    #[test]
    fn empty_display() {
        assert_eq!(empty_sync_summary_display(), SyncSummaryDisplay::Empty);
    }

    #[test]
    fn missing_values() {
        let mut summary = sample_summary();
        summary.min_battery = None;
        summary.max_watered_at = None;
        let display = station(format_sync_summary_display(&summary, None));
        assert_eq!(display.battery_pct, None);
        assert_eq!(display.last_watered, "never");
    }

    #[test]
    fn older_times_include_date() {
        let mut summary = sample_summary();
        summary.max_synced_at = DateTime::<Utc>::from_timestamp(1_700_001_920, 0).unwrap();
        let expected = summary
            .max_synced_at
            .with_timezone(&Local)
            .format("%d %b %H:%M")
            .to_string();
        let display = station(format_sync_summary_display(&summary, None));
        assert_eq!(display.last_sync, expected);
    }

    #[test]
    fn drift_units() {
        assert_eq!(format_drift(0), "0 s");
        assert_eq!(format_drift(45), "+45 s");
        assert_eq!(format_drift(-119), "-119 s");
        assert_eq!(format_drift(600), "+10 min");
        assert_eq!(format_drift(-10_800), "-3 h");
    }

    #[test]
    fn counts_have_separators() {
        assert_eq!(format_count(0), "0");
        assert_eq!(format_count(999), "999");
        assert_eq!(format_count(1000), "1,000");
        assert_eq!(format_count(1_234_567), "1,234,567");
        assert_eq!(format_count(-4200), "-4,200");
    }
}
