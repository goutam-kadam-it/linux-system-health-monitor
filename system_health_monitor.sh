#!/bin/bash
# ======================================================
# System Health Monitoring Script (Git Bash Compatible)
# Version: 1.0
# Author: Goutam Ashok Kadam
# ======================================================

# Configuration
LOG_DIR="$HOME/system_health_logs"
LOG_FILE="$LOG_DIR/health_report_$(date +%Y%m%d_%H%M%S).log"

# Create log directory if it doesn't exist
mkdir -p "$LOG_DIR"

# Print header
echo "=========================================="
echo "SYSTEM HEALTH CHECK REPORT"
echo "Generated on: $(date)"
echo "Hostname: $(hostname)"
echo "=========================================="
echo ""

# ==========================================
# CPU Usage (Windows compatible)
# ==========================================
echo ">> CPU Usage:"
# Try to get CPU info using Windows tools
CPU_USAGE=$(wmic cpu get loadpercentage 2>/dev/null | grep -Eo '[0-9]+' | head -1)
if [ -n "$CPU_USAGE" ]; then
    echo "CPU Usage: $CPU_USAGE%"
else
    echo "CPU Usage: Unable to detect (Git Bash limitation)"
fi
echo ""

# ==========================================
# Memory Usage (Windows compatible)
# ==========================================
echo ">> Memory Usage:"
# Get memory info using Windows tools
TOTAL_MEM=$(wmic computersystem get totalphysicalmemory 2>/dev/null | grep -Eo '[0-9]+')
FREE_MEM=$(wmic os get freephysicalmemory 2>/dev/null | grep -Eo '[0-9]+')
if [ -n "$TOTAL_MEM" ] && [ -n "$FREE_MEM" ]; then
    TOTAL_MEM_MB=$((TOTAL_MEM / 1024 / 1024))
    FREE_MEM_MB=$((FREE_MEM / 1024))
    USED_MEM_MB=$((TOTAL_MEM_MB - FREE_MEM_MB))
    MEM_USAGE=$((USED_MEM_MB * 100 / TOTAL_MEM_MB))
    echo "Total Memory: ${TOTAL_MEM_MB}MB"
    echo "Used Memory: ${USED_MEM_MB}MB"
    echo "Free Memory: ${FREE_MEM_MB}MB"
    echo "Memory Usage: ${MEM_USAGE}%"
else
    echo "Memory details: Unable to detect (Git Bash limitation)"
fi
echo ""

# ==========================================
# Disk Usage (Works in Git Bash)
# ==========================================
echo ">> Disk Usage:"
df -h | grep -E "Filesystem|[A-Z]:/"
echo ""

# ==========================================
# Top Processes (Windows compatible)
# ==========================================
echo ">> Top 5 Processes by CPU Usage:"
# Use PowerShell to get processes
powershell "Get-Process | Sort-Object CPU -Descending | Select-Object -First 5 Name, CPU, WorkingSet | Format-Table -AutoSize" 2>/dev/null
echo ""

# ==========================================
# System Uptime
# ==========================================
echo ">> System Uptime:"
if command -v uptime &> /dev/null; then
    uptime
else
    # Get uptime from Windows
    powershell "(Get-Date) - (Get-CimInstance Win32_OperatingSystem).LastBootUpTime | Select-Object Days, Hours, Minutes" 2>/dev/null
fi
echo ""

# ==========================================
# Save to log file
# ==========================================
{
    echo "=========================================="
    echo "SYSTEM HEALTH REPORT - $(date)"
    echo "Hostname: $(hostname)"
    echo "=========================================="
    echo "CPU Usage: $CPU_USAGE%"
    echo "------------------------------------------"
    echo "Disk Usage:"
    df -h | grep -E "[A-Z]:/"
    echo "=========================================="
} > "$LOG_FILE"

echo "=========================================="
echo "✅ Health check complete!"
echo "Log file: $LOG_FILE"
echo "=========================================="
