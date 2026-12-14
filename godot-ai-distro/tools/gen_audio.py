#!/usr/bin/env python3
"""Gera arquivos WAV (22050 Hz, 16 bits, mono) para projetos Godot.

Uso:
    python3 gen_audio.py --id click --type sfx --output assets/audio/sfx_click.wav
    python3 gen_audio.py --id main_music --type music --output assets/audio/main_music.wav
    python3 gen_audio.py --list

Não requer dependências externas além de Python 3 padrão.
"""
import argparse
import math
import struct
import wave

SAMPLE_RATE = 22050
PENTATONIC = [0, 2, 4, 7, 9]  # semitons

def note_freq(midi):
    return 440.0 * (2.0 ** ((midi - 69) / 12.0))

def gen_sfx(duration=0.15, base_midi=72, decay=8.0):
    n = int(SAMPLE_RATE * duration)
    samples = []
    for i in range(n):
        t = i / SAMPLE_RATE
        env = math.exp(-decay * t)
        freq = note_freq(base_midi)
        val = env * math.sin(2 * math.pi * freq * t)
        # harmonics
        val += 0.3 * env * math.sin(2 * math.pi * freq * 2 * t)
        val += 0.1 * env * math.sin(2 * math.pi * freq * 3 * t)
        samples.append(int(val * 32767 * 0.6))
    return samples

def gen_music(duration=4.0, base_midi=60, tempo=120):
    n = int(SAMPLE_RATE * duration)
    samples = [0.0] * n
    beat = 60.0 / tempo
    notes = []
    midi = base_midi
    t = 0.0
    while t < duration:
        degree = PENTATONIC[len(notes) % len(PENTATONIC)]
        midi = base_midi + degree
        notes.append((t, midi, beat * 0.8))
        t += beat
    for start, midi_note, dur in notes:
        freq = note_freq(midi_note)
        for i in range(int(SAMPLE_RATE * dur)):
            idx = int((start + i / SAMPLE_RATE) * SAMPLE_RATE)
            if idx >= n:
                break
            env = math.exp(-1.5 * (i / SAMPLE_RATE))
            samples[idx] += env * 0.4 * math.sin(2 * math.pi * freq * (i / SAMPLE_RATE))
            samples[idx] += 0.2 * env * math.sin(2 * math.pi * freq * 2 * (i / SAMPLE_RATE))
    peak = max(abs(s) for s in samples) or 1.0
    return [int(s / peak * 32767 * 0.7) for s in samples]

def write_wav(path, samples):
    with wave.open(path, "w") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SAMPLE_RATE)
        w.writeframes(struct.pack("<" + "h" * len(samples), *samples))

SFX_TYPES = {
    "click": (0.08, 84, 12.0),
    "success": (0.2, 72, 4.0),
    "error": (0.2, 48, 6.0),
    "pickup": (0.12, 76, 8.0),
}

def main():
    parser = argparse.ArgumentParser(description="Gera WAV para Godot")
    parser.add_argument("--id", default="sound", help="Identificador do som")
    parser.add_argument("--type", choices=["sfx", "music"], default="sfx")
    parser.add_argument("--output", default="output.wav")
    parser.add_argument("--list", action="store_true")
    args = parser.parse_args()

    if args.list:
        print("SFX disponíveis:", ", ".join(SFX_TYPES.keys()))
        print("Música: use --type music")
        return

    os.makedirs(os.path.dirname(args.output) or ".", exist_ok=True)
    if args.type == "sfx":
        dur, midi, decay = SFX_TYPES.get(args.id, (0.15, 72, 8.0))
        samples = gen_sfx(dur, midi, decay)
    else:
        samples = gen_music(4.0, 60, 120)
    write_wav(args.output, samples)
    print(f"Gerado: {args.output} ({len(samples)} samples)")

if __name__ == "__main__":
    import os
    main()
