# AGENTS.md

## Repository Overview

This repository contains the **HomeSitter** Flutter application inside `Source-Code/`.
Always keep the existing repository structure and tech stack:

- **Framework:** Flutter / Dart (`sdk: ^3.14.3`)
- **UI:** Material 3 (`material_ui`)
- **Local Persistence:** `shared_preferences`
- **Testing & Linting:** `flutter_test`, `flutter_lints` (`flutter analyze`)
- **App Root:** `Source-Code/lib/` (`core/`, `models/`, `providers/`, `routes/`, `screens/`, `services/`, `theme/`, `utils/`, `widgets/`)

## Core Rules

1. **Follow prompts exactly:** Implement only what the user explicitly requests. Do not add unrequested features, refactors, or structural changes.
2. **Protect secrets:** Never read, print, log, or commit secrets, API keys, credentials, or local machine files (such as `android/local.properties` or `.env`).
3. **Test before each commit:** Run `flutter analyze` and `flutter test` inside `Source-Code/` (and fix any failures) before committing code changes.
4. **Use the requested commit message:** Always use the exact commit message provided or requested by the user. Do not rewrite or ignore it.
5. **Never push:** Do not run `git push` (or force-push) under any circumstances unless the user explicitly overrides this rule in a later prompt.
