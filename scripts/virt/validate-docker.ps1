#Requires -RunAsAdministrator
$ErrorActionPreference = "Continue"

Write-Host "Validating Docker Desktop + WSL integration..." -ForegroundColor Cyan
try { Get-Service vmcompute,hns,LxssManager | Select-Object Name,Status | Format-Table -AutoSize } catch { }
Write-Host
try { docker version } catch { Write-Warning "docker version failed (is Docker Desktop running?)" }
Write-Host
try { docker info } catch { Write-Warning "docker info failed" }
Write-Host
try { docker run --rm hello-world } catch { Write-Warning "hello-world run failed" }





