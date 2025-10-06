Write-Host "=== CPU / Hypervisor ===" -ForegroundColor Cyan
Get-CimInstance Win32_ComputerSystem | Select-Object Manufacturer,Model,HypervisorPresent
Get-CimInstance Win32_Processor | Select-Object Name,VirtualizationFirmwareEnabled,SecondLevelAddressTranslationExtensions
(systeminfo) -split "`r`n" | Select-String -SimpleMatch "Hyper-V Requirements","Virtualization Enabled In Firmware","A hypervisor has been detected"

Write-Host "`n=== Boot config (bcdedit) ===" -ForegroundColor Cyan
bcdedit /enum {current} | Select-String -Pattern "hypervisorlaunchtype","hypervisordebug","nx"

Write-Host "`n=== Windows Features (state) ===" -ForegroundColor Cyan
$features = "Microsoft-Hyper-V-All","HypervisorPlatform","VirtualMachinePlatform","Microsoft-Windows-Subsystem-Linux","Containers","Microsoft-Hyper-V-Tools-All","Microsoft-Hyper-V-Management-PowerShell","Microsoft-Hyper-V-Hypervisor"
Get-WindowsOptionalFeature -Online |
  Where-Object { $features -contains $_.FeatureName } |
  Select-Object FeatureName,State | Format-Table -AutoSize

Write-Host "`n=== Key services ===" -ForegroundColor Cyan
Get-Service vmcompute,hns,LxssManager,vmms -ErrorAction SilentlyContinue | Select-Object Name,Status,StartType

Write-Host "`n=== WSL ===" -ForegroundColor Cyan
wsl --status 2>$null
wsl -l -v 2>$null