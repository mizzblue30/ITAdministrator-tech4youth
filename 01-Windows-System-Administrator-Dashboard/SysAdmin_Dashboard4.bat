@echo off
setlocal EnableExtensions
title Organization System Administrator Dashboard
color 0B

:: ============================================================
:: ORGANIZATION SYSTEM ADMINISTRATOR DASHBOARD
:: ============================================================

:: Set up directories
set "ROOT=C:\ITAutomation"
set "REPORTDIR=%ROOT%\Reports"
set "LOGDIR=%ROOT%\Logs"
set "SCRIPTDIR=%ROOT%\Scripts"

if not exist "%REPORTDIR%" mkdir "%REPORTDIR%"
if not exist "%LOGDIR%" mkdir "%LOGDIR%"
if not exist "%SCRIPTDIR%" mkdir "%SCRIPTDIR%"

set "LOG=%LOGDIR%\Admin_Operations.log"

:: Generate PowerShell helper scripts
call :BUILD_PS_MODULES

echo [%date% %time%] Dashboard launched by %USERNAME% on %COMPUTERNAME% >> "%LOG%"

:: ============================================================
:: MAIN MENU
:: ============================================================

:MENU
cls
echo ============================================================================
echo               ORGANIZATION SYSTEM ADMINISTRATOR DASHBOARD
echo   Host: %COMPUTERNAME%   ^|   User: %USERNAME%   ^|   Date: %date%
echo ============================================================================
echo.
echo   [1] Run Full System Performance Audit (TXT)
echo   [2] Scan Local Network ^& List All Connected Devices
echo   [3] Check Critical Windows Services ^& System Event Errors
echo   [4] Generate Master HTML Dashboard Report
echo   [5] Remote Device Actions
echo   [6] View Administrator Operations Log
echo   [7] Open Reports Folder
echo   [0] Exit
echo.
echo ============================================================================
set /p "CHOICE=Select an operation [0-7]: "

if "%CHOICE%"=="1" goto AUDIT
if "%CHOICE%"=="2" goto NETSCAN
if "%CHOICE%"=="3" goto SERVICES
if "%CHOICE%"=="4" goto HTMLREPORT
if "%CHOICE%"=="5" goto REMOTE
if "%CHOICE%"=="6" goto VIEWLOG
if "%CHOICE%"=="7" goto OPENFOLDER
if "%CHOICE%"=="0" goto EXIT

echo Invalid selection.
timeout /t 2 >nul
goto MENU


:: ============================================================
:: [1] SYSTEM PERFORMANCE AUDIT
:: ============================================================

:AUDIT
cls
echo [*] Running System Performance Audit...
echo [%date% %time%] Executed System Performance Audit >> "%LOG%"

for /f %%D in ('powershell -NoProfile -Command "Get-Date -Format yyyyMMdd_HHmmss"') do set "STAMP=%%D"

set "REPORT=%REPORTDIR%\%COMPUTERNAME%_Performance_%STAMP%.txt"

echo ================================================== > "%REPORT%"
echo WINDOWS SYSTEM PERFORMANCE AUDIT - %COMPUTERNAME% >> "%REPORT%"
echo Audit Time: %date% %time% >> "%REPORT%"
echo ================================================== >> "%REPORT%"

echo [1/4] Gathering OS and Uptime information...

powershell -NoProfile -Command "$o=Get-CimInstance Win32_OperatingSystem; 'OS: '+$o.Caption; 'Last Boot: '+$o.LastBootUpTime; 'Uptime: '+((Get-Date)-$o.LastBootUpTime)" >> "%REPORT%" 2>&1

echo. >> "%REPORT%"

echo [2/4] Checking Disk Capacity...

powershell -NoProfile -Command "Get-CimInstance Win32_LogicalDisk -Filter 'DriveType=3' | Select-Object DeviceID,VolumeName,@{N='SizeGB';E={[math]::Round($_.Size/1GB,2)}},@{N='FreeGB';E={[math]::Round($_.FreeSpace/1GB,2)}},@{N='FreePct';E={[math]::Round(100*$_.FreeSpace/$_.Size,2)}} | Format-Table -AutoSize" >> "%REPORT%" 2>&1

powershell -NoProfile -Command "Get-CimInstance Win32_LogicalDisk -Filter 'DriveType=3' | Where-Object { 100*$_.FreeSpace/$_.Size -lt 15 } | ForEach-Object { 'WARNING: Drive '+$_.DeviceID+' has under 15 percent free space' }" >> "%REPORT%" 2>&1

echo. >> "%REPORT%"

echo [3/4] Checking Memory and CPU...

powershell -NoProfile -Command "$o=Get-CimInstance Win32_OperatingSystem; $c=Get-CimInstance Win32_Processor | Select-Object -First 1; 'CPU: '+$c.Name+' (Load: '+$c.LoadPercentage+'%)'; 'Total RAM (GB): '+[math]::Round($o.TotalVisibleMemorySize/1MB,2); 'Free RAM (GB): '+[math]::Round($o.FreePhysicalMemory/1MB,2)" >> "%REPORT%" 2>&1

echo. >> "%REPORT%"

echo [4/4] Listing Top 10 Memory-Consuming Processes...

powershell -NoProfile -Command "Get-Process | Sort-Object WorkingSet64 -Descending | Select-Object -First 10 Name,Id,@{N='MemoryMB';E={[math]::Round($_.WorkingSet64/1MB,2)}} | Format-Table -AutoSize" >> "%REPORT%" 2>&1

echo.
echo [+] Audit saved to: %REPORT%
pause
goto MENU


:: ============================================================
:: [2] LOCAL NETWORK AND CONNECTED DEVICES SCAN
:: ============================================================

:NETSCAN
cls
echo [*] Analyzing Network Configuration and Connected Devices...
echo [%date% %time%] Executed Network Configuration and Device Discovery >> "%LOG%"

for /f %%D in ('powershell -NoProfile -Command "Get-Date -Format yyyyMMdd_HHmmss"') do set "STAMP=%%D"

set "NETREPORT=%REPORTDIR%\%COMPUTERNAME%_NetworkDevices_%STAMP%.txt"

powershell -NoProfile -ExecutionPolicy Bypass -File "%SCRIPTDIR%\NetScan.ps1" -ReportPath "%NETREPORT%"

echo.
pause
goto MENU


:: ============================================================
:: [3] CRITICAL SERVICES AND SYSTEM EVENT ERRORS
:: ============================================================

:SERVICES
cls
echo [*] Checking Critical Windows Services and Recent System Errors...
echo [%date% %time%] Checked Services and System Event Errors >> "%LOG%"

for /f %%D in ('powershell -NoProfile -Command "Get-Date -Format yyyyMMdd_HHmmss"') do set "STAMP=%%D"

set "SERVICEREPORT=%REPORTDIR%\%COMPUTERNAME%_Services_%STAMP%.txt"

powershell -NoProfile -ExecutionPolicy Bypass -File "%SCRIPTDIR%\CheckServices.ps1" -ReportPath "%SERVICEREPORT%"

echo.
echo [+] Services report: %SERVICEREPORT%
pause
goto MENU


:: ============================================================
:: [4] MASTER HTML DASHBOARD REPORT
:: ============================================================

:HTMLREPORT
cls
echo [*] Compiling Master HTML Executive Dashboard Report...
echo [%date% %time%] Generated Master HTML Dashboard Report >> "%LOG%"

for /f %%D in ('powershell -NoProfile -Command "Get-Date -Format yyyyMMdd_HHmmss"') do set "STAMP=%%D"

set "HTML=%REPORTDIR%\%COMPUTERNAME%_AdminDashboard_%STAMP%.html"

powershell -NoProfile -ExecutionPolicy Bypass -File "%SCRIPTDIR%\BuildHtmlReport.ps1" -HtmlPath "%HTML%" -LogPath "%LOG%"

echo.
pause
goto MENU


:: ============================================================
:: [5] REMOTE DEVICE ACTIONS
:: ============================================================

:REMOTE
cls
echo ============================================================================
echo                        REMOTE DEVICE MANAGEMENT
echo ============================================================================
echo.

set "TARGET="
set /p "TARGET=Enter Target IP Address or Hostname (or 0 to go back): "

if "%TARGET%"=="0" goto MENU

powershell -NoProfile -Command "if ($env:TARGET -match '^[A-Za-z0-9.-]{1,253}$') { exit 0 } else { exit 1 }"

if errorlevel 1 (
    echo Invalid target. Use only letters, numbers, dots and hyphens.
    pause
    goto REMOTE
)

:REMOTE_SUBMENU
cls
echo ============================================================================
echo   Target Device: %TARGET%
echo ============================================================================
echo.
echo   [1] Check Common Open Ports
echo   [2] Query Remote Hardware, OS, Disk and Logged-In User
echo   [3] Remotely Restart Target PC
echo   [4] Change Target Device
echo   [0] Back to Main Dashboard
echo.
set /p "RCHOICE=Select remote action [0-4]: "

if "%RCHOICE%"=="1" goto REMOTE_PORTSCAN

if "%RCHOICE%"=="2" (
    for /f %%D in ('powershell -NoProfile -Command "Get-Date -Format yyyyMMdd_HHmmss"') do set "STAMP=%%D"
    set "SPECREPORT=%REPORTDIR%\%COMPUTERNAME%_RemoteSpecs_%TARGET%_%STAMP%.txt"
    echo [%date% %time%] Queried remote specs on %TARGET% >> "%LOG%"
    powershell -NoProfile -ExecutionPolicy Bypass -File "%SCRIPTDIR%\RemoteActions.ps1" -Target "%TARGET%" -Action "Specs" -ReportPath "%SPECREPORT%"
    pause
    goto REMOTE_SUBMENU
)

if "%RCHOICE%"=="3" goto REMOTE_RESTART
if "%RCHOICE%"=="4" goto REMOTE
if "%RCHOICE%"=="0" goto MENU

goto REMOTE_SUBMENU


:: ============================================================
:: [5.1] REMOTE PORT SCAN
:: ============================================================

:REMOTE_PORTSCAN

for /f %%D in ('powershell -NoProfile -Command "Get-Date -Format yyyyMMdd_HHmmss"') do set "STAMP=%%D"

set "SCANREPORT=%REPORTDIR%\%COMPUTERNAME%_PortScan_%TARGET%_%STAMP%.txt"

echo [%date% %time%] Port scan run on %TARGET% >> "%LOG%"

powershell -NoProfile -ExecutionPolicy Bypass -File "%SCRIPTDIR%\RemoteActions.ps1" -Target "%TARGET%" -Action "PortScan" -ReportPath "%SCANREPORT%"

pause
goto REMOTE_SUBMENU


:: ============================================================
:: [5.2] REMOTE RESTART
:: ============================================================

:REMOTE_RESTART

set "CONFIRM="
set /p "CONFIRM=Are you sure you want to RESTART %TARGET%? (Y/N): "

if /i not "%CONFIRM%"=="Y" (
    echo Restart cancelled.
    pause
    goto REMOTE_SUBMENU
)

for /f %%D in ('powershell -NoProfile -Command "Get-Date -Format yyyyMMdd_HHmmss"') do set "STAMP=%%D"

set "RESTARTREPORT=%REPORTDIR%\%COMPUTERNAME%_RemoteRestart_%TARGET%_%STAMP%.txt"

echo [%date% %time%] Initiated remote restart on %TARGET% >> "%LOG%"

powershell -NoProfile -ExecutionPolicy Bypass -File "%SCRIPTDIR%\RemoteActions.ps1" -Target "%TARGET%" -Action "Restart" -ReportPath "%RESTARTREPORT%"

pause
goto REMOTE_SUBMENU


:: ============================================================
:: [6] VIEW ADMINISTRATOR OPERATIONS LOG
:: ============================================================

:VIEWLOG
cls
echo ==================================================
echo        ADMINISTRATOR OPERATIONS LOG
echo ==================================================
echo.

if exist "%LOG%" (
    type "%LOG%"
) else (
    echo No log entries found yet.
)

echo.
pause
goto MENU


:: ============================================================
:: [7] OPEN REPORTS FOLDER
:: ============================================================

:OPENFOLDER
start "" "%REPORTDIR%"
goto MENU


:: ============================================================
:: EXIT
:: ============================================================

:EXIT
echo [%date% %time%] Dashboard closed by %USERNAME% >> "%LOG%"
endlocal
exit /b 0


:: ============================================================
:: HELPER: GENERATE POWERSHELL MODULES
:: ============================================================

:BUILD_PS_MODULES


:: ------------------------------------------------------------
:: 1. NetScan.ps1
:: ------------------------------------------------------------

(
echo param([string]$ReportPath^)
echo $lines = @()
echo $lines += "LOCAL NETWORK CONFIGURATION"
echo $lines += "Computer: $env:COMPUTERNAME"
echo $lines += "Date: $(Get-Date)"
echo $ip = Get-NetIPAddress -AddressFamily IPv4 ^| Where-Object { $_.InterfaceAlias -notmatch 'Loopback' -and $_.IPAddress -notlike '169.254.*' } ^| Select-Object -First 1
echo $lines += "Admin IP: $($ip.IPAddress)"
echo $lines += "Interface: $($ip.InterfaceAlias)"
echo $lines += ""
echo $lines += "CONNECTED NETWORK DEVICES"
echo $neighbors = Get-NetNeighbor -AddressFamily IPv4 ^| Where-Object { $_.State -in @('Reachable','Stale','Permanent'^) -and $_.IPAddress -notlike '169.254.*' }
echo $devices = foreach ($n in $neighbors^) {
echo     $hostname = "Not resolved"
echo     try { $hostname = [System.Net.Dns]::GetHostEntry($n.IPAddress).HostName } catch {}
echo     [PSCustomObject]@{ IPAddress=$n.IPAddress; MACAddress=$n.LinkLayerAddress; Hostname=$hostname; State=$n.State }
echo }
echo $lines += ($devices ^| Format-Table -AutoSize ^| Out-String)
echo $lines ^| Out-File -FilePath $ReportPath -Encoding UTF8
echo $lines ^| ForEach-Object { Write-Host $_ }
echo Write-Host "[+] Network report saved to: $ReportPath" -ForegroundColor Green
) > "%SCRIPTDIR%\NetScan.ps1"


:: ------------------------------------------------------------
:: 2. CheckServices.ps1
:: ------------------------------------------------------------

(
echo param([string]$ReportPath^)
echo Start-Transcript -Path $ReportPath -Force ^| Out-Null
echo Write-Host "CRITICAL WINDOWS SERVICES" -ForegroundColor Cyan
echo $svcs = @('Dnscache','Dhcp','LanmanServer','LanmanWorkstation','WinRM','EventLog','wuauserv'^)
echo Get-Service -Name $svcs -ErrorAction SilentlyContinue ^| Select-Object Name, DisplayName, Status ^| Format-Table -AutoSize
echo Write-Host "`nRECENT SYSTEM ERRORS - LAST 24 HOURS" -ForegroundColor Yellow
echo Get-WinEvent -FilterHashtable @{LogName='System'; Level=2; StartTime=(Get-Date^).AddDays(-1^)} -MaxEvents 10 -ErrorAction SilentlyContinue ^| Select-Object TimeCreated, Id, ProviderName, Message ^| Format-Table -Wrap
echo Stop-Transcript ^| Out-Null
) > "%SCRIPTDIR%\CheckServices.ps1"


:: ------------------------------------------------------------
:: 3. BuildHtmlReport.ps1
:: ------------------------------------------------------------

(
echo param([string]$HtmlPath, [string]$LogPath^)
echo $os = Get-CimInstance Win32_OperatingSystem
echo $cpu = Get-CimInstance Win32_Processor ^| Select-Object -First 1
echo $disks = Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3" ^| Select-Object DeviceID, VolumeName, @{N='SizeGB';E={[math]::Round($_.Size/1GB,2^)}}, @{N='FreeGB';E={[math]::Round($_.FreeSpace/1GB,2^)}} ^| ConvertTo-Html -Fragment
echo $logs = if (Test-Path $LogPath^) { (Get-Content $LogPath -Tail 15^) -join "<br>" } else { "No logs yet." }
echo $html = "<html><head><style>body{font-family:Segoe UI,sans-serif;background:#111;color:#eee;padding:20px;}table{border-collapse:collapse;width:100%%;}th,td{border:1px solid #444;padding:8px;text-align:left;}th{background:#222;color:#0ff;}</style></head><body>"
echo $html += "<h1>System Admin Dashboard - $($env:COMPUTERNAME)</h1>"
echo $html += "<p><b>OS:</b> $($os.Caption) ^| <b>CPU:</b> $($cpu.Name)</p>"
echo $html += "<h2>Disk Storage</h2>$disks<h2>Recent Operations Log</h2><div style='background:#1c1c1c;padding:10px;border:1px solid #333;'>$logs</div></body></html>"
echo $html ^| Out-File -FilePath $HtmlPath -Encoding UTF8
echo Start-Process $HtmlPath
echo Write-Host "[+] HTML Dashboard opened: $HtmlPath" -ForegroundColor Green
) > "%SCRIPTDIR%\BuildHtmlReport.ps1"


:: ------------------------------------------------------------
:: 4. RemoteActions.ps1
:: ------------------------------------------------------------

(
echo param([string]$Target, [string]$Action, [string]$ReportPath^)

echo if ($Action -eq 'PortScan'^) {
echo     $results = foreach ($p in @(22,80,443,445,3389,5985^)^) {
echo         $res = Test-NetConnection -ComputerName $Target -Port $p -WarningAction SilentlyContinue
echo         [PSCustomObject]@{ Port=$p; Open=$res.TcpTestSucceeded }
echo     }
echo     $results ^| Format-Table -AutoSize
echo     if ($ReportPath^) {
echo         "PORT SCAN REPORT" ^| Out-File -FilePath $ReportPath -Encoding UTF8
echo         "Target: $Target" ^| Out-File -FilePath $ReportPath -Append -Encoding UTF8
echo         "Date: $(Get-Date)" ^| Out-File -FilePath $ReportPath -Append -Encoding UTF8
echo         $results ^| Format-Table -AutoSize ^| Out-String ^| Out-File -FilePath $ReportPath -Append -Encoding UTF8
echo         Write-Host "[+] Scan saved to: $ReportPath" -ForegroundColor Green
echo     }
echo }

echo elseif ($Action -eq 'Specs'^) {
echo     try {
echo         $results = Invoke-Command -ComputerName $Target -ErrorAction Stop -ScriptBlock {
echo             $os = Get-CimInstance Win32_OperatingSystem
echo             $computer = Get-CimInstance Win32_ComputerSystem
echo             $disks = Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3"
echo             $diskInfo = $disks ^| Select-Object DeviceID, VolumeName, @{N='SizeGB';E={[math]::Round($_.Size/1GB,2^)}}, @{N='FreeGB';E={[math]::Round($_.FreeSpace/1GB,2^)}}
echo             [PSCustomObject]@{ Computer=$env:COMPUTERNAME; OS=$os.Caption; LastBoot=$os.LastBootUpTime; User=$computer.UserName }
echo             $diskInfo
echo         }
echo         $results ^| Format-List
echo         if ($ReportPath^) {
echo             "REMOTE HARDWARE REPORT" ^| Out-File -FilePath $ReportPath -Encoding UTF8
echo             "Target: $Target" ^| Out-File -FilePath $ReportPath -Append -Encoding UTF8
echo             "Date: $(Get-Date)" ^| Out-File -FilePath $ReportPath -Append -Encoding UTF8
echo             $results ^| Format-List ^| Out-String ^| Out-File -FilePath $ReportPath -Append -Encoding UTF8
echo             Write-Host "[+] Remote specs saved to: $ReportPath" -ForegroundColor Green
echo         }
echo     } catch {
echo         $errorMessage = $_.Exception.Message
echo         Write-Host "[!] Remote query failed: $errorMessage" -ForegroundColor Red
echo         if ($ReportPath^) {
echo             "REMOTE HARDWARE QUERY FAILED" ^| Out-File -FilePath $ReportPath -Encoding UTF8
echo             "Target: $Target" ^| Out-File -FilePath $ReportPath -Append -Encoding UTF8
echo             "Date: $(Get-Date)" ^| Out-File -FilePath $ReportPath -Append -Encoding UTF8
echo             "Error: $errorMessage" ^| Out-File -FilePath $ReportPath -Append -Encoding UTF8
echo             Write-Host "[+] Failure report saved to: $ReportPath" -ForegroundColor Yellow
echo         }
echo     }
echo }

echo elseif ($Action -eq 'Restart'^) {
echo     try {
echo         "REMOTE RESTART REQUEST" ^| Out-File -FilePath $ReportPath -Encoding UTF8
echo         "Target: $Target" ^| Out-File -FilePath $ReportPath -Append -Encoding UTF8
echo         "Date: $(Get-Date)" ^| Out-File -FilePath $ReportPath -Append -Encoding UTF8
echo         Restart-Computer -ComputerName $Target -Force -Confirm:$false -ErrorAction Stop
echo         "Restart command submitted successfully." ^| Out-File -FilePath $ReportPath -Append -Encoding UTF8
echo         Write-Host "[+] Restart command submitted to $Target" -ForegroundColor Green
echo     } catch {
echo         $errorMessage = $_.Exception.Message
echo         "Restart request failed: $errorMessage" ^| Out-File -FilePath $ReportPath -Append -Encoding UTF8
echo         Write-Host "[!] Restart request failed: $errorMessage" -ForegroundColor Red
echo     }
echo     Write-Host "[+] Restart report saved to: $ReportPath" -ForegroundColor Yellow
echo }
) > "%SCRIPTDIR%\RemoteActions.ps1"

exit /b 0