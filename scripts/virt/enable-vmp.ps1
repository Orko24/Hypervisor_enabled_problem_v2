#Requires -RunAsAdministrator
$ErrorActionPreference = "Stop"

param(
    [switch]$Restart
)

Write-Host "Enabling VirtualMachinePlatform..." -ForegroundColor Cyan
dism /online /enable-feature /featurename:VirtualMachinePlatform /all /norestart

if ($Restart) {
    Write-Host "Rebooting now..." -ForegroundColor Yellow
    shutdown /r /t 0
}





