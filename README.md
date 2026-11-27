# AI Agent Hub · Autonomous Control Center & Game Studio

**AI Agent Hub** — Şahin Kərimovun daimi avtonom iş stansiyası, süni intellekt agentləri mərkəzi və çarpaz-platformalı müasir oyun layihələri ekosistemidir.

---

## 🎮 Layihələr və Oyunlar (Projects)

### 1. 🐸 Zuma Radiant Quest (`projects/zuma_radiant_quest`)
Mayya məbədinin dərinliklərində ultra-parlaq, 60/120 FPS çarpaz-platformalı (**Windows**, **Android**, **iOS**) Zuma Deluxe üslublu arcade macəra oyunu.

- **🌟 Əsas Xüsusiyyətlər:**
  - **Böyüdülmüş 360° Atıcı:** Siçanı və ya barmaq toxunuşunu hamar izləyən postamentli daş atıcı.
  - **Parlaq Kristallar:** 6 parlaq rəng (Yaqut, Sapfir, Zümrüd, Topaz, Ametist, Almaz), Emissive Bloom aurası və dönən ulduz parıltıları (glints).
  - **10 Unikal Məbəd Mərhələsi:** Quetzalcoatl Qülləsi, Zümrüd Çayı, Günəş Mehrabı, Runa Labirinti, Kəllə Sərdabəsi, Ulduzlu Pillələr, Vulkanik Mağara, Donmuş Zirvə, El Dorado və Kosmik Sonsuzluq Final Portalı!
  - **Maqnit Qaytarılması (Rollback):** Boşluqlar yarananda arxa zəncirin maqnit kimi dartılması və ardıcıl `COMBO x2, x3...` partlayışları.
  - **4 Gücləndirici:** Bomba (radial partlayış), Geri Çəkilmə (rewind), Yavaşlama (freeze), Lazer Dəqiqlik (aim sight).
  - **Məbəd Mağazası:** 5 Atıcı Heyvan (Qurbağa, Əjdaha, Salamandra, Tısbağa, Skarobey), 5 Məbəd Fonu (Mayya Daşı, Zümrüd Meşə, El Dorado, Vulkan, Kosmik Kəhkəşan) və 4 Musiqi Teması.
  - **Gündəlik, Həftəlik və Aylıq Tapşırıqlar:** Avtomatik yenilənən tapşırıqlar və zəngin qızıl mükafatları.
  - **Sıfır-Plugin Prosessual Audio:** Windows (`winmm`), Android (`SoundPool` + `MediaPlayer`) və iOS (`AVAudioPlayer`) üçün daxili 16-bit PCM səs və musiqi sintezatoru.

- **📦 Buraxılışlar (Releases):**
  - **Windows Release EXE:** `projects/zuma_radiant_quest/build/windows/x64/runner/Release/zuma_radiant_quest.exe`
  - **Android Release APK:** `projects/zuma_radiant_quest/build/app/outputs/flutter-apk/app-release.apk`
  - **iOS Bulud CI:** `.github/workflows/build_ios.yml` (GitHub Actions macOS Runner)

---

### 2. 🍄 Super Mario: Radiant Kingdom (`projects/super_mario_kingdom`)
Klassik Nintendo Mario ruhunda hazırlanmış, parlaq və dinamik çarpaz-platformalı platforma oyunu.

- **🌟 Əsas Xüsusiyyətlər:**
  - **3 Zəngin Dünya + Boss Döyüşü:**
    - 1-1: Günəşli Göbələk Vadisi (Piranha, Goomba, Koopa, Tramplin, Checkpoint bayrağı).
    - 1-2: Mərcan Kristal Səmaları (Hərəkətli platformalar, Starman yenilməzlik gücü).
    - 1-3: Ulduz İşıqlı Lava Qalası (Lava körpüləri, Fire Flower stansiyaları və **King Koopa Rex** boss döyüşü).
  - **Mexanikalar:** Air Dash (havada sıçrayış), Ground Pound (şaquli zərbə), Combo Fever çarpanı və dinamik kamera.
  - **İkiqat İdarəetmə:** Windows klaviaturası və Android/iOS üçün ekran sensor idarəetməsi.

---

## 🤖 AI Agent Hub İdarəetmə Mərkəzi
- **Browser-Use (Veb Avtomatlaşdırma Agenti)**: İnternetdə avtonom naviqasiya və məlumat toplama.
- **Microsoft UFO (Windows Əməliyyat Agenti)**: Windows tətbiqlərini vizual görüb idarə edən agent.
- **Composio Hub**: 1000+ API və xidmət şəbəkəsi.
- **Canlı İcra Konsolu**: Server-Sent Events (SSE) ilə real vaxtda axın edən terminal interfeysi.

---

## 🚀 Başlatma Təlimatı

### Windows Masaüstü Oyunları:
- **Zuma Radiant Quest:** `projects/zuma_radiant_quest/build/windows/x64/runner/Release/zuma_radiant_quest.exe` faylını iki dəfə klikləyin.
- **Super Mario Kingdom:** `projects/super_mario_kingdom/build/windows/x64/runner/Release/super_mario_kingdom.exe` faylını klikləyin.

### Android Quraşdırma:
- Hazır `.apk` fayllarını telefonunuza köçürüb quraşdırın:
  - `projects/zuma_radiant_quest/build/app/outputs/flutter-apk/app-release.apk`
  - `projects/super_mario_kingdom/build/app/outputs/flutter-apk/app-release.apk`
