param([string]$HtmlPath, [string]$LogPath)
$os = Get-CimInstance Win32_OperatingSystem
$cpu = Get-CimInstance Win32_Processor | Select-Object -First 1
$disks = Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3" | Select-Object DeviceID, VolumeName, @{N='SizeGB';E={[math]::Round($_.Size/1GB,2)}}, @{N='FreeGB';E={[math]::Round($_.FreeSpace/1GB,2)}} | ConvertTo-Html -Fragment
$logs = if (Test-Path $LogPath) { (Get-Content $LogPath -Tail 15) -join "<br>" } else { "No logs yet." }
$html = "<html><head><style>body{font-family:Segoe UI,sans-serif;background:#111;color:#eee;padding:20px;}table{border-collapse:collapse;width:100%;}th,td{border:1px solid #444;padding:8px;text-align:left;}th{background:#222;color:#0ff;}</style></head><body>"
$html += "<h1>System Admin Dashboard - $($env:COMPUTERNAME)</h1>"
$html += "<p><b>OS:</b> $($os.Caption) ^| <b>CPU:</b> $($cpu.Name)</p>"
$html += "<h2>Disk Storage</h2>$disks<h2>Recent Operations Log</h2><div style='background:#1c1c1c;padding:10px;border:1px solid #333;'>$logs</div></body></html>"
$html | Out-File -FilePath $HtmlPath -Encoding UTF8
Start-Process $HtmlPath
Write-Host "[+] HTML Dashboard opened: $HtmlPath" -ForegroundColor Green
