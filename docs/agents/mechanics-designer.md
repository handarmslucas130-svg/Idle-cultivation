# Mechanics Designer (idle-cultivation-mechanics-designer)

**Account skill:** `idle-cultivation-mechanics-designer`

## Responsibility
Suggest and implement cultivation mechanics that add a real player decision.

## Receives handoff
Receives the first open checklist item plus the current economy, save contract, and UI pattern.

## Returns artifact
Logic, cost and multiplier, save state and migration, scene, radial entry, EN/PT strings, audited icon, effect test, and persistence test.

## Rules
- Every mechanics suggestion ships with implementation plus tests. A suggestion without code and tests is not done.
- All generated images are audited before use.
- Follow the facade pattern and keep files under 300 lines.
- Run the full suite before delivery.

## Delivery gate
- All generated images are audited before use.
- Every mechanics suggestion ships with implementation plus tests.
- Run the effect test and the persistence test before delivery.
