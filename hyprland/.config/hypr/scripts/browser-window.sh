#!/bin/bash
# Spread restored Zen windows: first -> workspace 1, second -> workspace 7.
# Hyprland uses the Lua config, so dispatch takes hl.dsp.* syntax.

zen_windows() {
    hyprctl clients -j | jq -r '.[] | select(.class=="zen") | .address'
}

move_silent() { # <workspace> <address>
    hyprctl dispatch "hl.dsp.window.move({ workspace = \"$1\", follow = false, window = \"address:$2\" })" >/dev/null
}

# Wait (up to ~15s) until Zen has restored its windows and the count settles.
prev=-1
stable=0
for _ in $(seq 30); do
    sleep 0.5
    count=$(zen_windows | wc -l)
    if [ "$count" -gt 0 ] && [ "$count" -eq "$prev" ]; then
        stable=$((stable + 1))
        [ "$stable" -ge 3 ] && break
    else
        stable=0
    fi
    prev=$count
done

mapfile -t windows < <(zen_windows)

[ ${#windows[@]} -ge 1 ] && move_silent 1 "${windows[0]}"
[ ${#windows[@]} -ge 2 ] && move_silent 7 "${windows[1]}"
