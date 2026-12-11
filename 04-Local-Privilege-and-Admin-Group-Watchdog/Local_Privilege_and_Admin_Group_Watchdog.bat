@echo off
setlocal EnableExtensions EnableDelayedExpansion
title Local Administrators Watchdog

color 0B
echo ==========================================================
echo LOCAL ADMINISTRATORS WATCHDOG
echo ==========================================================
echo.

set "DIR=C:\ITAutomation\Reports"
set "APPROVED=%DIR%\Approved_Admins.txt"
set "CURRENT=%DIR%\Current_Admins.tmp"
set "UNAUTH_FILE=%DIR%\Unauthorized.tmp"
set "MISSING_FILE=%DIR%\Missing.tmp"
set "REPORT=%DIR%\Admin_Watchdog_Report.txt"
set "HISTORY=%DIR%\Admin_Watchdog_History.log"

if not exist "%DIR%" mkdir "%DIR%"

type nul > "%CURRENT%"
type nul > "%UNAUTH_FILE%"
type nul > "%MISSING_FILE%"

set "UNAUTH=0"
set "MISSING=0"
set "BASELINE=0"

echo Reading the Administrators group...
echo.

for /f "delims=" %%A in ('net localgroup Administrators ^| findstr /v /i /b /c:"Alias name" /c:"Comment" /c:"Members" /c:"----" /c:"The command completed" /c:"The command failed"') do (
>>"%CURRENT%" echo %%A
)

for %%A in ("%CURRENT%") do set "CURRENT_SIZE=%%~zA"

if "!CURRENT_SIZE!"=="0" (
echo ERROR: Could not read the Administrators group.
echo Right-click this file and choose Run as administrator.
echo.
pause
color 07
exit /b 1
)

if not exist "%APPROVED%" (
copy "%CURRENT%" "%APPROVED%" >nul
set "BASELINE=1"
)

for /f "usebackq delims=" %%A in ("%CURRENT%") do (
findstr /x /i /l /c:"%%A" "%APPROVED%" >nul
if errorlevel 1 (
set /a UNAUTH+=1
>>"%UNAUTH_FILE%" echo %%A
)
)

for /f "usebackq delims=" %%A in ("%APPROVED%") do (
findstr /x /i /l /c:"%%A" "%CURRENT%" >nul
if errorlevel 1 (
set /a MISSING+=1
>>"%MISSING_FILE%" echo %%A
)
)

if "!BASELINE!"=="1" (
set "STATUS=BASELINE CREATED"
set "MSG=First run. The current list was saved as the approved list. Check that every name is really allowed."
color 0E
) else if not "!UNAUTH!"=="0" (
set "STATUS=ALERT - UNAUTHORIZED ADMIN FOUND"
set "MSG=!UNAUTH! account or accounts are administrators but are not on the approved list."
color 0C
) else if not "!MISSING!"=="0" (
set "STATUS=CHANGED - APPROVED ADMIN MISSING"
set "MSG=!MISSING! approved account or accounts are no longer administrators."
color 0E
) else (
set "STATUS=OK"
set "MSG=The Administrators group matches the approved list."
color 0A
)

echo ==========================================================
echo STATUS: !STATUS!
echo ==========================================================
echo.
echo !MSG!
echo.
echo Current administrators:
type "%CURRENT%"
echo.

(
echo ==========================================================
echo LOCAL ADMINISTRATORS WATCHDOG REPORT
echo ==========================================================
echo Computer : %COMPUTERNAME%
echo Run by : %USERNAME%
echo Date/Time : %DATE% %TIME%
echo Status : !STATUS!
echo.
echo !MSG!
echo.
echo ---- Current administrators ----
type "%CURRENT%"
echo.
echo ---- Administrators NOT on the approved list ----
) > "%REPORT%"

if "!UNAUTH!"=="0" (
echo None >> "%REPORT%"
) else (
type "%UNAUTH_FILE%" >> "%REPORT%"
)

(
echo.
echo ---- Approved accounts no longer in the group ----
) >> "%REPORT%"

if "!MISSING!"=="0" (
echo None >> "%REPORT%"
) else (
type "%MISSING_FILE%" >> "%REPORT%"
)

(
echo.
echo Approved list file: %APPROVED%
echo Note: this report is only as reliable as the approved list. Keep that file protected.
) >> "%REPORT%"

>>"%HISTORY%" echo %DATE% %TIME% ^| %COMPUTERNAME% ^| !STATUS! ^| unauthorized=!UNAUTH! missing=!MISSING!

echo Report saved to: %REPORT%
echo History log: %HISTORY%

start "" "%REPORT%"

del "%CURRENT%" "%UNAUTH_FILE%" "%MISSING_FILE%" 2>nul

echo.
pause
color 07