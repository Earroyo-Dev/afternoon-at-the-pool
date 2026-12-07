#!/usr/bin/env python3
"""Deterministically synthesizes the four original bracelet encounter WAV cues.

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


def main() -> None:
    write_mono_wav(AUDIO_DIR / "glint_twinkle.wav", generate_glint_twinkle(), target_peak=0.45)
    write_mono_wav(AUDIO_DIR / "pickup_chime.wav", generate_pickup_chime())
    write_mono_wav(AUDIO_DIR / "return_chime.wav", generate_return_chime())
    write_mono_wav(AUDIO_DIR / "encounter_complete.wav", generate_encounter_complete())


if __name__ == "__main__":
    main()
