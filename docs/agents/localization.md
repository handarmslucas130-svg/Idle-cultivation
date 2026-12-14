# Localization (idle-cultivation-localization)

**Account skill:** `idle-cultivation-localization`

## Responsibility
Manage English and Portuguese strings through CSV and tr().

## Receives handoff
Receives the new screen or mechanic and its EN/PT copy.

## Returns artifact
Translation keys in translations.csv, regenerated translation files, and a no-missing-key check.

## Rules
- Use tr() for every user-facing string.
- Keep EN and PT columns complete.
- Apply the locale through GameManager.apply_locale().
