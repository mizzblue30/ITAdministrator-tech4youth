@echo off
setlocal EnableExtensions EnableDelayedExpansion
title NTFS Alternate Data Stream Scanner

color 0B
echo ==========================================================
echo NTFS ALTERNATE DATA STREAM SCANNER
echo ==========================================================
echo.

set "REPORT_DIR=C:\ITAutomation\Reports"
set "RAW=%REPORT_DIR%\ADS_raw.tmp"
set "REPORT=%REPORT_DIR%\ADS_Report.html"
set "ERROR_LOG=%REPORT_DIR%\ADS_Errors.tmp"

if not exist "%REPORT_DIR%" mkdir "%REPORT_DIR%"

type nul > "%RAW%"
type nul > "%ERROR_LOG%"

set "SCAN_FAILED=0"

echo Scanning:
echo C:\Users
echo C:\ProgramData
echo C:\Windows\Temp
echo.
echo Starting scan... this can take several minutes.
echo.

powershell -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Continue'; $roots=@('C:\Users','C:\ProgramData','C:\Windows\Temp'); $findings=New-Object System.Collections.ArrayList; $skipped=New-Object System.Collections.ArrayList; $ignore=@('::$DATA',':$DATA','Zone.Identifier','SmartScreen'); function Scan-Folder([string]$dir){ try { $items=Get-ChildItem -LiteralPath $dir -Force -ErrorAction Stop } catch { [void]$skipped.Add('Folder could not be inspected: '+$dir); return }; foreach($i in $items){ if($i.PSIsContainer){ if(-not ($i.Attributes -band [IO.FileAttributes]::ReparsePoint)){ Scan-Folder $i.FullName } } else { try { $streams=Get-Item -LiteralPath $i.FullName -Stream * -Force -ErrorAction Stop } catch { [void]$skipped.Add('File could not be inspected: '+$i.FullName); continue }; foreach($s in $streams){ if($s.Stream -notin $ignore){ $level=if($s.Length -gt 2000){'REVIEW - exceeds 2000 bytes'}else{'Named ADS detected'}; [void]$findings.Add(('{0} | Stream: {1} | Size: {2} bytes | {3}' -f $i.FullName,$s.Stream,$s.Length,$level)) } } } } }; foreach($root in $roots){ Write-Host ('Scanning '+$root); if(-not (Test-Path -LiteralPath $root)){ [void]$skipped.Add('Folder not found: '+$root); continue }; Scan-Folder $root }; if($findings.Count -gt 0){ $findings | Set-Content -LiteralPath '%RAW%' }; if($skipped.Count -gt 0){ $skipped | Set-Content -LiteralPath '%ERROR_LOG%' }"

if errorlevel 1 set "SCAN_FAILED=1"

for %%A in ("%RAW%") do set "FINDING_SIZE=%%~zA"
for %%A in ("%ERROR_LOG%") do set "ERROR_SIZE=%%~zA"

set "SKIP_COUNT=0"
for /f %%C in ('find /c /v "" ^< "%ERROR_LOG%"') do set "SKIP_COUNT=%%C"

if "!SCAN_FAILED!"=="1" (
set "STATUS=ERROR"
set "MSG=PowerShell encountered an execution error."
set "COLOR=#c62828"
color 0C
) else if not "!FINDING_SIZE!"=="0" (
set "STATUS=WARNING"
set "MSG=Named alternate data streams detected. Review the findings. Items skipped: !SKIP_COUNT!"
set "COLOR=#c62828"
color 0C
) else if not "!ERROR_SIZE!"=="0" (
set "STATUS=INCOMPLETE - NO FINDINGS IN ACCESSIBLE FILES"
set "MSG=No named alternate data streams were found in accessible files. !SKIP_COUNT! items could not be inspected. See the skipped-items log below."
set "COLOR=#ef6c00"
color 0E
) else (
set "STATUS=CLEAN"
set "MSG=No named alternate data streams detected. All accessible files were checked."
set "COLOR=#2e7d32"
color 0A
)

echo.
echo ==========================================================
echo SCAN STATUS: !STATUS!
echo ==========================================================
echo.
echo !MSG!
echo.

(
echo ^<!DOCTYPE html^>
echo ^<html^>
echo ^<head^>
echo ^<title^>NTFS ADS Scanner Report^</title^>
echo ^<style^>
echo body { font-family: Arial; margin: 30px; background: #f4f6f8; }
echo .box { background: white; padding: 20px; border-radius: 8px; }
echo h1 { color: #263238; }
echo .status { color: !COLOR!; font-size: 24px; font-weight: bold; }
echo pre { white-space: pre-wrap; overflow-wrap: anywhere; background: #eee; padding: 15px; }
echo ^</style^>
echo ^</head^>
echo ^<body^>
echo ^<div class="box"^>
echo ^<h1^>NTFS Alternate Data Stream Scanner^</h1^>
echo ^<p^>^<b^>Folders scanned:^</b^> C:\Users, C:\ProgramData, C:\Windows\Temp^</p^>
echo ^<p class="status"^>Scan Status: !STATUS!^</p^>
echo ^<p^>!MSG!^</p^>
echo ^<h2^>Scan Findings^</h2^>
echo ^<pre^>
) > "%REPORT%"

if not "!FINDING_SIZE!"=="0" (
type "%RAW%" >> "%REPORT%"
) else (
echo No named alternate data streams detected in the scan results. >> "%REPORT%"
)

(
echo ^</pre^>
echo ^<h2^>Skipped Items ^(Could Not Be Inspected^)^</h2^>
echo ^<pre^>
) >> "%REPORT%"

if not "!ERROR_SIZE!"=="0" (
type "%ERROR_LOG%" >> "%REPORT%"
) else (
echo Nothing was skipped. >> "%REPORT%"
)

(
echo ^</pre^>
echo ^<p^>A CLEAN result means no named alternate data streams were found in the files inspected. An INCOMPLETE result means some items could not be inspected. This scan does not guarantee that the system is malware-free. Detected alternate data streams also require further investigation to determine whether they are malicious.^</p^>
echo ^</div^>
echo ^</body^>
echo ^</html^>
) >> "%REPORT%"

echo Report saved to: %REPORT%

if not "!ERROR_SIZE!"=="0" echo Skipped-items log saved to: %ERROR_LOG%

start "" "%REPORT%"

del "%RAW%" 2>nul

echo.
pause
color 07
