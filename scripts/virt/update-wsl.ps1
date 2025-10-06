#Requires -RunAsAdministrator
$ErrorActionPreference = "Stop"

Write-Host "Updating WSL and setting default to WSL2..." -ForegroundColor Cyan
try { & wsl.exe --update --web-download } catch { Write-Warning "wsl --update failed: $($_.Exception.Message)" }
try { & wsl.exe --set-default-version 2 } catch { Write-Warning "wsl --set-default-version failed: $($_.Exception.Message)" }
try { & wsl.exe --shutdown } catch { }
try { & wsl.exe -l -v } catch { }





