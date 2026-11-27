#!/usr/bin/env python3
"""
Autonomous Telegram Gateway Bridge for Shahin Karimov
Connects your Telegram directly to this local workstation agent loop.
Requires ZERO paid AI APIs: uses Telegram's free Bot API.
"""

import os
import sys
import time
import json
import requests
from pathlib import Path

CONFIG_DIR = Path(r"C:\Users\shahin.karimov\.gemini\config")
ENV_FILE = CONFIG_DIR / "telegram_bot.env"
INBOX_FILE = CONFIG_DIR / "telegram_inbox.jsonl"
SYSTEM_MEMORY = CONFIG_DIR / "SYSTEM_MEMORY.md"

def load_env():
    env_vars = {}
    if ENV_FILE.exists():
        with open(ENV_FILE, "r", encoding="utf-8") as f:
            for line in f:
                line = line.strip()
                if line and not line.startswith("#") and "=" in line:
                    k, v = line.split("=", 1)
                    env_vars[k.strip()] = v.strip()
    return env_vars

def send_telegram_message(token, chat_id, text):
    url = f"https://api.telegram.org/bot{token}/sendMessage"
    payload = {
        "chat_id": chat_id,
        "text": text,
        "parse_mode": "HTML"
    }
    try:
        requests.post(url, json=payload, timeout=10)
    except Exception as e:
        print(f"[Error] send_telegram_message: {e}")

def send_telegram_photo(token, chat_id, photo_path, caption=None):
    url = f"https://api.telegram.org/bot{token}/sendPhoto"
    data = {"chat_id": chat_id}
    if caption:
        data["caption"] = caption
    try:
        with open(photo_path, "rb") as f:
            files = {"photo": f}
            requests.post(url, data=data, files=files, timeout=30)
    except Exception as e:
        print(f"[Error] send_telegram_photo: {e}")

def get_workstation_status():
    status_text = "<b>💻 Şahin Kərimov İş Stansiyası Statusu:</b>\n\n"
    status_text += "• <b>Core 24 Qoruyucuları:</b> Aktiv (Always-Active)\n"
    status_text += "• <b>MCP Serverlər:</b> Memory, Playwright, Filesystem, Firebase\n"
    status_text += "• <b>Rejim:</b> 100% Avtonom (Zero-Terminal)\n\n"
    
    # Check latest commit in claude-skills
    try:
        res = os.popen(r"git -C C:\Users\shahin.karimov\claude-skills log -1 --oneline").read().strip()
        status_text += f"• <b>Son Git Commit:</b> <code>{res}</code>\n"
    except Exception:
        pass

    return status_text

def capture_screenshot(url, output_path):
    # Uses npx playwright to take a headless screenshot
    cmd = f'npx -y playwright screenshot "{url}" "{output_path}" --wait-for-timeout=3000'
    os.system(cmd)
    return os.path.exists(output_path)

def start_polling():
    env = load_env()
    token = env.get("TELEGRAM_BOT_TOKEN")
    allowed_id = env.get("TELEGRAM_ALLOWED_USER_ID")

    if not token or "YOUR_TELEGRAM" in token:
        print("Bot tokeni qeyd edilməyib. Zəhmət olmasa telegram_bot.env faylını doldurun.")
        return

    print("[*] Telegram Gateway başladıldı. Əmrlər gözlənilir...")
    offset = 0

    while True:
        try:
            url = f"https://api.telegram.org/bot{token}/getUpdates?offset={offset}&timeout=20"
            r = requests.get(url, timeout=25)
            if r.status_code != 200:
                time.sleep(3)
                continue

            data = r.json()
            for update in data.get("result", []):
                offset = update["update_id"] + 1
                msg = update.get("message")
                if not msg:
                    continue

                chat_id = msg["chat"]["id"]
                user_id = str(msg.get("from", {}).get("id", ""))
                text = msg.get("text", "").strip()

                # Təhlükəsizlik yoxlanışı (Yalnız Şahin Kərimov idarə edə bilər)
                if allowed_id and allowed_id != "YOUR_TELEGRAM_USER_ID_HERE" and user_id != allowed_id:
                    send_telegram_message(token, chat_id, "⚠️ Bu bota yalnız səlahiyyətli mühəndis daxil ola bilər.")
                    continue

                print(f"[Telegram] Gələn mesaj: {text}")

                if text == "/start":
                    welcome = (
                        "<b>👋 Salam Şahin bəy!</b>\n\n"
                        "Mən sizin kompüterinizdəki <b>Avtonom Agent Gateway</b>-əm.\n"
                        "Komandalar:\n"
                        "• /status — Kompüterin və alətlərin cari vəziyyəti\n"
                        "• /screenshot &lt;url&gt; — Saytın brauzer görüntüsünü çəkib göndər\n"
                        "• İstənilən digər mətni yazsanız, o birbaşa agentin tapşırıq növbəsinə əlavə olunur."
                    )
                    send_telegram_message(token, chat_id, welcome)

                elif text == "/status":
                    send_telegram_message(token, chat_id, get_workstation_status())

                elif text.startswith("/screenshot"):
                    parts = text.split(maxsplit=1)
                    if len(parts) < 2:
                        send_telegram_message(token, chat_id, "İstifadə: <code>/screenshot https://example.com</code>")
                    else:
                        target_url = parts[1]
                        send_telegram_message(token, chat_id, f"🌐 <code>{target_url}</code> açılır və şəkil çəkilir...")
                        shot_path = str(CONFIG_DIR / "telegram_shot.png")
                        if capture_screenshot(target_url, shot_path):
                            send_telegram_photo(token, chat_id, shot_path, caption=f"📸 Screenshot: {target_url}")
                        else:
                            send_telegram_message(token, chat_id, "❌ Şəkil çəkilərkən xəta baş verdi.")

                else:
                    # Mətni agent inbox-a əlavə et
                    inbox_entry = {
                        "timestamp": time.strftime("%Y-%m-%d %H:%M:%S"),
                        "from_id": user_id,
                        "text": text
                    }
                    with open(INBOX_FILE, "a", encoding="utf-8") as f:
                        f.write(json.dumps(inbox_entry, ensure_ascii=False) + "\n")

                    send_telegram_message(
                        token, chat_id, 
                        f"✅ <b>Tapşırıq qəbul edildi və növbəyə alındı:</b>\n\n<i>{text}</i>"
                    )

        except requests.exceptions.RequestException:
            time.sleep(2)
        except Exception as e:
            print(f"[Xəta] Loop: {e}")
            time.sleep(2)

if __name__ == "__main__":
    start_polling()
