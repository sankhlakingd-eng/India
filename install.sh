#!/bin/bash

# ==========================================
# 🎨 Premium GUI Colors Setup
# ==========================================
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
BOLD='\033[1m'
NC='\033[0m'

YML_FILE="windows10.yml"

# ==========================================
# 🖥️ GUI Helper Functions
# ==========================================
print_header() {
    clear
    echo -e "${CYAN}╔══════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${NC}        ${BOLD}${YELLOW}🚀 DOCKER WINDOWS AUTO INSTALLER 🚀${NC}        ${CYAN}║${NC}"
    echo -e "${CYAN}╚══════════════════════════════════════════════════════════╝${NC}"
    echo ""
}

print_sub_header() {
    local title=$1
    clear
    echo -e "${CYAN}══════════════════════════════════════════════════════════${NC}"
    echo -e "  ${BOLD}${YELLOW}👉 ${title}${NC}"
    echo -e "${CYAN}══════════════════════════════════════════════════════════${NC}"
    echo ""
}

print_step() {
    local step=$1
    local total=$2
    local text=$3
    echo -e "  ${BLUE}[${step}/${total}]${NC} ${CYAN}🔄 ${text}${NC}"
}

print_success() {
    echo -e "  ${GREEN}✅ Success!${NC}\n"
}

print_error() {
    echo -e "\n  ${RED}❌ Error: $1${NC}\n"
}

# ==========================================
# 🛡️ Root Privilege Check
# ==========================================
if [ "$EUID" -ne 0 ]; then
    echo -e "${RED}❌ Error: Is script ko root privileges chahiye.${NC}"
    echo -e "${YELLOW}👉 Please run: sudo bash $0${NC}"
    read -p "Press Enter to close..."
    exit 1
fi

# ==========================================
# 🛠️ Common Setup Function (Asks for details & generates YML)
# ==========================================
ask_and_generate_yml() {
    local version=$1
    local container_name=$2
    
    echo -e "${YELLOW}╭──────────────────────────────────────────────────────╮${NC}"
    echo -e "${YELLOW}│${NC}  ${BOLD}Configuration Setup${NC}                                   ${YELLOW}│${NC}"
    echo -e "${YELLOW}╰──────────────────────────────────────────────────────╯${NC}"
    echo ""
    echo -ne "  ${CYAN}👤 Enter Windows Username (Default: Admin): ${NC}"
    read WIN_USER
    [ -z "$WIN_USER" ] && WIN_USER="Admin"
    
    echo -ne "  ${CYAN}🔑 Enter Windows Password (Default: admin@123): ${NC}"
    read -s WIN_PASS
    echo ""
    [ -z "$WIN_PASS" ] && WIN_PASS="admin@123"
    
    echo -ne "  ${CYAN}🌐 Enter Web Access Port (Default: 8006): ${NC}"
    read WEB_PORT
    [ -z "$WEB_PORT" ] && WEB_PORT="8006"
    
    echo -ne "  ${CYAN}🖥️  Enter RDP Port (Default: 3389): ${NC}"
    read RDP_PORT
    [ -z "$RDP_PORT" ] && RDP_PORT="3389"
    
    echo ""
    echo -e "${GREEN}✔ Configuration Saved!${NC}"
    sleep 1
    
    print_step 3 4 "Generating $YML_FILE"
    cat << EOF > $YML_FILE
services:
  windows:
    image: dockurr/windows
    container_name: ${container_name}
    environment:
      VERSION: "${version}"
      USERNAME: "${WIN_USER}"
      PASSWORD: "${WIN_PASS}"
      RAM_SIZE: "4G"
      CPU_CORES: "4"
      DISK_SIZE: "400G"
      DISK2_SIZE: "100G"
    devices:
      - /dev/kvm
      - /dev/net/tun
    cap_add:
      - NET_ADMIN
    ports:
      - "${WEB_PORT}:8006"
      - "${RDP_PORT}:3389/tcp"
      - "${RDP_PORT}:3389/udp"
    stop_grace_period: 2m
EOF
    print_success
}

# ==========================================
# 🪟 Windows 10 Functions
# ==========================================
install_win10() {
    print_sub_header "📥 INSTALL WINDOWS 10"
    
    print_step 1 4 "Updating System Packages"
    apt-get update -y > /dev/null 2>&1
    print_success
    
    print_step 2 4 "Installing Docker"
    apt-get install -y docker.io docker-compose > /dev/null 2>&1
    systemctl enable docker > /dev/null 2>&1
    systemctl start docker > /dev/null 2>&1
    print_success
    
    ask_and_generate_yml "10" "windows"
    
    print_step 4 4 "Starting Windows 10"
    docker-compose -f $YML_FILE up -d > /dev/null 2>&1
    print_success
    
    SERVER_IP=$(hostname -I | awk '{print $1}')
    echo -e "${GREEN}╔══════════════════════════════════════════════════════════╗${NC}"
    echo -e "${GREEN}║${NC}              ${BOLD}🎉 WINDOWS 10 READY! 🎉${NC}                 ${GREEN}║${NC}"
    echo -e "${GREEN}╠══════════════════════════════════════════════════════════╣${NC}"
    echo -e "${GREEN}║${NC}  ${BOLD}🌐 Web:${NC} http://${SERVER_IP}:${WEB_PORT}                       ${GREEN}║${NC}"
    echo -e "${GREEN}║${NC}  ${BOLD}🖥️  RDP:${NC} ${SERVER_IP}:${RDP_PORT}                       ${GREEN}║${NC}"
    echo -e "${GREEN}╚══════════════════════════════════════════════════════════╝${NC}"
    read -p "Press Enter to continue..."
}

# ==========================================
# 🪟 Windows 11 Functions
# ==========================================
install_win11() {
    print_sub_header "📥 INSTALL WINDOWS 11"
    
    if [ -f "$YML_FILE" ]; then
        echo -e "${YELLOW}⚠️  Existing configuration found. Switching to Windows 11...${NC}"
        echo ""
        print_step 1 3 "Stopping & Removing Old Windows Container"
        docker-compose -f $YML_FILE down > /dev/null 2>&1
        print_success
        
        print_step 2 3 "Editing $YML_FILE to VERSION: 11"
        sed -i 's/VERSION: "10"/VERSION: "11"/g' $YML_FILE
        sed -i 's/container_name: windows/container_name: windows11/g' $YML_FILE
        print_success
        
        print_step 3 3 "Starting Windows 11"
        docker-compose -f $YML_FILE up -d > /dev/null 2>&1
        print_success
    else
        echo -e "${YELLOW}⚠️  No existing config. Fresh install for Windows 11...${NC}"
        echo ""
        print_step 1 4 "Updating System Packages"
        apt-get update -y > /dev/null 2>&1
        print_success
        
        print_step 2 4 "Installing Docker"
        apt-get install -y docker.io docker-compose > /dev/null 2>&1
        systemctl enable docker > /dev/null 2>&1
        systemctl start docker > /dev/null 2>&1
        print_success
        
        ask_and_generate_yml "11" "windows11"
        
        print_step 4 4 "Starting Windows 11"
        docker-compose -f $YML_FILE up -d > /dev/null 2>&1
        print_success
    fi
    
    SERVER_IP=$(hostname -I | awk '{print $1}')
    echo -e "${GREEN}╔══════════════════════════════════════════════════════════╗${NC}"
    echo -e "${GREEN}║${NC}              ${BOLD}🎉 WINDOWS 11 READY! 🎉${NC}                 ${GREEN}║${NC}"
    echo -e "${GREEN}╠══════════════════════════════════════════════════════════╣${NC}"
    echo -e "${GREEN}║${NC}  ${BOLD}🌐 Web:${NC} http://${SERVER_IP}:${WEB_PORT:-8006}                  ${GREEN}║${NC}"
    echo -e "${GREEN}║${NC}  ${BOLD}🖥️  RDP:${NC} ${SERVER_IP}:${RDP_PORT:-3389}                  ${GREEN}║${NC}"
    echo -e "${GREEN}╚══════════════════════════════════════════════════════════╝${NC}"
    read -p "Press Enter to continue..."
}

# ==========================================
# 🔄 Common Control Functions (Start, Stop, Update, Uninstall)
# ==========================================
start_windows() {
    print_sub_header "▶️  START WINDOWS"
    [ ! -f "$YML_FILE" ] && { print_error "Config file not found! Install first."; read -p "Press Enter..."; return; }
    print_step 1 1 "Starting Container"
    docker-compose -f $YML_FILE up -d > /dev/null 2>&1
    print_success
    read -p "Press Enter to continue..."
}

stop_windows() {
    print_sub_header "⏹️  STOP WINDOWS"
    [ ! -f "$YML_FILE" ] && { print_error "Config file not found!"; read -p "Press Enter..."; return; }
    print_step 1 1 "Stopping Container"
    docker-compose -f $YML_FILE stop > /dev/null 2>&1
    print_success
    read -p "Press Enter to continue..."
}

update_windows() {
    print_sub_header "🔄 UPDATE WINDOWS"
    [ ! -f "$YML_FILE" ] && { print_error "Config file not found!"; read -p "Press Enter..."; return; }
    print_step 1 2 "Pulling Latest Image"
    docker-compose -f $YML_FILE pull > /dev/null 2>&1
    print_success
    print_step 2 2 "Recreating Container"
    docker-compose -f $YML_FILE up -d > /dev/null 2>&1
    print_success
    read -p "Press Enter to continue..."
}

uninstall_windows() {
    print_sub_header "🗑️  UNINSTALL WINDOWS"
    [ ! -f "$YML_FILE" ] && { print_error "Nothing to uninstall!"; read -p "Press Enter..."; return; }
    print_step 1 2 "Stopping & Removing Container"
    docker-compose -f $YML_FILE down > /dev/null 2>&1
    print_success
    print_step 2 2 "Removing Configuration File"
    rm -f $YML_FILE
    print_success
    read -p "Press Enter to continue..."
}

# ==========================================
# 📋 Sub-Menus
# ==========================================
windows10_menu() {
    while true; do
        print_header
        echo -e "${CYAN}╔══════════════════════════════════════════════════════════╗${NC}"
        echo -e "${CYAN}║${NC}           ${BOLD}${YELLOW}🪟 WINDOWS 10 MANAGEMENT MENU 🪟${NC}           ${CYAN}║${NC}"
        echo -e "${CYAN}╠══════════════════════════════════════════════════════════╣${NC}"
        echo -e "${CYAN}║${NC}  ${GREEN}[1]${NC} 📥 Install Windows 10                               ${CYAN}║${NC}"
        echo -e "${CYAN}║${NC}  ${GREEN}[2]${NC} ▶️  Start Windows 10                                ${CYAN}║${NC}"
        echo -e "${CYAN}║${NC}  ${GREEN}[3]${NC} ⏹️  Stop Windows 10                                 ${CYAN}║${NC}"
        echo -e "${CYAN}║${NC}  ${GREEN}[4]${NC} 🔄 Update Windows 10                                ${CYAN}║${NC}"
        echo -e "${CYAN}║${NC}  ${GREEN}[5]${NC} 🗑️  Uninstall Windows 10                            ${CYAN}║${NC}"
        echo -e "${CYAN}║${NC}  ${RED}[6]${NC} 🔙 Back to Main Menu                                ${CYAN}║${NC}"
        echo -e "${CYAN}╚══════════════════════════════════════════════════════════╝${NC}"
        echo ""
        echo -ne "${YELLOW}👉 Enter your choice [1-6]: ${NC}"
        read choice
        
        case $choice in
            1) install_win10 ;;
            2) start_windows ;;
            3) stop_windows ;;
            4) update_windows ;;
            5) uninstall_windows ;;
            6) break ;;
            *) echo -e "\n  ${RED}❌ Invalid choice.${NC}"; sleep 1 ;;
        esac
    done
}

windows11_menu() {
    while true; do
        print_header
        echo -e "${CYAN}╔══════════════════════════════════════════════════════════╗${NC}"
        echo -e "${CYAN}║${NC}           ${BOLD}${YELLOW}🪟 WINDOWS 11 MANAGEMENT MENU 🪟${NC}           ${CYAN}║${NC}"
        echo -e "${CYAN}╠══════════════════════════════════════════════════════════╣${NC}"
        echo -e "${CYAN}║${NC}  ${GREEN}[1]${NC} 📥 Install Windows 11 (Auto Switch)                 ${CYAN}║${NC}"
        echo -e "${CYAN}║${NC}  ${GREEN}[2]${NC} ▶️  Start Windows 11                                ${CYAN}║${NC}"
        echo -e "${CYAN}║${NC}  ${GREEN}[3]${NC} ⏹️  Stop Windows 11                                 ${CYAN}║${NC}"
        echo -e "${CYAN}║${NC}  ${GREEN}[4]${NC} 🔄 Update Windows 11                                ${CYAN}║${NC}"
        echo -e "${CYAN}║${NC}  ${GREEN}[5]${NC} 🗑️  Uninstall Windows 11                            ${CYAN}║${NC}"
        echo -e "${CYAN}║${NC}  ${RED}[6]${NC} 🔙 Back to Main Menu                                ${CYAN}║${NC}"
        echo -e "${CYAN}╚══════════════════════════════════════════════════════════╝${NC}"
        echo ""
        echo -ne "${YELLOW}👉 Enter your choice [1-6]: ${NC}"
        read choice
        
        case $choice in
            1) install_win11 ;;
            2) start_windows ;;
            3) stop_windows ;;
            4) update_windows ;;
            5) uninstall_windows ;;
            6) break ;;
            *) echo -e "\n  ${RED}❌ Invalid choice.${NC}"; sleep 1 ;;
        esac
    done
}

# ==========================================
# 🏠 Main Menu
# ==========================================
while true; do
    print_header
    echo -e "${CYAN}╔══════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${NC}        ${BOLD}${YELLOW}🚀 DOCKER WINDOWS AUTO INSTALLER 🚀${NC}        ${CYAN}║${NC}"
    echo -e "${CYAN}╠══════════════════════════════════════════════════════════╣${NC}"
    echo -e "${CYAN}║${NC}  ${GREEN}[1]${NC} 🪟 Windows 10 Management                          ${CYAN}║${NC}"
    echo -e "${CYAN}║${NC}  ${GREEN}[2]${NC} 🪟 Windows 11 Management                          ${CYAN}║${NC}"
    echo -e "${CYAN}║${NC}  ${RED}[3]${NC} 🚪 Exit Script                                    ${CYAN}║${NC}"
    echo -e "${CYAN}╚══════════════════════════════════════════════════════════╝${NC}"
    echo ""
    echo -ne "${YELLOW}👉 Enter your choice [1-3]: ${NC}"
    read choice
    
    case $choice in
        1) windows10_menu ;;
        2) windows11_menu ;;
        3) 
            print_header
            echo -e "${RED}👋 Exiting Script. Goodbye!${NC}\n"
            exit 0 
            ;;
        *) echo -e "\n  ${RED}❌ Invalid choice.${NC}"; sleep 1 ;;
    esac
done
