# elevate_reset.ps1  — run this from a NORMAL PowerShell window.
# It re-launches itself as Administrator to reset the MySQL root password.

$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $isAdmin) {
    # Re-launch this very script elevated, wait for it to finish, show result
    $scriptPath = $MyInvocation.MyCommand.Definition
    $result = Start-Process powershell.exe `
        -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$scriptPath`"" `
        -Verb RunAs -Wait -PassThru
    Write-Host ""
    Write-Host "Elevated process exited with code: $($result.ExitCode)"
    if ($result.ExitCode -eq 0) {
        Write-Host "SUCCESS — root password is now: SmartBiz2024!"
        Write-Host "Next step: run  python setup_mysql.py SmartBiz2024!"
    } else {
        Write-Host "FAILED — check the elevated window output above."
    }
    exit $result.ExitCode
}

# ── Running as Administrator from here ─────────────────────────────────────
$m = "C:\Program Files\MySQL\MySQL Server 8.0\bin"
$d = "C:\ProgramData\MySQL\MySQL Server 8.0\Data"
$f = "$env:TEMP\mysql_reset_init.sql"
$newPwd = "SmartBiz2024!"

Write-Host "[1/5] Writing init SQL to $f ..."
Set-Content -Path $f -Value "ALTER USER 'root'@'localhost' IDENTIFIED WITH caching_sha2_password BY '$newPwd'; FLUSH PRIVILEGES;" -Encoding UTF8

Write-Host "[2/5] Stopping MySQL80 service ..."
Stop-Service MySQL80 -Force -ErrorAction Stop
Start-Sleep -Seconds 4
Write-Host "      Service stopped."

Write-Host "[3/5] Starting mysqld with --init-file ..."
$proc = Start-Process -FilePath "$m\mysqld.exe" `
    -ArgumentList "--defaults-file=`"C:\ProgramData\MySQL\MySQL Server 8.0\my.ini`"","--init-file=`"$f`"","--console" `
    -PassThru -NoNewWindow -RedirectStandardError "$env:TEMP\mysqld_reset.log"
Write-Host "      mysqld PID: $($proc.Id) — waiting 10s for init to complete ..."
Start-Sleep -Seconds 10

Write-Host "[4/5] Stopping temporary mysqld ..."
$proc | Stop-Process -Force -ErrorAction SilentlyContinue
Start-Sleep -Seconds 3

Write-Host "[5/5] Restarting MySQL80 service ..."
Start-Service MySQL80 -ErrorAction Stop
Start-Sleep -Seconds 5
Write-Host "      Service running."

# Verify
Write-Host ""
Write-Host "Verifying connection ..."
$verify = & "$m\mysql.exe" -u root "--password=$newPwd" -e "SELECT 'Password reset OK' AS status;" 2>&1
$clean  = $verify | Where-Object { $_ -notmatch "Warning" }
Write-Host $clean

if ($clean -match "Password reset OK") {
    Write-Host ""
    Write-Host "======================================"
    Write-Host " MySQL root password set to:"
    Write-Host " $newPwd"
    Write-Host "======================================"
    Remove-Item $f -ErrorAction SilentlyContinue
    exit 0
} else {
    Write-Host "Verification did not return expected result."
    Write-Host "mysqld init log:"
    Get-Content "$env:TEMP\mysqld_reset.log" -ErrorAction SilentlyContinue | Select-Object -Last 20
    exit 1
}
