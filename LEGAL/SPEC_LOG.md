# LEGAL/SPEC_LOG.md — Katana: The Alien Planet

**Entity / Attribution:** Forge Ronin Studio (EST. 2026, Columbus, GA)  
**Project:** `forge-ronin-katana`  
**Branch:** `Forge_Ronin_Studio`  
**Effective Date:** 2026-12-24  
**Parallel Layman Reference:** `FLOW/KATANA_ALIEN_PLANET.md`

---

## 1. Attribution & Intellectual Property Ownership
* All source code, build scripts, architectural documentation, and studio-authored assets contained in `forge-ronin-katana` are authored, owned, and released strictly under **Forge Ronin Studio**.
* No personal names are attached to project licenses, trademarks, or release headers.
* Historical hardware concepts referenced in `FLOW/KATANA_ALIEN_PLANET.md` serve strictly as high-level architectural inspiration (e.g., separation of render planes, explicit memory ownership, fixed budgets, and decoupled audio triggers). No proprietary vendor documentation, SDK code, or patented hardware implementations are reproduced.

## 2. Clean-Room & Zero-Emulation Declaration
* **Zero Emulation:** Katana is a native, original software game engine and runtime—not a console emulator, hypervisor, or binary translator.
* **Zero BIOS / ROM Dependencies:** This repository contains no Sega, Sony, or other third-party firmware, BIOS dumps, cryptographic keys, copyrighted disc images, or ripped commercial assets.
* **Zero Ad SDKs / Telemetry:** Builds contain zero third-party advertising SDKs, tracking libraries, or mandatory cloud dependencies.

## 3. Original C99 Technical Architecture
* **Language & Compiler Standard:** Core runtime and simulation modules are written in strict, zero-dependency pure C99 (`-std=c99 -Wall -Wextra -pedantic -O2`).
* **Deterministic Execution:** Physics, hitbox evaluation, and frame data run on a locked **120Hz fixed-timestep accumulator**, isolated from rendering and external I/O.
* **Asset Pipeline:** Runtime assets are embedded at compile time into `assets/gen/*.h` via `xxd -i` from studio-controlled source files in `assets/raw/`.
* **Execution Model:** Offline-first local execution. External AI/Copilot tooling (e.g., Google AI Studio CLI or local `llama.cpp` endpoints) operates strictly out-of-band as a developer workflow for unified diffs and documentation checks—never inside the compiled runtime loop.
* **Secrets Handling:** API credentials (e.g., `GEMINI_API_KEY`) are strictly prohibited inside `src/`, `assets/gen/`, and version-controlled files.

## 4. Revision Log
| Date | Version / Commit Scope | Summary |
| :--- | :--- | :--- |
| 2026-12-24 | `v0.1.0-alpha` | Initialized `LEGAL/SPEC_LOG.md` establishing **Forge Ronin Studio** attribution, zero-emulation/clean-room declaration, and C99 architectural boundaries aligned with `FLOW/KATANA_ALIEN_PLANET.md`. |
