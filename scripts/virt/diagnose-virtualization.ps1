#Requires -RunAsAdministrator
$ErrorActionPreference = "Stop"

param(
    [string]$LogPath
)

function Write-Section {
    param([string]$Title)
    Write-Host "`n=== $Title ===" -ForegroundColor Cyan
}

function Ensure-LogPath {
    param([string]$ProvidedPath)
    if ([string]::IsNullOrWhiteSpace($ProvidedPath)) {
        $timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
        $logsDir = Join-Path -Path (Join-Path -Path $PSScriptRoot -ChildPath "..") -ChildPath "logs"
        New-Item -ItemType Directory -Force -Path $logsDir | Out-Null
        return (Join-Path -Path $logsDir -ChildPath "diagnostics_$timestamp.txt")
    }
    $dir = Split-Path -Path $ProvidedPath -Parent
    if (-not (Test-Path -Path $dir)) {
        New-Item -ItemType Directory -Force -Path $dir | Out-Null
    }
    return $ProvidedPath
}

$resolvedLogPath = Ensure-LogPath -ProvidedPath $LogPath

Start-Transcript -Path $resolvedLogPath -Append | Out-Null
try {
    Write-Section "OS Build"
    try {
        $cv = Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion"
        [PSCustomObject]@{
            ProductName     = $cv.ProductName
            DisplayVersion  = $cv.DisplayVersion
            EditionID       = $cv.EditionID
            ReleaseId       = $cv.ReleaseId
            CurrentBuild    = $cv.CurrentBuild
            BuildLabEx      = $cv.BuildLabEx
            Composition     = $cv.CompositionEditionID
        } | Format-List
    } catch {
        Write-Warning "Unable to read CurrentVersion registry: $($_.Exception.Message)"
    }

    Write-Section "CPU / Hypervisor"
    Get-CimInstance Win32_ComputerSystem | Select-Object Manufacturer,Model,HypervisorPresent | Format-List
    Get-CimInstance Win32_Processor | Select-Object Name,VirtualizationFirmwareEnabled,SecondLevelAddressTranslationExtensions | Format-List
    Write-Host
    try {
        $siLines = (systeminfo.exe) -split "`r`n"
        $siLines | Select-String -SimpleMatch "Hyper-V Requirements","Virtualization Enabled In Firmware","A hypervisor has been detected" | ForEach-Object { $_.ToString() }
    } catch {
        Write-Warning "systeminfo.exe failed: $($_.Exception.Message)"
    }

    Write-Section "Boot config (bcdedit)"
    try {
        bcdedit /enum {current} | Select-String -Pattern "hypervisorlaunchtype","hypervisordebug","nx","nointegritychecks" | ForEach-Object { $_.ToString() }
    } catch {
        Write-Warning "bcdedit failed: $($_.Exception.Message)"
    }

    Write-Section "Windows Features"
    $features = @(
        "Microsoft-Hyper-V-All",
        "Microsoft-Hyper-V-Hypervisor",
        "Microsoft-Hyper-V-Tools-All",
        "Microsoft-Hyper-V-Management-PowerShell",
        "HypervisorPlatform",
        "VirtualMachinePlatform",
        "Microsoft-Windows-Subsystem-Linux",
        "Containers"
    )
    try {
        Get-WindowsOptionalFeature -Online |
            Where-Object { $features -contains $_.FeatureName } |
            Select-Object FeatureName,State | Format-Table -AutoSize
    } catch {
        Write-Warning "Get-WindowsOptionalFeature failed: $($_.Exception.Message)"
    }

    Write-Section "Key Services"
    Get-Service vmcompute,hns,LxssManager,vmms -ErrorAction SilentlyContinue |
        Select-Object Name,Status,StartType | Format-Table -AutoSize

    Write-Section "WSL"
    try { & wsl.exe --status 2>$null } catch { Write-Warning "wsl --status failed: $($_.Exception.Message)" }
    try { & wsl.exe -l -v 2>$null } catch { Write-Warning "wsl -l -v failed: $($_.Exception.Message)" }
    try { & wsl.exe --version 2>$null } catch { }

    Write-Section "VBS / Credential Guard"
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
    } catch { }

    Write-Section "Third-party hypervisor drivers"
    try {
        Get-CimInstance Win32_SystemDriver |
            Where-Object { $_.Name -match 'vbox|vmware' } |
            Select-Object Name,State,PathName | Format-Table -AutoSize
    } catch {
        Write-Warning "Driver query failed: $($_.Exception.Message)"
    }

    Write-Host "`nDiagnostics written to: $resolvedLogPath" -ForegroundColor Green
} finally {
    try { Stop-Transcript | Out-Null } catch { }
}





