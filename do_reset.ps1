# do_reset.ps1  — Must run as Administrator
$m      = "C:\Program Files\MySQL\MySQL Server 8.0\bin"
$datadir = "C:\ProgramData\MySQL\MySQL Server 8.0\Data"
$newPwd = "SmartBiz2024!"
$out    = "$env:TEMP\reset_done.txt"
$sgtLog = "$env:TEMP\mysqld_sgt.log"

"STARTED" | Out-File $out -Encoding UTF8

# 1. Stop service
"[1] Stopping MySQL80..." | Add-Content $out
try { Stop-Service MySQL80 -Force -ErrorAction Stop } catch {}
Get-Process mysqld -ErrorAction SilentlyContinue | Stop-Process -Force
Start-Sleep 5
"    Stopped." | Add-Content $out

# 2. Remove lock files that prevent a second instance
"[2] Removing lock files..." | Add-Content $out
Remove-Item "$datadir\*.pid" -ErrorAction SilentlyContinue
Remove-Item "$datadir\auto.cnf.lock" -ErrorAction SilentlyContinue
"    Done." | Add-Content $out

# 3. Start with my.ini but override port and skip-grant-tables
"[3] Starting mysqld on port 3307 with skip-grant-tables..." | Add-Content $out
$myini = "C:\ProgramData\MySQL\MySQL Server 8.0\my.ini"
$argStr = "--defaults-file=`"$myini`" --skip-grant-tables --port=3307 --mysqlx=OFF"
$proc = Start-Process "$m\mysqld.exe" -ArgumentList $argStr `
    -PassThru -NoNewWindow -RedirectStandardError $sgtLog
Start-Sleep 15
"    mysqld PID=$($proc.Id), Exited=$($proc.HasExited)" | Add-Content $out

if ($proc.HasExited) {
    "    ERROR: mysqld exited immediately!" | Add-Content $out
    Get-Content $sgtLog -ErrorAction SilentlyContinue | Select-Object -Last 20 | Add-Content $out
} else {
    # 4. Reset password on port 3307
    "[4] Resetting root password..." | Add-Content $out
    $sql = "FLUSH PRIVILEGES; ALTER USER 'root'@'localhost' IDENTIFIED WITH caching_sha2_password BY '$newPwd'; FLUSH PRIVILEGES;"
    $r = & "$m\mysql.exe" -u root -h 127.0.0.1 -P 3307 --connect-timeout=10 -e $sql 2>&1
    "    SQL result: $r" | Add-Content $out

    # 5. Kill the bare instance
    "[5] Stopping bare mysqld..." | Add-Content $out
    try { Stop-Process -Id $proc.Id -Force } catch {}
    Get-Process mysqld -ErrorAction SilentlyContinue | Stop-Process -Force
    Start-Sleep 4
    "    Done." | Add-Content $out
}

# 6. Restart service
"[6] Starting MySQL80 service..." | Add-Content $out
Start-Service MySQL80
Start-Sleep 6
$svcStatus = (Get-Service MySQL80).Status
"    Status: $svcStatus" | Add-Content $out

# 7. Verify
"[7] Verifying new password..." | Add-Content $out
$v = & "$m\mysql.exe" -u root "--password=$newPwd" -e "SELECT 'RESET_OK' AS r;" 2>&1
$vClean = ($v | Where-Object { $_ -notmatch "Warning" }) -join " "
"    $vClean" | Add-Content $out

if ($vClean -match "RESET_OK") {
    "SUCCESS: root password = $newPwd" | Add-Content $out
    exit 0
} else {
    "FAILED" | Add-Content $out
    exit 1
}
"DONE" | Add-Content $out
