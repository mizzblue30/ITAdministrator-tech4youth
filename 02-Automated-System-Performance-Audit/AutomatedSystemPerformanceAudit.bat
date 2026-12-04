@echo off
setlocal EnableExtensions
title Windows System Performance Audit

set "ROOT=C:\ITAutomation"
set "REPORTDIR=%ROOT%\Reports"
set "LOGDIR=%ROOT%\Logs"

if not exist "%REPORTDIR%" mkdir "%REPORTDIR%"
if not exist "%LOGDIR%" mkdir "%LOGDIR%"

for /f %%H in ('hostname') do set "HOSTNAME=%%H"
for /f %%D in ('powershell -NoProfile -Command "Get-Date -Format yyyyMMdd_HHmmss"') do set "STAMP=%%D"

set "REPORT=%REPORTDIR%\%HOSTNAME%_Performance_%STAMP%.txt"
set "CSV=%REPORTDIR%\%HOSTNAME%_Metrics_%STAMP%.csv"
set "LOG=%LOGDIR%\Audit_Run.log"

echo Audit started: %date% %time%>>"%LOG%"
echo Host: %HOSTNAME%>>"%LOG%"

echo ================================================== > "%REPORT%"
echo WINDOWS SYSTEM PERFORMANCE AUDIT >> "%REPORT%"
echo Hostname: %HOSTNAME% >> "%REPORT%"
echo Audit time: %date% %time% >> "%REPORT%"
echo ================================================== >> "%REPORT%"

echo [1] SYSTEM INFORMATION >> "%REPORT%"
systeminfo >> "%REPORT%" 2>&1

echo.>>"%REPORT%"

echo [2] RUNNING PROCESSES >> "%REPORT%"
tasklist /fo table >> "%REPORT%" 2>&1

echo.>>"%REPORT%"

echo [3] DISK CAPACITY >> "%REPORT%"
powershell -NoProfile -Command "$disks=Get-CimInstance Win32_LogicalDisk -Filter 'DriveType=3'; foreach($d in $disks){'Drive: '+$d.DeviceID; 'Volume: '+$d.VolumeName; 'Size GB: '+[math]::Round($d.Size/1GB,2); 'Free GB: '+[math]::Round($d.FreeSpace/1GB,2); 'Free Percent: '+[math]::Round(100*$d.FreeSpace/$d.Size,2)+'%%'}" >> "%REPORT%" 2>&1

echo.>>"%REPORT%"

echo [4] MEMORY SUMMARY >> "%REPORT%"
powershell -NoProfile -Command "$o=Get-CimInstance Win32_OperatingSystem; $total=[math]::Round($o.TotalVisibleMemorySize/1048576,2); $free=[math]::Round($o.FreePhysicalMemory/1048576,2); $used=[math]::Round($total-$free,2); $pct=[math]::Round(100*$used/$total,2); 'Total RAM GB: '+$total; 'Free RAM GB: '+$free; 'Used RAM GB: '+$used; 'Memory used percent: '+$pct" >> "%REPORT%" 2>&1

echo.>>"%REPORT%"

echo [5] CPU SAMPLE >> "%REPORT%"
powershell -NoProfile -Command "$cpus=Get-CimInstance Win32_Processor; foreach($c in $cpus){'Processor: '+$c.Name; 'Number of Cores: '+$c.NumberOfCores; 'Logical Processors: '+$c.NumberOfLogicalProcessors; 'CPU Load Percentage: '+$c.LoadPercentage}" >> "%REPORT%" 2>&1

echo.>>"%REPORT%"

echo [6] UPTIME >> "%REPORT%"
powershell -NoProfile -Command "$o=Get-CimInstance Win32_OperatingSystem; 'Last boot: '+$o.LastBootUpTime; 'Uptime: '+((Get-Date)-$o.LastBootUpTime)" >> "%REPORT%" 2>&1

echo.>>"%REPORT%"

echo [7] THRESHOLD CHECKS >> "%REPORT%"
powershell -NoProfile -Command "$o=Get-CimInstance Win32_OperatingSystem; $freePct=100*$o.FreePhysicalMemory/$o.TotalVisibleMemorySize; if($freePct -lt 15){Write-Output 'WARNING: Free memory below 15 percent'}else{Write-Output 'Memory free percentage OK'}; $disks=Get-CimInstance Win32_LogicalDisk -Filter 'DriveType=3'; foreach($d in $disks){$p=100*$d.FreeSpace/$d.Size; if($p -lt 15){Write-Output ('WARNING: '+$d.DeviceID+' free space below 15 percent')}else{Write-Output ($d.DeviceID+' disk free percentage OK')}}" >> "%REPORT%" 2>&1

echo.>>"%REPORT%"

echo [8] TOP RESOURCE-CONSUMING PROCESSES >> "%REPORT%"
powershell -NoProfile -Command "$p=Get-Process; 'TOP 5 PROCESSES BY MEMORY USAGE'; $p | Sort-Object WorkingSet64 -Descending | Select-Object -First 5 ProcessName,Id,@{Name='MemoryMB';Expression={[math]::Round($_.WorkingSet64/1MB,2)}},@{Name='CPUTimeSeconds';Expression={[math]::Round($_.CPU,2)}} | Format-Table -AutoSize | Out-String -Width 180; 'TOP 5 PROCESSES BY CUMULATIVE CPU TIME'; $p | Where-Object {$_.CPU -ne $null} | Sort-Object CPU -Descending | Select-Object -First 5 ProcessName,Id,@{Name='CPUTimeSeconds';Expression={[math]::Round($_.CPU,2)}} | Format-Table -AutoSize | Out-String -Width 180" >> "%REPORT%" 2>&1

echo.>>"%REPORT%"

echo [9] NETWORK USAGE >> "%REPORT%"
powershell -NoProfile -Command "$adapters=Get-NetAdapter; foreach($a in $adapters){$s=Get-NetAdapterStatistics -Name $a.Name -ErrorAction SilentlyContinue; 'Adapter: '+$a.Name; 'Status: '+$a.Status; 'Link Speed: '+$a.LinkSpeed; if($s){'Bytes Received: '+$s.ReceivedBytes; 'Bytes Sent: '+$s.SentBytes}else{'Network statistics unavailable'}; ''}" >> "%REPORT%" 2>&1

echo Hostname,AuditTimestamp,CPUName,CPUReportedLoad,TotalRAMGB,FreeRAMGB,MemoryFreePercent,DiskDrive,DiskSizeGB,DiskFreeGB,DiskFreePercent > "%CSV%"
powershell -NoProfile -Command "$h=$env:COMPUTERNAME; $ts=Get-Date -Format o; $cpu=@(Get-CimInstance Win32_Processor)[0]; $os=Get-CimInstance Win32_OperatingSystem; $total=[math]::Round($os.TotalVisibleMemorySize/1048576,2); $free=[math]::Round($os.FreePhysicalMemory/1048576,2); $mp=[math]::Round(100*$os.FreePhysicalMemory/$os.TotalVisibleMemorySize,2); $disks=Get-CimInstance Win32_LogicalDisk -Filter 'DriveType=3'; foreach($d in $disks){$size=[math]::Round($d.Size/1GB,2); $diskfree=[math]::Round($d.FreeSpace/1GB,2); $dp=[math]::Round(100*$d.FreeSpace/$d.Size,2); $line=($h,$ts,$cpu.Name,$cpu.LoadPercentage,$total,$free,$mp,$d.DeviceID,$size,$diskfree,$dp) -join ','; [IO.File]::AppendAllText($env:CSV,$line+[Environment]::NewLine)}" 2>> "%LOG%"

echo Report created: %REPORT%>>"%LOG%"
echo CSV created: %CSV%>>"%LOG%"
echo Audit completed: %date% %time%>>"%LOG%"

echo.
echo Audit complete.
echo Report: %REPORT%
echo CSV: %CSV%

pause
endlocal
exit /b 0
