#Requires -RunAsAdministrator
$ErrorActionPreference = "Stop"

Write-Host "Repairing Windows image (DISM + SFC)..." -ForegroundColor Cyan
try { DISM /Online /Cleanup-Image /RestoreHealth } catch { Write-Warning $_ }
try { sfc /scannow } catch { Write-Warning $_ }
Write-Host "If repairs were made, reboot is recommended." -ForegroundColor Yellow





