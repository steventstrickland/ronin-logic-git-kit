#!/bin/sh
set -eu

KIT_DIR="${RONIN_KIT_DIR:-$HOME/source/ronin-logic-git-kit}"
ANDROID_TPL="$KIT_DIR/templates/android"

USE_C99=0
USE_ANDROID=0
NAME=""
PARENT_DIR="$HOME/source"

usage() {
    printf "Usage: ronin-init [--c99] [--android] <project-name> [parent-dir]\n"
    printf "  --c99      Scaffold Makefile, src/main.c, and assets/\n"
    printf "  --android  Pull repeatable Android button/hook skeleton into android/\n"
    printf "  -h, --help Show this help\n"
}

while [ "$#" -gt 0 ]; do
    case "$1" in
        --c99)
            USE_C99=1
            ;;
        --android)
            USE_ANDROID=1
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        -*)
            printf "[ERROR] Unknown option: %s\n" "$1" >&2
            usage >&2
            exit 1
            ;;
        *)
            if [ -z "$NAME" ]; then
                NAME="$1"
            elif [ "$PARENT_DIR" = "$HOME/source" ]; then
                PARENT_DIR="$1"
            else
                printf "[ERROR] Unexpected argument: %s\n" "$1" >&2
                exit 1
            fi
            ;;
    esac
    shift
done

if [ -z "$NAME" ]; then
    printf "[ERROR] Missing project name.\n" >&2
    usage >&2
    exit 1
fi

TARGET="$PARENT_DIR/$NAME"
mkdir -p "$TARGET/FLOW" "$TARGET/LEGAL" "$TARGET/android" "$TARGET/assets" "$TARGET/sandbox" "$TARGET/src"

if [ ! -f "$TARGET/.gitignore" ]; then
    cat <<'GITIGNORE' > "$TARGET/.gitignore"
build/
.deps/
*.o
*.out
GITIGNORE
fi

if [ ! -f "$TARGET/README.md" ]; then
    cat <<EOF > "$TARGET/README.md"
# $NAME

Forge Ronin Studio project scaffolded with ronin-init.
EOF
fi
