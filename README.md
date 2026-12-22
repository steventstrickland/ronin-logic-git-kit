# Forge Ronin Studio - Ronin Logic Git Kit

Zero-dependency scaffolding kit using the three-rail split:
- **POSIX `sh`:** orchestration, Git gates, and repeatable scaffolding (`ronin-init`)
- **C99:** deterministic core logic (`gcc -std=c99 -Wall -Wextra -pedantic -02`)
- **Android (Overlay/UI Rail):** repeatable button action contract and lightweight GUI/Launcher hooks

## White House Tree
```text
~/source/
  ronin-logic-git-kit/
    README.md
    ronin-init.sh
    FLOW/00_START_HERE.md
    LEGAL/LICENSE_AND_BOUNDARIES.md
    templates/android/
      README.md
      action_button.contract
      src/ronin_action_hook.c
      res/layout/ronin_overlay_button.xml
