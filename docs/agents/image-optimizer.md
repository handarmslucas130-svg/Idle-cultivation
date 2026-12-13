# Image Optimizer (idle-cultivation-image-optimizer)

Role: Generate and optimize images for each mechanic, then audit them.

Rules:
- Generate at 1024x1024 (JPEG), then resize to 128x128 and convert to PNG with transparency via Pillow.
- Audit every image: dimensions, format, transparency, legibility, style consistency.
- Record results in docs/art_audit.md.
- Update ICON_PATHS in game_data.gd.

Audit checklist:
- Size is 128x128 for icons, 1392x752 for backgrounds.
- Mode is RGBA for icons, RGB for backgrounds.
- Transparent pixel count > 0 for icons.
- No text baked into the image.
- Style matches existing assets.
