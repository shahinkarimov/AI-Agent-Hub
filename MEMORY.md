# Master Layihə Yaddaşı (MEMORY.md)

## Mərkəz Haqqında
- **Adı:** AI Agent Hub (Pinned Master Autonomous Workstation)
- **Sahibi:** Şahin Kərimov
- **Status:** Aktiv və Bütün Sistemlərə İnteqrasiya Olunmuş

---

## Qəbul Edilmiş Qlobal Memarlıq Qərarları (ADRs)

1. **[ADR-001]: Tək Pinned Master Workspace**  
   Bütün avtonom işlər, testlər və yeni layihələr pərakəndə qovluqlarda deyil, `C:\Users\shahin.karimov\AI-Agent-Hub` daxilində və onun `projects/` qovluğunda icra olunur.
2. **[ADR-002]: Zero-Terminal İstifadəçi Rejimi**  
   İstifadəçi yalnız çatda yazır. Bütün terminal əmrləri, git əməliyyatları, testlər və skript icraları 100% avtonom şəkildə agent tərəfindən idarə olunur.
3. **[ADR-003]: Playwright Sistem Chrome İnteqrasiyası**  
   Veb layihələrinin vizual yoxlanışı və screenshot üçün Windows-dakı mövcud Google Chrome kanalı istifadə olunur.
4. **[ADR-004]: Core 24 Toxunulmaz Qoruyucu Şəbəkəsi**  
   Token qənaəti, sıfır hallusinasiya, fayl əsaslı planlaşdırma və yoxlama dövrəsi hər bir əməliyyatda məcburidir.

---

## Dəyişməz Qaydalar (Locked Constraints)
- Heç bir xarici ödənişli AI API tələb olunmur; yalnız Google DeepMind daxili sessiyası və yerli alətlər istifadə edilir.
- Heç vaxt istifadəçidən "terminalda komanda yaz" istənilmir.
