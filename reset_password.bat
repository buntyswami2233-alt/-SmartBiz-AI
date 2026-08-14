:: reset_password.bat
:: Double-click this file → it will ask to Run as Administrator
:: Sets MySQL root password to:  SmartBiz2024!

@echo off
echo Stopping MySQL service...
net stop MySQL80
timeout /t 4 /nobreak >nul

echo Starting MySQL in safe mode...
start "" "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysqld.exe" --skip-grant-tables --skip-networking

echo Waiting for MySQL to start...
timeout /t 10 /nobreak >nul

echo Resetting password...
"C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe" -u root -e "FLUSH PRIVILEGES; ALTER USER 'root'@'localhost' IDENTIFIED WITH caching_sha2_password BY 'SmartBiz2024!'; FLUSH PRIVILEGES;"

echo Stopping safe-mode MySQL...
taskkill /F /IM mysqld.exe >nul 2>&1
timeout /t 3 /nobreak >nul

echo Starting MySQL service normally...
net start MySQL80
timeout /t 5 /nobreak >nul

echo Verifying...
"C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe" -u root --password=SmartBiz2024! -e "SELECT 'Password reset OK';"

echo.
echo Done! Now run:  python finish_setup.py SmartBiz2024!
pause
