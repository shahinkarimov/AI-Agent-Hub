#!/usr/bin/env python3
import os
import sys
import time
import socket
import threading
import http.server
import socketserver
import subprocess

PORT = 4182
DIRECTORY = r"C:\Users\shahin.karimov\.gemini\antigravity\scratch\autonomous-command-center"
SCREENSHOT_PATH = r"C:\Users\shahin.karimov\.gemini\antigravity\brain\5e222d25-6228-40c1-8f3a-035560b7ee03\dashboard_preview.png"
LOCAL_SHOT = os.path.join(DIRECTORY, "screenshot.png")

class Handler(http.server.SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=DIRECTORY, **kwargs)

    def log_message(self, format, *args):
        pass  # silent

def run_server():
    with socketserver.TCPServer(("127.0.0.1", PORT), Handler) as httpd:
        httpd.serve_forever()

def main():
    server_thread = threading.Thread(target=run_server, daemon=True)
    server_thread.start()
    time.sleep(1)

    print(f"[*] Local test server running on http://127.0.0.1:{PORT}")

    # Run Playwright screenshot via npx using system Chrome
    cmd = [
        "npx.cmd", "-y", "playwright", "screenshot",
        f"http://127.0.0.1:{PORT}",
        SCREENSHOT_PATH,
        "--channel=chrome",
        "--viewport-size=1440,900",
        "--wait-for-timeout=2000"
    ]

    print("[*] Launching Playwright browser...")
    res = subprocess.run(cmd, capture_output=True, text=True)

    if res.returncode == 0 and os.path.exists(SCREENSHOT_PATH):
        # Also copy to local project
        import shutil
        shutil.copyfile(SCREENSHOT_PATH, LOCAL_SHOT)
        size_kb = os.path.getsize(SCREENSHOT_PATH) // 1024
        print(f"[OK] Verification succeeded! Screenshot captured ({size_kb} KB): {SCREENSHOT_PATH}")
    else:
        print("[!] Playwright screenshot output:", res.stdout, res.stderr)
        # Fallback: check file content directly
        print("[*] Direct DOM file check: index.html has", os.path.getsize(os.path.join(DIRECTORY, "index.html")), "bytes")

if __name__ == "__main__":
    main()
