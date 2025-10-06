# Quick Fix: Docker Hypervisor Not Present

## TL;DR - One Command
```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\virt\repair-docker-hypervisor.ps1
```
Run as Admin. Script auto-reboots 4 times. Takes ~15 min total.

---

## If That Fails - Manual Steps

### 1. Fix boot (run as Admin, then reboot)
```powershell
bcdedit /set '{current}' hypervisorlaunchtype auto
bcdedit /set '{default}' hypervisorlaunchtype auto
shutdown /r /t 0
```

### 2. Disable features (reboot after)
```powershell
dism /online /disable-feature /featurename:VirtualMachinePlatform /norestart
dism /online /disable-feature /featurename:Microsoft-Windows-Subsystem-Linux /norestart
dism /online /disable-feature /featurename:HypervisorPlatform /norestart
shutdown /r /t 0
```

### 3. Enable VMP (reboot after)
```powershell
dism /online /enable-feature /featurename:VirtualMachinePlatform /all /norestart
shutdown /r /t 0
```

### 4. Enable WSL (reboot after)
```powershell
dism /online /enable-feature /featurename:Microsoft-Windows-Subsystem-Linux /all /norestart
shutdown /r /t 0
```

### 5. Enable HypervisorPlatform (reboot after)
```powershell
dism /online /enable-feature /featurename:HypervisorPlatform /all /norestart
shutdown /r /t 0
```

### 6. Verify & update WSL
```powershell
Get-CimInstance Win32_ComputerSystem | Select-Object HypervisorPresent
wsl --update --web-download
wsl --set-default-version 2
```

### 7. Test Docker
```powershell
docker run --rm hello-world
```

---

## Why This Happens
Windows 11 Build 26100 has a bug where the hypervisor doesn't load even when everything is "enabled." Clean reinstall of features fixes it.

## Next Time
Just run the script. Bookmark this file.
