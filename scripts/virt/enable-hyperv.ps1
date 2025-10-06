#Requires -RunAsAdministrator
$ErrorActionPreference = "Stop"

param(
    [switch]$Restart
)

Write-Host "Enabling Microsoft-Hyper-V-All (classic Hyper-V) ..." -ForegroundColor Cyan
dism /online /enable-feature /featurename:Microsoft-Hyper-V-All /all /norestart

if ($Restart) {
    Write-Host "Rebooting now..." -ForegroundColor Yellow
    shutdown /r /t 0
}





