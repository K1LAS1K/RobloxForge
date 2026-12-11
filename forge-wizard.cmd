@echo off
setlocal
cd /d "%~dp0"
where py >nul 2>nul
if not errorlevel 1 (
    py -3 "%~dp0forge.py" wizard
) else (
    where python >nul 2>nul
    if errorlevel 1 (
        echo Python 3.10 or newer is required. Install it from python.org.
        pause
        exit /b 1
    )
    python "%~dp0forge.py" wizard
)
set "FORGE_STATUS=%ERRORLEVEL%"
echo.
pause
exit /b %FORGE_STATUS%
