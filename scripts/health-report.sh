#!/usr/bin/env bash

logfile="/opt/webapp/logs/health-report.txt"

echo -e "SERVER HEALTH REPORT $(date +"%F %T")\n" > "$logfile"

#CHECKING:
#CPU
echo -e "CPU CHECK:\nLoad Average" >> "$logfile"
uptime >> "$logfile"
echo "Top Output" >> "$logfile"
top -bn 1 | grep "^%Cpu" >> "$logfile"

echo >> "$logfile"

#Memory
echo  "MEMORY CHECK:" >> "$logfile"
free -h >> "$logfile"

echo >> "$logfile"

#Disk
echo "DISK USAGE:" >> "$logfile"
df -h >> "$logfile"

echo >> "$logfile"

#Inode
echo "INODE USAGE:" >> "$logfile"
df -i >> "$logfile"

echo >> "$logfile"

#Nginx
echo -e "NGINX LOGS $(date +%F):\nAccess Log" >> "$logfile"
if grep "$(date +"%d/%b/%Y")" /var/log/nginx/access.log >> "$logfile"
then
    exit 0
else
    echo "No access log entries found for today" >> "$logfile"
fi

echo >> "$logfile"

echo "Error Log" >> "$logfile"
if grep "$(date +"%d/%b/%Y")" /var/log/nginx/error.log >> "$logfile"
then
    exit 0
else
    echo "No error log entries found for today" >> "$logfile"
fi

echo >> "$logfile"

#UFW
echo "UFW STATUS" >> "$logfile"
sudo ufw status >> "$logfile"

echo >> "$logfile"

#Fail2ban Status
echo "FAIL2BAN STATUS" >> "$logfile"
sudo fail2ban-client status sshd >> "$logfile"
