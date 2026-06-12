#!/bin/bash

# ============================================
# System Health Monitor Script
# Author: Om Patkar
# Description:
# Monitors CPU, Memory, and Disk usage
# Generates a timestamped report
# ============================================

# ---------- Colors ----------
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# ---------- Report Setup ----------
REPORT_DIR="$HOME/system-health-monitor/reports"
TIMESTAMP=$(date +"%Y-%m-%d_%H-%M-%S")
REPORT_FILE="$REPORT_DIR/health_report_$TIMESTAMP.txt"

# ---------- Thresholds ----------
CPU_THRESHOLD=80
MEM_THRESHOLD=80
DISK_THRESHOLD=80

# ============================================
# FUNCTIONS
# ============================================

print_header() {
    echo "============================================"
    echo "        SYSTEM HEALTH MONITOR REPORT"
    echo "Generated : $(date)"
    echo "Hostname  : $(hostname)"
    echo "============================================"
    echo ""
}

check_system_info() {
    echo -e "${BLUE}[SYSTEM INFORMATION]${NC}"

    echo "Hostname      : $(hostname)"
    echo "OS            : $(lsb_release -d 2>/dev/null | cut -f2)"
    echo "Kernel        : $(uname -r)"
    echo "Uptime        : $(uptime -p)"
    echo "Load Average  : $(awk '{print $1,$2,$3}' /proc/loadavg)"
    echo "Logged Users  : $(who | wc -l)"

    echo ""
}

check_cpu() {
    echo -e "${BLUE}[CPU USAGE]${NC}"

    CPU_USAGE=$(top -bn1 | grep "Cpu(s)" | awk '{print $2}' | cut -d',' -f1)
    CPU_IDLE=$(top -bn1 | grep "Cpu(s)" | awk '{print $8}' | cut -d',' -f1)

    echo "CPU Usage : ${CPU_USAGE}%"
    echo "CPU Idle  : ${CPU_IDLE}%"

    echo ""
    echo "Top 5 CPU Processes:"

    ps aux --sort=-%cpu | \
    awk 'NR==1 || NR<=6 {printf "%-10s %-8s %-8s %s\n",$1,$2,$3,$11}'

    CPU_INT=${CPU_USAGE%.*}

    if [ "$CPU_INT" -gt "$CPU_THRESHOLD" ] 2>/dev/null; then
        echo -e "\n${RED}WARNING: CPU usage above ${CPU_THRESHOLD}%${NC}"
    else
        echo -e "\n${GREEN}CPU usage is normal${NC}"
    fi

    echo ""
}

check_memory() {
    echo -e "${BLUE}[MEMORY USAGE]${NC}"

    TOTAL_MEM=$(free -h | awk 'NR==2 {print $2}')
    USED_MEM=$(free -h | awk 'NR==2 {print $3}')
    FREE_MEM=$(free -h | awk 'NR==2 {print $4}')

    MEM_PERCENT=$(free | awk 'NR==2 {printf "%.1f",$3*100/$2}')

    TOTAL_SWAP=$(free -h | awk 'NR==3 {print $2}')
    USED_SWAP=$(free -h | awk 'NR==3 {print $3}')

    echo "Total Memory : $TOTAL_MEM"
    echo "Used Memory  : $USED_MEM ($MEM_PERCENT%)"
    echo "Free Memory  : $FREE_MEM"
    echo "Swap Total   : $TOTAL_SWAP"
    echo "Swap Used    : $USED_SWAP"

    echo ""
    echo "Top 5 Memory Processes:"

    ps aux --sort=-%mem | \
    awk 'NR==1 || NR<=6 {printf "%-10s %-8s %-8s %s\n",$1,$2,$4,$11}'

    MEM_INT=${MEM_PERCENT%.*}

    if [ "$MEM_INT" -gt "$MEM_THRESHOLD" ] 2>/dev/null; then
        echo -e "\n${RED}WARNING: Memory usage above ${MEM_THRESHOLD}%${NC}"
    else
        echo -e "\n${GREEN}Memory usage is normal${NC}"
    fi

    echo ""
}

check_disk() {
    echo -e "${BLUE}[DISK USAGE]${NC}"

    echo "Filesystem Usage:"
    df -h | awk 'NR==1 || /^\/dev/'

    echo ""

    df -h | awk '/^\/dev/ {print $5,$6}' | while read usage mount
    do
        usage_num=${usage%\%}

        if [ "$usage_num" -gt "$DISK_THRESHOLD" ] 2>/dev/null; then
            echo -e "${RED}WARNING: $mount is $usage full${NC}"
        else
            echo -e "${GREEN}$mount usage is normal ($usage)${NC}"
        fi
    done

    echo ""
}

check_top_processes() {
    echo -e "${BLUE}[TOP 10 CPU PROCESSES]${NC}"

    ps aux --sort=-%cpu | head -11 | \
    awk '{printf "%-10s %-8s %-8s %-8s %s\n",$1,$2,$3,$4,$11}'

    echo ""
}

generate_report() {
{
    print_header
    check_system_info
    check_cpu
    check_memory
    check_disk
    check_top_processes

    echo "============================================"
    echo "Report saved to:"
    echo "$REPORT_FILE"
    echo "============================================"

} | tee "$REPORT_FILE"
}

# ============================================
# MAIN
# ============================================

echo -e "${YELLOW}"
echo "======================================"
echo "     SYSTEM HEALTH MONITOR v1.0"
echo "           By Om Patkar"
echo "======================================"
echo -e "${NC}"

mkdir -p "$REPORT_DIR"

generate_report

echo ""
echo -e "${GREEN}Report successfully saved:${NC}"
echo "$REPORT_FILE"
echo ""
