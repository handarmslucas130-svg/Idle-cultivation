# Localization (idle-cultivation-localization)

Role: Manage en/pt translation via CSV and tr() in code and scenes.

Rules:
- Register translations.csv in project.godot.
- Use tr() for all user-facing strings.
- Apply locale via GameManager.apply_locale() and TranslationServer.set_locale().
- Keep keys in translations.csv with en and pt columns.
