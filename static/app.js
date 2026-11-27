// AI Agent Hub - Frontend Controller
let eventSource = null;
let currentTab = 'dashboard';

document.addEventListener('DOMContentLoaded', () => {
    initSSE();
    checkStatus();
    setInterval(checkStatus, 3000);
});

// Tab Switcher
function switchTab(tab) {
    currentTab = tab;
    const tabs = ['dashboard', 'browser', 'ufo', 'composio', 'harvester'];
    
    tabs.forEach(t => {
        const btn = document.getElementById(`tab-${t}`);
        const content = document.getElementById(`content-${t}`);
        
        if (t === tab) {
            btn.className = 'tab-btn px-4 py-2 rounded-lg text-sm font-medium transition-all flex items-center gap-2 bg-zinc-800 text-white shadow-sm';
            content.classList.remove('hidden');
        } else {
            btn.className = 'tab-btn px-4 py-2 rounded-lg text-sm font-medium transition-all flex items-center gap-2 text-zinc-400 hover:text-white hover:bg-zinc-800/50';
            content.classList.add('hidden');
        }
    });

    if (window.lucide) {
        lucide.createIcons();
    }
}

// Presets
function setBrowserPreset(text) {
    const input = document.getElementById('browserTaskInput');
    if (input) input.value = text;
}

function setUfoPreset(text) {
    const input = document.getElementById('ufoRequestInput');
    if (input) input.value = text;
}

// Quick Run from Dashboard
function quickRunBrowser(task) {
    switchTab('browser');
    const input = document.getElementById('browserTaskInput');
    if (input) input.value = task;
    startBrowserUse();
}

function quickRunUFO(task) {
    switchTab('ufo');
    const input = document.getElementById('ufoRequestInput');
    if (input) input.value = task;
    startUFO();
}

function quickRunComposio(cmd) {
    switchTab('composio');
    runComposioCommand(cmd);
}

// Server-Sent Events (SSE) for Real-Time Console Streaming
function initSSE() {
    if (eventSource) {
        eventSource.close();
    }

    eventSource = new EventSource('/api/logs/stream');

    eventSource.onmessage = (event) => {
        try {
            const data = JSON.parse(event.data);
            appendLog(data.msg, data.level || 'info');
        } catch (e) {
            appendLog(event.data, 'info');
        }
    };

    eventSource.onerror = (err) => {
        console.warn('SSE bağlantısı kəsildi, yenidən cəhd edilir...', err);
        setTimeout(initSSE, 2000);
    };
}

// Append formatted line to Console
function appendLog(message, level = 'info') {
    const consoleDiv = document.getElementById('consoleOutput');
    if (!consoleDiv) return;

    const time = new Date().toLocaleTimeString('az-AZ', { hour12: false });
    const row = document.createElement('div');
    row.className = 'flex items-start gap-2 leading-relaxed';

    let badgeClass = 'text-zinc-500';
    let textClass = 'text-zinc-300';
    let icon = '•';

    if (level === 'success') {
        badgeClass = 'text-emerald-400 font-semibold';
        textClass = 'text-emerald-300';
        icon = '✓';
    } else if (level === 'error') {
        badgeClass = 'text-rose-400 font-semibold';
        textClass = 'text-rose-300';
        icon = '✗';
    } else if (level === 'warning') {
        badgeClass = 'text-amber-400 font-semibold';
        textClass = 'text-amber-300';
        icon = '!';
    }

    row.innerHTML = `
        <span class="text-zinc-600 select-none text-[10px] pt-0.5">${time}</span>
        <span class="${badgeClass} select-none text-xs">${icon}</span>
        <span class="${textClass} flex-1 break-all">${escapeHtml(message)}</span>
    `;

    consoleDiv.appendChild(row);
    consoleDiv.scrollTop = consoleDiv.scrollHeight;
}

function escapeHtml(text) {
    const div = document.createElement('div');
    div.innerText = text;
    return div.innerHTML;
}

function clearConsole() {
    const consoleDiv = document.getElementById('consoleOutput');
    if (consoleDiv) {
        consoleDiv.innerHTML = '<div class="text-zinc-500 select-none">🧹 Konsol təmizləndi...</div>';
    }
    fetch('/api/logs/clear', { method: 'POST' }).catch(() => {});
}

// System Status Check
async function checkStatus() {
    try {
        const res = await fetch('/api/status');
        const data = await res.json();

        const statusDot = document.getElementById('statusDot');
        const statusPing = document.getElementById('statusPing');
        const statusText = document.getElementById('statusText');
        const stopBtn = document.getElementById('globalStopBtn');
        const totalBadge = document.getElementById('headerTotalSkills');

        if (totalBadge && data.total_skills) {
            totalBadge.textContent = `${data.total_skills.toLocaleString()} Skill Aktiv`;
        }

        if (data.is_running) {
            statusDot.className = 'relative inline-flex rounded-full h-2 w-2 bg-amber-500';
            statusPing.className = 'animate-ping absolute inline-flex h-full w-full rounded-full bg-amber-400 opacity-75';
            statusText.textContent = `İcrada: ${data.active_agent}`;
            statusText.className = 'text-amber-400 font-semibold';
            if (stopBtn) stopBtn.classList.remove('hidden');
        } else {
            statusDot.className = 'relative inline-flex rounded-full h-2 w-2 bg-emerald-500';
            statusPing.className = 'animate-ping absolute inline-flex h-full w-full rounded-full bg-emerald-400 opacity-75';
            statusText.textContent = 'Sistem Hazırdır';
            statusText.className = 'text-zinc-300 font-medium';
            if (stopBtn) stopBtn.classList.add('hidden');
        }
    } catch (e) {
        console.error('Status fetch error:', e);
    }
}

// Start Browser-Use
async function startBrowserUse() {
    const taskInput = document.getElementById('browserTaskInput');
    const maxStepsInput = document.getElementById('browserMaxSteps');
    const visibleToggle = document.getElementById('browserVisibleToggle');

    const task = taskInput ? taskInput.value.trim() : '';
    const maxSteps = maxStepsInput ? parseInt(maxStepsInput.value) || 10 : 10;
    const headless = visibleToggle ? !visibleToggle.checked : false;

    if (!task) {
        appendLog('Zəhmət olmasa, icra ediləcək veb tapşırığı daxil edin!', 'warning');
        if (taskInput) taskInput.focus();
        return;
    }

    appendLog(`Browser-Use tapşırığı göndərilir: "${task}"...`, 'info');

    try {
        const res = await fetch('/api/browser-use/start', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({
                task: task,
                max_steps: maxSteps,
                headless: headless
            })
        });

        const data = await res.json();
        if (!res.ok) {
            appendLog(`Xəta: ${data.error || 'Naməlum xəta'}`, 'error');
        } else {
            checkStatus();
        }
    } catch (err) {
        appendLog(`Serverlə əlaqə qurula bilmədi: ${err.message}`, 'error');
    }
}

// Start Microsoft UFO
async function startUFO() {
    const reqInput = document.getElementById('ufoRequestInput');
    const request = reqInput ? reqInput.value.trim() : '';

    if (!request) {
        appendLog('Zəhmət olmasa, Windows üçün tapşırıq daxil edin!', 'warning');
        if (reqInput) reqInput.focus();
        return;
    }

    appendLog(`Microsoft UFO tapşırığı göndərilir: "${request}"...`, 'info');

    try {
        const res = await fetch('/api/ufo/start', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({
                request: request,
                mode: 'normal'
            })
        });

        const data = await res.json();
        if (!res.ok) {
            appendLog(`Xəta: ${data.error || 'Naməlum xəta'}`, 'error');
        } else {
            checkStatus();
        }
    } catch (err) {
        appendLog(`Serverlə əlaqə qurula bilmədi: ${err.message}`, 'error');
    }
}

// Run Composio Command
async function runComposioCommand(command) {
    if (!command) return;
    appendLog(`Composio əmri icra edilir: ${command}...`, 'info');

    try {
        const res = await fetch('/api/composio/run', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ command: command })
        });

        const data = await res.json();
        if (!res.ok) {
            appendLog(`Xəta: ${data.error || 'Naməlum xəta'}`, 'error');
        } else {
            checkStatus();
        }
    } catch (err) {
        appendLog(`Serverlə əlaqə qurula bilmədi: ${err.message}`, 'error');
    }
}

// Run Custom Composio Input
function runCustomComposio() {
    const input = document.getElementById('composioCustomCmd');
    if (!input || !input.value.trim()) {
        appendLog('Zəhmət olmasa icra ediləcək Composio əmrini yazın!', 'warning');
        return;
    }
    runComposioCommand(input.value.trim());
}

// Start Harvester
async function startHarvester() {
    const daysInput = document.getElementById('harvesterDays');
    const reposInput = document.getElementById('harvesterRepos');
    const days = daysInput ? parseInt(daysInput.value) || 365 : 365;
    const maxRepos = reposInput ? parseInt(reposInput.value) || 25 : 25;

    appendLog(`🌾 Avtonom Skill Harvester başladılır (Son ${days} gün, max ${maxRepos} repo)...`, 'info');

    try {
        const res = await fetch('/api/harvester/start', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ days_back: days, max_repos: maxRepos })
        });
        const data = await res.json();
        if (!res.ok) {
            appendLog(`Xəta: ${data.error || 'Naməlum xəta'}`, 'error');
        } else {
            checkStatus();
        }
    } catch (err) {
        appendLog(`Serverlə əlaqə qurula bilmədi: ${err.message}`, 'error');
    }
}

// Stop Running Agent
async function stopExecution() {
    appendLog('Agent dayandırılır...', 'warning');
    try {
        const res = await fetch('/api/stop', { method: 'POST' });
        const data = await res.json();
        checkStatus();
    } catch (err) {
        appendLog(`Dayandırma xətası: ${err.message}`, 'error');
    }
}
