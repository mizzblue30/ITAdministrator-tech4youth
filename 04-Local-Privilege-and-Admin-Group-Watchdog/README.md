# Project 04: Local Administrators Watchdog

**Status:** Completed
**Platform:** Windows 11
**Tools:** Windows Batch Scripting

## 1. Project Overview

This project involves developing a Windows-based watchdog that audits the local Administrators group to detect unauthorized privilege escalation.

Attackers often add their own account to the Administrators group to gain full control of a computer. This script records which accounts are approved, then compares the group against that approved list every time it runs.

The script reads the group with batch commands, compares it to the approved list, saves a report, and writes a history log.

## 2. Monitored Group

The script audits one group:

* "Administrators" (local group)

## 3. Key Features

* Reads current members of the local Administrators group.
* Creates an approved baseline list on the first run.
* Detects accounts that are administrators but not approved.
* Detects approved accounts that are no longer administrators.
* Saves a text report for each run.
* Keeps a history log with one line per run.
* Colour-coded console status.

## 4. Status Classification

The script uses four status classifications:

| Status | Meaning |
|---|---|
| BASELINE CREATED | First run. The current list was saved as the approved list. |
| OK | The Administrators group matches the approved list. |
| ALERT - UNAUTHORIZED ADMIN FOUND | An account is an administrator but is not on the approved list. |
| CHANGED - APPROVED ADMIN MISSING | An approved account is no longer an administrator. |

## 5. Test Results

The script was tested on a Windows 11 system using a controlled test.

| Step | Action | Result |
|---|---|---|
| 1 | First run | BASELINE CREATED. Approved list saved: Administrator, PC |
| 2 | Created a temporary account named "testadmin" and added it to the Administrators group | Done on purpose to simulate an attacker |
| 3 | Ran the script again | ALERT - UNAUTHORIZED ADMIN FOUND. "testadmin" was listed as not approved |
| 4 | Deleted the "testadmin" account | Removed the simulated threat |
| 5 | Ran the script again | OK. The group matched the approved list again |

The approved list was not edited during the test. The alert appeared because the group no longer matched the baseline.

This confirmed that the script detects an unauthorized administrator and clears once it is removed.

Test commands used (run in an administrator Command Prompt):

net user testadmin /add
net localgroup Administrators testadmin /add
net user testadmin /delete

## 6. Project Structure

```
Local-Administrators-Watchdog/
│
├── README.md
├── Local_Privilege_and_Admin_Group_Watchdog.bat
│
└── Screenshots/
    ├── 1- Baseline-Created.png
    |-- 2- Test-Account-created.png
    ├── 3- Alert-Detected.png
    └── 4- Status-OK.png
```

## 7. How to Run

1. Download or clone this repository.
2. Open the project folder.
3. Double-click "Local_Privilege_and_Admin_Group_Watchdog.bat".
4. Review the status shown in the console.
5. Open the generated report.

The report is saved to:

"C:\ITAutomation\Reports\Admin_Watchdog_Report.txt"

The history log is saved to:

"C:\ITAutomation\Reports\Admin_Watchdog_History.log"

The approved list is saved to:

"C:\ITAutomation\Reports\Approved_Admins.txt"

## 8. Limitations

* The first run trusts whatever is in the group at that moment, so the baseline must be checked manually.
* The approved list is a plain text file. Anyone who can edit it can hide an unauthorized administrator.
* The script checks the group only when it is run. It does not monitor continuously.
* It does not show who added an account or when.
* It audits the local Administrators group only, not domain groups.

## 9. Skills Demonstrated

* Windows system administration.
* Batch scripting.
* Privilege and access control auditing.
* Baseline comparison.
* Security monitoring.
* Report and log generation.
* Testing and validation.

## 10. Learning Outcome

This project provided practical experience in auditing privileged accounts, building a baseline comparison, testing a detection with a controlled change, and documenting the limits of a monitoring script.
