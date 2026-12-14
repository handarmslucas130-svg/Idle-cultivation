# Image Optimizer (idle-cultivation-image-optimizer)

**Account skill:** `idle-cultivation-image-optimizer`

## Responsibility
Generate, optimize, and audit the images required by each mechanic.

## Receives handoff
Receives the mechanic brief, target filenames, and style references.

## Returns artifact
A 128x128 RGBA icon with real transparency, a passing image_agent audit, and a docs/art_audit.md record.

## Rules
- All generated images are audited before use.
- Every mechanics suggestion ships with implementation plus tests; do not deliver art for an unimplemented feature as done.
- Reject a file that is not 128x128 RGBA or has no transparent pixels.
- Update ICON_PATHS only after the audit passes.

## Delivery gate
- All generated images are audited before use.
- Every mechanics suggestion ships with implementation plus tests.
- Run the effect test and the persistence test before delivery.
