param([string]$ReportPath)
$ip = Get-NetIPAddress -AddressFamily IPv4 | Where-Object { $_.InterfaceAlias -notmatch 'Loopback' -and $_.IPAddress -notlike '169.254.*' } | Select-Object -First 1
Write-Host "Admin IP: $($ip.IPAddress) | Interface: $($ip.InterfaceAlias)" -ForegroundColor Cyan
$neighbors = Get-NetNeighbor -AddressFamily IPv4 | Where-Object { $_.State -in @('Reachable','Stale','Permanent') } | Select-Object IPAddress, LinkLayerAddress, State
$neighbors | Format-Table -AutoSize
$neighbors | Out-File -FilePath $ReportPath -Encoding UTF8
Write-Host "[+] Network report saved to: $ReportPath" -ForegroundColor Green
