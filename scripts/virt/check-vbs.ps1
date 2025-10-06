#Requires -RunAsAdministrator
$ErrorActionPreference = "Stop"

Write-Host "Checking VBS / Credential Guard status..." -ForegroundColor Cyan
try {
    $dg = Get-CimInstance -ClassName Win32_DeviceGuard -ErrorAction Stop
    [PSCustomObject]@{
        SecurityServicesConfigured = ($dg.SecurityServicesConfigured -join ",")
        SecurityServicesRunning    = ($dg.SecurityServicesRunning -join ",")
        VirtualizationBasedSecurityStatus = $dg.VirtualizationBasedSecurityStatus
    } | Format-List
} catch {
    Write-Warning "Win32_DeviceGuard not available: $($_.Exception.Message)"
}

try {
    $hvci = Get-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\DeviceGuard\Scenarios\HypervisorEnforcedCodeIntegrity" -ErrorAction Stop
    Write-Host ("HVCI (Memory integrity) Enabled: " + ($hvci.Enabled -eq 1))
} catch { Write-Host "HVCI key not found" }

Write-Host "If needed, you can toggle Memory Integrity in Windows Security > Device Security > Core Isolation." -ForegroundColor Yellow





