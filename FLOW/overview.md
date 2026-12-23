# Forge Ronin Studio — FLOW Overview

`ronin-logic-git-kit` turns a Linux workspace into a repeatable local engineering setup without heavy runtimes or cloud lock-in.

## Daily Loop
1. Run `ronin-onboard` once to set baseline Git defaults, ignore rules, and rollback habits.
2. Run `ronin-init` to scaffold a new project lane (including `--c99` when starting C99 work).
3. Run `ronin-pull` for safe fast-forward syncs.
4. Run `ronin-manual --cli` or `ronin-manual --html` to inspect commands, docs, and commit history.

## Packaging Rule
- Archives stage from a clean `git archive` export (no `.git` folder, no local secrets).
- `pack_release` prefers `zip` when installed and falls back automatically to `.tar.gz`.
- Publish `SHA256SUMS` alongside every release so buyers can verify downloads locally.
