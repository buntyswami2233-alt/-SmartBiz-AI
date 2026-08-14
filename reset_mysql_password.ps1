# reset_mysql_password.ps1
# Run this script as Administrator in PowerShell
# It resets the MySQL root password to: SmartBiz2024!

$mysqld  = "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysqld.exe"
$mysql   = "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe"
$datadir = "C:\ProgramData\MySQL\MySQL Server 8.0\Data"
$initFile = "$env:TEMP\mysql_reset_init.sql"
$newPassword = "SmartBiz2024!"

# 1. Write the init SQL
Set-Content -Path $initFile -Value @"
ALTER USER 'root'@'localhost' IDENTIFIED BY '$newPassword';
FLUSH PRIVILEGES;
"@

Write-Host "[1/4] Stopping MySQL80 service..."
Stop-Service MySQL80 -Force
Start-Sleep -Seconds 4

Write-Host "[2/4] Starting mysqld with --init-file to reset password..."
$proc = Start-Process -FilePath $mysqld `
    -ArgumentList "--init-file=`"$initFile`"", "--datadir=`"$datadir`"", "--console" `
    -PassThru -NoNewWindow
Start-Sleep -Seconds 8

Write-Host "[3/4] Stopping temporary mysqld instance..."
$proc | Stop-Process -Force -ErrorAction SilentlyContinue
Start-Sleep -Seconds 3

Write-Host "[4/4] Restarting MySQL80 service normally..."
Start-Service MySQL80
Start-Sleep -Seconds 4

# Verify
$result = & $mysql -u root --password=$newPassword -e "SELECT 'Password reset OK' AS result;" 2>&1
if ($result -match "Password reset OK") {
    Write-Host ""
    Write-Host "SUCCESS: MySQL root password is now: $newPassword"
    Write-Host "Update your .env file:  DB_PASSWORD=$newPassword"
} else {
    Write-Host "Verification output: $result"
    Write-Host "If you see access denied, the init-file method may need the full my.ini path."
    Write-Host "Try: & '$mysql' -u root --password='$newPassword' -e `"SELECT 1;`""
}

Remove-Item $initFile -ErrorAction SilentlyContinue
