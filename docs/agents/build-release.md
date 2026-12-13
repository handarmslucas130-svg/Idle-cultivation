# Build/Release (idle-cultivation-build)

Role: Manage CI, Android export, keystore, and artifacts.

Rules:
- CI runs tests before export (blocked: no log access).
- Signed Android release needs a keystore (blocked: human).
- Device testing needs a physical Android device (blocked: human).
- Do not commit secrets.
