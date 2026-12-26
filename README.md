# Linux System Health Monitoring & Automation

## Overview

A menu-based Linux system monitoring and automation project built using Bash scripting.

The script performs system health checks for disk usage, memory consumption, CPU utilization, and systemd services. It generates a comprehensive health report and delivers it through email.

Cron is used to automate report generation and email delivery every four hours.

## Features

- **Disk Monitoring:** Checks filesystem usage and reports HEALTHY, WARNING, or CRITICAL status.
- **Memory Monitoring:** Calculates memory utilization and identifies potential resource issues.
- **CPU Monitoring:** Checks CPU utilization and evaluates system performance.
- **Service Monitoring:** Identifies running and failed systemd services.
- **Health Reporting:** Combines all monitoring results into a comprehensive report.
- **Email Notifications:** Sends health reports through Gmail SMTP using msmtp.
- **Cron Automation:** Automatically executes health checks and sends reports every four hours.
- **Interactive Menu:** Allows users to execute individual health checks manually.

## Technologies Used

- Linux (Ubuntu)
- Bash Shell Scripting
- systemd
- Cron
- msmtp
- mailutils
- Git and GitHub

## Project Structure

```text
system-monitoring/
├── menu.sh
├── README.md
└── .gitignore
```

## Prerequisites

Before running the project, ensure you have:

- A Linux system with Bash.
- systemd and Cron.
- `df`, `free`, `top`, and `awk` utilities.
- Gmail account for email notifications.

Install the required packages on Ubuntu:

```bash
sudo apt update
sudo apt install cron msmtp-mta mailutils -y
```

Enable Cron:

```bash
sudo systemctl enable --now cron
```

## Installation

Clone the repository:

```bash
git clone https://github.com/samyogeshtandel7890-dotcom/system-automation.git
```

Navigate to the project directory:

```bash
cd system-automation
```

Make the script executable:

```bash
chmod +x menu.sh
```

Update the email variable inside `menu.sh` with your recipient email address:

```bash
EMAIL="your-email@example.com"
```

## Usage

### 1. Interactive Monitoring

Run:

```bash
./menu.sh
```

The interactive menu provides the following options:

```text
=============================
 System Health Check Menu
=============================
1. Check Disk Usage
2. Monitor Running Services
3. Assess Memory Usage
4. Evaluate CPU Usage
5. Send Comprehensive Report
6. Exit
```

### 2. Generate and Email a Health Report

Run:

```bash
./menu.sh --email
```

This executes the monitoring functions, generates the report, and sends it through email without opening the interactive menu.

The generated report is saved at:

```text
/tmp/sys_health_report.txt
```

## Email Configuration

This project uses msmtp as the SMTP client and mailutils to send email reports.

For Gmail:

1. Enable Google's 2-Step Verification.
2. Generate a Gmail App Password.
3. Configure msmtp in your user's `~/.msmtprc` file.

Example configuration:

```ini
defaults
auth on
tls on
tls_starttls on
tls_trust_file /etc/ssl/certs/ca-certificates.crt
logfile ~/.msmtp.log

account gmail
host smtp.gmail.com
port 587
from your-email@gmail.com
user your-email@gmail.com
password YOUR_GMAIL_APP_PASSWORD

account default : gmail
```

Secure the configuration file:

```bash
chmod 600 ~/.msmtprc
```

Test email delivery:

```bash
echo "Test email" | mail -s "Monitoring Test" your-email@gmail.com
```

**Security:** Never commit your Gmail App Password or SMTP credentials to GitHub.

## Cron Automation

Cron automates the execution of the health monitoring script every four hours.

Open the user's crontab:

```bash
crontab -e
```

Add the following entry:

```cron
0 */4 * * * /absolute/path/to/menu.sh --email >> /absolute/path/to/cron.log 2>&1
```

Replace the paths with the actual project location.

### Verify Cron

Check scheduled jobs:

```bash
crontab -l
```

Check Cron service:

```bash
systemctl status cron
```

Monitor execution logs:

```bash
tail -f /absolute/path/to/cron.log
```

The schedule runs at minute zero of every fourth hour, according to the system's timezone.

## Sample Health Report

```text
================================
       SYSTEM HEALTH REPORT
================================
Date: System Date
Hostname: Linux Host

===== DISK HEALTH CHECK =====
Disk Usage: 40%
Status: HEALTHY

===== MEMORY HEALTH CHECK =====
Memory Usage: 29%
Status: HEALTHY

===== CPU HEALTH CHECK =====
CPU Usage: 7%
Status: HEALTHY

===== SERVICE HEALTH CHECK =====
Running Services: 22
Failed Services: 1
Failed Service Names:
openipmi.service
Status: WARNING

OVERALL STATUS: WARNING
```

*Values shown above are illustrative; actual results depend on the monitored system.*

## Future Improvements

- Add configurable monitoring thresholds.
- Improve CPU and memory monitoring accuracy.
- Add log rotation and historical health reports.
- Integrate Prometheus and Grafana for visualization.
- Add alerting for critical system conditions.

## Author

Sameep Tandel


