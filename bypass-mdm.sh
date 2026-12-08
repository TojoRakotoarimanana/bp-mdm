#!/bin/bash

# Define color codes
RED='\033[1;31m'
GRN='\033[1;32m'
BLU='\033[1;34m'
YEL='\033[1;33m'
PUR='\033[1;35m'
CYAN='\033[1;36m'
NC='\033[0m'

# Auto-detect volumes dynamically
detect_volumes() {
    # In Recovery mode, use diskutil to find mounted volumes
    if [ -f /System/Library/CoreServices/Recovery.plist ]; then
        # We're in Recovery mode
        SYSTEM_VOL=$(diskutil list | grep -i "apfs" | grep -i "system" | awk '{print $(NF)}' | head -1)
        if [ -z "$SYSTEM_VOL" ]; then
            # Fallback to common Recovery mount points
            if [ -f "/Volumes/Macintosh HD/etc/hosts" ]; then
                SYSTEM_VOL="/Volumes/Macintosh HD"
            elif [ -f "/Volumes/System/etc/hosts" ]; then
                SYSTEM_VOL="/Volumes/System"
            elif [ -f "/etc/hosts" ]; then
                SYSTEM_VOL="/"
            else
                # Last resort - find first volume with etc/hosts
                SYSTEM_VOL=$(find /Volumes -maxdepth 2 -name "hosts" -type f 2>/dev/null | head -1 | xargs dirname | xargs dirname)
            fi
        fi
    else
        # Normal mode - use mount
        SYSTEM_VOL=$(mount | grep -i "apfs.*system" | head -1 | awk '{print $3}')
        if [ -z "$SYSTEM_VOL" ] && [ -d "/System/Volumes/Data" ]; then
            SYSTEM_VOL="/System/Volumes/Data"
        fi
    fi

    # Ensure SYSTEM_VOL is set
    if [ -z "$SYSTEM_VOL" ]; then
        SYSTEM_VOL="/"
    fi

    # Find Data volume mount point
    DATA_VOL=$(mount | grep -i "apfs.*data" | head -1 | awk '{print $3}')
    if [ -z "$DATA_VOL" ]; then
        # In Recovery, Data is usually on the main volume
        if [ -f "/Volumes/Macintosh HD - Data/etc/hosts" ]; then
            DATA_VOL="/Volumes/Macintosh HD - Data"
        elif [ -f "/Volumes/Data/etc/hosts" ]; then
            DATA_VOL="/Volumes/Data"
        else
            DATA_VOL="$SYSTEM_VOL"
        fi
    fi

    export SYSTEM_VOL DATA_VOL
}

# Display header
echo -e "${CYAN}Bypass MDM By Assaf Dori (assafdori.com)${NC}"
echo ""

# Detect volumes
detect_volumes
echo -e "${BLU}Detected volumes: System=$SYSTEM_VOL, Data=$DATA_VOL${NC}"

# Prompt user for choice
PS3='Please enter your choice: '
options=("Bypass MDM from Recovery" "Reboot & Exit")
select opt in "${options[@]}"; do
    case $opt in
        "Bypass MDM from Recovery")
            # Bypass MDM from Recovery
            echo -e "${YEL}Bypass MDM from Recovery"
            if [ -d "$SYSTEM_VOL/Volumes/Macintosh HD - Data" ]; then
                diskutil rename "Macintosh HD - Data" "Data"
            fi

            # Create Temporary User
            echo -e "${NC}Create a Temporary User"
            read -p "Enter Temporary Fullname (Default is 'Apple'): " realName
            realName="${realName:=Apple}"
            read -p "Enter Temporary Username (Default is 'Apple'): " username
            username="${username:=Apple}"
            read -p "Enter Temporary Password (Default is '1234'): " passw
            passw="${passw:=1234}"

            # Create User
            dscl_path="$DATA_VOL/private/var/db/dslocal/nodes/Default"
            echo -e "${GRN}Creating Temporary User"
            dscl -f "$dscl_path" localhost -create "/Local/Default/Users/$username"
            dscl -f "$dscl_path" localhost -create "/Local/Default/Users/$username" UserShell "/bin/zsh"
            dscl -f "$dscl_path" localhost -create "/Local/Default/Users/$username" RealName "$realName"
            dscl -f "$dscl_path" localhost -create "/Local/Default/Users/$username" UniqueID "501"
            dscl -f "$dscl_path" localhost -create "/Local/Default/Users/$username" PrimaryGroupID "20"
            mkdir "$DATA_VOL/Users/$username"
            dscl -f "$dscl_path" localhost -create "/Local/Default/Users/$username" NFSHomeDirectory "/Users/$username"
            dscl -f "$dscl_path" localhost -passwd "/Local/Default/Users/$username" "$passw"
            dscl -f "$dscl_path" localhost -append "/Local/Default/Groups/admin" GroupMembership $username

            # Block MDM domains
            echo "0.0.0.0 deviceenrollment.apple.com" >> "$SYSTEM_VOL/etc/hosts"
            echo "0.0.0.0 mdmenrollment.apple.com" >> "$SYSTEM_VOL/etc/hosts"
            echo "0.0.0.0 iprofiles.apple.com" >> "$SYSTEM_VOL/etc/hosts"
            echo -e "${GRN}Successfully blocked MDM & Profile Domains"

            # Remove configuration profiles
            touch "$DATA_VOL/private/var/db/.AppleSetupDone"
            mkdir -p "$DATA_VOL/var/db/ConfigurationProfiles/Settings"
            rm -rf "$DATA_VOL/var/db/ConfigurationProfiles/Settings/.cloudConfigHasActivationRecord"
            rm -rf "$DATA_VOL/var/db/ConfigurationProfiles/Settings/.cloudConfigRecordFound"
            touch "$DATA_VOL/var/db/ConfigurationProfiles/Settings/.cloudConfigProfileInstalled"
            touch "$DATA_VOL/var/db/ConfigurationProfiles/Settings/.cloudConfigRecordNotFound"

            echo -e "${GRN}MDM enrollment has been bypassed!${NC}"
            echo -e "${NC}Exit terminal and reboot your Mac.${NC}"
            break
            ;;
        "Disable Notification (SIP)")
            # Disable Notification (SIP)
            echo -e "${RED}Please Insert Your Password To Proceed${NC}"
            sudo rm /var/db/ConfigurationProfiles/Settings/.cloudConfigHasActivationRecord
            sudo rm /var/db/ConfigurationProfiles/Settings/.cloudConfigRecordFound
            sudo touch /var/db/ConfigurationProfiles/Settings/.cloudConfigProfileInstalled
            sudo touch /var/db/ConfigurationProfiles/Settings/.cloudConfigRecordNotFound
            break
            ;;
        "Disable Notification (Recovery)")
            # Disable Notification (Recovery)
            rm -rf /Volumes/Macintosh\ HD/var/db/ConfigurationProfiles/Settings/.cloudConfigHasActivationRecord
            rm -rf /Volumes/Macintosh\ HD/var/db/ConfigurationProfiles/Settings/.cloudConfigRecordFound
            touch /Volumes/Macintosh\ HD/var/db/ConfigurationProfiles/Settings/.cloudConfigProfileInstalled
            touch /Volumes/Macintosh\ HD/var/db/ConfigurationProfiles/Settings/.cloudConfigRecordNotFound
            break
            ;;
        "Check MDM Enrollment")
            # Check MDM Enrollment
            echo ""
            echo -e "${GRN}Check MDM Enrollment. Error is success${NC}"
            echo ""
            echo -e "${RED}Please Insert Your Password To Proceed${NC}"
            echo ""
            sudo profiles show -type enrollment
            break
            ;;
        "Reboot & Exit")
            # Reboot & Exit
            echo "Rebooting..."
            reboot
            break
            ;;
        *) echo "Invalid option $REPLY" ;;
    esac
done
