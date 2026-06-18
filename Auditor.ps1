# ========================================================================
# PROJECT: WINDOWS SECURITY & HARDENING AUDITOR (FINAL BUILD)
# LOGIC: Privilege Check + IFEO Registry Hook Scan + Windows Defender Status
# ========================================================================

Clear-Host
Write-Host "=====================================================" -ForegroundColor Cyan
Write-Host "         WINDOWS SECURITY & HARDENING AUDITOR        " -ForegroundColor Cyan
Write-Host "=====================================================" -ForegroundColor Cyan
Write-Host ""

# ------------------------------------------------------------------------
# MILESTONE 1: Privilege Verification
# ------------------------------------------------------------------------
$CurrentUser = [Security.Principal.WindowsIdentity]::GetCurrent()
$Principal = New-Object Security.Principal.WindowsPrincipal($CurrentUser)
$IsAdmin = $Principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $IsAdmin) {
    Write-Host "[ERROR] Access Denied! Please restart as Administrator." -ForegroundColor Red
    Exit
}
Write-Host "[SUCCESS] Administrative privileges verified." -ForegroundColor Green
Write-Host "Starting Deep Diagnostics..." -ForegroundColor Yellow
Write-Host "-----------------------------------------------------" -ForegroundColor Gray

# ------------------------------------------------------------------------
# MILESTONE 2: Image File Execution Options (IFEO) Hook Detection
# ------------------------------------------------------------------------
$RegistryPath = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options"
$OfficeApps = @("winword.exe", "excel.exe", "powerpnt.exe")

Write-Host "[*] PHASE 1: Auditing Windows Registry for Process Hooks..." -ForegroundColor White

foreach ($App in $OfficeApps) {
    $FullAppPath = "$RegistryPath\$App"
    if (Test-Path $FullAppPath) {
        Write-Host " -> Found Registry Entry for: $App" -ForegroundColor Yellow
        
        $VerifierDll = Get-ItemProperty -Path $FullAppPath -Name "VerifierDlls" -ErrorAction SilentlyContinue
        $GlobalFlag = Get-ItemProperty -Path $FullAppPath -Name "GlobalFlag" -ErrorAction SilentlyContinue
        
        if ($VerifierDll -or ($GlobalFlag.GlobalFlag -eq 256)) {
            Write-Host "    [!] WARNING: Active Hook Detected on $App!" -ForegroundColor Red
            if ($VerifierDll) { Write-Host "    [!] Injected DLL: $($VerifierDll.VerifierDlls)" -ForegroundColor LightRed }
            if ($GlobalFlag) { Write-Host "    [!] Active GlobalFlag: $($GlobalFlag.GlobalFlag)" -ForegroundColor LightRed }
        }
        else {
            Write-Host "    [SAFE] Entry exists but no unauthorized DLL hooks found." -ForegroundColor Green
        }
    }
    else {
        Write-Host " -> [CLEAN] No hooks or modifications found for $App." -ForegroundColor Green
    }
}
Write-Host "-----------------------------------------------------" -ForegroundColor Gray

# ------------------------------------------------------------------------
# MILESTONE 3: Windows Defender Real-Time Protection Audit
# ------------------------------------------------------------------------
Write-Host "[*] PHASE 2: Auditing Windows Defender Status..." -ForegroundColor White

try {
    $DefenderStatus = Get-MpComputerStatus -ErrorAction Stop
    
    if ($DefenderStatus.RealTimeProtectionEnabled -eq $true) {
        Write-Host " [SAFE] Windows Defender Real-Time Protection is ENABLED." -ForegroundColor Green
    }
    else {
        Write-Host " [ALERT] Windows Defender Real-Time Protection is DISABLED!" -ForegroundColor Red
    }

    if ($DefenderStatus.AntispywareSignatureAge -le 2) {
        Write-Host " [SAFE] Virus Signatures are up-to-date (Age: $($DefenderStatus.AntispywareSignatureAge) days)." -ForegroundColor Green
    }
    else {
        Write-Host " [WARNING] Virus Signatures are outdated! (Age: $($DefenderStatus.AntispywareSignatureAge) days)." -ForegroundColor Yellow
    }
} 
catch {
    Write-Host " [CRITICAL ERROR] Could not retrieve Windows Defender Status!" -ForegroundColor Red
}

Write-Host ""
Write-Host "=====================================================" -ForegroundColor Cyan