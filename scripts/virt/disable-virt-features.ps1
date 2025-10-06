#Requires -RunAsAdministrator
$ErrorActionPreference = "Stop"

param(
    [switch]$Restart
)

$features = @(
    "VirtualMachinePlatform",
    "Microsoft-Windows-Subsystem-Linux",
    "HypervisorPlatform",
    "Microsoft-Hyper-V-All"
)

Write-Host "Disabling virtualization-related Windows features..." -ForegroundColor Cyan
foreach ($f in $features) {
    try {
        dism /online /disable-feature /featurename:$f /norestart | Out-Null
        Write-Host "Disabled $f" -ForegroundColor DarkGray
    } catch {
        Write-Warning "Failed to disable $($f): $($_.Exception.Message)"
    }
}

if ($Restart) {
    Write-Host "Rebooting now..." -ForegroundColor Yellow
    shutdown /r /t 0
}


