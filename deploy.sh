#!/usr/bin/env bash

#Alert if not ran with sudo
if [[ $EUID -ne 0 ]]
then
    echo "This script must be run with sudo"
    exit 1
fi

#Print deployment time to log file
dep_log="/opt/webapp/logs/deployment.log"
echo "DEPLOYMENT REPORT $(date "+%T %F")" >> "$dep_log"

#Repository files
repo_files=(
    "/home/subramani/projects/webapp/website/index.html"
    "/home/subramani/projects/webapp/docs/documentation.txt"
    "/home/subramani/projects/webapp/scripts/backup.sh"
    "/home/subramani/projects/webapp/scripts/health-report.sh"
    "/home/subramani/projects/webapp/scripts/nginx-monitor.sh"
    "/home/subramani/projects/webapp/configs/cron/alice"
    "/home/subramani/projects/webapp/configs/fail2ban/jail.local"
    "/home/subramani/projects/webapp/configs/nginx/webapp"
    "/home/subramani/projects/webapp/configs/ssh/99-hardening.conf"
)

#Live files
live_index="/opt/webapp/public/index.html"
live_documentation="/opt/webapp/docs/documentation.txt"
live_backup_script="/opt/webapp/scripts/backup.sh"
live_health_report_script="/opt/webapp/scripts/health-report.sh"
live_nginx_monitor_script="/opt/webapp/scripts/nginx-monitor.sh"
live_alice="$(crontab -l -u alice)"
live_jail_local="/etc/fail2ban/jail.local"
live_webapp_conf="/etc/nginx/sites-available/webapp"
live_99_hardening="/etc/ssh/sshd_config.d/99-hardening.conf"

for repo_file in "${repo_files[@]}"
do
    case "$repo_file" in
        **/index.*)
            if cmp -s "$repo_file" "$live_index"; then
                echo "Index file is up-to-date" >> "$dep_log"
            else
                if cp "$repo_file" "$live_index"; then
                    echo "Index file has been updated" >> "$dep_log"
                else
                    echo "Index file updation failed" >> "$dep_log"
                fi
            fi
        ;;
        **/documentation.*)
            if cmp -s "$repo_file" "$live_documentation"; then
                echo "Documentation is up-to-date" >> "$dep_log"
            else
                if cp "$repo_file" "$live_documentation"; then
                    echo "Documentatioin has been updated" >> "$dep_log"
                else
                    echo "Documentation updation failed" >> "$dep_log"
                fi
            fi
        ;;
        **/backup.*)
            if cmp -s "$repo_file" "$live_backup_script"; then
                echo "Backup script is up-to-date" >> "$dep_log"
            else
                if cp "$repo_file" "$live_backup_script"; then
                    echo "Backup script has been updated" >> "$dep_log"
                else
                    echo "Backup script updation failed" >> "$dep_log"
                fi
            fi
        ;;
        **/health-report.*)
            if cmp -s "$repo_file" "$live_health_report_script"; then
                echo "Health-Report script is up-to-date" >> "$dep_log"
            else
                if cp "$repo_file" "$live_health_report_script"; then
                    echo "Health-Report script has been updated" >> "$dep_log"
                else
                    echo "Health-Report script updation failed" >> "$dep_log"
                fi
            fi
        ;;
        **/nginx-monitor.*)
            if cmp -s "$repo_file" "$live_nginx_monitor_script"; then
                echo "Nginx-Monitor script is up-to-date" >> "$dep_log"
            else
                if cp "$repo_file" "$live_nginx_monitor_script"; then
                    echo "Nginx-Monitor script has been updated" >> "$dep_log"
                else
                    echo "Nginx-Monitor script updation failed" >> "$dep_log"
                fi
            fi
        ;;
        **/alice)
            if [[ "$(cat "$repo_file")" == "$live_alice" ]]; then
                echo "Alice's crontab is up-to-date" >> "$dep_log"
            else
                if crontab -u alice "$repo_file"; then
                    echo "Alice's crontab has been updated" >> "$dep_log"
                else
                    echo "Alice's crontab updation failed" >> "$dep_log"
                fi
            fi
        ;;
        **/jail.*)
            if cmp -s "$repo_file" "$live_jail_local"; then
                echo "Jail.local is up-to-date" >> "$dep_log"
            else
                if cp "$repo_file" "$live_jail_local"; then
                    echo "Jail.local has been updated" >> "$dep_log"
                    sytemctl reload fail2ban 2> /dev/null
                else
                    echo "Jail.local updation failed" >> "$dep_log"
                fi
            fi
        ;;
        **/webapp)
            if cmp -s "$repo_file" "$live_webapp_conf"; then
                echo "Webapp-Site config is up-to-date" >> "$dep_log"
            else
                if cp "$repo_file" "$live_webapp_conf"; then
                    if nginx -t -q 2> /dev/null; then
                        echo "Webapp-Site config has been updated" >> "$dep_log"
                        systemctl reload nginx 2> /dev/null
                    fi
                else
                    echo "Webapp-Site config updation failed" >> "$dep_log"
                fi
            fi
        ;;
        **/99-hardening.*)
            if cmp -s "$repo_file" "$live_99_hardening"; then
                echo "ssh-hardening config is up-to-date" >> "$dep_log"
            else
                if cp "$repo_file" "$live_99_hardening"; then
                    if sshd -t 2> /dev/null; then
                        echo "ssh-hardening config has been updated" >> "$dep_log"
                        systemctl reload sshd 2> /dev/null
                    fi
                else
                    echo "ssh-hardening updation failed" >> "$dep_log"
                fi
            fi
        ;;
        *)
            echo "Unknown deployment type" >> "$dep_log"
        ;;
    esac
done
echo >> "$dep_log"
