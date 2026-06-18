#!/usr/bin/env python3
import os
import sys
import json
import time
import socket
import datetime
import subprocess
import urllib.request
from pathlib import Path

CACHE_DIR = Path(os.path.expanduser("~/.cache/themed"))
CONFIG_DIR = Path(os.path.expanduser("~/.config/themed"))
STATE_FILE = CACHE_DIR / "state.json"
SOCKET_FILE = CACHE_DIR / "daemon.sock"

# Default state
state = {
    "mode": "auto",       # light, dark, auto, manual
    "current": "dark",    # light, dark
    "manual_light": "07:00",
    "manual_dark": "21:00",
    "sunset": "19:00",
    "sunrise": "06:00"
}

def save_state():
    CACHE_DIR.mkdir(parents=True, exist_ok=True)
    with open(STATE_FILE, "w") as f:
        json.dump(state, f, indent=4)
    # Signal waybar (SIGRTMIN+8 -> 42)
    subprocess.run(["pkill", "-RTMIN+8", "waybar"], stderr=subprocess.DEVNULL)

def load_state():
    global state
    if STATE_FILE.exists():
        try:
            with open(STATE_FILE, "r") as f:
                state.update(json.load(f))
        except Exception:
            pass

def run_hooks(theme):
    hook_dir = CONFIG_DIR / "hooks.d"
    if not hook_dir.exists():
        return
    for hook in sorted(hook_dir.glob("*.sh")):
        if os.access(hook, os.X_OK):
            subprocess.Popen([str(hook), theme], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)

def set_theme(theme):
    if state["current"] != theme:
        state["current"] = theme
        run_hooks(theme)
        save_state()

def update_auto_times():
    # Hardcoded to Kyiv. Change coordinates dynamically if needed.
    url = "https://api.open-meteo.com/v1/forecast?latitude=50.45&longitude=30.52&daily=sunrise,sunset&timezone=auto&forecast_days=1"
    try:
        with urllib.request.urlopen(url, timeout=5) as response:
            data = json.loads(response.read().decode())
            # Extract time string "HH:MM"
            state["sunrise"] = data["daily"]["sunrise"][0].split("T")[1]
            state["sunset"] = data["daily"]["sunset"][0].split("T")[1]
    except Exception:
        pass # Fallback to existing cache if offline

def evaluate_policy():
    now_str = datetime.datetime.now().strftime("%H:%M")
    
    if state["mode"] == "light":
        set_theme("light")
    elif state["mode"] == "dark":
        set_theme("dark")
    elif state["mode"] == "manual":
        if state["manual_light"] <= now_str < state["manual_dark"]:
            set_theme("light")
        else:
            set_theme("dark")
    elif state["mode"] == "auto":
        # Parse sunset and subtract 1 hour
        sunset_dt = datetime.datetime.strptime(state["sunset"], "%H:%M")
        dark_trigger_dt = sunset_dt - datetime.timedelta(hours=1)
        dark_trigger = dark_trigger_dt.strftime("%H:%M")
        
        if state["sunrise"] <= now_str < dark_trigger:
            set_theme("light")
        else:
            set_theme("dark")

def handle_ipc(msg):
    try:
        cmd = json.loads(msg)
        if "action" in cmd:
            if cmd["action"] == "toggle":
                modes = ["light", "dark", "auto", "manual"]
                state["mode"] = modes[(modes.index(state["mode"]) + 1) % len(modes)]
            elif cmd["action"] == "set_mode":
                state["mode"] = cmd["value"]
            elif cmd["action"] == "set_manual":
                state["manual_light"] = cmd["light"]
                state["manual_dark"] = cmd["dark"]
        evaluate_policy()
        save_state()
        return json.dumps({"status": "ok"})
    except Exception as e:
        return json.dumps({"status": "error", "message": str(e)})

def server_loop():
    if SOCKET_FILE.exists():
        SOCKET_FILE.unlink()
    
    server = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
    server.bind(str(SOCKET_FILE))
    server.listen(5)
    server.setblocking(False)
    
    last_tick = 0
    last_api_fetch = 0
    
    while True:
        now = time.time()
        # Evaluate rules every 30 seconds
        if now - last_tick > 30:
            evaluate_policy()
            last_tick = now
        
        # Fetch sunset daily
        if now - last_api_fetch > 86400 or state["mode"] == "auto" and last_api_fetch == 0:
            update_auto_times()
            last_api_fetch = now
            
        try:
            conn, _ = server.accept()
            msg = conn.recv(1024).decode()
            if msg:
                response = handle_ipc(msg)
                conn.sendall(response.encode())
            conn.close()
        except BlockingIOError:
            time.sleep(0.5)

if __name__ == "__main__":
    load_state()
    evaluate_policy()
    save_state()
    try:
        server_loop()
    except KeyboardInterrupt:
        if SOCKET_FILE.exists():
            SOCKET_FILE.unlink()