from __future__ import annotations

import math
import random
import shutil
import struct
import subprocess
import tempfile
import wave
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
OUTPUT = ROOT / 'assets/wasteland/audio'
SAMPLE_RATE = 22050

# cue: waveform family, start Hz, end Hz, duration seconds, gain, noise mix
CUES = {
    'place': ('bell', 620, 940, 0.20, 0.36, 0.02),
    'upgrade': ('bell', 410, 1080, 0.42, 0.34, 0.01),
    'sell': ('bell', 920, 390, 0.30, 0.31, 0.01),
    'shot_melee': ('thud', 210, 72, 0.20, 0.39, 0.52),
    'shot_cannon': ('thud', 120, 48, 0.34, 0.43, 0.72),
    'shot_fire': ('saw', 580, 190, 0.19, 0.31, 0.29),
    'shot_lightning': ('square', 1250, 360, 0.20, 0.25, 0.12),
    'shot_ice': ('bell', 1420, 460, 0.22, 0.24, 0.03),
    'shot_blade': ('saw', 980, 300, 0.16, 0.22, 0.16),
    'skill_fireball': ('saw', 380, 1160, 0.32, 0.34, 0.30),
    'skill_lightning': ('square', 520, 1720, 0.36, 0.29, 0.20),
    'skill_freeze': ('bell', 980, 380, 0.38, 0.27, 0.02),
    'skill_shield': ('bell', 530, 930, 0.32, 0.25, 0.02),
    'skill_snowball': ('thud', 270, 82, 0.30, 0.34, 0.30),
    'skill_arrow': ('saw', 1180, 380, 0.30, 0.29, 0.26),
    'skill_fire_spin': ('saw', 240, 740, 0.42, 0.32, 0.18),
    'skill_molotov': ('thud', 390, 94, 0.34, 0.38, 0.48),
    'hit': ('thud', 160, 56, 0.15, 0.38, 0.48),
    'death': ('bell', 540, 170, 0.32, 0.22, 0.12),
    'boss': ('saw', 92, 58, 0.60, 0.30, 0.24),
    'wall': ('thud', 94, 40, 0.42, 0.40, 0.68),
    'wave': ('bell', 250, 740, 0.54, 0.30, 0.01),
    'victory': ('bell', 520, 1240, 0.70, 0.29, 0.01),
    'defeat': ('saw', 310, 72, 0.62, 0.30, 0.12),
    'rush': ('square', 260, 1550, 0.48, 0.27, 0.08),
}


def _envelope(progress: float, duration: float, family: str) -> float:
    attack = 0.008 if family in {'thud', 'saw', 'square'} else 0.012
    attack_gain = min(1.0, progress * duration / attack)
    decay = math.exp(-progress * (5.3 if family == 'bell' else 3.6))
    release_start = 0.74 if family == 'bell' else 0.68
    release = 1.0 if progress <= release_start else max(0.0, (1.0 - progress) / (1.0 - release_start))
    return attack_gain * decay * release


def _signal(family: str, phase: float, progress: float, rng: random.Random) -> float:
    if family == 'saw':
        # Band-limited additive saw approximation; the small harmonic count
        # avoids alias-heavy harshness on Web and mobile audio outputs.
        return sum(math.sin(phase * harmonic) / harmonic for harmonic in range(1, 7)) * 0.48
    if family == 'square':
        return 0.72 if math.sin(phase) >= 0.0 else -0.72
    if family == 'bell':
        return (
            math.sin(phase)
            + 0.42 * math.sin(phase * 2.01 + 0.2)
            + 0.22 * math.sin(phase * 3.97 + 0.7)
            + 0.10 * math.sin(phase * 6.13 + 1.0)
        ) * 0.52
    if family == 'thud':
        return 0.82 * math.sin(phase) + 0.24 * math.sin(phase * 0.51)
    return math.sin(phase)


def _render_wav(name: str, settings: tuple[str, float, float, float, float, float], path: Path) -> None:
    family, start_hz, end_hz, duration, gain, noise_mix = settings
    total = round(SAMPLE_RATE * duration)
    rng = random.Random(name)
    phase = 0.0
    samples = bytearray()
    for frame in range(total):
        progress = frame / max(1, total - 1)
        freq = start_hz * ((end_hz / start_hz) ** progress)
        phase += math.tau * freq / SAMPLE_RATE
        tone = _signal(family, phase, progress, rng)
        noise = rng.uniform(-1.0, 1.0)
        transient = noise * math.exp(-progress * 24.0)
        value = (tone * (1.0 - noise_mix) + noise * noise_mix * 0.40 + transient * noise_mix * 0.45)
        value *= _envelope(progress, duration, family) * gain
        value = max(-0.92, min(0.92, value))
        samples.extend(struct.pack('<h', round(value * 32767.0)))
    with wave.open(str(path), 'wb') as handle:
        handle.setnchannels(1)
        handle.setsampwidth(2)
        handle.setframerate(SAMPLE_RATE)
        handle.writeframes(samples)


def main() -> None:
    if shutil.which('ffmpeg') is None:
        raise SystemExit('ffmpeg is required to encode the runtime OGG assets')
    OUTPUT.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix='wasteland-sfx-') as workdir:
        temp = Path(workdir)
        for name, settings in CUES.items():
            wav_path = temp / f'{name}.wav'
            ogg_path = OUTPUT / f'{name}.ogg'
            _render_wav(name, settings, wav_path)
            subprocess.run(
                [
                    'ffmpeg', '-hide_banner', '-loglevel', 'error', '-y',
                    '-i', str(wav_path), '-ac', '1', '-ar', str(SAMPLE_RATE),
                    '-c:a', 'libvorbis', '-q:a', '3', str(ogg_path),
                ],
                check=True,
            )
    print(f'generated {len(CUES)} short mono OGG cues in {OUTPUT.relative_to(ROOT)}')


if __name__ == '__main__':
    main()
