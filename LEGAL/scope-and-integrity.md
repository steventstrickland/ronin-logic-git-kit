# Forge Ronin Studio — LEGAL & Integrity Spec

- **Entity:** Forge Ronin Studio
- **Scope:** Zero-dependency POSIX `sh` tooling for local Git workflow, scaffolding, and manual generation.
- **Path Hygiene:** Scripts and generated manuals must avoid hardcoding local usernames or home directories; use `$HOME` at runtime and `~` in display output.
- **Integrity:** Release bundles are paired with `SHA256SUMS` generated via `sha256sum` and verified with `sha256sum -c SHA256SUMS`.
- **Non-Custodial Boundary:** This kit contains no payment custody, credential storage, or third-party ad/telemetry SDKs.
