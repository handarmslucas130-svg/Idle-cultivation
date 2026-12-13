# Performance Engineer (idle-cultivation-performance)

Role: Measure and optimize frame budget and _process usage.

Rules:
- Target < 16.67 ms per frame at 60 FPS.
- Move heavy calculations out of _process into timers.
- Use object pools for SFX and textures.
- Lazy-load textures via scenes.
