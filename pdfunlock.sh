#!/bin/bash

# Auto-installer check: Jodi script-ti globally install na thake
if [ "$0" != "$PREFIX/bin/pdfunlock" ]; then
    clear
    echo -e "\e[1;36mSetting up PDF Unlocker for the first time...\e[0m\n"
    
    # Storage permission check
    [ ! -d "/sdcard/Download" ] && termux-setup-storage

    # Ghostscript dependency auto-install
    if ! command -v gs &> /dev/null; then
        echo -e "\e[1;33mInstalling Ghostscript...\e[0m"
        pkg update -y && pkg install ghostscript -y
    fi

    # Auto-copy to global bin path
    cp "$0" "$PREFIX/bin/pdfunlock"
    chmod +x "$PREFIX/bin/pdfunlock"
    
    echo -e "\e[1;32m\n[SUCCESS] Setup Completed!\e[0m"
    echo -e "From now on, you can simply type \e[1;33mpdfunlock\e[0m anytime.\n"
    sleep 2
fi

# Main PDF Unlocker Logic
TARGET_DIR="/sdcard/Download"

clear
echo -e "\e[1;34m======================================\e[0m"
echo -e "\e[1;36m       PDF SECURITY PURGER (GS)       \e[0m"
echo -e "\e[1;34m======================================\e[0m"
echo -e "\e[1;33mScanning folder:\e[0m $TARGET_DIR\n"

cd "$TARGET_DIR" || { echo "Directory not accessible!"; exit 1; }

mapfile -t files < <(find . -maxdepth 1 -iname "*.pdf" ! -name "unlocked_*" -printf "%f\n" | sort)

if [ ${#files[@]} -eq 0 ]; then
    echo -e "\e[1;31mNo PDF files found in Download folder!\e[0m"
    exit 1
fi

echo -e "\e[1;32mAvailable PDF Files:\e[0m"
for i in "${!files[@]}"; do
    printf "\e[1;33m[%2d]\e[0m %s\n" "$((i+1))" "${files[$i]}"
done

echo ""
read -p "Select PDF number to unlock (or 'q' to quit): " choice

if [[ "$choice" =~ ^[0-9]+$ ]] && [ "$choice" -ge 1 ] && [ "$choice" -le "${#files[@]}" ]; then
    selected_file="${files[$((choice-1))]}"
    output_file="unlocked_${selected_file}"

    echo -e "\n\e[1;36mProcessing:\e[0m $selected_file"
    
    gs -sDEVICE=pdfwrite \
       -dPDFSETTINGS=/prepress \
       -dCompatibilityLevel=1.4 \
       -dNOPAUSE \
       -dQUIET \
       -dBATCH \
       -sOutputFile="$output_file" "$selected_file"

    if [ $? -eq 0 ]; then
        echo -e "\e[1;32m[SUCCESS]\e[0m Unlocked PDF saved as: \e[1;37m$output_file\e[0m\n"
    else
        echo -e "\e[1;31m[FAILED]\e[0m Ghostscript error during execution.\n"
    fi
else
    echo -e "\e[1;31mExiting / Invalid selection.\e[0m"
fi
