param([string]$ReportPath)
Start-Transcript -Path $ReportPath -Force | Out-Null
Write-Host "CRITICAL WINDOWS SERVICES" -ForegroundColor Cyan
$svcs = @('Dnscache','Dhcp','LanmanServer','LanmanWorkstation','WinRM','EventLog','wuauserv')
Get-Service -Name $svcs -ErrorAction SilentlyContinue | Select-Object Name, DisplayName, Status | Format-Table -AutoSize
Write-Host "`nRECENT SYSTEM ERRORS - LAST 24 HOURS" -ForegroundColor Yellow
Get-WinEvent -FilterHashtable @{LogName='System'; Level=2; StartTime=(Get-Date).AddDays(-1)} -MaxEvents 10 -ErrorAction SilentlyContinue | Select-Object TimeCreated, Id, ProviderName, Message | Format-Table -Wrap
Stop-Transcript | Out-Null
