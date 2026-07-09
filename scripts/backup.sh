#!/usr/bin/env bash

#Variables
date=$(date +%F)
source_dir="/opt/webapp/public/*"
backup_dir="/opt/webapp/backup/public-$date/"
logfile="/opt/webapp/logs/backup.log"

#Backup /opt/webapp/public/* to /opt/webapp/backup/ and Logging the status in /opt/webapp/logs/backup.log

if [ -d /opt/webapp/public/ ]
then
    if mkdir -p "$backup_dir" && cp -r "$source_dir" "$backup_dir" 2> /tmp/backup-error.tmp
    then
        echo "$date BACKUP COMPLETED" >> "$logfile"
    else
	error="$(cat /tmp/backup-error.tmp)"
	echo "$date BACKUP FAILED: $error" >> "$logfile"
	rm /tmp/backup-error.tmp
    fi
else
    echo "$date BACKUP FAILED : source not exists" >> "$logfile"
fi
