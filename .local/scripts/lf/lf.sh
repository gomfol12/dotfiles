#!/bin/sh
set -e

if [ -n "$DISPLAY" ]; then
    if [ "$TERM" = "xterm-kitty" ]; then
        preview_state_dir="$(mktemp -d /tmp/lf-preview.XXXXXXXX)"
        export LF_PREVIEW_STATE_DIR="$preview_state_dir"

        # disable LFs cell negotiation to avoid weird characters printed on screen
        export TCELL_NEGOTIATE=disable
    else
        if ! command -v ueberzug >/dev/null; then
            printf "ueberzug not found\n"
            exit 1
        fi

        export FIFO_UEBERZUG="${TMPDIR:-/tmp}/lf-ueberzug-$$"

        cleanup()
        {
            exec 3>&-
            rm "$FIFO_UEBERZUG"
        }

        mkfifo "$FIFO_UEBERZUG"
        ueberzug layer -s <"$FIFO_UEBERZUG" &
        exec 3>"$FIFO_UEBERZUG"
        trap cleanup EXIT
    fi

    if ! [ -d "$HOME/.cache/lf" ]; then
        mkdir -p "$HOME/.cache/lf"
    fi

    if lf "$@" 3>&-; then
        status=0
    else
        status=$?
    fi

    if [ "$TERM" = "xterm-kitty" ]; then
        : >"$LF_PREVIEW_STATE_DIR/quit"
        exec 9>"$LF_PREVIEW_STATE_DIR/lock"
        flock -x 9
    fi
    ~/.local/scripts/lf/clear_img.sh
    if [ "$TERM" = "xterm-kitty" ]; then
        closed_state_dir="$LF_PREVIEW_STATE_DIR.closed"
        mv -- "$LF_PREVIEW_STATE_DIR" "$closed_state_dir"
        rm -f -- "$closed_state_dir/lock" "$closed_state_dir/quit"
        rmdir -- "$closed_state_dir"
    fi
else
    if lf "$@"; then
        status=0
    else
        status=$?
    fi
fi

exit "$status"
