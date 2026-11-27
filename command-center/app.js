const CORE_SKILLS = [
  "token-budget-advisor",
  "compact-conversation",
  "ai-session-optimizer",
  "prompt-caching-strategy",
  "clean-code",
  "anti-slop-ui",
  "memory-safety-patterns",
  "file-system-memory",
  "error-handling-patterns",
  "verification-loop",
  "gateguard",
  "zero-hallucination-coder",
  "code-simplification",
  "security-best-practices",
  "universal-skill-router",
  "session-guard",
  "work_efficiently",
  "git-safety-net",
  "locked-references",
  "written-gates-generation",
  "inferssd",
  "typegpu",
  "continuous-learning",
  "planning-with-files"
];

function init() {
  const container = document.getElementById("core-grid");
  if (!container) return;

  container.innerHTML = CORE_SKILLS.map((skill, idx) => `
    <div class="core-item">
      <span class="core-icon">✓</span>
      <span class="core-name">${idx + 1}. ${skill}</span>
    </div>
  `).join("");

  // Live log simulation
  const logEl = document.getElementById("terminal-log");
  const extraLogs = [
    "[11:58:48] Playwright MCP bağlantısı təsdiqləndi.",
    "[11:58:50] Knowledge Graph Memory indeksləndi.",
    "[11:58:52] Bütün testlər 100% uğurla tamamlandı."
  ];

  let logIdx = 0;
  const interval = setInterval(() => {
    if (logIdx < extraLogs.length) {
      const line = document.createElement("div");
      line.className = "log-line text-success";
      line.innerText = extraLogs[logIdx];
      logEl.appendChild(line);
      logEl.scrollTop = logEl.scrollHeight;
      logIdx++;
    } else {
      clearInterval(interval);
    }
  }, 600);
}

document.addEventListener("DOMContentLoaded", init);
