#!/bin/sh
set -eu

KIT_DIR="${RONIN_KIT_DIR:-$HOME/source/ronin-logic-git-kit}"

cd "$KIT_DIR"
printf "[INFO] Offline/local mode: using %s\n" "$KIT_DIR"

printf "\n--- Skeleton Tree ---\n"
find templates FLOW LEGAL -type f 2>/dev/null | sort || true

printf "\n--- Android Action Contract ---\n"
if [ -f templates/android/action_button.contract ]; then
    sed -n '1,20p' templates/android/action_button.contract
else
    printf "[WARN] Missing templates/android/action_button.contract\n"
fi

