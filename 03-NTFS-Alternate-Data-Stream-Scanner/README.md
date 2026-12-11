**Project 03: NTFS Alternate Data Stream (ADS) Scanner**

Status: Completed
Platform: Windows 11
Tools: Windows Batch Scripting, PowerShell, HTML

**1. Project Overview**

This project involves developing a Windows-based scanner to inspect selected directories for NTFS Alternate Data Streams (ADS).

Alternate Data Streams are a feature of the NTFS file system that allows additional data to be associated with files. Although they have legitimate uses, they can also be abused to conceal potentially suspicious data.

The scanner combines Batch scripting and PowerShell to inspect files, identify named alternate data streams, record items that could not be inspected, and generate an HTML report.

**2. Scan Locations**

The scanner examines the following directories:

* "C:\Users"
* "C:\ProgramData"
* "C:\Windows\Temp"

**3. Key Features**

* Recursive directory scanning.
* NTFS Alternate Data Stream enumeration.
* Filtering of selected standard and known streams, including "Zone.Identifier" and "SmartScreen".
* Identification of named ADS for further investigation.
* Flagging of streams exceeding 2,000 bytes for review.
* Error handling for inaccessible files and folders.
* Recording of skipped items.
* Automatic HTML security report generation.
* Colour-coded scan status.

**4. Scan Status Classification**

The scanner uses three main status classifications:

Status| Meaning
CLEAN| No named ADS detected in the files inspected, with no skipped items recorded.
INCOMPLETE| No named ADS detected in accessible files, but some items could not be inspected.
WARNING| Named alternate data streams were detected and require investigation.
ERROR| PowerShell encountered an execution error.

**5. Scan Results**

During testing on a Windows 11 system:

* No named alternate data streams were detected in accessible files.
* 99 files and folders could not be inspected.
* The scanner generated an HTML report showing the findings and skipped items.

The final scan status was:

INCOMPLETE – NO FINDINGS IN ACCESSIBLE FILES

This result means that no named ADS were found in the files successfully inspected. The skipped items were not verified.

**6. Project Structure**

03-NTFS-Alternate-Data-Stream-Scanner/
│
├── README.md
├── ADS_Scanner.bat
│
└── Screenshots/
    ├── Scanner-Execution.png
    ├── HTML-Report.png
    └── Skipped-Items.png

**7. How to Run**

1. Download or clone this repository.
2. Open the project folder.
3. Run "ADS_Scanner.bat".
4. Allow the scan to complete.
5. Review the generated HTML report.

The report is saved to:

"C:\ITAutomation\Reports\ADS_Report.html"

The skipped-items log is saved to:

"C:\ITAutomation\Reports\ADS_Errors.tmp"

**8. Limitations**

* Some protected Windows directories and application files may not be accessible during scanning.
* Skipped items are not inspected and therefore cannot be treated as clean.
* A detected ADS is not automatically malicious; further investigation is required.
* The scanner is an inspection and reporting tool, not a complete malware detection solution.
* The scan does not guarantee that a system is malware-free.

**9. Skills Demonstrated**

* Windows system administration.
* Batch scripting.
* PowerShell automation.
* NTFS file system concepts.
* Security inspection and monitoring.
* Error handling and reporting.
* HTML report generation.

**10. Learning Outcome**
This project provided practical experience in understanding NTFS Alternate Data Streams, automating file-system inspections, handling access restrictions, and generating reports that communicate security findings and scanning limitations

This project provided practical experience in understanding NTFS Alternate Data Streams, automating file-system inspections, handling access restrictions, and generating reports that communicate security findings and scanning limitations.
