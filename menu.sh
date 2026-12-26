#!/bin/bash

LOG_FILE="/var/log/sys_health.log"
EMAIL="525sameeptandel@gmail.com"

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
        echo "================================"
        echo "       SYSTEM HEALTH REPORT"
        echo "================================"
        echo "Date: $(date)"
        echo "Hostname: $(hostname)"

        echo ""
        check_disk_usage

        echo ""
        check_memory_usage

        echo ""
        check_cpu_usage

        echo ""
        monitor_services

    } > "$REPORT"

    if grep -q "Status: CRITICAL" "$REPORT"; then
        OVERALL_STATUS="CRITICAL"
    elif grep -q "Status: WARNING" "$REPORT"; then
        OVERALL_STATUS="WARNING"
    else
        OVERALL_STATUS="HEALTHY"
    fi

    echo "OVERALL STATUS: $OVERALL_STATUS" >> "$REPORT"

    echo "Sending report to $EMAIL..."

    if mail -s "System Health Report - $OVERALL_STATUS" "$EMAIL" < "$REPORT"; then
        echo "Email sent successfully!"
    else
        echo "ERROR: Email delivery failed."
        return 1
    fi

    echo "Report location: $REPORT"
}
if [ "$1" = "--email" ]; then
    send_report
    exit $?
fi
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
