mod particle;
mod presets;

use particle::{Particle, PARTICLE_STRIDE};
use presets::falling_hearts::FallingHearts;
use presets::rain_shower::RainShower;
use presets::snow_fall::SnowFall;
use presets::floating_bubbles::FloatingBubbles;
use presets::thunderstorm::Thunderstorm;
use presets::fireworks::Fireworks;
use presets::starry_night::StarryNight;
use presets::drifting_clouds::DriftingClouds;
use presets::matrix_rain::MatrixRain;
use presets::sakura_petals::SakuraPetals;
use presets::moonlight::Moonlight;
use presets::autumn_leaves::AutumnLeaves;
use serde_json::Value;
use wasm_bindgen::prelude::*;

enum Engine {
    Hearts(FallingHearts),
    Rain(RainShower),
    Snow(SnowFall),
    Bubbles(FloatingBubbles),
    Thunder(Thunderstorm),
    Fire(Fireworks),
    Starry(StarryNight),
    Clouds(DriftingClouds),
    Matrix(MatrixRain),
    Sakura(SakuraPetals),
    Moon(Moonlight),
    Leaves(AutumnLeaves),
}

struct State {
    engine: Option<Engine>,
    particles: Vec<Particle>,
    buffer: Vec<f32>,
}

static mut STATE: Option<State> = None;

fn state_mut() -> &'static mut State {
    unsafe {
        if STATE.is_none() {
            STATE = Some(State {
                engine: None,
                particles: Vec::new(),
                buffer: Vec::new(),
            });
        }
        STATE.as_mut().unwrap()
    }
}

#[wasm_bindgen]
pub fn overlay_init(preset_id: &str, params_json: &str, width: f32, height: f32) -> bool {
    let params: Value = match serde_json::from_str(params_json) {
        Ok(v) => v,
        Err(_) => Value::Object(Default::default()),
    };
    let engine = match preset_id {
        "falling-hearts" => Engine::Hearts(FallingHearts::new(&params, width, height)),
        "rain-shower" => Engine::Rain(RainShower::new(&params, width, height)),
        "snow-fall" => Engine::Snow(SnowFall::new(&params, width, height)),
        "floating-bubbles" => Engine::Bubbles(FloatingBubbles::new(&params, width, height)),
        "thunderstorm" => Engine::Thunder(Thunderstorm::new(&params, width, height)),
        "fireworks" => Engine::Fire(Fireworks::new(&params, width, height)),
        "starry-night" => Engine::Starry(StarryNight::new(&params, width, height)),
        "drifting-clouds" => Engine::Clouds(DriftingClouds::new(&params, width, height)),
        "matrix-rain" => Engine::Matrix(MatrixRain::new(&params, width, height)),
        "sakura-petals" => Engine::Sakura(SakuraPetals::new(&params, width, height)),
        "moonlight" => Engine::Moon(Moonlight::new(&params, width, height)),
        "autumn-leaves" => Engine::Leaves(AutumnLeaves::new(&params, width, height)),
        _ => return false,
    };
    let s = state_mut();
    s.engine = Some(engine);
    true
}

#[wasm_bindgen]
pub fn overlay_resize(width: f32, height: f32) {
    let s = state_mut();
    if let Some(engine) = &mut s.engine {
        match engine {
            Engine::Hearts(h) => h.resize(width, height),
            Engine::Rain(r) => r.resize(width, height),
            Engine::Snow(x) => x.resize(width, height),
            Engine::Bubbles(x) => x.resize(width, height),
            Engine::Thunder(x) => x.resize(width, height),
            Engine::Fire(x) => x.resize(width, height),
            Engine::Starry(x) => x.resize(width, height),
            Engine::Clouds(x) => x.resize(width, height),
            Engine::Matrix(x) => x.resize(width, height),
            Engine::Sakura(x) => x.resize(width, height),
            Engine::Moon(x) => x.resize(width, height),
            Engine::Leaves(x) => x.resize(width, height),
        }
    }
}

#[wasm_bindgen]
pub fn overlay_tick(_dt: f32) -> usize {
    let s = state_mut();
    let Some(engine) = &mut s.engine else {
        return 0;
    };
    match engine {
        Engine::Hearts(h) => h.tick(&mut s.particles),
        Engine::Rain(r) => r.tick(&mut s.particles),
        Engine::Snow(x) => x.tick(&mut s.particles),
        Engine::Bubbles(x) => x.tick(&mut s.particles),
        Engine::Thunder(x) => x.tick(&mut s.particles),
        Engine::Fire(x) => x.tick(&mut s.particles),
        Engine::Starry(x) => x.tick(&mut s.particles),
        Engine::Clouds(x) => x.tick(&mut s.particles),
        Engine::Matrix(x) => x.tick(&mut s.particles),
        Engine::Sakura(x) => x.tick(&mut s.particles),
        Engine::Moon(x) => x.tick(&mut s.particles),
        Engine::Leaves(x) => x.tick(&mut s.particles),
    }
    s.buffer.clear();
    s.buffer.reserve(s.particles.len() * PARTICLE_STRIDE);
    for p in &s.particles {
        s.buffer.extend_from_slice(&p.to_slice());
    }
    s.particles.len()
}

#[wasm_bindgen]
pub fn overlay_particles_ptr() -> *const f32 {
    let s = state_mut();
    s.buffer.as_ptr()
}

#[wasm_bindgen]
pub fn overlay_particle_stride() -> usize {
    PARTICLE_STRIDE
}
