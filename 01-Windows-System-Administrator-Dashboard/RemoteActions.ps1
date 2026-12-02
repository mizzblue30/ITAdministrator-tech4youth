param([string]$Target, [string]$Action, [string]$ReportPath)
if ($Action -eq 'PortScan') {
    $results = foreach ($p in @(22,80,443,445,3389,5985)) {
        $res = Test-NetConnection -ComputerName $Target -Port $p -WarningAction SilentlyContinue
        [PSCustomObject]@{ Port=$p; Open=$res.TcpTestSucceeded }
    }
    $results | Format-Table -AutoSize
    if ($ReportPath) {
        "PORT SCAN REPORT" | Out-File -FilePath $ReportPath -Encoding UTF8
        "Target: $Target" | Out-File -FilePath $ReportPath -Append -Encoding UTF8
        "Date: $(Get-Date)" | Out-File -FilePath $ReportPath -Append -Encoding UTF8
        $results | Format-Table -AutoSize | Out-String | Out-File -FilePath $ReportPath -Append -Encoding UTF8
        Write-Host "[+] Scan saved to: $ReportPath" -ForegroundColor Green
    }
}
elseif ($Action -eq 'Specs') {
    try {
        $results = Invoke-Command -ComputerName $Target -ErrorAction Stop -ScriptBlock {
            $os = Get-CimInstance Win32_OperatingSystem
            $computer = Get-CimInstance Win32_ComputerSystem
            $disks = Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3"
            $diskInfo = $disks | Select-Object DeviceID, VolumeName, @{N='SizeGB';E={[math]::Round($_.Size/1GB,2)}}, @{N='FreeGB';E={[math]::Round($_.FreeSpace/1GB,2)}}
            [PSCustomObject]@{ Computer=$env:COMPUTERNAME; OS=$os.Caption; LastBoot=$os.LastBootUpTime; User=$computer.UserName }
            $diskInfo
        }
        $results | Format-List
        if ($ReportPath) {
            "REMOTE HARDWARE REPORT" | Out-File -FilePath $ReportPath -Encoding UTF8
            "Target: $Target" | Out-File -FilePath $ReportPath -Append -Encoding UTF8
            "Date: $(Get-Date)" | Out-File -FilePath $ReportPath -Append -Encoding UTF8
            $results | Format-List | Out-String | Out-File -FilePath $ReportPath -Append -Encoding UTF8
            Write-Host "[+] Remote specs saved to: $ReportPath" -ForegroundColor Green
        }
    } catch {
        $errorMessage = $_.Exception.Message
        Write-Host "[!] Remote query failed: $errorMessage" -ForegroundColor Red
        if ($ReportPath) {
            "REMOTE HARDWARE QUERY FAILED" | Out-File -FilePath $ReportPath -Encoding UTF8
            "Target: $Target" | Out-File -FilePath $ReportPath -Append -Encoding UTF8
            "Date: $(Get-Date)" | Out-File -FilePath $ReportPath -Append -Encoding UTF8
            "Error: $errorMessage" | Out-File -FilePath $ReportPath -Append -Encoding UTF8
            Write-Host "[+] Failure report saved to: $ReportPath" -ForegroundColor Yellow
        }
    }
}
elseif ($Action -eq 'Restart') {
    try {
        "REMOTE RESTART REQUEST" | Out-File -FilePath $ReportPath -Encoding UTF8
        "Target: $Target" | Out-File -FilePath $ReportPath -Append -Encoding UTF8
        "Date: $(Get-Date)" | Out-File -FilePath $ReportPath -Append -Encoding UTF8
        Restart-Computer -ComputerName $Target -Force -Confirm:$false -ErrorAction Stop
        "Restart command submitted successfully." | Out-File -FilePath $ReportPath -Append -Encoding UTF8
        Write-Host "[+] Restart command submitted to $Target" -ForegroundColor Green
    } catch {
        $errorMessage = $_.Exception.Message
        "Restart request failed: $errorMessage" | Out-File -FilePath $ReportPath -Append -Encoding UTF8
        Write-Host "[!] Restart request failed: $errorMessage" -ForegroundColor Red
    }
    Write-Host "[+] Restart report saved to: $ReportPath" -ForegroundColor Yellow
}
