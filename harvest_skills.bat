@echo off
chcp 65001 >nul
title AI Skill Harvester - Autonomous Hunter
echo ========================================================
echo   AI SKILL HARVESTER (1-Year Historical Hunter)
echo ========================================================
echo.
echo [1/3] Navigating to Harvester engine...
cd /d "C:\Users\shahin.karimov\AI-Agent-Hub"

set PYTHON_EXE=C:\Users\shahin.karimov\AppData\Local\Programs\Python\Python313\python.exe

echo [2/3] Launching autonomous skill scraper (365 days back)...
"%PYTHON_EXE%" harvester.py 365 30

echo.
echo ========================================================
echo   Harvesting complete! Check above for summary.
echo ========================================================
pause
