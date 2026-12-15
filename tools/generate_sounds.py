#!/usr/bin/env python3
"""Deterministically synthesizes original encounter and tactile pool WAV cues.

Outputs 16-bit mono PCM WAV files at 44.1 kHz into assets/audio/ using only
the Python 3 standard library. Running this script repeatedly produces
byte-identical files without touching third-party CC0 recordings.
"""

from __future__ import annotations

import math
import struct
import wave
from pathlib import Path

SAMPLE_RATE = 44100
PEAK_LINEAR = 10.0 ** (-3.0 / 20.0)  # Normalize peaks to roughly -3 dBFS.
REPO_ROOT = Path(__file__).resolve().parent.parent
AUDIO_DIR = REPO_ROOT / "assets" / "audio"


def write_mono_wav(path: Path, samples: list[float], target_peak: float = PEAK_LINEAR) -> None:
    peak = max((abs(s) for s in samples), default=0.0)
    scale = (target_peak / peak) if peak > 1e-9 else 1.0
    pcm = bytearray()
    for sample in samples:
        clamped = max(-1.0, min(1.0, sample * scale))
        pcm.extend(struct.pack("<h", int(round(clamped * 32767.0))))

    path.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(path), "wb") as wav_file:
        wav_file.setnchannels(1)
        wav_file.setsampwidth(2)
        wav_file.setframerate(SAMPLE_RATE)
        wav_file.writeframes(bytes(pcm))


def add_bell_note(
    buffer: list[float],
    start_sec: float,
    freq: float,
    duration_sec: float,
    gain: float,
    attack_sec: float = 0.012,
    decay_rate: float = 5.5,
) -> None:
    """Adds a warm sunlit glassy-chime note with gentle harmonic overtones."""
    start_idx = int(round(start_sec * SAMPLE_RATE))
    length = int(round(duration_sec * SAMPLE_RATE))
    end_idx = min(len(buffer), start_idx + length)
    partials = (
        (1.0, 1.00, decay_rate),
        (2.0, 0.36, decay_rate * 1.65),
        (3.0, 0.14, decay_rate * 2.45),
        (4.0, 0.05, decay_rate * 3.20),
    )

    for idx in range(start_idx, end_idx):
        t = (idx - start_idx) / SAMPLE_RATE
        attack = min(1.0, t / attack_sec) if attack_sec > 0.0 else 1.0
        attack = 0.5 - 0.5 * math.cos(math.pi * attack)
        # Short smooth tail fade so one-shots never click at buffer end.
        remaining = (end_idx - 1 - idx) / SAMPLE_RATE
        tail = min(1.0, remaining / 0.025)
        tail = 0.5 - 0.5 * math.cos(math.pi * tail)

        value = 0.0
        for ratio, weight, rate in partials:
            phase = 2.0 * math.pi * (freq * ratio) * t
            value += weight * math.sin(phase) * math.exp(-rate * t)
        buffer[idx] += gain * attack * tail * value


def generate_glint_twinkle() -> list[float]:
    """Seamless 2.4 s shimmering pulse for the lost bracelet underwater."""
    duration = 2.4
    count = int(round(duration * SAMPLE_RATE))
    samples = [0.0] * count

    # Choose integer cycle counts across 2.4 s so every tone wraps cleanly at 0 phase.
    tones = (
        (round(659.25 * duration) / duration, 0.42, 1),   # ~E5
        (round(987.77 * duration) / duration, 0.34, 2),   # ~B5
        (round(1318.51 * duration) / duration, 0.28, 3),  # ~E6
        (round(1567.98 * duration) / duration, 0.14, 2),  # ~G6
    )

    for i in range(count):
        t = i / SAMPLE_RATE
        phase_loop = 2.0 * math.pi * t / duration
        # Slow twinkle swell matching the bracelet's gentle pulse.
        swell = 0.30 + 0.70 * (0.5 - 0.5 * math.cos(phase_loop)) ** 1.6
        shimmer = 0.82 + 0.18 * math.sin(3.0 * phase_loop)
        sample = 0.0
        for freq, weight, mod_cycles in tones:
            local_mod = 0.75 + 0.25 * math.sin(mod_cycles * phase_loop)
            sample += weight * local_mod * math.sin(2.0 * math.pi * freq * t)
        samples[i] = sample * swell * shimmer

    return samples


def generate_pickup_chime() -> list[float]:
    """Crisp rising fifth chime when collecting the bracelet underwater."""
    duration = 0.72
    samples = [0.0] * int(round(duration * SAMPLE_RATE))
    add_bell_note(samples, 0.00, 523.25, 0.48, 0.78, attack_sec=0.008, decay_rate=6.0)   # C5
    add_bell_note(samples, 0.11, 783.99, 0.58, 0.92, attack_sec=0.009, decay_rate=5.0)   # G5
    add_bell_note(samples, 0.12, 1046.50, 0.54, 0.32, attack_sec=0.014, decay_rate=6.2)  # C6
    return samples


def generate_return_chime() -> list[float]:
    """Bright ascending arpeggio when handing the bracelet back to its owner."""
    duration = 1.05
    samples = [0.0] * int(round(duration * SAMPLE_RATE))
    add_bell_note(samples, 0.00, 523.25, 0.56, 0.70, attack_sec=0.009, decay_rate=5.2)   # C5
    add_bell_note(samples, 0.09, 659.25, 0.62, 0.76, attack_sec=0.009, decay_rate=4.8)   # E5
    add_bell_note(samples, 0.18, 783.99, 0.70, 0.84, attack_sec=0.010, decay_rate=4.4)   # G5
    add_bell_note(samples, 0.27, 1046.50, 0.76, 0.95, attack_sec=0.011, decay_rate=3.8)  # C6
    return samples


def generate_encounter_complete() -> list[float]:
    """Warm sunlit chord flourish when the Encounter complete card opens."""
    duration = 1.45
    samples = [0.0] * int(round(duration * SAMPLE_RATE))
    add_bell_note(samples, 0.00, 392.00, 1.35, 0.55, attack_sec=0.018, decay_rate=2.9)   # G4
    add_bell_note(samples, 0.05, 523.25, 1.32, 0.72, attack_sec=0.018, decay_rate=2.8)   # C5
    add_bell_note(samples, 0.11, 659.25, 1.28, 0.74, attack_sec=0.018, decay_rate=2.8)   # E5
    add_bell_note(samples, 0.17, 783.99, 1.22, 0.70, attack_sec=0.018, decay_rate=2.9)   # G5
    add_bell_note(samples, 0.24, 1174.66, 1.15, 0.42, attack_sec=0.022, decay_rate=3.2)  # D6
    add_bell_note(samples, 0.30, 1046.50, 1.12, 0.58, attack_sec=0.022, decay_rate=2.7)  # C6
    return samples


def generate_board_spring() -> list[float]:
    """Warm springy wooden/fiberglass diving board thrum on launch."""
    duration = 0.68
    count = int(round(duration * SAMPLE_RATE))
    samples = [0.0] * count
    phase = 0.0
    phase2 = 0.0
    for i in range(count):
        t = i / SAMPLE_RATE
        attack = min(1.0, t / 0.010)
        attack = 0.5 - 0.5 * math.cos(math.pi * attack)
        remaining = (count - 1 - i) / SAMPLE_RATE
        tail = min(1.0, remaining / 0.03)
        tail = 0.5 - 0.5 * math.cos(math.pi * tail)
        # Spring flex pitch rises quickly from crouched tension then vibrates at 15 Hz.
        base_freq = 92.0 + 46.0 * (1.0 - math.exp(-t * 14.0))
        flutter = 14.0 * math.sin(2.0 * math.pi * 15.0 * t) * math.exp(-t * 3.8)
        freq = max(60.0, base_freq + flutter)
        phase += 2.0 * math.pi * freq / SAMPLE_RATE
        phase2 += 2.0 * math.pi * (freq * 2.15) / SAMPLE_RATE
        body = (
            0.78 * math.sin(phase) * math.exp(-t * 4.2)
            + 0.28 * math.sin(phase2) * math.exp(-t * 6.8)
            + 0.16 * math.sin(2.0 * math.pi * 245.0 * t) * math.exp(-t * 18.0)
        )
        samples[i] = body * attack * tail
    return samples


def generate_toy_bounce() -> list[float]:
    """Soft hollow inflatable vinyl plop when bumping the beach ball or float."""
    duration = 0.28
    count = int(round(duration * SAMPLE_RATE))
    samples = [0.0] * count
    phase = 0.0
    for i in range(count):
        t = i / SAMPLE_RATE
        attack = min(1.0, t / 0.006)
        attack = 0.5 - 0.5 * math.cos(math.pi * attack)
        remaining = (count - 1 - i) / SAMPLE_RATE
        tail = min(1.0, remaining / 0.025)
        tail = 0.5 - 0.5 * math.cos(math.pi * tail)
        # Resonant air-chamber pop that lifts slightly then settles.
        freq = 220.0 + 175.0 * math.sin(min(1.0, t / 0.08) * math.pi) * math.exp(-t * 10.0)
        phase += 2.0 * math.pi * freq / SAMPLE_RATE
        env = math.exp(-t * 15.5)
        samples[i] = (0.82 * math.sin(phase) + 0.22 * math.sin(phase * 1.98) * math.exp(-t * 22.0)) * env * attack * tail
    return samples


def generate_evening_crickets() -> list[float]:
    """Seamless 4.0 s gentle twilight summer cricket chorus for golden hour."""
    duration = 4.0
    count = int(round(duration * SAMPLE_RATE))
    samples = [0.0] * count

    # Three asynchronous gentle cricket voices with integer-cycle carriers across 4.0 s.
    voices = (
        # (carrier_hz, pulse_hz, chirp_windows_sec, gain)
        (round(3960.0 * duration) / duration, 36.0, ((0.20, 0.58), (1.35, 1.72), (2.55, 2.94)), 0.48),
        (round(4340.0 * duration) / duration, 40.0, ((0.72, 1.12), (2.05, 2.42), (3.22, 3.64)), 0.36),
        (round(4680.0 * duration) / duration, 34.0, ((0.44, 0.74), (1.78, 2.12), (2.98, 3.30)), 0.24),
    )

    for i in range(count):
        t = i / SAMPLE_RATE
        sample = 0.0
        for carrier, pulse_hz, windows, gain in voices:
            env = 0.0
            for start_s, end_s in windows:
                if start_s <= t <= end_s:
                    u = (t - start_s) / (end_s - start_s)
                    # Smooth chirp envelope with soft raised-cosine ends.
                    window = math.sin(math.pi * u) ** 1.3
                    # Stridulation pulses inside each chirp.
                    pulses = 0.5 - 0.5 * math.cos(2.0 * math.pi * pulse_hz * (t - start_s))
                    env += window * (pulses ** 1.8)
            if env > 0.0:
                tone = 0.85 * math.sin(2.0 * math.pi * carrier * t) + 0.15 * math.sin(2.0 * math.pi * (carrier * 2.0) * t)
                sample += gain * env * tone
        samples[i] = sample
    return samples


def generate_duck_squeak() -> list[float]:
    """Cute double-chirp rubber duck squeak."""
    duration = 0.24
    count = int(round(duration * SAMPLE_RATE))
    samples = [0.0] * count
    phase = 0.0
    for i in range(count):
        t = i / SAMPLE_RATE
        # Soft upbeat chirp rising from 940 Hz to 1480 Hz then dipping slightly.
        u = t / duration
        env = math.sin(math.pi * u) ** 1.4
        freq = 940.0 + 540.0 * math.sin(math.pi * min(1.0, u * 1.15))
        phase += 2.0 * math.pi * freq / SAMPLE_RATE
        tone = 0.78 * math.sin(phase) + 0.24 * math.sin(phase * 2.0) + 0.08 * math.sin(phase * 3.0)
        samples[i] = tone * env
    return samples


def generate_hoop_score() -> list[float]:
    """Playful sunny triad pop-chime when scoring with the beach ball."""
    duration = 0.85
    samples = [0.0] * int(round(duration * SAMPLE_RATE))
    add_bell_note(samples, 0.00, 587.33, 0.45, 0.72, attack_sec=0.007, decay_rate=6.2)   # D5
    add_bell_note(samples, 0.08, 739.99, 0.50, 0.78, attack_sec=0.007, decay_rate=5.8)   # F#5
    add_bell_note(samples, 0.16, 880.00, 0.56, 0.85, attack_sec=0.008, decay_rate=5.0)   # A5
    add_bell_note(samples, 0.24, 1174.66, 0.60, 0.92, attack_sec=0.009, decay_rate=4.2)  # D6
    return samples


def generate_deck_step() -> list[float]:
    """Gentle barefoot tap on warm poolside tile."""
    duration = 0.095
    count = int(round(duration * SAMPLE_RATE))
    samples = [0.0] * count
    # Deterministic lightweight pseudo-noise for soft skin-on-tile texture.
    seed = 1337
    for i in range(count):
        t = i / SAMPLE_RATE
        seed = (seed * 1103515245 + 12345) & 0x7FFFFFFF
        noise = (seed / 0x7FFFFFFF) * 2.0 - 1.0
        attack = min(1.0, t / 0.004)
        env = attack * math.exp(-t * 48.0)
        thump = math.sin(2.0 * math.pi * (145.0 - 55.0 * (t / duration)) * t)
        samples[i] = (0.72 * thump + 0.28 * noise * math.exp(-t * 65.0)) * env
    return samples


def generate_ocean_waves() -> list[float]:
    """Seamless 6.0-second coastal ocean surf loop with rolling wave swells."""
    duration = 6.0
    count = int(round(duration * SAMPLE_RATE))
    raw_noise = [0.0] * count
    seed = 202612
    for i in range(count):
        seed = (seed * 1103515245 + 12345) & 0x7FFFFFFF
        raw_noise[i] = (seed / 0x7FFFFFFF) * 2.0 - 1.0

    # Two-pole circular low-pass smoothing (wraps cleanly around loop boundary!).
    low = [0.0] * count
    shimmer = [0.0] * count
    lp_a = 0.0
    lp_b = 0.0
    for pass_idx in range(2):
        for i in range(count):
            x = raw_noise[i]
            lp_a += 0.028 * (x - lp_a)
            lp_b += 0.14 * (x - lp_b)
            if pass_idx == 1:
                low[i] = lp_a
                shimmer[i] = lp_b - lp_a

    samples = [0.0] * count
    for i in range(count):
        u = i / count  # Periodic [0, 1) phase for a click-free loop!
        swell_main = 0.52 + 0.48 * math.sin(2.0 * math.pi * u - 0.6)
        swell_sub = 0.55 + 0.45 * math.sin(4.0 * math.pi * u + 0.9)
        foam_crest = max(0.0, math.sin(2.0 * math.pi * u - 0.35)) ** 2.2
        samples[i] = low[i] * (0.45 + 0.65 * swell_main * swell_sub) + shimmer[i] * (0.10 + 0.38 * foam_crest)
    return samples


def generate_seagull_call() -> list[float]:
    """Gentle distant coastal gull double-call."""
    duration = 0.88
    count = int(round(duration * SAMPLE_RATE))
    samples = [0.0] * count
    calls = [
        (0.04, 0.34, 1340.0, 960.0, 0.85),
        (0.42, 0.80, 1260.0, 810.0, 1.00),
    ]
    phase = 0.0
    for i in range(count):
        t = i / SAMPLE_RATE
        val = 0.0
        for start_s, end_s, f_hi, f_lo, gain in calls:
            if start_s <= t <= end_s:
                u = (t - start_s) / (end_s - start_s)
                env = (math.sin(math.pi * u) ** 1.35) * gain
                arch = math.sin(math.pi * min(1.0, u * 1.25))
                vib = 18.0 * math.sin(2.0 * math.pi * 22.0 * t)
                freq = f_lo + (f_hi - f_lo) * (1.0 - u * 0.82) * (0.65 + 0.35 * arch) + vib
                phase += 2.0 * math.pi * freq / SAMPLE_RATE
                tone = 0.72 * math.sin(phase) + 0.22 * math.sin(phase * 2.0) + 0.06 * math.sin(phase * 3.0)
                val += tone * env
        samples[i] = val
    return samples


def main() -> None:
    write_mono_wav(AUDIO_DIR / "glint_twinkle.wav", generate_glint_twinkle(), target_peak=0.45)
    write_mono_wav(AUDIO_DIR / "pickup_chime.wav", generate_pickup_chime())
    write_mono_wav(AUDIO_DIR / "return_chime.wav", generate_return_chime())
    write_mono_wav(AUDIO_DIR / "encounter_complete.wav", generate_encounter_complete())
    write_mono_wav(AUDIO_DIR / "board_spring.wav", generate_board_spring(), target_peak=0.62)
    write_mono_wav(AUDIO_DIR / "toy_bounce.wav", generate_toy_bounce(), target_peak=0.52)
    write_mono_wav(AUDIO_DIR / "evening_crickets.wav", generate_evening_crickets(), target_peak=0.30)
    write_mono_wav(AUDIO_DIR / "duck_squeak.wav", generate_duck_squeak(), target_peak=0.50)
    write_mono_wav(AUDIO_DIR / "hoop_score.wav", generate_hoop_score(), target_peak=0.68)
    write_mono_wav(AUDIO_DIR / "deck_step.wav", generate_deck_step(), target_peak=0.32)
    write_mono_wav(AUDIO_DIR / "ocean_waves.wav", generate_ocean_waves(), target_peak=0.42)
    write_mono_wav(AUDIO_DIR / "seagull_call.wav", generate_seagull_call(), target_peak=0.32)


if __name__ == "__main__":
    main()
