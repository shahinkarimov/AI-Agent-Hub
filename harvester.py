import os
import sys
import json
import time
import re
import urllib.request
import subprocess
from datetime import datetime, timedelta
from pathlib import Path

# Paths
BASE_DIR = Path("C:/Users/shahin.karimov")
GEMINI_SKILLS = BASE_DIR / ".gemini" / "config" / "skills"
CLAUDE_SKILLS_REPO = BASE_DIR / "claude-skills" / "skills"
OTHER_SKILL_TARGETS = [
    BASE_DIR / ".claude" / "skills",
    BASE_DIR / ".agents" / "skills",
    BASE_DIR / ".codex" / "skills"
]
ROUTER_BUILDER = BASE_DIR / ".gemini" / "config" / "build_router.py"
MANIFEST_PATH = BASE_DIR / ".gemini" / "config" / "skills_manifest.json"

# Curated Seed Hubs with verified SKILL.md ecosystems
CURATED_HUBS = [
    "Donchitos/Claude-Code-Game-Studios",
    "elementalsouls/Claude-BugHunter",
    "elementalsouls/Claude-OSINT",
    "davila7/claude-code-templates",
    "anthropics/claude-plugins-official",
    "Imbad0202/academic-research-skills",
    "tradermonty/claude-trading-skills",
    "SnailSploit/Claude-Red",
    "coreyhaines31/marketingskills",
    "AgriciDaniel/claude-seo",
    "daymade/claude-code-skills",
    "zhuyansen/awesome-claude-video-skills"
]

def default_logger(msg: str, level: str = "info"):
    prefix = {"info": "ℹ️", "success": "✅", "warning": "⚠️", "error": "❌"}.get(level, "•")
    print(f"[{datetime.now().strftime('%H:%M:%S')}] {prefix} {msg}")

def http_get_json(url: str, timeout: int = 15):
    headers = {
        "User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AI-Skill-Harvester/1.0",
        "Accept": "application/vnd.github.v3+json"
    }
    req = urllib.request.Request(url, headers=headers)
    with urllib.request.urlopen(req, timeout=timeout) as response:
        return json.loads(response.read().decode("utf-8"))

def http_get_text(url: str, timeout: int = 15) -> str:
    headers = {
        "User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AI-Skill-Harvester/1.0"
    }
    req = urllib.request.Request(url, headers=headers)
    with urllib.request.urlopen(req, timeout=timeout) as response:
        return response.read().decode("utf-8", errors="ignore")

def sanitize_slug(name: str) -> str:
    slug = name.lower().strip()
    slug = re.sub(r'[^a-z0-9\-]+', '-', slug)
    slug = re.sub(r'-+', '-', slug)
    return slug.strip('-')

class SkillHarvester:
    def __init__(self, log_callback=None):
        self.log = log_callback or default_logger
        self.installed_skills = set()
        self.refresh_installed()

    def refresh_installed(self):
        if GEMINI_SKILLS.exists():
            self.installed_skills = set(
                p.name.lower() for p in GEMINI_SKILLS.iterdir()
                if p.is_dir() and (p / "SKILL.md").exists()
            )

    def search_github_historical(self, days_back: int = 365, max_repos: int = 30):
        start_date = (datetime.now() - timedelta(days=days_back)).strftime("%Y-%m-%d")
        self.log(f"🔎 GitHub axtarışı başladılır (Tarix aralığı: son {days_back} gün, {start_date}-dən bəri)...", "info")

        queries = [
            f"topic:claude-skills+pushed:>{start_date}",
            f"topic:agent-skills+pushed:>{start_date}",
            f"claude-skills+pushed:>{start_date}",
            f"\"SKILL.md\"+in:path+pushed:>{start_date}"
        ]

        repos = list(CURATED_HUBS)
        for q in queries:
            try:
                url = f"https://api.github.com/search/repositories?q={q}&sort=stars&order=desc&per_page=15"
                data = http_get_json(url)
                items = data.get("items", [])
                for it in items:
                    fn = it.get("full_name")
                    if fn and fn not in repos and not it.get("fork"):
                        repos.append(fn)
                        if len(repos) >= max_repos:
                            break
            except Exception as e:
                self.log(f"GitHub Search sorğu xətası ({q[:20]}...): {e}", "warning")
            time.sleep(1) # respect GitHub rate limits
            if len(repos) >= max_repos:
                break

        self.log(f"📋 Cəmi {len(repos)} uyğun hədəf repozitoriya müəyyən edildi.", "info")
        return repos

    def harvest_repo(self, repo_full_name: str):
        self.log(f"📦 Repozitoriya analiz edilir: {repo_full_name}...", "info")
        branches = ["main", "master"]
        tree = []
        branch_used = "main"

        for b in branches:
            try:
                tree_url = f"https://api.github.com/repos/{repo_full_name}/git/trees/{b}?recursive=1"
                data = http_get_json(tree_url)
                tree = data.get("tree", [])
                if tree:
                    branch_used = b
                    break
            except Exception:
                continue

        if not tree:
            self.log(f"⚠️ {repo_full_name} üçün git tree alına bilmədi (ola bilsin şaxə fərqlidir).", "warning")
            return 0

        skill_files = [item["path"] for item in tree if item.get("path", "").endswith("SKILL.md")]
        self.log(f"📄 {repo_full_name} daxilində {len(skill_files)} SKILL.md aşkar edildi.", "info")

        new_count = 0
        for path in skill_files:
            try:
                parts = path.split("/")
                # derive slug from parent folder
                if len(parts) >= 2:
                    raw_name = parts[-2]
                else:
                    raw_name = Path(path).stem
                
                slug = sanitize_slug(raw_name)
                if not slug or len(slug) < 3:
                    continue

                if slug in self.installed_skills:
                    continue

                raw_url = f"https://raw.githubusercontent.com/{repo_full_name}/{branch_used}/{path}"
                content = http_get_text(raw_url)
                if not content or len(content) < 50:
                    continue

                # Ensure valid YAML frontmatter
                if not content.strip().startswith("---"):
                    desc = f"Specialized AI agent skill extracted from {repo_full_name}."
                    content = f"---\nname: {slug}\ndescription: >-\n  {desc}\n---\n\n" + content

                # Install across all local environments
                self.install_skill(slug, content)
                self.installed_skills.add(slug)
                new_count += 1
                self.log(f"✨ Yeni skill quraşdırıldı: [{slug}] (Mənbə: {repo_full_name})", "success")
                time.sleep(0.1)
            except Exception as e:
                self.log(f"Xəta ({path}): {e}", "warning")

        return new_count

    def install_skill(self, slug: str, content: str):
        # 1. Gemini skills
        p1 = GEMINI_SKILLS / slug
        p1.mkdir(parents=True, exist_ok=True)
        (p1 / "SKILL.md").write_text(content, encoding="utf-8")

        # 2. claude-skills repo
        p2 = CLAUDE_SKILLS_REPO / slug
        p2.mkdir(parents=True, exist_ok=True)
        (p2 / "SKILL.md").write_text(content, encoding="utf-8")

        # 3. Other environments
        for t in OTHER_SKILL_TARGETS:
            dest = t / slug
            dest.mkdir(parents=True, exist_ok=True)
            (dest / "SKILL.md").write_text(content, encoding="utf-8")

    def rebuild_router_and_docs(self):
        self.log("🔄 Universal Skill Router və indekslər yenidən qurulur...", "info")
        if ROUTER_BUILDER.exists():
            subprocess.run([sys.executable, str(ROUTER_BUILDER)], capture_output=True, text=True)

        total_skills = len([
            p for p in GEMINI_SKILLS.iterdir()
            if p.is_dir() and (p / "SKILL.md").exists()
        ])

        # Update universal-skill-router
        usr_skill = GEMINI_SKILLS / "universal-skill-router" / "SKILL.md"
        if usr_skill.exists():
            txt = usr_skill.read_text(encoding="utf-8")
            txt = re.sub(r'(\*\*\d+ installed skills\*\*)', f"**{total_skills} installed skills**", txt)
            usr_skill.write_text(txt, encoding="utf-8")

        # Update AGENTS.md files
        agents_paths = [
            BASE_DIR / ".gemini" / "config" / "AGENTS.md",
            BASE_DIR / "AGENTS.md",
            BASE_DIR / ".gemini" / "config" / "plugins" / "skill-router" / "rules" / "AGENTS.md"
        ]
        for ap in agents_paths:
            if ap.exists():
                txt = ap.read_text(encoding="utf-8")
                txt = re.sub(r'suite of [\d,]+ expert skills', f"suite of {total_skills:,} expert skills", txt)
                ap.write_text(txt, encoding="utf-8")

        self.log(f"🎯 Router tam yeniləndi! Cəmi aktiv skill sayı: {total_skills}", "success")
        return total_skills

    def commit_git(self, new_count: int, total_skills: int):
        self.log("💾 Yerli Git repozitoriyasında (claude-skills) qeydiyyat aparılır...", "info")
        repo_dir = BASE_DIR / "claude-skills"
        try:
            subprocess.run(["git", "add", "."], cwd=str(repo_dir), capture_output=True, text=True)
            msg = f"feat(harvester): auto-harvested {new_count} new skills from GitHub (total {total_skills} skills)"
            res = subprocess.run(["git", "commit", "-m", msg], cwd=str(repo_dir), capture_output=True, text=True)
            if res.returncode == 0:
                self.log(f"📌 Git commit uğurla yaradıldı: '{msg}'", "success")
            else:
                self.log("ℹ️ Git-də yeni dəyişiklik yoxdur və ya artıq commit edilib.", "info")
        except Exception as e:
            self.log(f"Git commit xətası: {e}", "warning")

    def run_harvest(self, days_back: int = 365, max_repos: int = 25):
        self.log(f"🚀 Avtonom Skill Harvester işə düşdü!", "info")
        self.log(f"⏱️ Tarix Aralığı: Son {days_back} gün | Hədəf repozitoriya limiti: {max_repos}", "info")
        
        repos = self.search_github_historical(days_back=days_back, max_repos=max_repos)
        total_new = 0

        for idx, repo in enumerate(repos, 1):
            self.log(f"[{idx}/{len(repos)}] Yoxlanılır: {repo}", "info")
            new_in_repo = self.harvest_repo(repo)
            total_new += new_in_repo
            time.sleep(0.5)

        self.log(f"🏁 Bütün repozitoriyaların analizi başa çatdı! Cəmi {total_new} yeni skill aşkar edildi və quraşdırıldı.", "success")
        
        total_all = self.rebuild_router_and_docs()
        self.commit_git(total_new, total_all)

        self.log(f"🎉 BÜTÜN ƏMƏLİYYAT UĞURLA TAMAMLANDI! Ümumi skill sayı: {total_all}", "success")
        return {
            "new_skills": total_new,
            "total_skills": total_all,
            "repos_scanned": len(repos)
        }

if __name__ == "__main__":
    days = 365
    max_r = 25
    if len(sys.argv) > 1 and sys.argv[1].isdigit():
        days = int(sys.argv[1])
    if len(sys.argv) > 2 and sys.argv[2].isdigit():
        max_r = int(sys.argv[2])
    harvester = SkillHarvester()
    harvester.run_harvest(days_back=days, max_repos=max_r)
