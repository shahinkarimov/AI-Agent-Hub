# Layihə Yaddaşı və Qərarlar Qeydiyyatı (MEMORY.md)

## Layihə Haqqında
- **Adı:** Autonomous AI Command Center
- **Yaradılma tarixi:** 2026-11-27 11:58
- **Status:** COMPLETED & VERIFIED

---

## Qəbul Edilmiş Memarlıq Qərarları (ADRs)
1. **[ADR-001]: Standart Asılılıqsız Arxitektura**  
   Xarici framework-lər (React/Vue/Node modulları) yükləmədən, anında açılan sürətli və təmiz HTML5/CSS/JS seçildi.
2. **[ADR-002]: Playwright ilə Sistem Chrome İstifadəsi**  
   Əlavə 300MB Chromium endirmək əvəzinə, Windows-dakı mövcud Google Chrome (`--channel=chrome`) istifadə edilərək canlı testlər və screenshot aparıldı.

---

## Dəyişməz Qaydalar (Locked Constraints)
- Core 24 Always-Active Guardrails qüvvədədir.
- Təxmin etmək qadağandır (Zero-Hallucination).

---

## Öyrənilmiş Dərslər (Continuous Learning)
- *Playwright headless screenshot zamanı `--channel=chrome` istifadə edildikdə Windows-da sıfır əlavə yükləmə ilə dərhal nəticə alınır.*
