#!/usr/bin/env python3
"""Clock for waybar's centre box.

Idle:     10:41:05  -  Friday, 18
Playing:  󰎆 Song title

Playback changes are picked up instantly via `playerctl --follow`. When music
stops, the title is held for HOLD seconds so the switch back to the date lines
up with the cava modules hiding (their "sleep_timer" in the waybar config).
"""
import json
import subprocess
import sys
import threading
import time
from datetime import datetime
from html import escape
from zoneinfo import ZoneInfo

TZ = ZoneInfo("Asia/Kolkata")
TITLE_LEN = int(sys.argv[1]) if len(sys.argv) > 1 else 35  # max title characters
TITLE_COLOR = "#babbf1"
HOLD = 1.0  # keep in step with cava "sleep_timer"

state = {"playing": False, "title": "", "artist": "", "stopped_at": 0.0}
lock = threading.Lock()
changed = threading.Event()


def follow_player():
    """Track playback status from playerctl's event stream."""
    while True:
        try:
            proc = subprocess.Popen(
                ["playerctl", "--follow", "metadata", "--format",
                 "{{status}}\t{{title}}\t{{artist}}"],
                stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, text=True,
            )
            for line in proc.stdout:
                status, _, rest = line.rstrip("\n").partition("\t")
                title, _, artist = rest.partition("\t")
                with lock:
                    was_playing = state["playing"]
                    state["playing"] = status == "Playing"
                    if state["playing"]:
                        state["title"], state["artist"] = title, artist
                    elif was_playing:
                        state["stopped_at"] = time.monotonic()
                changed.set()
        except Exception:
            pass
        time.sleep(2)  # playerctl exited (e.g. not installed); retry


def render():
    now = datetime.now(TZ)
    with lock:
        show_track = state["title"] and (
            state["playing"] or time.monotonic() - state["stopped_at"] < HOLD
        )
        title, artist = state["title"], state["artist"]
    if show_track:
        short = title if len(title) <= TITLE_LEN else title[: TITLE_LEN - 1] + "…"
        text = f"<span color='{TITLE_COLOR}' weight='500'>󰎆 {escape(short)}</span>"
        tooltip = escape(f"{title} - {artist}" if artist else title)
        cls = "playing"
    else:
        text = f"{now:%H:%M:%S}  -  {now:%A, %d}"
        tooltip, cls = "", "idle"
    print(json.dumps({"text": text, "tooltip": tooltip, "class": cls}), flush=True)


def main():
    threading.Thread(target=follow_player, daemon=True).start()
    while True:
        render()
        # wake on the next second, or right away when playback changes
        wait = 1 - (time.time() % 1)
        with lock:
            if not state["playing"] and state["stopped_at"]:
                left = HOLD - (time.monotonic() - state["stopped_at"])
                if 0 < left < wait:
                    wait = left + 0.01  # re-render exactly when the hold ends
        changed.wait(wait)
        changed.clear()


if __name__ == "__main__":
    try:
        main()
    except (BrokenPipeError, KeyboardInterrupt):
        sys.exit(0)
