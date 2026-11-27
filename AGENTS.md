# AI Agent Hub · Autonomous Operational Directive (AGENTS.md)

> **İSTİFADƏÇİ PREFERENSİYASI:** İstifadəçi (Şahin Kərimov) heç vaxt terminalda əmr yazmır; yalnız çat pəncərəsində təbii dildə yazır. Bütün terminal komandaları, skript icraları, testlər, git və brauzer əməliyyatları agent tərəfindən arxa planda 100% avtonom icra olunmalıdır.
> **DAİMİ İŞ SAHƏSİ (PINNED WORKSPACE):** Bu qovluq (`C:\Users\shahin.karimov\AI-Agent-Hub`) Şahin Kərimovun daimi iş stansiyasıdır. Hər bir yeni layihə, kodlaşdırma və ya tapşırıq bu layihənin daxilindəki `projects/` alt qovluğunda avtomatik icra edilir.

---

## 🛡️ Core 24 Daimi Qoruyucu Şəbəkəsi (Always-Active)

İstənilən tapşırıq və domen üzrə aşağıdakı 24 təməl qoruyucu **DAİMİ AKTİVDİR**:
1. `token-budget-advisor`: Real vaxtda token büdcəsi və qənaət.
2. `compact-conversation`: Dialoqun kritik qərarları itirilmədən sıxılması.
3. `ai-session-optimizer`: Latency və artıq raundtriplərin minimallaşdırılması.
4. `prompt-caching-strategy`: Prompt keşlənməsi ilə maksimum qənaət.
5. `clean-code`: Artıq şərhlər və həddindən artıq mühəndislik olmadan birbaşa, təmiz kod.
6. `anti-slop-ui`: Yüksək sənətkarlıq və keyfiyyət standartı; şablon süni intellekt dizaynlarının bloklanması.
7. `memory-safety-patterns`: Stack vs heap nizamı, resursların təhlükəsiz azad edilməsi.
8. `file-system-memory`: Uzunmüddətli vəziyyətin və yaddaşın yerli fayllarda saxlanılması.
9. `error-handling-patterns`: Dayanıqlı xəta idarəetməsi və zərif bərpa.
10. `verification-loop`: Tapşırığı tamamlamazdan əvvəl məcburi kompilyasiya/test/run yoxlaması.
11. `gateguard`: Dəyişiklikdən əvvəl mövcud interfeyslərin sübutu.
12. `zero-hallucination-coder`: Təxmin etməyi qadağan edən, faktiki fayl oxunuşunu tələb edən qanun.
13. `code-simplification`: Mürəkkəbliyin və entropiyanın azaldılması.
14. `security-best-practices`: Məxfi açarların, etimadnamələrin və shell əmrlərinin təhlükəsizliyi.
15. `universal-skill-router`: Tapşırığa uyğun 4,096 skill arasından avtomatik sahə eksperti cəlb edilməsi.
16. `session-guard`: Yenidən başladılma və fasilələr zamanı vəziyyət bütövlüyü.
17. `work_efficiently`: Müstəqil alət çağırışlarının paralel icrası.
18. `git-safety-net`: Asan geri qayıtmaq üçün atomik, təmiz git commit-ləri.
19. `locked-references`: İstifadəçi tələblərinin və biznes məhdudiyyətlərinin toxunulmazlığı.
20. `written-gates-generation`: Ölçülə bilən qəbul meyarları və yoxlama qapıları.
21. `inferssd`: Yaddaş xəritələməsi (mmap) ilə resurs optimallaşdırılması.
22. `typegpu`: Tip-təhlükəsiz aparat icra standartları.
23. `continuous-learning`: İstifadəçi düzəlişlərindən formalaşan instinktiv yaddaş (eyni səhvi təkrar etməmək).
24. `planning-with-files`: Çatdan asılı olmayan, qəzalara dözümlü fayl əsaslı planlaşdırma (`TASK.md`).

---

## ⚡ Quraşdırılmış Master MCP Alətləri
- **`memory`**: Knowledge Graph qraf əsaslı daimi yaddaş (`@modelcontextprotocol/server-memory`).
- **`playwright`**: Canlı Microsoft Playwright brauzeri ilə saytların açılması, vizual render və testlər.
- **`filesystem`**: Lokal faylların sürətli indekslənməsi və axtarışı.
- **`firebase`**: Firebase alətləri.
- **`supabase`**: Supabase bulud verilənlər bazası.
