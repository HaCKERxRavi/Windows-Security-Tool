# Windows Security & Hardening Auditor

A lightweight, automated system auditing tool designed to inspect critical Windows security postures, detect persistent process hooks, and verify Microsoft Defender configuration status.

## 🛠️ Features
- **Privilege Verification:** Validates administrative access tokens required for deep low-level system interaction.
- **Registry Hook Audit:** Scans Image File Execution Options (IFEO) paths for unauthorized DLL persistence mechanisms.
- **Antivirus Assessment:** Direct evaluation of Windows Defender Real-Time Protection states and signature update telemetry.

## 📁 File Structure
- `Auditor.ps1` - Core PowerShell logic engine handling system queries.
- `Start.bat` - Automation wrapper ensuring auto-elevation to high integrity level.

## 🚀 Execution Instructions
1. Download or clone the directory.
2. Double-click `Start.bat`.
3. Accept the User Account Control (UAC) prompt to allow the security audit to execute.