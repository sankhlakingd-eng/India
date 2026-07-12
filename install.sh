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

# ==========================================
# 🖥️ GUI Helper Functions
# ==========================================
print_header() {
    clear
    echo -e "${CYAN}╔══════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${NC}        ${BOLD}${YELLOW}🚀 DOCKER WINDOWS 10 AUTO INSTALLER 🚀${NC}        ${CYAN}║${NC}"
    echo -e "${CYAN}╚══════════════════════════════════════════════════════════╝${NC}"
    echo ""
}

print_step() {
    local step=$1
    local total=$2
    local text=$3
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "  ${BOLD}[ ${step} / ${total} ]${NC} ${CYAN}🔄 ${text}${NC}"
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
}

print_success() {
    echo -e "  ${GREEN}✅ Success!${NC}\n"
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
# 🎬 Start Execution
# ==========================================
print_header

# 🗣️ User Configuration
echo -e "${YELLOW}╭──────────────────────────────────────────────────────╮${NC}"
echo -e "${YELLOW}│${NC}  ${BOLD}User Configuration Setup${NC}                              ${YELLOW}│${NC}"
echo -e "${YELLOW}╰──────────────────────────────────────────────────────╯${NC}"
echo ""
echo -ne "  ${CYAN}👤 Enter Windows Username (Default: Admin): ${NC}"
read WIN_USER

if [ -z "$WIN_USER" ]; then
    WIN_USER="Admin"
fi

echo -ne "  ${CYAN}🔑 Enter Windows Password (Default: admin@123): ${NC}"
read -s WIN_PASS
echo ""

if [ -z "$WIN_PASS" ]; then
    WIN_PASS="admin@123"
fi

echo ""
echo -e "${GREEN}✔ Configuration Saved: User=[${WIN_USER}]${NC}"
echo ""

# 🌐 Port Forwarding Configuration
echo -e "${YELLOW}╭──────────────────────────────────────────────────────╮${NC}"
echo -e "${YELLOW}│${NC}  ${BOLD}Port Forwarding Setup${NC}                                 ${YELLOW}│${NC}"
echo -e "${YELLOW}╰──────────────────────────────────────────────────────╯${NC}"
echo ""
echo -ne "  ${CYAN}🌐 Enter Web Access Port (Default: 8006): ${NC}"
read WEB_PORT

if [ -z "$WEB_PORT" ]; then
    WEB_PORT="8006"
fi

echo -ne "  ${CYAN}🖥️  Enter RDP Port (Default: 3389): ${NC}"
read RDP_PORT

if [ -z "$RDP_PORT" ]; then
    RDP_PORT="3389"
fi

echo ""
echo -e "${GREEN}✔ Port Configuration: Web=[${WEB_PORT}], RDP=[${RDP_PORT}]${NC}"
echo ""
sleep 1

# 🛠️ Step 1: apt update
print_step 1 6 "Updating System Packages (apt update)"
apt-get update -y > /dev/null 2>&1
print_success

# 🛠️ Step 2: Install Docker
print_step 2 6 "Installing Docker & Docker-Compose"
apt-get install -y docker.io docker-compose > /dev/null 2>&1
systemctl enable docker > /dev/null 2>&1
systemctl start docker > /dev/null 2>&1
print_success

# 🛠️ Step 3: Generate YAML File with Custom Ports
print_step 3 6 "Generating windows10.yml with Custom Ports"
cat << EOF > windows10.yml
services:
  windows:
    image: dockurr/windows
    container_name: windows
    environment:
      VERSION: "10"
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

# 🛠️ Step 4: Pull Image
print_step 4 6 "Pulling Windows Docker Image (Background)"
docker pull dockurr/windows > /dev/null 2>&1
print_success

# 🛠️ Step 5: Stop existing container if running
print_step 5 6 "Stopping Existing Container (if any)"
docker-compose -f windows10.yml down > /dev/null 2>&1
print_success

# 🛠️ Step 6: Docker Compose Up with Custom Ports
print_step 6 6 "Starting Windows 10 with Custom Port Forwarding"
docker-compose -f windows10.yml up -d > /dev/null 2>&1
print_success

# 🎉 Final Success GUI
SERVER_IP=$(hostname -I | awk '{print $1}')

echo -e "${GREEN}╔══════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║${NC}              ${BOLD}🎉 INSTALLATION COMPLETE! 🎉${NC}              ${GREEN}║${NC}"
echo -e "${GREEN}╠══════════════════════════════════════════════════════════╣${NC}"
echo -e "${GREEN}║${NC}  ${BOLD}🌐 Web Access (NoVNC):${NC} http://${SERVER_IP}:${WEB_PORT}         ${GREEN}║${NC}"
echo -e "${GREEN}║${NC}  ${BOLD}🖥️  RDP Access:${NC}         ${SERVER_IP}:${RDP_PORT}             ${GREEN}║${NC}"
echo -e "${GREEN}║${NC}  ${BOLD}👤 Username:${NC}           ${WIN_USER}                           ${GREEN}║${NC}"
echo -e "${GREEN}╠══════════════════════════════════════════════════════════╣${NC}"
echo -e "${GREEN}║${NC}  ${BOLD}📌 Port Forwarding Active:${NC}                                ${GREEN}║${NC}"
echo -e "${GREEN}║${NC}     External ${WEB_PORT} → Internal 8006 (Web)                   ${GREEN}║${NC}"
echo -e "${GREEN}║${NC}     External ${RDP_PORT} → Internal 3389 (RDP)                   ${GREEN}║${NC}"
echo -e "${GREEN}╚══════════════════════════════════════════════════════════╝${NC}"
echo ""

# ==========================================
# 🛑 Prevent Auto-Exit
# ==========================================
read -p "Press Enter to close this window..."
