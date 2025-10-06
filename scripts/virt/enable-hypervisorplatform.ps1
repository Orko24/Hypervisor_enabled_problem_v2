#Requires -RunAsAdministrator
$ErrorActionPreference = "Stop"

param(
    [switch]$Restart
)

Write-Host "Enabling HypervisorPlatform..." -ForegroundColor Cyan
dism /online /enable-feature /featurename:HypervisorPlatform /all /norestart

if ($Restart) {
    Write-Host "Rebooting now..." -ForegroundColor Yellow
    shutdown /r /t 0
}





