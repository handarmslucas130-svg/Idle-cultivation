import wave, math, random, json, os, struct

SR = 22050
random.seed(42)

MAJOR_PENT = [0, 2, 4, 7, 9]
MINOR_PENT = [0, 3, 5, 7, 10]

ROOT_HZ = {"C":261.63, "D":293.66, "E":329.63, "F":349.23, "G":392.00, "A":440.00, "B":493.88}

KEY_MAP = {
    "main_music": ("D", "major"),
    "sect_music": ("C", "major"),
    "upgrades_music": ("E", "minor"),
    "shop_music": ("G", "major"),
    "dungeon_music": ("D", "minor"),
    "library_music": ("A", "major"),
    "mentor_music": ("F", "major"),
    "monster_capture_music": ("D", "minor"),
    "pill_craft_music": ("C", "minor"),
    "realm_path_music": ("E", "major"),
    "settings_music": ("B", "major"),
    "title_music": ("C", "major"),
}

MOOD_PARAMS = {
    "calm": {"bpm": 60, "primary": "guzheng", "perc": False},
    "uplifting": {"bpm": 90, "primary": "dizi", "perc": True},
    "motivational": {"bpm": 120, "primary": "erhu", "perc": True},
    "cheerful": {"bpm": 110, "primary": "guzheng", "perc": True, "secondary": "dizi"},
    "tense": {"bpm": 80, "primary": "erhu", "perc": True, "low": True},
    "mystical": {"bpm": 70, "primary": "guzheng", "perc": False, "high": True},
    "wise": {"bpm": 65, "primary": "guzheng", "perc": False},
    "exciting": {"bpm": 130, "primary": "dizi", "perc": True},
    "focused": {"bpm": 85, "primary": "guzheng", "perc": False},
    "adventurous": {"bpm": 100, "primary": "erhu", "perc": True},
    "majestic": {"bpm": 75, "primary": "guzheng", "perc": True, "brass": True},
}


def write_wav(path, samples, sr=SR):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with wave.open(path, 'w') as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(sr)
        data = bytearray()
        for s in samples:
            v = int(max(-1.0, min(1.0, s)) * 32767)
            data += struct.pack('<h', v)
        w.writeframes(data)


def env_adsr(t, dur, attack=0.05, decay=0.1, sustain=0.6, release=0.2):
    if t < attack:
        return t / attack if attack > 0 else 1.0
    elif t < attack + decay:
        return 1.0 - (1.0 - sustain) * (t - attack) / decay
    elif t < dur - release:
        return sustain
    else:
        rem = dur - t
        return sustain * (rem / release) if release > 0 else 0.0


def synth_guzheng(freq, dur, sr=SR):
    n = int(sr * dur)
    out = [0.0] * n
    for i in range(n):
        t = i / sr
        env = math.exp(-t * 5.0)
        v = 0.0
        for h in [1, 2, 3, 4, 5, 6]:
            amp = 1.0 / (h * h)
            v += amp * math.sin(2 * math.pi * freq * h * t)
        vib = 1.0 + 0.004 * math.sin(2 * math.pi * 5.0 * t)
        out[i] = v * env * vib * 0.25
    return out


def synth_dizi(freq, dur, sr=SR):
    n = int(sr * dur)
    out = [0.0] * n
    for i in range(n):
        t = i / sr
        env = env_adsr(t, dur, 0.06, 0.1, 0.7, 0.12)
        v = math.sin(2 * math.pi * freq * t)
        breath = 0.08 * (random.random() * 2 - 1) * env
        vib = 1.0 + 0.006 * math.sin(2 * math.pi * 6.0 * t)
        out[i] = (v * vib + breath) * env * 0.35
    return out


def synth_erhu(freq, dur, sr=SR):
    n = int(sr * dur)
    out = [0.0] * n
    for i in range(n):
        t = i / sr
        env = env_adsr(t, dur, 0.12, 0.15, 0.75, 0.2)
        v = 0.0
        for h in range(1, 7):
            amp = 1.0 / h
            phase = (h % 2) * math.pi * 0.5
            v += amp * math.sin(2 * math.pi * freq * h * t + phase)
        vib = 1.0 + 0.009 * math.sin(2 * math.pi * 5.5 * t)
        out[i] = v * env * vib * 0.2
    return out


def synth_pad(freq, dur, sr=SR, low=False):
    n = int(sr * dur)
    out = [0.0] * n
    for i in range(n):
        t = i / sr
        env = env_adsr(t, dur, 0.4, 0.3, 0.8, 0.6)
        mult = 0.5 if low else 1.0
        f = freq * mult
        v = math.sin(2 * math.pi * f * t) * 0.5
        v += math.sin(2 * math.pi * f * 0.5 * t) * 0.3
        v += math.sin(2 * math.pi * f * 2.0 * t) * 0.1
        out[i] = v * env * 0.15
    return out


def synth_brass(freq, dur, sr=SR):
    n = int(sr * dur)
    out = [0.0] * n
    for i in range(n):
        t = i / sr
        env = env_adsr(t, dur, 0.08, 0.1, 0.7, 0.15)
        v = 0.0
        for h in range(1, 5):
            amp = 1.0 / (h * 0.8)
            v += amp * math.sin(2 * math.pi * freq * h * t)
        out[i] = v * env * 0.2
    return out


def synth_perc(dur, sr=SR, low=False):
    n = int(sr * dur)
    out = [0.0] * n
    for i in range(n):
        t = i / sr
        env = math.exp(-t * (12.0 if not low else 8.0))
        v = (random.random() * 2 - 1) * env
        out[i] = v * (0.12 if not low else 0.18)
    return out


def note_freq(root, scale, degree):
    oct_shift = degree // len(scale)
    deg = degree % len(scale)
    semitone = scale[deg] + 12 * oct_shift
    return root * (2 ** (semitone / 12.0))


def gen_music(track_id, mood, duration):
    root_key, scale_type = KEY_MAP[track_id]
    root = ROOT_HZ[root_key]
    scale = MAJOR_PENT if scale_type == "major" else MINOR_PENT
    params = MOOD_PARAMS.get(mood, {"bpm": 90, "primary": "guzheng", "perc": False})
    bpm = params["bpm"]
    beat = 60.0 / bpm
    note_dur = beat / 2.0  # eighth notes

    n_samples = int(SR * duration)
    buffer = [0.0] * n_samples

    primary = params["primary"]
    has_perc = params.get("perc", False)
    has_pad = True
    low = params.get("low", False)
    high = params.get("high", False)
    secondary = params.get("secondary", None)
    brass = params.get("brass", False)

    # Generate melody degrees (random walk)
    n_notes = int(duration / note_dur)
    degree = 2
    degrees = []
    for i in range(n_notes):
        step = random.choice([-2, -1, -1, 0, 1, 1, 2, 3])
        degree = max(0, min(12, degree + step))
        degrees.append(degree)

    synth_map = {"guzheng": synth_guzheng, "dizi": synth_dizi, "erhu": synth_erhu}

    # Render melody
    t_cursor = 0.0
    for d in degrees:
        freq = note_freq(root, scale, d)
        if high:
            freq *= 2.0
        if low:
            freq *= 0.5
        # choose instrument
        inst = primary
        if secondary and random.random() < 0.3:
            inst = secondary
        note_samples = synth_map[inst](freq, note_dur, SR)
        start = int(t_cursor * SR)
        for j, s in enumerate(note_samples):
            if start + j < n_samples:
                buffer[start + j] += s
        t_cursor += note_dur
        if t_cursor >= duration:
            break

    # Bass line (root, octave down, quarter notes)
    bass_dur = beat
    t_cursor = 0.0
    while t_cursor < duration:
        freq = root * 0.5
        note_samples = synth_guzheng(freq, bass_dur * 0.8, SR)
        # make it quieter and more bass-like
        note_samples = [s * 0.4 for s in note_samples]
        start = int(t_cursor * SR)
        for j, s in enumerate(note_samples):
            if start + j < n_samples:
                buffer[start + j] += s
        t_cursor += bass_dur

    # Pad (sustained chord, low volume)
    # Render as overlapping long notes
    chord_notes = [0, 2, 4]  # root, third, fifth (pentatonic approx)
    pad_freqs = [note_freq(root, scale, cn) for cn in chord_notes]
    if low:
        pad_freqs = [f * 0.5 for f in pad_freqs]
    pad_samples = None
    # generate pad for whole duration
    pad_buf = [0.0] * n_samples
    for pf in pad_freqs:
        ps = synth_pad(pf, duration, SR, low=low)
        for i in range(n_samples):
            pad_buf[i] += ps[i]
    for i in range(n_samples):
        buffer[i] += pad_buf[i] * 0.5

    # Brass layer (majestic)
    if brass:
        t_cursor = 0.0
        while t_cursor < duration:
            freq = note_freq(root, scale, random.choice([0, 2, 4]))
            ns = synth_brass(freq, beat * 2, SR)
            ns = [s * 0.3 for s in ns]
            start = int(t_cursor * SR)
            for j, s in enumerate(ns):
                if start + j < n_samples:
                    buffer[start + j] += s
            t_cursor += beat * 2

    # Percussion
    if has_perc:
        t_cursor = 0.0
        while t_cursor < duration:
            # kick on beat 1, snare on beat 3
            if random.random() < 0.7:
                ns = synth_perc(0.15, SR, low=low)
                start = int(t_cursor * SR)
                for j, s in enumerate(ns):
                    if start + j < n_samples:
                        buffer[start + j] += s
            t_cursor += beat / 2

    # Normalize
    peak = max((abs(s) for s in buffer), default=1.0)
    if peak > 0:
        buffer = [s / peak * 0.75 for s in buffer]

    return buffer


def gen_sfx(sfx_id):
    sr = SR
    if sfx_id == "click_sfx":
        n = int(sr * 0.08)
        out = [0.0] * n
        for i in range(n):
            t = i / sr
            v = math.sin(2 * math.pi * 880 * t) * (1.0 - t / 0.08)
            out[i] = v * 0.5
        return out
    elif sfx_id == "level_up_sfx":
        n = int(sr * 1.0)
        out = [0.0] * n
        for i in range(n):
            t = i / sr
            # rising chime
            freq = 440 + 440 * (t / 1.0)
            v = math.sin(2 * math.pi * freq * t) * (1.0 - t / 1.0)
            v += 0.3 * math.sin(2 * math.pi * freq * 1.5 * t) * (1.0 - t / 1.0)
            out[i] = v * 0.5
        return out
    elif sfx_id == "breakthrough_success_sfx":
        n = int(sr * 1.2)
        out = [0.0] * n
        for i in range(n):
            t = i / sr
            env = 1.0 - t / 1.2
            if env < 0:
                env = 0
            v = (math.sin(2 * math.pi * 440 * t) * 0.4 +
                 math.sin(2 * math.pi * 660 * t) * 0.3 +
                 math.sin(2 * math.pi * 880 * t) * 0.2)
            out[i] = v * env
        return out
    elif sfx_id == "breakthrough_fail_sfx":
        n = int(sr * 1.2)
        out = [0.0] * n
        for i in range(n):
            t = i / sr
            env = 1.0 - t / 1.2
            if env < 0:
                env = 0
            freq = 440 - 200 * (t / 1.2)
            v = math.sin(2 * math.pi * freq * t) * env
            out[i] = v * 0.4
        return out
    elif sfx_id == "buy_sfx":
        n = int(sr * 0.8)
        out = [0.0] * n
        for i in range(n):
            t = i / sr
            env = 1.0 - t / 0.8
            if env < 0:
                env = 0
            v = math.sin(2 * math.pi * 660 * t) * env
            v += 0.5 * math.sin(2 * math.pi * 990 * t) * env
            out[i] = v * 0.4
        return out
    elif sfx_id == "error_sfx":
        n = int(sr * 0.5)
        out = [0.0] * n
        for i in range(n):
            t = i / sr
            env = 1.0 - t / 0.5
            if env < 0:
                env = 0
            v = math.sin(2 * math.pi * 220 * t) * env
            out[i] = v * 0.5
        return out
    elif sfx_id == "capture_beast_sfx":
        n = int(sr * 1.0)
        out = [0.0] * n
        for i in range(n):
            t = i / sr
            env = 1.0 - t / 1.0
            if env < 0:
                env = 0
            freq = 330 + 330 * math.sin(2 * math.pi * 4 * t)
            v = math.sin(2 * math.pi * freq * t) * env
            v += 0.3 * (random.random() * 2 - 1) * env
            out[i] = v * 0.4
        return out
    elif sfx_id == "prestige_sfx":
        n = int(sr * 1.5)
        out = [0.0] * n
        for i in range(n):
            t = i / sr
            env = 1.0 - t / 1.5
            if env < 0:
                env = 0
            v = (math.sin(2 * math.pi * 330 * t) * 0.3 +
                 math.sin(2 * math.pi * 495 * t) * 0.3 +
                 math.sin(2 * math.pi * 660 * t) * 0.2 +
                 math.sin(2 * math.pi * 990 * t) * 0.1)
            out[i] = v * env
        return out
    return [0.0] * int(sr * 0.5)


def main():
    base = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    audio_dir = os.path.join(base, "assets", "audio")
    os.makedirs(audio_dir, exist_ok=True)

    # Parse manifest
    with open(os.path.join(base, "docs", "audio_plan_raw.txt")) as f:
        manifest = json.load(f)

    for item in manifest:
        tid = item["id"]
        kind = item["kind"]
        duration = item["duration_sec"]
        mood = item["mood"]
        filename = item["filename"]
        path = os.path.join(base, filename)

        if os.path.exists(path):
            print(f"SKIP (exists): {tid}")
            continue

        print(f"Generating {tid} ({kind}, {duration}s, {mood})...")
        if kind == "music":
            samples = gen_music(tid, mood, duration)
        else:
            samples = gen_sfx(tid)
        write_wav(path, samples)
        print(f"  -> {path} ({len(samples)} samples)")

    print("Done.")


if __name__ == "__main__":
    main()
