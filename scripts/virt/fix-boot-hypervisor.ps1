#Requires -RunAsAdministrator
$ErrorActionPreference = "Stop"

param(
    [switch]$Restart
)

Write-Host "Configuring boot to load Microsoft hypervisor..." -ForegroundColor Cyan

try { bcdedit /set hypervisorlaunchtype auto | Out-Null } catch { Write-Warning $_ }
try { bcdedit /set hypervisordebug off | Out-Null } catch { Write-Warning $_ }
try { bcdedit /set nx OptIn | Out-Null } catch { Write-Warning $_ }

Write-Host "Current boot settings:" -ForegroundColor Cyan
try {
    bcdedit /enum {current} | Select-String -Pattern "hypervisorlaunchtype","hypervisordebug","nx" | ForEach-Object { $_.ToString() }
} catch { Write-Warning $_ }

if ($Restart) {
    Write-Host "Rebooting now..." -ForegroundColor Yellow
    shutdown /r /t 0
}





