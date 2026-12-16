# Shale redesign workspace

Shale is a Quickshell (QML) desktop shell for Hyprland with a Python helper (`helpers/backend.py`). This private repo
is where the "Rack, studio edition" redesign is built. The owner tests every change on their own machine. Don't run
the shell yourself: `scripts/dev run` stops the installed Shale and replaces it on the owner's live desktop.

## Read first, every session
1. `docs/PLAN.md`: the stages. Do only the stage the owner names, then stop.
2. `docs/design/README.md`: the design language (tokens, controls, type, motion, words).
3. `docs/design/PANELS.md`: what each panel contains and which QML files it maps to.
4. For each panel you build, look at `docs/design/previews/<Board>.png` (what it must look like) and read
   `docs/design/previews/<Board>.html` for exact sizes, colours and text. `docs/design/mockups/<Board>.dc.html`
   holds the interactions (a small JS class per board); read it for behaviour, don't port the JS.
5. Before calling a panel done, compare it with its preview: same structure, spacing, colours and wording.

## Rules
- Commits: short imperative subject in plain English, like the existing history. Never add `Co-Authored-By`,
  "Generated with", or any mention of Claude, Anthropic or AI in commits, code, comments or docs.
- Work on the branch the owner names (default `redesign`). Push it when the stage is done. Never push to `main`,
  never force-push, never create tags or releases.
- Everything in this repo may be edited when the task needs it: views, `helpers/`, `services/`, `core/` (including
  `ShellState.qml` and `Backend.qml`), the lock's PAM flow, IPC, install and update scripts, docs and this file.
  Change what the task needs, not more.
- Keep what users already rely on working unless the task is to change it: IPC names (`ShellState.panels`, `shell`
  IPC target), settings keys (saved configs must still load), keyboard handling and each panel's data. When you
  rewrite a view or module, carry its existing bindings, models and handlers over rather than inventing new ones.
- Read a file before changing it. Match the surrounding code style and comment density.
- Every new animation honours `Theme.reduced` and `Theme.lowPower` (duration 0 or shorter).
- New settings: an entry in `core/settings.json` (default, `choices` or a named `check` in
  `helpers/settings_schema.py`, message, `page`, `private`) and a row in the matching settings page.
- No new runtime dependencies. Fonts are bundled under `assets/fonts` with their OFL licence files and loaded with
  `FontLoader`.
- `tests/` is not in this repo (it is local only, in `~/Documents/quickshell/tests`; `scripts/dev tests` runs it).
  Don't create it here.
- If `/usr/lib/qt6/bin/qmllint` (or `qmllint6`) exists, lint the QML you changed. If it doesn't, say so in the summary.
- `docs/design/`, `docs/DEV.md`, `docs/PLAN.md`, `scripts/dev` and this file are editable too when needed. In
  `docs/PLAN.md`, record what later stages must reuse, fix or know as a short "Carry-over from stage N" note just
  above the next stage.

## End of a session
Finish with a short summary for the owner: what changed (files), what to look at when testing (which panels, which
interactions), anything unfinished, and lint results. The owner tests with `scripts/dev run` and pastes
`scripts/dev errors` output into the next session.
