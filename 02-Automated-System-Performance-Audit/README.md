Automated System Performance Audit and Reporting

Project Overview

This project involves developing a Windows Batch script that automates system performance auditing and reporting.

The script uses Windows built-in commands and PowerShell to collect system information, monitor resource usage, identify potential performance concerns, and generate reports for administrative review.

Objectives

- Automate routine Windows system performance audits.
- Collect CPU, memory, disk, process, and network information.
- Identify potential performance concerns using predefined thresholds.
- Generate timestamped text and CSV reports.
- Maintain an audit log to track script execution.

Technologies Used

- Windows Batch Scripting
- PowerShell
- Windows Management Instrumentation (WMI/CIM)
- Windows Command Prompt
- Windows Task Scheduler

Audit Sections

1. System Information: Displays system identity and operating system details.
2. Running Processes: Lists currently running processes.
3. Disk Capacity: Reports fixed disk capacity, available space, and free-space percentage.
4. Memory Summary: Reports total, used, and available physical memory.
5. CPU Sample: Collects processor name, core count, logical processors, and reported CPU load.
6. System Uptime: Reports the last boot time and system uptime.
7. Threshold Checks: Checks available physical memory and disk free space against a 15% warning threshold.
8. Top Resource-Consuming Processes: Identifies the top five processes by memory usage and cumulative CPU time.
9. Network Usage: Collects network adapter status, link speed, and cumulative bytes sent and received.

Generated Outputs

- TXT Report: Readable system performance audit.
- CSV Report: Structured performance metrics for spreadsheet analysis.
- Audit Log: Records audit start time, hostname, report generation, and completion.

Project Structure

02-Automated-System-Performance-Audit/
│
├── README.md
├── SystemPerformanceAudit.bat
│
├── Reports/
│   ├── Performance_Report.txt
│   └── Metrics_Report.csv
│
├── Logs/
│   └── Audit_Run.log
│
└── Screenshots/

Execution

1. Save the batch script as "SystemPerformanceAudit.bat".
2. Run the script on a Windows system.
3. Allow the audit to collect system information.
4. Review the generated TXT and CSV reports.
5. Check "Audit_Run.log" for execution records.

Monitoring and Safety

The script is designed for monitoring and reporting only. It does not automatically terminate processes, delete files, or modify system configurations.

Threshold warnings help administrators identify conditions that may require further investigation.

Project Outcome

This project demonstrates practical skills in Windows system administration, batch scripting, PowerShell automation, performance monitoring, threshold evaluation, and automated reporting.
