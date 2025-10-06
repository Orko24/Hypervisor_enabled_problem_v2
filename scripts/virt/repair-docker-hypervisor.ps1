#Requires -RunAsAdministrator
<#
.SYNOPSIS
    One-click repair for Docker + WSL2 hypervisor issues on Windows 11 Build 26100+

.DESCRIPTION
    This script fixes the "hypervisor not present" error even when virtualization is enabled in BIOS.
    It performs a clean disable/enable cycle of Windows virtualization features and sets boot config.

.PARAMETER SkipReboot
    If specified, the script will not automatically reboot. You must reboot manually after each phase.

.EXAMPLE
    .\repair-docker-hypervisor.ps1
    Runs full repair with automatic reboots between phases.

.EXAMPLE
    .\repair-docker-hypervisor.ps1 -SkipReboot
    Runs repair but prompts you to reboot manually.
#>

param(
    [switch]$SkipReboot
)

$ErrorActionPreference = "Continue"

function Write-Section {
    param([string]$Title)
    Write-Host "`n========================================" -ForegroundColor Cyan
    Write-Host "  $Title" -ForegroundColor Cyan
    Write-Host "========================================`n" -ForegroundColor Cyan
}

function Test-RebootPending {
    $rebootKey = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending"
    return (Test-Path $rebootKey)
}

function Invoke-Reboot {
    param([string]$Reason)
    if ($SkipReboot) {
        Write-Host "`n[ACTION REQUIRED] Reboot your PC now, then re-run this script." -ForegroundColor Yellow
        Write-Host "Reason: $Reason" -ForegroundColor Yellow
        exit 0
    } else {
        Write-Host "`nRebooting in 5 seconds... ($Reason)" -ForegroundColor Yellow
        Start-Sleep -Seconds 5
        shutdown /r /t 0
        exit 0
    }
}

# Phase detection
$phaseFile = Join-Path $env:TEMP "docker_repair_phase.txt"
$currentPhase = 0
if (Test-Path $phaseFile) {
    $currentPhase = [int](Get-Content $phaseFile -Raw)
}

Write-Host "Docker + WSL2 Hypervisor Repair Tool" -ForegroundColor Green
Write-Host "Current Phase: $currentPhase`n" -ForegroundColor Gray

switch ($currentPhase) {
    0 {
        Write-Section "Phase 0: Boot Configuration"
        try {
            bcdedit /set '{current}' hypervisorlaunchtype auto | Out-Null
            bcdedit /set '{default}' hypervisorlaunchtype auto | Out-Null
            Write-Host "[OK] Set hypervisorlaunchtype to Auto" -ForegroundColor Green
        } catch {
            Write-Warning "bcdedit failed (may require Secure Boot adjustment): $_"
        }

        Write-Section "Phase 1: Disabling Virtualization Features"
        $features = @(
            "VirtualMachinePlatform",
            "Microsoft-Windows-Subsystem-Linux",
            "HypervisorPlatform",
            "Microsoft-Hyper-V-Hypervisor"
        )
        foreach ($f in $features) {
            Write-Host "Disabling $f..." -NoNewline
            try {
                dism /online /disable-feature /featurename:$f /norestart 2>&1 | Out-Null
                Write-Host " [OK]" -ForegroundColor Green
            } catch {
                Write-Host " [SKIP]" -ForegroundColor DarkGray
            }
        }

        Set-Content -Path $phaseFile -Value "1" -Force
        Invoke-Reboot "Features disabled, enabling VMP next"
    }

    1 {
        Write-Section "Phase 2: Enabling VirtualMachinePlatform"
        dism /online /enable-feature /featurename:VirtualMachinePlatform /all /norestart
        Set-Content -Path $phaseFile -Value "2" -Force
        Invoke-Reboot "VMP enabled, enabling WSL next"
    }

    2 {
        Write-Section "Phase 3: Enabling WSL"
        dism /online /enable-feature /featurename:Microsoft-Windows-Subsystem-Linux /all /norestart
        Set-Content -Path $phaseFile -Value "3" -Force
        Invoke-Reboot "WSL enabled, enabling HypervisorPlatform next"
    }

    3 {
        Write-Section "Phase 4: Enabling HypervisorPlatform"
        dism /online /enable-feature /featurename:HypervisorPlatform /all /norestart
        Set-Content -Path $phaseFile -Value "4" -Force
        Invoke-Reboot "HypervisorPlatform enabled, finalizing"
    }

    4 {
        Write-Section "Phase 5: Verification & WSL Update"
        
        Write-Host "Checking hypervisor status..." -ForegroundColor Cyan
        $hypervisor = Get-CimInstance Win32_ComputerSystem | Select-Object -ExpandProperty HypervisorPresent
        if ($hypervisor) {
            Write-Host "[OK] HypervisorPresent = True" -ForegroundColor Green
        } else {
            Write-Host "[FAIL] HypervisorPresent = False" -ForegroundColor Red
            Write-Host "Check BIOS settings or run: DISM /Online /Cleanup-Image /RestoreHealth" -ForegroundColor Yellow
        }

        Write-Host "`nUpdating WSL..." -ForegroundColor Cyan
        try { wsl --update --web-download } catch { Write-Warning $_ }
        try { wsl --set-default-version 2 } catch { Write-Warning $_ }
        try { wsl --shutdown } catch { }

        Write-Host "`nChecking Docker..." -ForegroundColor Cyan
        try {
            docker version 2>&1 | Out-Null
            Write-Host "[OK] Docker is responding" -ForegroundColor Green
        } catch {
            Write-Host "[WARN] Docker not running or not installed" -ForegroundColor Yellow
            Write-Host "Start Docker Desktop and ensure 'Use WSL 2 based engine' is enabled in Settings." -ForegroundColor Yellow
        }

        Remove-Item -Path $phaseFile -Force -ErrorAction SilentlyContinue
        Write-Host "`n[COMPLETE] Repair finished. Test Docker with: docker run --rm hello-world" -ForegroundColor Green
    }
}
