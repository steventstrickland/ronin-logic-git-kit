#!/bin/sh
# Forge Ronin Studio — Repo-Scoped Cartridge Manual Generator
# Mirrors only this repo's FLOW/, LEGAL/, commands, and commit trail.
set -eu

SCRIPT_PATH="$0"
if [ -L "$SCRIPT_PATH" ]; then
    RESOLVED=$(readlink -f "$SCRIPT_PATH" 2>/dev/null || true)
    [ -n "$RESOLVED" ] && SCRIPT_PATH="$RESOLVED"
fi
REPO_DIR="${RONIN_KIT_DIR:-$(CDPATH= cd -- "$(dirname -- "$SCRIPT_PATH")" && pwd)}"
OUT_HTML="${RONIN_MANUAL_HTML:-$REPO_DIR/MANUAL.html}"
MODE="both"

while [ "$#" -gt 0 ]; do
    case "$1" in
        --cli|--html|--both)
            MODE="${1#--}"
            ;;
        --out)
            shift
            OUT_HTML="${1:?--out requires a path}"
            ;;
        *)
            printf "Unknown flag: %s\n" "$1" >&2
            exit 2
            ;;
    esac
    shift
done

cd "$REPO_DIR"
REPO_NAME=$(basename "$REPO_DIR")
BRANCH=$(git rev-parse --abbrev-ref HEAD 2>/dev/null || printf "detached")
HEAD_SHORT=$(git rev-parse --short HEAD 2>/dev/null || printf "none")
DIRTY=$(git status --porcelain 2>/dev/null | wc -l | tr -d ' ')
LOG_LINES=$(git log --graph --oneline --decorate -n 12 2>/dev/null || printf "No commits yet")

collect_doc_files() {
    SUBDIR="$1"
    if [ -d "$REPO_DIR/$SUBDIR" ]; then
        find "$REPO_DIR/$SUBDIR" -type f | sort
    fi
}

collect_commands() {
    BIN_DIR="$HOME/.local/bin"
    for script in "$REPO_DIR"/ronin-*.sh; do
        [ -f "$script" ] || continue
        base=$(basename "$script")
        cmd=${base%.sh}
        link_status="not linked"
        if [ -L "$BIN_DIR/$cmd" ]; then
            target=$(readlink "$BIN_DIR/$cmd" 2>/dev/null || true)
            if [ "$target" = "$script" ]; then
                link_status="linked -> ~${BIN_DIR#"$HOME"}/$cmd"
            else
                link_status="symlinked elsewhere ($target)"
            fi
        fi
        printf "%-18s %s (%s)\n" "$cmd" "$base" "$link_status"
    done
}

FLOW_FILES=$(collect_doc_files "FLOW")
LEGAL_FILES=$(collect_doc_files "LEGAL")
CMD_LIST=$(collect_commands)

render_doc_excerpts() {
    SUBDIR="$1"
    FILES=$(collect_doc_files "$SUBDIR")
    if [ -z "$FILES" ]; then
        printf "None in %s/\n" "$SUBDIR"
        return 0
    fi
    printf '%s\n' "$FILES" | while IFS= read -r file; do
        rel=${file#"$REPO_DIR/"}
        printf -- "--- %s ---\n" "$rel"
        sed -n '1,20p' "$file"
        printf "\n"
    done
}

FLOW_EXCERPTS=$(render_doc_excerpts "FLOW")
LEGAL_EXCERPTS=$(render_doc_excerpts "LEGAL")

html_escape() {
    printf '%s' "$1" | sed -e 's/&/\&amp;/g' -e 's/</\&lt;/g' -e 's/>/\&gt;/g'
}

print_cli() {
    printf "+====================================================================+\n"
    printf "| %s // MANUAL  [%s @ %s | dirty:%s] |\n" "$REPO_NAME" "$BRANCH" "$HEAD_SHORT" "$DIRTY"
    printf "+====================================================================+\n"
    printf "\nCOMMANDS (THIS REPO)\n%s\n" "${CMD_LIST:-None found}"
    printf "\nFLOW BOOKLET\n%s\n" "$FLOW_EXCERPTS"
    printf "LEGAL SPEC\n%s\n" "$LEGAL_EXCERPTS"
    printf "COMMIT TRAIL\n%s\n" "$LOG_LINES"
}

write_html() {
    ESC_REPO=$(html_escape "$REPO_NAME")
    ESC_BRANCH=$(html_escape "$BRANCH")
    ESC_HEAD=$(html_escape "$HEAD_SHORT")
    ESC_DIRTY=$(html_escape "$DIRTY")
    ESC_CMD=$(html_escape "${CMD_LIST:-None found}")
    ESC_FLOW=$(html_escape "$FLOW_EXCERPTS")
    ESC_LEGAL=$(html_escape "$LEGAL_EXCERPTS")
    ESC_LOG=$(html_escape "$LOG_LINES")

    cat <<EOF > "$OUT_HTML"
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<title>$ESC_REPO — Manual</title>
<style>
  body { background:#090b0d; color:#e6edf3; font-family:ui-monospace,SFMono-Regular,Menlo,monospace; margin:0; padding:24px; }
  .wrap { max-width:920px; margin:0 auto; }
  h1 { color:#d8ff14; font-size:20px; margin:0 0 6px; }
  .meta { color:#8b949e; font-size:12px; margin-bottom:20px; }
  h2 { color:#3fb950; font-size:13px; text-transform:uppercase; margin:20px 0 8px; }
  pre { background:#11151a; border:1px solid #262e38; border-radius:6px; padding:14px; overflow:auto; font-size:12.5px; line-height:1.45; }
</style>
</head>
<body>
<div class="wrap">
  <h1>$ESC_REPO // MANUAL</h1>
  <div class="meta">branch: $ESC_BRANCH · head: $ESC_HEAD · dirty: $ESC_DIRTY</div>
  <h2>Commands</h2>
  <pre>$ESC_CMD</pre>
  <h2>FLOW</h2>
  <pre>$ESC_FLOW</pre>
  <h2>LEGAL</h2>
  <pre>$ESC_LEGAL</pre>
  <h2>Commit Trail</h2>
  <pre>$ESC_LOG</pre>
</div>
</body>
</html>
EOF
}

case "$MODE" in
    cli)
        print_cli
        ;;
    html)
        write_html
        printf "Wrote %s\n" "$OUT_HTML"
        ;;
    both)
        print_cli
        write_html
        if command -v google-chrome >/dev/null 2>&1; then
            google-chrome "$OUT_HTML" >/dev/null 2>&1 &
        elif command -v xdg-open >/dev/null 2>&1; then
            xdg-open "$OUT_HTML" >/dev/null 2>&1 &
        fi
        printf "\nUpdated %s\n" "$OUT_HTML"
        ;;
esac
