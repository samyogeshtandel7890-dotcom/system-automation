#!/bin/bash

LOG_FILE="/var/log/sys_health.log"
EMAIL="your-email@example.com"

check_disk_usage() {
    echo "===== DISK HEALTH CHECK ====="

    DISK_INFO=$(df -hP / | awk 'NR==2')
    DISK_USAGE=$(df -P / | awk 'NR==2 {gsub("%","",$5); print $5}')

    echo "$DISK_INFO"

    if [ "$DISK_USAGE" -ge 85 ]; then
        echo "Status: CRITICAL"
    elif [ "$DISK_USAGE" -ge 70 ]; then
        echo "Status: WARNING"
    else
        echo "Status: HEALTHY"
    fi
}

monitor_services() {
    echo "===== SERVICE HEALTH CHECK ====="

    RUNNING_SERVICES=$(systemctl list-units --type=service --state=running --no-legend | wc -l)
    FAILED_SERVICES=$(systemctl --failed --type=service --no-legend | wc -l)

    echo "Running Services: $RUNNING_SERVICES"
    echo "Failed Services: $FAILED_SERVICES"

    if [ "$FAILED_SERVICES" -gt 0 ]; then
        echo "Failed Service Names:"
        systemctl --failed --type=service --no-legend | awk '{print $2}'
        echo "Status: WARNING"
    else
        echo "Status: HEALTHY"
    fi
}
check_memory_usage() {
    echo "===== MEMORY HEALTH CHECK ====="

    MEMORY_INFO=$(free -m | awk '/^Mem:/')
    MEMORY_USAGE=$(free -m | awk '/^Mem:/ {printf "%.0f", ($3/$2)*100}')

    echo "$MEMORY_INFO"
    echo "Memory Usage: ${MEMORY_USAGE}%"

    if [ "$MEMORY_USAGE" -ge 85 ]; then
        echo "Status: CRITICAL"
    elif [ "$MEMORY_USAGE" -ge 70 ]; then
        echo "Status: WARNING"
    else
        echo "Status: HEALTHY"
    fi
}
check_cpu_usage() {
    echo "===== CPU HEALTH CHECK ====="

    CPU_USAGE=$(top -bn1 | grep "%Cpu" | awk '{printf "%.0f", 100 - $8}')

    echo "CPU Usage: ${CPU_USAGE}%"

    if [ "$CPU_USAGE" -ge 85 ]; then
        echo "Status: CRITICAL"
    elif [ "$CPU_USAGE" -ge 70 ]; then
        echo "Status: WARNING"
    else
        echo "Status: HEALTHY"
    fi
}

send_report() {
    REPORT="/tmp/sys_health_report.txt"
    echo "Generating system health report..."
    
    {
        echo "=== System Health Report ==="
        echo "Date: $(date)"
        echo -e "\nDisk Usage:"
        df -h
        echo -e "\nRunning Services:"
        systemctl list-units --type=service --state=running
        echo -e "\nMemory Usage:"
        free -m
        echo -e "\nCPU Usage:"
        top -bn1 | grep "Cpu"
    } > "$REPORT"

    mail -s "System Health Report" "$EMAIL" < "$REPORT"
    echo "Report sent successfully!"
}

while true; do
    echo "============================="
    echo " System Health Check Menu"
    echo "============================="
    echo "1. Check Disk Usage"
    echo "2. Monitor Running Services"
    echo "3. Assess Memory Usage"
    echo "4. Evaluate CPU Usage"
    echo "5. Send Comprehensive Report"
    echo "6. Exit"
    read -p "Enter your choice: " choice

    case $choice in
        1) check_disk_usage ;;
        2) monitor_services ;;
        3) check_memory_usage ;;
        4) check_cpu_usage ;;
        5) send_report ;;
        6) echo "Exiting..."; exit 0 ;;
        *) echo "Invalid option. Please try again." ;;
    esac
    echo "Press Enter to continue..."
    read
done
