import os
import sys
import asyncio
import subprocess
import threading
import queue
import json
from pathlib import Path
from typing import Optional
from fastapi import FastAPI, BackgroundTasks, Request
from fastapi.responses import HTMLResponse, StreamingResponse, JSONResponse
from fastapi.staticfiles import StaticFiles
from fastapi.templating import Jinja2Templates
from pydantic import BaseModel

# Load .env
dotenv_path = Path("C:/Users/shahin.karimov/.env")
if dotenv_path.exists():
    from dotenv import load_dotenv
    load_dotenv(dotenv_path=dotenv_path)

app = FastAPI(title="AI Agent Hub")

BASE_DIR = Path("C:/Users/shahin.karimov/AI-Agent-Hub")
templates = Jinja2Templates(directory=str(BASE_DIR / "templates"))
app.mount("/static", StaticFiles(directory=str(BASE_DIR / "static")), name="static")

# Shared state
class AgentManager:
    def __init__(self):
        self.active_agent: Optional[str] = None
        self.active_process: Optional[subprocess.Popen] = None
        self.active_task: Optional[asyncio.Task] = None
        self.log_queue = queue.Queue()
        self.is_running = False
        self.browser_instance = None

    def log(self, message: str, level: str = "info"):
        data = json.dumps({"msg": message, "level": level})
        self.log_queue.put(data)

    def stop_current(self):
        self.log("🛑 Dayandırma əmri göndərildi...", "warning")
        if self.active_process and self.active_process.poll() is None:
            try:
                self.active_process.terminate()
                self.active_process.wait(timeout=3)
            except Exception:
                self.active_process.kill()
            self.active_process = None

        if self.browser_instance:
            try:
                loop = asyncio.new_event_loop()
                loop.run_until_complete(self.browser_instance.kill())
                loop.close()
            except Exception:
                pass
            self.browser_instance = None

        self.is_running = False
        self.active_agent = None
        self.log("✅ Agent dayandırıldı.", "success")

manager = AgentManager()

@app.get("/", response_class=HTMLResponse)
async def get_index(request: Request):
    return templates.TemplateResponse(request=request, name="index.html")

@app.get("/api/status")
async def get_status():
    api_key = os.environ.get("GEMINI_API_KEY") or os.environ.get("GOOGLE_API_KEY")
    skills_dir = Path("C:/Users/shahin.karimov/.gemini/config/skills")
    skills_count = len([p for p in skills_dir.iterdir() if p.is_dir() and (p / "SKILL.md").exists()]) if skills_dir.exists() else 0
    return {
        "api_key_configured": bool(api_key),
        "is_running": manager.is_running,
        "active_agent": manager.active_agent,
        "total_skills": skills_count,
        "tools": {
            "browser_use": True,
            "ufo": Path("C:/Users/shahin.karimov/UFO").exists(),
            "composio": True,
            "harvester": True
        }
    }

@app.get("/api/logs/stream")
async def stream_logs():
    async def event_generator():
        while True:
            try:
                data = manager.log_queue.get_nowait()
                yield f"data: {data}\n\n"
            except queue.Empty:
                await asyncio.sleep(0.1)
    return StreamingResponse(event_generator(), media_type="text/event-stream")

@app.post("/api/logs/clear")
async def clear_logs():
    while not manager.log_queue.empty():
        manager.log_queue.get()
    return {"status": "cleared"}

# ----------------- Browser-Use -----------------
class BrowserUseRequest(BaseModel):
    task: str
    max_steps: int = 10
    headless: bool = False

@app.post("/api/browser-use/start")
async def start_browser_use(payload: BrowserUseRequest, background_tasks: BackgroundTasks):
    if manager.is_running:
        return JSONResponse(status_code=400, content={"error": "Artıq başqa bir agent icra olunur!"})

    api_key = os.environ.get("GEMINI_API_KEY") or os.environ.get("GOOGLE_API_KEY")
    if not api_key:
        return JSONResponse(status_code=400, content={"error": "GEMINI_API_KEY təyin edilməyib!"})

    manager.is_running = True
    manager.active_agent = "browser-use"
    manager.log(f"🚀 Browser-Use başladılır: '{payload.task}'", "info")
    manager.log(f"⚙️ Model: Gemini 2.5 Flash | Maksimum addım: {payload.max_steps} | Headless: {payload.headless}", "info")

    def run_browser_thread():
        loop = asyncio.new_event_loop()
        asyncio.set_event_loop(loop)
        try:
            from langchain_google_genai import ChatGoogleGenerativeAI
            from browser_use import Agent, Browser

            llm = ChatGoogleGenerativeAI(model="gemini-2.5-flash", api_key=api_key)
            browser = Browser(headless=payload.headless)
            manager.browser_instance = browser

            agent = Agent(
                task=payload.task,
                llm=llm,
                browser=browser
            )

            manager.log("🌐 Brauzer açılır və agent tapşırığı icra etməyə başlayır...", "info")
            
            async def run_agent():
                result = await agent.run(max_steps=payload.max_steps)
                manager.log(f"🎯 Nəticə: {result}", "success")

            loop.run_until_complete(run_agent())
        except Exception as e:
            manager.log(f"❌ Xəta baş verdi: {str(e)}", "error")
        finally:
            manager.is_running = False
            manager.active_agent = None
            manager.log("🏁 Browser-Use tapşırığı tamamladı.", "info")

    threading.Thread(target=run_browser_thread, daemon=True).start()
    return {"status": "started", "agent": "browser-use"}

# ----------------- Microsoft UFO -----------------
class UFORequest(BaseModel):
    request: str
    mode: str = "normal"

@app.post("/api/ufo/start")
async def start_ufo(payload: UFORequest):
    if manager.is_running:
        return JSONResponse(status_code=400, content={"error": "Artıq başqa bir agent icra olunur!"})

    ufo_dir = Path("C:/Users/shahin.karimov/UFO")
    if not ufo_dir.exists():
        return JSONResponse(status_code=400, content={"error": "UFO qovluğu tapılmadı!"})

    manager.is_running = True
    manager.active_agent = "ufo"
    manager.log(f"🖥️ Microsoft UFO başladılır: '{payload.request}'", "info")
    manager.log(f"⚙️ Rejim: {payload.mode} | Hədəf: Windows OS", "info")

    def run_ufo_thread():
        try:
            cmd = [
                sys.executable,
                "-m", "ufo",
                "--request", payload.request,
                "--mode", payload.mode
            ]
            env = os.environ.copy()
            api_key = os.environ.get("GEMINI_API_KEY") or os.environ.get("GOOGLE_API_KEY")
            env["GEMINI_API_KEY"] = api_key or ""
            env["GOOGLE_API_KEY"] = api_key or ""

            process = subprocess.Popen(
                cmd,
                cwd=str(ufo_dir),
                stdout=subprocess.PIPE,
                stderr=subprocess.STDOUT,
                text=True,
                bufsize=1,
                universal_newlines=True,
                env=env
            )
            manager.active_process = process

            for line in process.stdout:
                line_str = line.strip()
                if line_str:
                    manager.log(line_str, "info")

            process.wait()
            if process.returncode == 0:
                manager.log("🎉 Microsoft UFO tapşırığı uğurla başa vurdu!", "success")
            else:
                manager.log(f"⚠️ UFO {process.returncode} kodu ilə bitdi.", "warning")
        except Exception as e:
            manager.log(f"❌ Xəta: {str(e)}", "error")
        finally:
            manager.active_process = None
            manager.is_running = False
            manager.active_agent = None

    threading.Thread(target=run_ufo_thread, daemon=True).start()
    return {"status": "started", "agent": "ufo"}

# ----------------- Composio -----------------
class ComposioRequest(BaseModel):
    command: str

@app.post("/api/composio/run")
async def run_composio(payload: ComposioRequest):
    if manager.is_running:
        return JSONResponse(status_code=400, content={"error": "Artıq başqa bir proses icra olunur!"})

    manager.is_running = True
    manager.active_agent = "composio"
    manager.log(f"🔌 Composio əmri icra edilir: 'composio {payload.command}'", "info")

    def run_comp_thread():
        try:
            cmd = ["composio"] + payload.command.split()
            process = subprocess.Popen(
                cmd,
                stdout=subprocess.PIPE,
                stderr=subprocess.STDOUT,
                text=True,
                bufsize=1,
                universal_newlines=True,
                shell=True
            )
            manager.active_process = process

            for line in process.stdout:
                line_str = line.strip()
                if line_str:
                    manager.log(line_str, "info")

            process.wait()
            manager.log("✨ Composio əməliyyatı tamamlandı.", "success")
        except Exception as e:
            manager.log(f"❌ Xəta: {str(e)}", "error")
        finally:
            manager.active_process = None
            manager.is_running = False
            manager.active_agent = None

    threading.Thread(target=run_comp_thread, daemon=True).start()
    return {"status": "started", "agent": "composio"}

# ----------------- Skill Harvester -----------------
class HarvesterRequest(BaseModel):
    days_back: int = 365
    max_repos: int = 25

@app.post("/api/harvester/start")
async def start_harvester(payload: HarvesterRequest):
    if manager.is_running:
        return JSONResponse(status_code=400, content={"error": "Artıq başqa bir agent icra olunur!"})

    manager.is_running = True
    manager.active_agent = "harvester"

    def run_harvester_thread():
        try:
            from harvester import SkillHarvester
            h = SkillHarvester(log_callback=manager.log)
            h.run_harvest(days_back=payload.days_back, max_repos=payload.max_repos)
        except Exception as e:
            manager.log(f"❌ Harvester xətası: {str(e)}", "error")
        finally:
            manager.is_running = False
            manager.active_agent = None

    threading.Thread(target=run_harvester_thread, daemon=True).start()
    return {"status": "started", "agent": "harvester"}

# ----------------- Stop Agent -----------------
@app.post("/api/stop")
async def stop_agent():
    manager.stop_current()
    return {"status": "stopped"}
