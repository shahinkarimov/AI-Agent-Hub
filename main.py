import sys
import os
import time
import threading
import urllib.request
from pathlib import Path

# Add project root to path
PROJECT_DIR = Path(__file__).resolve().parent
sys.path.insert(0, str(PROJECT_DIR))

# Load .env
dotenv_path = Path("C:/Users/shahin.karimov/.env")
if dotenv_path.exists():
    from dotenv import load_dotenv
    load_dotenv(dotenv_path=dotenv_path)

import uvicorn
import webview
from app import app

HOST = "127.0.0.1"
PORT = 8765
URL = f"http://{HOST}:{PORT}"

def start_server():
    config = uvicorn.Config(
        app=app,
        host=HOST,
        port=PORT,
        log_level="error",
        access_log=False
    )
    server = uvicorn.Server(config)
    server.run()

def wait_for_server(timeout=10.0):
    start = time.time()
    while time.time() - start < timeout:
        try:
            with urllib.request.urlopen(f"{URL}/api/status", timeout=1) as response:
                if response.status == 200:
                    return True
        except Exception:
            time.sleep(0.2)
    return False

def main():
    # Start server in background daemon thread
    server_thread = threading.Thread(target=start_server, daemon=True)
    server_thread.start()

    # Wait for server to be responsive
    if not wait_for_server():
        print("Xəta: Daxili server başladıla bilmədi.")
        sys.exit(1)

    # Launch native desktop webview with browser fallback
    try:
        window = webview.create_window(
            title="AI Agent Hub · Autonomous Control Center",
            url=URL,
            width=1280,
            height=860,
            min_size=(960, 600),
            background_color="#09090b"
        )
        webview.start(private_mode=False)
    except Exception as e:
        print(f"Webview xətası ({e}), standart brauzer ilə açılır...")
        import webbrowser
        webbrowser.open(URL)
        server_thread.join()

if __name__ == "__main__":
    main()
