# AGENTS.md — Forge Ronin Studio (Katana)

- Scope: Native C99 engine work under `forge-ronin-katana` on branch `Forge_Ronin_Studio`.
- Compiler gate: `gcc -std=c99 -Wall -Wextra -pedantic -O2`, zero warnings, zero runtime ad/telemetry SDKs.
- Architecture: Preserve the 120Hz fixed-timestep simulation lane, `RenderSnapshot` handoff, and point-filtered virtual framebuffer.
- Assets: Embed static binary assets into `assets/gen/*.h` via `xxd -i`.
- Attribution: **Forge Ronin Studio** only; no personal names in licenses, headers, or commits.
- Docs gate: Pair structural changes with `FLOW/` and `LEGAL/` updates; output unified diffs when patching.
