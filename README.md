# ITAdministrator-tech4youth
ITAdministrator

About This Repository

Welcome to my System Administration portfolio.

This repository documents my practical learning and hands-on projects in IT and System Administration. It contains scripts, automation tasks, system configurations, troubleshooting exercises, and technical documentation developed through practical work.

My goal is to build practical skills in system administration, improve operational efficiency through automation, and develop a strong understanding of managing and maintaining IT infrastructure.

Tools & Technologies

- Windows 11 Pro
- Windows Command Prompt (CMD)
- PowerShell
- Batch Scripting (.bat)
- Windows Services
- Network Administration
- System Monitoring and Auditing
- HTML Reporting

Projects

**01. Windows System Administrator Dashboard**

Status: Completed

An automated Windows administration dashboard developed using Batch scripting and PowerShell.

**Features:**

- System performance auditing.
- Local network discovery.
- Critical Windows services monitoring.
- System event error checks.
- HTML dashboard report generation.
- Remote device administration functions (subject to further testing).
- Administrator operations logging.

**Project Files:** [01-Windows-System-Administrator-Dashboard](01-Windows-System-Administrator-Dashboard/)

Learning Objectives

- Windows system administration.
- PowerShell and Batch automation.
- Network monitoring and troubleshooting.
- User and access management.
- System availability and performance monitoring.
- Technical documentation and reporting.
  
**02. Automated System Performance Audit and Reporting**

Status: Completed

A Windows Batch script that automates system performance auditing and generates reports for administrative review.

**Features:**

- System information collection.
- Running process inventory.
- Disk capacity monitoring.
- Memory usage analysis.
- CPU information and load monitoring.
- System uptime reporting.
- Resource threshold checks.
- Top resource-consuming processes.
- Network usage statistics.
- Automated TXT and CSV report generation.
- Audit execution logging.

**Project Files:** [02-Automated-System-Performance-Audit](./02-Automated-System-Performance-Audit/)

**3. NTFS Alternate Data Stream (ADS) Scanner**

Status: Completed

A Windows-based scanner developed using Batch scripting and PowerShell to inspect selected directories for NTFS Alternate Data Streams (ADS).

The tool identifies named alternate data streams, records items that could not be inspected, and generates an HTML report for review.

**Features:**

* Recursive directory scanning.
* NTFS Alternate Data Stream inspection.
* Filtering of selected standard and known streams.
* Identification of named ADS for further investigation.
* Flagging of streams exceeding 2,000 bytes for review.
* Error handling for inaccessible files and folders.
* Skipped-items logging.
* Automated HTML security report generation.
* Colour-coded scan status.

Testing Note: During testing, no named ADS were detected in accessible files. However, 99 items could not be inspected, resulting in an incomplete scan. The findings do not establish that the system is malware-free.

**Project Files:** [03-NTFS-Alternate-Data-Stream-Scanner](./03-NTFS-Alternate-Data-Stream-Scanner/)

## 04. Local Administrators Watchdog

**Status:** Completed

A Windows Batch script that audits the local Administrators group to detect unauthorized privilege escalation.

**Features:**

* Reads current members of the local Administrators group.
* Creates an approved baseline list on the first run.
* Detects administrators that are not on the approved list.
* Detects approved administrators that were removed.
* Colour-coded status: BASELINE CREATED, OK, ALERT, CHANGED.
* Automated text report and run history log.

**Testing Note:** The script was tested by adding a temporary account to the Administrators group. It raised an ALERT naming the account, and returned to OK once the account was deleted. The approved list is a plain text file, so it must be protected in real use.

**Project Files:** [04-Local-Administrators-Watchdog](./04-Local-Administrators-Watchdog/)

Repository Updates

This repository will be updated as I complete new practical projects, improve existing scripts, and expand my system administration skills.
