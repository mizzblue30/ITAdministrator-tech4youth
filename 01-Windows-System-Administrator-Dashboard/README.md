Windows System Administrator Dashboard

Project Overview

The Windows System Administrator Dashboard is a practical system administration project developed using Batch scripting and PowerShell.

The project combines different administrative and monitoring tasks into one menu-driven dashboard to simplify routine Windows system administration activities.

Project Objectives

- Automate routine system administration tasks.
- Monitor system performance and resource usage.
- Discover devices on the local network.
- Monitor critical Windows services.
- Identify system event errors.
- Generate HTML system reports.
- Perform basic remote administration checks.
- Maintain administrator operation logs.

Tools and Technologies

- Windows 11 Pro
- Windows Command Prompt (CMD)
- PowerShell
- Batch Scripting (.bat)
- HTML
- XAMPP (used in the testing environment)

Dashboard Features

1. System Performance Audit

Collects information about the computer's operating system, hardware, memory, storage, and system performance.

2. Local Network Discovery

Uses PowerShell to retrieve information about devices identified on the local network.

3. Windows Services and Event Monitoring

Checks selected critical Windows services and reviews system event errors.

4. HTML Dashboard Report

Generates an HTML report presenting collected system administration information.

5. Remote Administration Functions

Includes options for checking common ports, querying remote system information, and initiating remote administration actions. Some remote functions require further testing.

6. Administrator Operations Logging

Maintains records of administrative operations performed through the dashboard.

Project Structure

01-Windows-System-Administrator-Dashboard/
│
├── Screenshots/
│
├── BuildHtmlReport.ps1
├── CheckServices.ps1
├── NetScan.ps1
├── Project-Report.md
├── RemoteActions.ps1
└── System_Dashboard_Dashboard_4.bat

Testing and Evidence

Screenshots and supporting evidence are available in the "Screenshots" folder.

The project was tested on a Windows 11 Pro system. Testing covered system performance auditing, network discovery, Windows service monitoring, HTML report generation, and port checks.

Remote administration functions have not all been fully verified.

Learning Outcomes

Through this project, I gained practical experience in:

- Windows system administration.
- Batch scripting and PowerShell automation.
- System performance monitoring.
- Network diagnostics.
- Windows service management.
- Event log monitoring.
- HTML report generation.
- Basic remote administration concepts.

Project Status

Core dashboard features implemented and tested. Further testing and improvements are ongoing.
