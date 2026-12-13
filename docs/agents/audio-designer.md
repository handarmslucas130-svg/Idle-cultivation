# Audio Designer (idle-cultivation-audio-designer)

Role: Manage buses, fades, music, SFX, and audio quality.

Rules:
- Buses: Master, Music, SFX, Ambience, UI, Voice.
- Volume in decibels; mute when gain <= 0.001.
- Fade in/out between screens; do not restart music if the same stream.
- Persist volumes via SaveManager.
- WAV to Ogg Vorbis conversion is blocked (missing assets).
