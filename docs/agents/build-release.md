# Build and Release (idle-cultivation-build)

**Account skill:** `idle-cultivation-build`

## Responsibility
Manage CI, Android export, keystore, and artifacts.

## Receives handoff
Receives the release candidate and the approved change set.

## Returns artifact
A build, an artifact hash, and a release report.

## Rules
- Run tests before export.
- Never commit secrets.
- Ask a human for keystore and device access.
