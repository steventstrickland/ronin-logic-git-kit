#!/bin/sh
# ==============================================================================
# RONIN LOGIC — Live Terminal Onboarding & Fail-Proof Git Engine
# Pure POSIX sh | Zero Dependencies | Atomic Backups | Offline & Production-Safe
# ==============================================================================

set -eu

# --- Paths & Constants ---
GITIGNORE_GLOBAL="$HOME/.gitignore_global"
SIDECAR_DIR="$HOME/.config/ronin-logic"
SIDECAR_FILE="$SIDECAR_DIR/PRIVATE_SIDECAR.local.md"
BACKUP_DIR="$SIDECAR_DIR/backups"
SSH_DIR="$HOME/.ssh"
SSH_KEY="$SSH_DIR/id_ed25519"
ALLOWED_SIGNERS="$SSH_DIR/allowed_signers"
BOX_INNER=68

# --- Color Palette (TTY + NO_COLOR Safe) ---
if [ -t 1 ] && [ -z "${NO_COLOR:-}" ]; then
    C_RESET=$(printf '\033[0m')
    C_KEY=$(printf '\033[1;34m')     # Bright blue: function/action keys
    C_OK=$(printf '\033[1;32m')      # Green: ready/verified
    C_WARN=$(printf '\033[1;33m')    # Amber: missing/attention
    C_DIM=$(printf '\033[2m')        # Muted: stationary legend/hints
else
    C_RESET=""
    C_KEY=""
    C_OK=""
    C_WARN=""
    C_DIM=""
fi

# --- Live Agent Text Box Helpers ---
clear_screen() {
    printf "\033[2J\033[H" 2>/dev/null || printf "\n\n"
}

strip_ansi() {
    # Removes CSI escape sequences (e.g. \033[1;32m) for accurate column math
    printf '%s' "$1" | sed -e 's/\x1b\[[0-9;]*m//g' 2>/dev/null || printf '%s' "$1"
}

print_padded_line() {
    RAW="$1"
    PLAIN=$(strip_ansi "$RAW")
    LEN=${#PLAIN}
    if [ "$LEN" -gt "$BOX_INNER" ]; then
        PAD_LEN=0
    else
        PAD_LEN=$((BOX_INNER - LEN))
    fi
    PAD=$(printf "%${PAD_LEN}s" "")
    printf "| %s%s |\n" "$RAW" "$PAD"
}

draw_box() {
    TITLE="$1"
    BODY="$2"
    printf "+----------------------------------------------------------------------+\n"
    print_padded_line "RONIN LOGIC // $TITLE"
    printf "+----------------------------------------------------------------------+\n"
    printf "%s\n" "$BODY" | while IFS= read -r line; do
        print_padded_line "$line"
    done
    printf "+----------------------------------------------------------------------+\n"
}

draw_menu_row() {
    KEY_TOK="$1"
    DESC="$2"
    COLORED_ROW="${C_KEY}${KEY_TOK}${C_RESET} ${DESC}"
    print_padded_line "$COLORED_ROW"
}

draw_menu_box() {
    printf "+----------------------------------------------------------------------+\n"
    print_padded_line "RONIN LOGIC // AGENT MENU — CHOOSE AN ACTION"
    printf "+----------------------------------------------------------------------+\n"
    draw_menu_row "[1]" "Run Guided Onboarding (Backup, Config, Ignore, Sidecar, SSH)"
    draw_menu_row "[2]" "Verify Production Health & Show Public Key"
    draw_menu_row "[3]" "Open Private Sidecar Notepad (Local Only)"
    draw_menu_row "[4]" "Live CLI Quick-Reference"
    draw_menu_row "[r]" "Rollback Latest Backup (Restore .gitconfig & Global Ignore)"
    draw_menu_row "[q]" "Quit"
    printf "+----------------------------------------------------------------------+\n"
}

draw_legend() {
    printf "%sKEY LEGEND:%s %s[BLUE]%s = Pressable Key   %s[READY]%s = OK   %s[MISSING]%s = Needs Setup\n" \
        "$C_DIM" "$C_RESET" "$C_KEY" "$C_RESET" "$C_OK" "$C_RESET" "$C_WARN" "$C_RESET"
}

status_badge() {
    if [ "$1" = "ok" ]; then
        printf "%s[READY]%s" "$C_OK" "$C_RESET"
    else
        printf "%s[MISSING]%s" "$C_WARN" "$C_RESET"
    fi
}

check_health() {
    GIT_OK="no"; command -v git >/dev/null 2>&1 && GIT_OK="ok"
    SSH_OK="no"; [ -f "$SSH_KEY" ] && SSH_OK="ok"
    IGN_OK="no"; [ -f "$GITIGNORE_GLOBAL" ] && IGN_OK="ok"
    SIDE_OK="no"; [ -f "$SIDECAR_FILE" ] && SIDE_OK="ok"
    USER_VAL=$(git config --global user.name 2>/dev/null || printf "Not set")
    MAIL_VAL=$(git config --global user.email 2>/dev/null || printf "Not set")

    printf "Git Binary   : %s\n" "$(status_badge "$GIT_OK")"
    printf "User Name    : %s\n" "$USER_VAL"
    printf "User Email   : %s\n" "$MAIL_VAL"
    printf "Global Ignore: %s (%s)\n" "$(status_badge "$IGN_OK")" "$GITIGNORE_GLOBAL"
    printf "Private Note : %s (chmod 600, ignored)\n" "$(status_badge "$SIDE_OK")"
    printf "Ed25519 Key  : %s (%s)" "$(status_badge "$SSH_OK")" "$SSH_KEY"
}

draw_status_box() {
    HEALTH_OUT=$(check_health)
    draw_box "SYSTEM STATUS (LIVE)" "$HEALTH_OUT"
}

backup_file() {
    SRC="$1"
    STAMP=$(date +"%Y%m%d_%H%M%S")
    if [ -f "$SRC" ]; then
        mkdir -p "$BACKUP_DIR"
        chmod 700 "$BACKUP_DIR"
        cp -p "$SRC" "$BACKUP_DIR/$(basename "$SRC").bak.$STAMP"
        printf "  -> Backed up %s\n" "$SRC"
    fi
}

find_latest_backup() {
    BASE_NAME="$1"
    ls -1t "$BACKUP_DIR/${BASE_NAME}.bak."* 2>/dev/null | head -n 1 || true
}

restore_one_file() {
    BASE_NAME="$1"
    DEST_PATH="$2"
    LATEST=$(find_latest_backup "$BASE_NAME")

    if [ -z "$LATEST" ]; then
        printf "  [SKIP] No backup found for %s\n" "$DEST_PATH"
        return 0
    fi

    if [ -f "$DEST_PATH" ]; then
        backup_file "$DEST_PATH"
    fi

    TMP_DEST="${DEST_PATH}.tmp.$$"
    cp -p "$LATEST" "$TMP_DEST"
    mv -f "$TMP_DEST" "$DEST_PATH"
    printf "  [OK]   Restored %s <- %s\n" "$DEST_PATH" "$(basename "$LATEST")"
}

rollback_latest() {
    clear_screen
    draw_box "ONE-KEY ROLLBACK — DRY-RUN PREVIEW" \
"Reviews the latest .gitconfig and .gitignore_global snapshots in
~/.config/ronin-logic/backups/ before overwriting. Current files are
snapshotted first if you confirm."

    if [ ! -d "$BACKUP_DIR" ]; then
        printf "\n[INFO] Backup directory does not exist: %s\n" "$BACKUP_DIR"
        printf "Press Enter to return..."
        read -r _
        return
    fi

    GIT_BAK=$(find_latest_backup ".gitconfig")
    IGN_BAK=$(find_latest_backup "$(basename "$GITIGNORE_GLOBAL")")

    printf "\nPlanned restore actions:\n"
    if [ -n "$GIT_BAK" ]; then
        printf "  [TARGET] %s <- %s\n" "$HOME/.gitconfig" "$(basename "$GIT_BAK")"
    else
        printf "  [SKIP]   %s (no backup snapshot)\n" "$HOME/.gitconfig"
    fi

    if [ -n "$IGN_BAK" ]; then
        printf "  [TARGET] %s <- %s\n" "$GITIGNORE_GLOBAL" "$(basename "$IGN_BAK")"
    else
        printf "  [SKIP]   %s (no backup snapshot)\n" "$GITIGNORE_GLOBAL"
    fi

    if [ -z "$GIT_BAK" ] && [ -z "$IGN_BAK" ]; then
        printf "\n[INFO] Nothing to restore. Press Enter to return..."
        read -r _
        return
    fi

    printf "\nProceed with rollback? [y/N]: "
    read -r CONFIRM
    case "$CONFIRM" in
        [yY]|[yY][eE][sS])
            printf "\nRestoring latest backups...\n"
            restore_one_file ".gitconfig" "$HOME/.gitconfig"
            restore_one_file "$(basename "$GITIGNORE_GLOBAL")" "$GITIGNORE_GLOBAL"
            printf "\n[DONE] Rollback complete."
            ;;
        *)
            printf "\n[CANCELLED] Rollback aborted. No files were modified."
            ;;
    esac

    printf " Press Enter to return..."
    read -r _
}

# --- Core Workflows ---
run_onboarding() {
    clear_screen
    draw_box "LIVE AGENT COACH — GUIDED SETUP" \
"I will configure your Git identity, lock down your global .gitignore,
create your private sidecar notepad (chmod 600), and optionally set up
local Ed25519 SSH commit signing. Nothing leaves this machine."

    if ! command -v git >/dev/null 2>&1; then
        printf "\n[ERROR] 'git' is not installed. Install Git first and re-run.\n"
        printf "Press Enter to return..."
        read -r _
        return
    fi

    CUR_NAME=$(git config --global user.name 2>/dev/null || printf "")
    CUR_MAIL=$(git config --global user.email 2>/dev/null || printf "")

    printf "\nStep 1/4: Identity\n"
    printf "  Full Name [%s]: " "${CUR_NAME:-Your Name}"
    read -r IN_NAME
    GIT_NAME="${IN_NAME:-$CUR_NAME}"

    printf "  Work/Personal Email [%s]: " "${CUR_MAIL:-you@example.com}"
    read -r IN_MAIL
    GIT_MAIL="${IN_MAIL:-$CUR_MAIL}"

    printf "  Editor [nano]: "
    read -r IN_ED
    GIT_ED="${IN_ED:-nano}"

    if [ -z "$GIT_NAME" ] || [ -z "$GIT_MAIL" ]; then
        printf "\n[ABORTED] Name and email are required. Zero files were changed.\n"
        printf "Press Enter to return..."
        read -r _
        return
    fi

    printf "\nStep 2/4: Atomic Backup & Global .gitignore\n"
    backup_file "$HOME/.gitconfig"
    backup_file "$GITIGNORE_GLOBAL"

    cat <<'EOF' > "$GITIGNORE_GLOBAL"
# Ronin Logic — Global .gitignore (Production Safety Baseline)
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
id_ed25519
id_ed25519.*
id_rsa
id_rsa.*
allowed_signers
.DS_Store
Thumbs.db
desktop.ini
*.swp
*.swo
*~
.vscode/
.idea/
EOF

    git config --global core.excludesFile "$GITIGNORE_GLOBAL"
    git config --global user.name "$GIT_NAME"
    git config --global user.email "$GIT_MAIL"
    git config --global core.editor "$GIT_ED"
    git config --global init.defaultBranch main
    git config --global pull.rebase false
    printf "  -> Global .gitignore and core Git config wired.\n"

    printf "\nStep 3/4: Private Sidecar Notepad (Owner-Only)\n"
    mkdir -p "$SIDECAR_DIR"
    chmod 700 "$SIDECAR_DIR"
    if [ ! -f "$SIDECAR_FILE" ]; then
        cat <<EOF > "$SIDECAR_FILE"
# PRIVATE SIDECAR — Ronin Logic Local Notepad
# Created: $(date +"%Y-%m-%d %H:%M:%S")
# Permissions: 600 (Owner Read/Write Only) | Ignored by Git

## System Identity
- User: $GIT_NAME
- Email: $GIT_MAIL
- Editor: $GIT_ED
- SSH Key: $SSH_KEY

## Private Notes (Never Commit or Share)
- [ ] Host aliases / internal URLs
- [ ] Local project paths
- [ ] Recovery reference notes
EOF
        chmod 600 "$SIDECAR_FILE"
        printf "  -> Created private sidecar: %s\n" "$SIDECAR_FILE"
    else
        chmod 600 "$SIDECAR_FILE"
        printf "  -> Preserved existing private sidecar: %s\n" "$SIDECAR_FILE"
    fi

    printf "\nStep 4/4: Ed25519 SSH Key & Commit Signing\n"
    mkdir -p "$SSH_DIR"
    chmod 700 "$SSH_DIR"
    if [ ! -f "$SSH_KEY" ]; then
        printf "  Generate local Ed25519 key pair now? [y/N]: "
        read -r GEN
        case "$GEN" in
            [yY]|[yY][eE][sS])
                ssh-keygen -t ed25519 -C "$GIT_MAIL" -f "$SSH_KEY"
                ;;
            *)
                printf "  -> Skipped key generation.\n"
                ;;
        esac
    else
        printf "  -> Existing Ed25519 key kept intact: %s\n" "$SSH_KEY"
    fi

    if [ -f "$SSH_KEY.pub" ]; then
        PUB=$(cat "$SSH_KEY.pub")
        touch "$ALLOWED_SIGNERS"
        grep -Fq "$PUB" "$ALLOWED_SIGNERS" || printf "%s namespaces=\"git\" %s\n" "$GIT_MAIL" "$PUB" >> "$ALLOWED_SIGNERS"
        chmod 644 "$ALLOWED_SIGNERS"

        git config --global gpg.format ssh
        git config --global user.signingkey "$SSH_KEY.pub"
        git config --global commit.gpgsign true
        git config --global gpg.ssh.allowedSignersFile "$ALLOWED_SIGNERS"
        printf "  -> SSH commit signing enabled.\n"
    fi

    printf "\n[SUCCESS] Onboarding complete. Press Enter to return..."
    read -r _
}

verify_system() {
    clear_screen
    draw_status_box
    printf "\nRunning ignore-gate test on PRIVATE_SIDECAR.local.md:\n"
    if git check-ignore -q "$SIDECAR_FILE" 2>/dev/null; then
        printf "  [PASS] Git refuses to track your private sidecar.\n"
    else
        printf "  [WARN] Not inside a Git repo or global ignore not yet set.\n"
    fi
    if [ -f "$SSH_KEY.pub" ]; then
        printf "\nPublic Key (safe for GitHub/GitLab):\n  %s\n" "$(cat "$SSH_KEY.pub")"
    fi
    printf "\nPress Enter to return..."
    read -r _
}

open_sidecar() {
    if [ ! -f "$SIDECAR_FILE" ]; then
        printf "\n[INFO] Private sidecar not created yet. Run option [1] first.\n"
        printf "Press Enter to return..."
        read -r _
        return
    fi
    ED=$(git config --global core.editor 2>/dev/null || printf "nano")
    "$ED" "$SIDECAR_FILE"
}

show_cli_cheat() {
    clear_screen
    draw_box "LIVE CLI QUICK-REFERENCE" \
"git status              Check working tree & staged files
git add <file>          Stage changes for commit
git commit -S -m \"msg\"  Create signed commit
git pull --ff-only      Safe fast-forward pull (no surprise merges)
git switch -c <branch>  Create and switch to a new branch
git log --oneline -n 10 Compact visual commit history
git check-ignore -v <f> Prove a private file is blocked by .gitignore"
    printf "\nPress Enter to return..."
    read -r _
}

# --- Main Loop (Live Terminal Dashboard) ---
while true; do
    clear_screen
    draw_status_box
    printf "\n"
    draw_menu_box
    draw_legend
    printf "\n%sronin-logic>%s " "$C_KEY" "$C_RESET"
    read -r CHOICE
    case "$CHOICE" in
        1) run_onboarding ;;
        2) verify_system ;;
        3) open_sidecar ;;
        4) show_cli_cheat ;;
        r|R) rollback_latest ;;
        q|Q) printf "\nExiting Ronin Logic Onboard. Stay sovereign.\n"; exit 0 ;;
        *) printf "\nInvalid option. Press Enter to retry..."; read -r _ ;;
    esac
done
