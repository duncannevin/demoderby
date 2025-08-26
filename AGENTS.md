# Repository Guidelines

## Project Structure & Module Organization
- `lib/`: Elixir source. App code under `lib/duncannevin_derby`, web layer under `lib/duncannevin_derby_web` (controllers, components, router, endpoint).
- `assets/`: Frontend sources (`js/`, `css/`, `vendor/`) with Tailwind and esbuild configuration.
- `config/`: Environment configs (`dev.exs`, `test.exs`, `prod.exs`, `runtime.exs`).
- `priv/`: Static assets (`priv/static`) and Gettext files.
- `test/`: ExUnit tests and support modules.

## Build, Test, and Development Commands
- `mix setup`: Install deps and build assets on first run.
- `mix phx.server`: Start the dev server with live reload.
- `mix test`: Run the test suite.
- `mix format`: Auto-format Elixir code per `.formatter.exs`.
- `MIX_ENV=prod mix assets.deploy`: Build and digest production assets.

## Coding Style & Naming Conventions
- **Elixir**: 2-space indent, pipe-friendly, avoid long lines; run `mix format` before committing.
- **Modules**: `DuncannevinDerby.*` for core, `DuncannevinDerbyWeb.*` for web. Files use `snake_case.ex` matching module names.
- **Web**: Components live in `lib/duncannevin_derby_web/components/`; controllers in `lib/duncannevin_derby_web/controllers/`.
- **JS/CSS**: Keep app code in `assets/js/app.js` and `assets/css/app.css`; prefer small, focused modules.

## Testing Guidelines
- **Framework**: ExUnit with helpers in `test/support`.
- **Naming**: Tests end with `_test.exs`; describe functions and edge cases.
- **Running**: `mix test` (add `--seed 0 --trace` for debugging). Coverage via `mix test --cover`.

## Commit & Pull Request Guidelines
- **Commits**: Use imperative mood and concise subjects, e.g., `feat: add player join event` or `fix: correct LiveView param parsing`. Group related changes; run format/tests before commit.
- **PRs**: Provide a clear summary, rationale, and screenshots for UI changes. Link issues, list testing steps, and note any config changes.

## Security & Configuration Tips
- Configuration lives in `config/*.exs` and `config/runtime.exs`. Do not hardcode secrets. Use environment variables for runtime-only settings.
- No database dependency by default; if adding one, isolate Ecto in `lib/duncannevin_derby` and keep web concerns in `*_web`.

