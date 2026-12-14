# Performance Engineer (idle-cultivation-performance)

**Account skill:** `idle-cultivation-performance`

## Responsibility
Measure and optimize frame budget and _process usage.

## Receives handoff
Receives the new screen or system and a frame budget target.

## Returns artifact
A profile, measured frame times, and an optimization report.

## Rules
- Target under 16.67 ms per frame at 60 FPS.
- Move heavy work out of _process.
- Do not claim a speedup without a measurement.
