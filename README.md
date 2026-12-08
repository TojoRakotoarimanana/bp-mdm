# MDM Bypass for macOS

Bypass Mobile Device Management (MDM) enrollment in Recovery Mode. Works on Big Sur through Golden Gate.

![mdm-screen](https://raw.githubusercontent.com/TojoRakotoarimanana/bp-mdm/main/mdm-screen.png)

## Features

- Universal volume detection across macOS 11-15
- Input validation for usernames and passwords
- Automatic UID conflict resolution
- Duplicate entry prevention in hosts file
- Color-coded status messages
- Comprehensive error handling

## Prerequisites

- Erase the drive before starting (recommended)
- Reinstall macOS from external drive (recommended)
- Recovery Mode access

## Usage

### Quick Start

1. Force shutdown your Mac
2. Boot to Recovery Mode:
   - **Apple Silicon**: Hold Power button until "Loading startup options"
   - **Intel**: Hold `CMD + R` during boot
3. Connect to WiFi
4. Open Terminal (Utilities menu)
5. Run:
```bash
curl -L https://raw.githubusercontent.com/TojoRakotoarimanana/bp-mdm/main/mdm-bypass.sh | bash
```
6. Select option 1 and follow prompts
7. Reboot when complete

### User Setup

Press Enter for defaults:
- **Fullname**: Apple
- **Username**: Apple  
- **Password**: 1234

### After Reboot

1. Login with temporary account (Apple / 1234)
2. Skip all setup prompts
3. Create your real admin account in Settings
4. Delete the temporary Apple profile
5. Done!

## Troubleshooting

**Volume detection fails**
- Ensure you're in Recovery Mode (not normal boot)
- Verify macOS is installed
- Check drive visibility in Disk Utility

**Permission denied**
- Run from Terminal in Recovery Mode (has elevated privileges)
- Ensure script is executable: `chmod +x mdm-bypass.sh`

**Invalid username/password**
- Username: letters, numbers, underscore, hyphen only (start with letter/underscore)
- Password: minimum 4 characters
- Press Enter for defaults if unsure

## Disclaimer

This tool bypasses local MDM configuration. Your device's serial number will still appear in organizational inventory. Use responsibly on personal devices only.

## License

Provided as-is for educational purposes.
