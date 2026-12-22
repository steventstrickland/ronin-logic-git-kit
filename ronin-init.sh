#!/bin/sh
# ==============================================================================
# RONIN LOGIC — Repeatable Project Skeleton Generator (White House Layout)
# Pure POSIX sh | Zero Dependencies | Safe (Never Overwrites Existing Files)
# Usage: ronin-init.sh [--c99] <project-name> [parent-dir]
# ==============================================================================

set -eu

USE_C99=0
NAME=""
BASE_DIR="$HOME/source"

# --- Parse Flags & Positional Args ---
while [ "$#" -gt 0 ]; do
    case "$1" in
        --c99)
            USE_C99=1
            ;;
        -h|--help)
            printf "Usage: %s [--c99] <project-name> [parent-dir]\n" "$(basename "$0")"
            printf "  --c99    Also scaffold Makefile, src/main.c, and assets/\n"
            exit 0
            ;;
        -*)
            printf "[ERROR] Unknown option: %s\n" "$1" >&2
            exit 2
            ;;
        *)
            if [ -z "$NAME" ]; then
                NAME="$1"
            else
                BASE_DIR="$1"
            fi
            ;;
    esac
    shift
done

if [ -z "$NAME" ]; then
    printf "Usage: %s [--c99] <project-name> [parent-dir]\n" "$(basename "$0")" >&2
    exit 2
fi

TARGET="$BASE_DIR/$NAME"

if [ -e "$TARGET" ]; then
    printf "[ABORTED] %s already exists. Zero files changed.\n" "$TARGET" >&2
    exit 1
fi

# --- Stamp Out Public Front Yard + Mud Room ---
mkdir -p "$TARGET/FLOW" \
         "$TARGET/LEGAL" \
         "$TARGET/sandbox" \
         "$TARGET/android"

touch "$TARGET/sandbox/.gitkeep"

cat <<'GITEOF' > "$TARGET/.gitignore"
# Build artifacts & staged optional deps (never committed)
.deps/
build/
out/

# Private operator state & secrets (Backyard / White House boundary)
*.local.md
*.local.txt
PRIVATE_SIDECAR*
*.secret
*.secrets
.env
.env.*
!.env.example
*.pem
*.key
GITEOF

cat <<MDEOF > "$TARGET/README.md"
# $NAME

Built on the **Ronin Logic / Forge Ronin Studio** Trinity & White House layout.

## Three Rails
1. **Rail 1 — Sandbox / Dry-Run:** \`sandbox/\` (isolated test fixtures; runtime cage in \`/tmp/\`)
2. **Rail 2 — Live Workstation CLI:** POSIX \`sh\` / C99 source at repo root
3. **Rail 3 — GUI / Mobile Surface:** \`android/\` (offline-first companion)

## Documentation Tracks
- \`FLOW/\` — Plain-English guides
- \`LEGAL/\` — Technical specifications, boundaries, and licensing
MDEOF

cat <<'FLOWEOF' > "$TARGET/FLOW/00_START_HERE.md"
# Start Here

1. Define the project scope in `README.md`.
2. Keep test fixtures in `sandbox/` and staged optional deps in `.deps/` (gitignored).
3. Keep all private keys, tokens, and notes strictly outside this repo in `~/.ssh` and `~/.config/ronin-logic/`.
FLOWEOF

cat <<'LEGALEOF' > "$TARGET/LEGAL/LICENSE_AND_BOUNDARIES.md"
# License & Operational Boundaries

## Zero-Dependency & Boundary Rule
Relies strictly on standard OS primitives rather than external wrapper frameworks.
Public source files stay separated from private operator state (`~/.ssh`, `~/.gitconfig`,
`~/.gitignore_global`, and owner-only sidecar notes).
LEGALEOF

cat <<'ANDEOF' > "$TARGET/android/README.md"
# Rail 3 — Android GUI Surface
Offline-first companion mirroring Sandbox / Live boundaries. Never bundles private keys.
ANDEOF

# --- Optional C99 Scaffolding ---
if [ "$USE_C99" -eq 1 ]; then
    mkdir -p "$TARGET/src" "$TARGET/assets"
    touch "$TARGET/assets/.gitkeep"

    cat <<CEOF > "$TARGET/src/main.c"
#include <stdio.h>

int main(void) {
    printf("$NAME — C99 Ronin core ready.\n");
    return 0;
}
CEOF

    cat <<MAKEEOF > "$TARGET/Makefile"
CC      := gcc
CFLAGS  := -std=c99 -Wall -Wextra -pedantic -O2
TARGET  := build/$NAME
SRC     := src/main.c

.PHONY: all clean run

all: \$(TARGET)

\$(TARGET): \$(SRC)
	@mkdir -p build
	\$(CC) \$(CFLAGS) -o \$(TARGET) \$(SRC)

run: all
	@./\$(TARGET)

clean:
	@rm -rf build
MAKEEOF
fi

printf "[OK] Created Ronin Logic project skeleton at:\n  %s\n\n" "$TARGET"
find "$TARGET" -maxdepth 2 | sort
