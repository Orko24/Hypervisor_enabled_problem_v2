# Docker WSL2 Hypervisor Repair Tool

## Problem
Docker Desktop fails with "hypervisor not present" or WSL2 errors even though:
- Virtualization is enabled in BIOS
- Windows features appear enabled
- `systeminfo` shows virtualization support

This is a known issue on **Windows 11 Build 26100** where the Microsoft hypervisor fails to load despite correct configuration.

## Solution

### One-Click Repair (Recommended)
Run this script as Administrator. It will automatically reboot between phases:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\virt\repair-docker-hypervisor.ps1
```

The script will:
1. Set boot config to load hypervisor
2. Cleanly disable all virtualization features
3. Re-enable features one-by-one with reboots
4. Update WSL to version 2
5. Verify Docker functionality

**Total time:** ~15-20 minutes (4 reboots)

### Manual Repair (If Script Fails)
If you prefer manual control or the script errors:

#### Step 1: Fix Boot Config
```powershell
bcdedit /set '{current}' hypervisorlaunchtype auto
bcdedit /set '{default}' hypervisorlaunchtype auto
shutdown /r /t 0
```

#### Step 2: Disable Features
```powershell
dism /online /disable-feature /featurename:VirtualMachinePlatform /norestart
dism /online /disable-feature /featurename:Microsoft-Windows-Subsystem-Linux /norestart
dism /online /disable-feature /featurename:HypervisorPlatform /norestart
shutdown /r /t 0
```

#### Step 3: Enable VirtualMachinePlatform
```powershell
dism /online /enable-feature /featurename:VirtualMachinePlatform /all /norestart
shutdown /r /t 0
```

#### Step 4: Enable WSL
```powershell
dism /online /enable-feature /featurename:Microsoft-Windows-Subsystem-Linux /all /norestart
shutdown /r /t 0
```

#### Step 5: Enable HypervisorPlatform
```powershell
dism /online /enable-feature /featurename:HypervisorPlatform /all /norestart
shutdown /r /t 0
```

#### Step 6: Verify & Update WSL
```powershell
Get-CimInstance Win32_ComputerSystem | Select-Object HypervisorPresent
wsl --update --web-download
wsl --set-default-version 2
wsl --shutdown
```

#### Step 7: Configure Docker Desktop
1. Open Docker Desktop
2. Settings → General → Enable "Use the WSL 2 based engine"
3. Settings → Resources → WSL Integration → Enable your distro
4. Restart Docker Desktop

#### Step 8: Test
```powershell
docker version
docker run --rm hello-world
```

## Diagnostics
Run diagnostics to capture full system state (saves log to `scripts/logs/`):

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\virt\diagnose-virtualization.ps1
```

## Additional Scripts

| Script | Purpose |
|--------|---------|
| `diagnose-virtualization.ps1` | Full system diagnostics with log output |
| `fix-boot-hypervisor.ps1` | Fix bcdedit hypervisor settings |
| `disable-virt-features.ps1` | Disable all virtualization features |
| `enable-vmp.ps1` | Enable VirtualMachinePlatform |
| `enable-wsl.ps1` | Enable WSL |
| `enable-hypervisorplatform.ps1` | Enable HypervisorPlatform |
| `update-wsl.ps1` | Update WSL and set default to v2 |
| `validate-docker.ps1` | Test Docker functionality |
| `check-vbs.ps1` | Check VBS/Credential Guard conflicts |
| `repair-image.ps1` | Repair Windows image (DISM + SFC) |

All scripts support `-Restart` flag for automatic reboot.

## Troubleshooting

### HypervisorPresent Still False
1. Check BIOS settings:
   - Intel VT-x / AMD-V enabled
   - VT-d / AMD IOMMU enabled
   - Secure Boot may need to be disabled temporarily

2. Repair Windows image:
   ```powershell
   DISM /Online /Cleanup-Image /RestoreHealth
   sfc /scannow
   shutdown /r /t 0
   ```

3. Check for conflicting software:
   - Uninstall VirtualBox, VMware Workstation, or other hypervisors
   - Disable antivirus hypervisor protection temporarily

### Docker Still Fails
- Ensure Docker Desktop is using WSL 2 engine (Settings → General)
- Check WSL distro is running version 2: `wsl -l -v`
- Reinstall Docker Desktop if needed

### Error 50 on Microsoft-Hyper-V-Hypervisor
This is expected and harmless. Docker only needs `HypervisorPlatform`, not the full Hyper-V role.

## Prevention
- Avoid toggling Windows features from the GUI (use DISM)
- Always reboot after feature changes
- Keep WSL updated: `wsl --update`
- Keep Docker Desktop updated

## System Requirements
- Windows 11 Build 26100+ (or Windows 10 with WSL2 support)
- CPU with virtualization support (Intel VT-x or AMD-V)
- Virtualization enabled in BIOS/UEFI
- Administrator privileges

## Known Issues
- Build 26100 has unstable Hyper-V/WSL2 integration
- Some insider builds require multiple repair cycles
- Secure Boot may block some bcdedit changes (safe to ignore)

## Credits
Built to fix the persistent "hypervisor not present" bug on Windows 11 Build 26100.
