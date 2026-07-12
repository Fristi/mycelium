#![no_std]
#![no_main]

mod processor;
mod battery;
mod moisture;
mod gauge;
mod state;
mod utils;
mod ble;
mod watering;
mod soil_calibration;
mod watering_policy;

use embassy_executor::Spawner;
use embassy_time::{Duration, Timer};
use crate::{watering::Watering};
use {esp_alloc as _, esp_backtrace as _};
#[cfg(feature = "watering-gpio")]
use crate::watering::new_gpio_watering;

esp_bootloader_esp_idf::esp_app_desc!();

#[esp_rtos::main]
async fn main(_s: Spawner) {
    // let state = get_device_state();
    // let mut cfg = RtcSleepConfig::deep();
    // cfg.set_rtc_fastmem_pd_en(false);
    // let wakeup_source = TimerWakeupSource::new(core::time::Duration::from_secs(1));

    // match process(state, DebugProcessor::new()).await {
    //     Ok(result) => {
    //         set_device_state(result.next_state);
    //         let mut rtc = result.rtc;
    //         rtc.sleep(&cfg, &[&wakeup_source]);
    //     },
    //     Err(err) => {
    //         error!("Process crashed! {}", err);
    //     }
    // }

    let cpu_clock = esp_hal::clock::CpuClock::max();

    esp_println::logger::init_logger_from_env();



    let peripherals = esp_hal::init(esp_hal::Config::default().with_cpu_clock(cpu_clock));

    esp_alloc::heap_allocator!(size: 72 * 1024);
    let timg0 = esp_hal::timer::timg::TimerGroup::new(peripherals.TIMG0);
    let sw_int = esp_hal::interrupt::software::SoftwareInterruptControl::new(peripherals.SW_INTERRUPT);
    esp_rtos::start(timg0.timer0, sw_int.software_interrupt0);


    let output_config = esp_hal::gpio::OutputConfig::default();

    let mut watering_low_power = esp_hal::gpio::Output::new(peripherals.GPIO19, esp_hal::gpio::Level::Low, output_config);
    watering_low_power.set_low();

    #[cfg(feature = "watering-gpio")]
    let mut gpio_watering = new_gpio_watering(peripherals.GPIO2, output_config);

    #[cfg(not(feature = "watering-gpio"))]
    let mut noop_watering = watering::NoopWatering;

    loop {
        #[cfg(feature = "watering-gpio")]
        watering(&mut gpio_watering).await.unwrap();
        #[cfg(not(feature = "watering-gpio"))]
        watering(&mut noop_watering).await.unwrap();
    }



}

async fn watering<W: Watering>(watering: &mut W) -> anyhow::Result<()> {
    watering.water_for(Duration::from_millis(1000)).await?;
    Timer::after(Duration::from_secs(10)).await;
    Ok(())
}
