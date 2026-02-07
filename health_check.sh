#!/bin/bash

# Load configuration
source ./config.conf

REPORT="reports/health_report_$(date +%F_%T).log"

echo "===== SERVER HEALTH REPORT =====" >> $REPORT
echo "Date: $(date)" >> $REPORT
echo "Hostname: $(hostname)" >> $REPORT
echo "-------------------------------" >> $REPORT

# Disk usage
DISK_USAGE=$(df / | tail -1 | awk '{print $5}' | sed 's/%//')
echo "Disk Usage: $DISK_USAGE%" >> $REPORT
if [ $DISK_USAGE -gt $DISK_THRESHOLD ]; then
  echo "ALERT: Disk usage exceeded threshold!" >> $REPORT
fi

# Memory usage
MEM_USAGE=$(free | grep Mem | awk '{print $3/$2 * 100.0}')
MEM_USAGE=${MEM_USAGE%.*}
echo "Memory Usage: $MEM_USAGE%" >> $REPORT
if [ $MEM_USAGE -gt $MEM_THRESHOLD ]; then
  echo "ALERT: Memory usage exceeded threshold!" >> $REPORT
fi

# CPU load
CPU_LOAD=$(uptime | awk -F'load average:' '{ print $2 }' | cut -d',' -f1 | tr -d ' ')
CPU_LOAD_INT=${CPU_LOAD%.*}
echo "CPU Load: $CPU_LOAD" >> $REPORT
if [ $CPU_LOAD_INT -gt $CPU_THRESHOLD ]; then
  echo "ALERT: CPU load high!" >> $REPORT
fi

# Service check
if systemctl is-active --quiet $SERVICE; then
  echo "Service $SERVICE is running" >> $REPORT
else
  echo "ALERT: Service $SERVICE is NOT running" >> $REPORT
fi

# Log errors
echo "Recent Errors from Logs:" >> $REPORT
grep -i error $LOG_FILE | tail -5 >> $REPORT

echo "===== END OF REPORT =====" >> $REPORT















