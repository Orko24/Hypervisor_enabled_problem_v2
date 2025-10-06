#Requires -RunAsAdministrator
$ErrorActionPreference = "Stop"

param(
    [switch]$Restart
)

Write-Host "Enabling Microsoft-Windows-Subsystem-Linux..." -ForegroundColor Cyan
dism /online /enable-feature /featurename:Microsoft-Windows-Subsystem-Linux /all /norestart

if ($Restart) {
    Write-Host "Rebooting now..." -ForegroundColor Yellow
    shutdown /r /t 0
}





