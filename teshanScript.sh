#!/bin/bash
# ---------------- COLORS ----------------
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
WHITE='\033[1;37m'
RESET='\033[0m'

# ---------------- LOG FILE ----------------
LOG_FILE="$HOME/.teshanos_log.txt"

# ---------------- THEMES ----------------
THEME="dark"
set_theme() {
    case $1 in
        dark) RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; BLUE='\033[0;34m'; CYAN='\033[0;36m'; MAGENTA='\033[0;35m'; WHITE='\033[1;37m'; ;;
        green) RED='\033[0;92m'; GREEN='\033[0;32m'; YELLOW='\033[1;92m'; BLUE='\033[0;32m'; CYAN='\033[0;32m'; MAGENTA='\033[0;32m'; WHITE='\033[0;32m'; ;;
        cyan) RED='\033[0;36m'; GREEN='\033[0;36m'; YELLOW='\033[1;36m'; BLUE='\033[0;36m'; CYAN='\033[0;96m'; MAGENTA='\033[0;36m'; WHITE='\033[1;36m'; ;;
        matrix) RED='\033[0;92m'; GREEN='\033[0;32m'; YELLOW='\033[1;92m'; BLUE='\033[0;92m'; CYAN='\033[0;32m'; MAGENTA='\033[0;92m'; WHITE='\033[0;92m'; ;;
    esac
}

# ---------------- ASCII BANNER ----------------
ascii_banner() {
banner=" 
▄▄▄▄▄▄▄▄ ..▄▄ ·  ▄ .▄ ▄▄▄·  ▐ ▄     .▄▄ ·  ▄▄· ▄▄▄  ▪   ▄▄▄·▄▄▄▄▄
•██  ▀▄.▀·▐█ ▀. ██▪▐█▐█ ▀█ •█▌▐█    ▐█ ▀. ▐█ ▌▪▀▄ █·██ ▐█ ▄█•██  
 ▐█.▪▐▀▀▪▄▄▀▀▀█▄██▀▐█▄█▀▀█ ▐█▐▐▌    ▄▀▀▀█▄██ ▄▄▐▀▀▄ ▐█· ██▀· ▐█.▪
 ▐█▌·▐█▄▄▌▐█▄▪▐███▌▐▀▐█ ▪▐▌██▐█▌    ▐█▄▪▐█▐███▌▐█•█▌▐█▌▐█▪·• ▐█▌·
 ▀▀▀  ▀▀▀  ▀▀▀▀ ▀▀▀ · ▀  ▀ ▀▀ █▪     ▀▀▀▀ ·▀▀▀ .▀  ▀▀▀▀.▀    ▀▀▀    "

for ((i=0; i<${#banner}; i++)); do
    echo -n "${banner:$i:1}"
    sleep 0.002
done
echo -e "\n"
}

# ---------------- UTILITY ----------------
log_command() { echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" >> "$LOG_FILE"; }
beep() { echo -ne "\a"; }

progress_bar() {
    echo -ne "["
    for ((i=0; i<50; i++)); do
        echo -ne "#"
        sleep 0.02
    done
    echo -ne "] 100% Complete\n"
    beep
}

# ---------------- TOOLS ----------------
network_scan() {
    read -p "Enter subnet (e.g., 192.168.1): " subnet
    if [[ ! $subnet =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
        echo -e "${RED}Invalid subnet format! Use like 192.168.1${RESET}"
        return
    fi
    echo -e "${YELLOW}Scanning $subnet.0/24...${RESET}"
    for i in {1..254}; do
        (ping -c 1 -W 1 "$subnet.$i" &>/dev/null && echo "${GREEN}$subnet.$i is alive${RESET}") &
    done
    progress_bar
    wait
    echo -e "${BLUE}Scan complete!${RESET}"; beep
}

generate_password() {
    read -p "Enter password length: " len
    pass=$(< /dev/urandom tr -dc 'A-Za-z0-9!@#$%^&*' | head -c $len)
    echo -e "${CYAN}Generated Password: ${pass}${RESET}"
    if [[ ${#pass} -ge 12 ]]; then echo -e "${GREEN}Strength: Strong${RESET}"
    elif [[ ${#pass} -ge 8 ]]; then echo -e "${YELLOW}Strength: Medium${RESET}"
    else echo -e "${RED}Strength: Weak${RESET}"; fi
    beep
}

file_manager() {
    echo -e "${BLUE}Mini File Manager:${RESET}"
    echo "Commands: list | delete | copy | move"
    read -p "Enter command: " fcmd
    case $fcmd in
        list) ls -lah ;;
        delete) read -p "File to delete: " f; rm -i "$f" ;;
        copy) read -p "Source: " src; read -p "Destination: " dest; cp "$src" "$dest" ;;
        move) read -p "Source: " src; read -p "Destination: " dest; mv "$src" "$dest" ;;
        *) echo "Invalid file command" ;;
    esac
    beep
}

command_stats() {
    echo -e "${YELLOW}Most used commands:${RESET}"
    if [ -f "$LOG_FILE" ]; then
        awk '{print $3}' "$LOG_FILE" | sort | uniq -c | sort -nr | head
    else
        echo "No commands logged yet."
    fi
    beep
}

whois_lookup() { read -p "Enter domain/IP: " target; whois $target; beep; }
nslookup_tool() { read -p "Enter domain: " domain; nslookup $domain; beep; }
traceroute_tool() { read -p "Enter IP/domain: " target; traceroute $target; beep; }

portscan_tool() {
    read -p "Enter target IP: " target
    read -p "Start port: " start
    read -p "End port: " end
    echo -e "${YELLOW}Scanning ports $start-$end on $target...${RESET}"
    for ((port=$start; port<=$end; port++)); do
        (timeout 1 bash -c "echo > /dev/tcp/$target/$port" 2>/dev/null && echo "${GREEN}Port $port is open${RESET}") &
    done
    progress_bar
    wait
    echo -e "${BLUE}Port scan complete!${RESET}"; beep
}

ipinfo_tool() { echo -e "${YELLOW}Fetching public IP info...${RESET}"; curl -s https://ipinfo.io; beep; }

# ---------------- MINI SAFE HACKING LAB ----------------
safe_lab() {
    echo -e "${MAGENTA}=== Mini Safe Hacking Lab ===${RESET}"
    echo "1) Password Strength Test"
    echo "2) IP Info Automation"
    echo "3) DNS Brute Force Simulation"
    echo "4) Port Brute Force Simulation"
    read -p "Choose challenge: " lab
    case $lab in
        1) read -p "Enter password to test: " p; [[ ${#p} -ge 12 ]] && echo -e "${GREEN}Strong${RESET}" || echo -e "${RED}Weak${RESET}" ;;
        2) read -p "Enter IP: " ip; curl -s ipinfo.io/$ip ;;
        3) echo -e "${YELLOW}Simulating DNS brute force...${RESET}"; sleep 1; echo "Done! (Safe)" ;;
        4) read -p "Enter target IP for simulation: " tip; echo -e "${YELLOW}Simulating port brute force on $tip...${RESET}"; sleep 1; echo "Done! (Safe)" ;;
        *) echo "Invalid choice" ;;
    esac
    beep
}

# ---------------- AUTO ALIASES ----------------
alias scan='network_scan'
alias pw='generate_password'
alias fm='file_manager'
alias stats='command_stats'
alias whois_os='whois_lookup'
alias ns='nslookup_tool'
alias trace='traceroute_tool'
alias port='portscan_tool'
alias ipinfo='ipinfo_tool'
alias lab='safe_lab'
alias theme='set_theme'

# ---------------- MENU ----------------
teshanos_menu() {
    echo -e "${MAGENTA}"
    echo "=== TeshanOS v9 ULTRA Menu ==="
    echo "1) Network Scan"
    echo "2) Password Generator"
    echo "3) File Manager"
    echo "4) Command Stats"
    echo "5) Whois Lookup"
    echo "6) DNS Lookup"
    echo "7) Traceroute"
    echo "8) Port Scanner"
    echo "9) Public IP Info"
    echo "10) Mini Safe Hacking Lab"
    echo "11) Change Theme"
    echo "12) Exit"
    echo -e "${RESET}"
    read -p "Choose option or alias: " choice
    log_command "$choice"
    case $choice in
        1) network_scan ;;
        2) generate_password ;;
        3) file_manager ;;
        4) command_stats ;;
        5) whois_lookup ;;
        6) nslookup_tool ;;
        7) traceroute_tool ;;
        8) portscan_tool ;;
        9) ipinfo_tool ;;
        10) safe_lab ;;
        11) echo "Themes: dark | green | cyan | matrix"; read t; set_theme $t ;;
        12|exit) echo -e "${RED}Exiting TeshanOS...${RESET}"; exit ;;
        scan|pw|fm|stats|whois_os|ns|trace|port|ipinfo|lab|theme) eval $choice ;;
        *) echo "Unknown command"; beep ;;
    esac
}

# ---------------- MAIN LOOP ----------------
ascii_banner
while true; do
    teshanos_menu
done
