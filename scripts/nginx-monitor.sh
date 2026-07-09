#!/usr/bin/env bash

#Variables
logfile="/opt/webapp/logs/nginx-monitor.log"

#Monitoring and restarting if DOWN
if systemctl is-active --quiet nginx
then
    exit 0
else
    if sudo systemctl restart nginx --wait 2> /tmp/nginx-error.tmp
    then
        echo "$(date +"%F %T") NGINX WAS DOWN - RESTARTED SUCCESSFULLY" >> "$logfile"
    else
        error="$(cat /tmp/nginx-error.tmp)"
        echo "$(date +"%F %T") NGINX WAS DOWN - RESTART FAILED: $error" >> "$logfile"
    fi
fi
