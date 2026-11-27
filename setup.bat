@echo off
chcp 65001 >nul
echo ========================================================
echo   AI AGENT HUB · AVTONOM İŞ STANSİYASI QURAŞDIRICISI
echo ========================================================
echo.
echo [1/4] Node.js və Python yoxlanılır...
node -v || (echo [XƏTA] Zəhmət olmasa Node.js quraşdırın: https://nodejs.org && pause && exit /b 1)
python --version || (echo [XƏTA] Zəhmət olmasa Python quraşdırın: https://python.org && pause && exit /b 1)

echo.
echo [2/4] MCP Serverləri keşlənir və yoxlanılır...
call npx -y @playwright/mcp@latest --version
call npx -y @modelcontextprotocol/server-memory --version

echo.
echo [3/4] Yerli konfiqurasiya və qovluqlar hazırlanır...
if not exist projects mkdir projects
if not exist command-center mkdir command-center
python bootstrap.py

echo.
echo ========================================================
echo [UĞURLU] AI Agent Hub bu kompüterdə tam hazırdır!
echo Antigravity və ya Claude Code-da bu qovluğu açın:
echo %CD%
echo ========================================================
pause
