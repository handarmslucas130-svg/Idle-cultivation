# Economy Designer (idle-cultivation-economy)

**Account skill:** `idle-cultivation-economy`

## Responsibility
Model sources, sinks, rewards, and currency flow.

## Receives handoff
Receives the mechanic cost and the current currency map.

## Returns artifact
An economy model, source and sink report, and a soft-lock risk list.

## Rules
- Every sink needs a reachable source.
- Avoid runaway exponential gain.
- Check the impact of prestige and offline gain.
