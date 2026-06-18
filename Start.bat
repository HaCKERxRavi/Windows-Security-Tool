@echo off
:: TITLE: Windows Security Auditor Launcher
:: LOGIC: Auto-elevate to Admin and trigger PowerShell script seamlessly

:: Check for Admin Rights
net session >nul 2>&1
if %errorLevel% == 0 (
    goto :RunScript
) else (
    goto :UACPrompt
)

:UACPrompt
    echo [INFO] Requesting Administrative Privileges...
    echo Set UAC = CreateObject^("Shell.Application"^) > "%temp%\getadmin.vbs"
    echo UAC.ShellExecute "cmd.exe", "/c ""%~s0""", "", "runas", 1 >> "%temp%\getadmin.vbs"
    "%temp%\getadmin.vbs"
    del "%temp%\getadmin.vbs"
    exit /B

:RunScript
    echo [SUCCESS] Running Auditor with Full Privileges...
    cd /d "%~dp0"
    powershell -NoProfile -ExecutionPolicy Bypass -File "Auditor.ps1"
    pause