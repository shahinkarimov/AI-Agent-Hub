# AI Agent Hub · Autonomous Control Center

**AI Agent Hub** — Browser-Use, Microsoft UFO və Composio alətlərini vahid, müasir masaüstü interfeysində birləşdirən avtonom AI mərkəzidir.

---

## 🚀 Xüsusiyyətlər və İmkanlar

1. **Browser-Use (Veb Avtomatlaşdırma Agenti)**:
   - İnternetdə avtonom naviqasiya, axtarış, formaların doldurulması və məlumatların toplanması.
   - Vizual rejim (brauzerin ekranda açılması) və arxa plan (headless) dəstəyi.
   - Gemini 2.5 Flash ilə yüksək sürət və dəqiqlik.

2. **Microsoft UFO (Windows Əməliyyat Agenti)**:
   - Windows OS tətbiqlərini (Notepad, Kalkulyator, Excel, Fayl meneceri və s.) insan kimi vizual görüb idarə edir.
   - Pəncərələri tanıyır, düymələri klikləyir və mətni daxil edir.

3. **Composio Hub (1000+ Tətbiq Şəbəkəsi)**:
   - GitHub, Notion, Gmail, Slack, Trello və yüzlərlə servisə hazır inteqrasiya və autentifikasiya alətləri.

4. **Canlı İcra Konsolu (Live Terminal Streaming)**:
   - Hər bir agentin atdığı addımları, düşüncələrini və nəticələrini real vaxtda (SSE vasitəsilə) ekranda göstərir.

---

## 🖥️ Proqramı Necə Açmaq olar?

- **Masaüstündən (1 Kliklə):**
  Masaüstünüzdə yerləşən **`AI Agent Hub`** qısa yoluna (shortcut) iki dəfə klikləyin.

- **Və ya Qovluqdan:**
  `C:\Users\shahin.karimov\AI-Agent-Hub\launch.bat` faylını işə salın.

---

## 🛠️ Layihə Strukturu

- `app.py`: FastAPI arxa plan serveri (API, SSE log axını, proses meneceri).
- `main.py`: Yerli masaüstü pəncərəsi (PyWebView + uvicorn) başladıcı.
- `templates/index.html`: Tailwind CSS və Lucide ikonları ilə müasir qaranlıq interfeys.
- `static/app.js`: Real-vaxt log konsolu, tab dəyişmə və agent idarəetmə skripti.
- `launch.bat` / `launch.vbs`: Səssiz masaüstü başlatma skriptləri.
