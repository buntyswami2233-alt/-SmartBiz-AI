# finish_setup.ps1
# Run this from the smart-business-ai\ folder AFTER resetting MySQL root password.
# Usage:  powershell -ExecutionPolicy Bypass -File finish_setup.ps1 [password]
# Default password: SmartBiz2024!

param([string]$Password = "SmartBiz2024!")

$m       = "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe"
$schema  = Join-Path $PSScriptRoot "schema.sql"
$seed    = Join-Path $PSScriptRoot "seed.py"
$envFile = Join-Path $PSScriptRoot ".env"

Write-Host ""
Write-Host "============================================"
Write-Host "  Smart Business AI - MySQL Setup"
Write-Host "============================================"

# ── Step 1: Test connection ─────────────────────────────────────────────────
Write-Host ""
Write-Host "[1/4] Testing MySQL connection (root / $Password)..."
$test = & $m -u root "--password=$Password" --connect-timeout=5 -e "SELECT VERSION();" 2>&1
$clean = ($test | Where-Object { $_ -notmatch "Warning" }) -join ""
if ($clean -match "ERROR") {
    Write-Host "  FAILED: $clean"
    Write-Host ""
    Write-Host "  Wrong password. Run this script with your actual password:"
    Write-Host "  powershell -File finish_setup.ps1 YOUR_PASSWORD_HERE"
    exit 1
}
$ver = $clean.Trim()
Write-Host "  Connected! $ver"

# ── Step 2: Load schema ─────────────────────────────────────────────────────
Write-Host ""
Write-Host "[2/4] Creating database and tables from schema.sql..."
$schemaSql = Get-Content $schema -Raw -Encoding UTF8
$r = $schemaSql | & $m -u root "--password=$Password" 2>&1
$rClean = ($r | Where-Object { $_ -notmatch "Warning" }) -join "`n"
if ($rClean -match "ERROR") {
    Write-Host "  Warning: $rClean"
} else {
    Write-Host "  Database 'smart_business_ai' and all tables created OK"
}

# ── Step 3: Write .env ──────────────────────────────────────────────────────
Write-Host ""
Write-Host "[3/4] Writing .env file..."
$secret = -join ((65..90 + 97..122 + 48..57) | Get-Random -Count 24 | ForEach-Object {[char]$_})
$envContent = @"
FLASK_APP=run.py
FLASK_ENV=development
SECRET_KEY=SmartBizAI-$secret

DB_TYPE=mysql
SQLITE_FILE=smart_business.db

DB_HOST=localhost
DB_PORT=3306
DB_USER=root
DB_PASSWORD=$Password
DB_NAME=smart_business_ai

LOW_STOCK_THRESHOLD=10
REORDER_LEAD_DAYS=7
"@
Set-Content $envFile $envContent -Encoding UTF8
Write-Host "  Written: $envFile"

# ── Step 4: Seed database ───────────────────────────────────────────────────
Write-Host ""
Write-Host "[4/4] Seeding database with 60 days of sample data..."
$seedOut = & python $seed 2>&1
$seedOut | ForEach-Object { Write-Host "  $_" }

Write-Host ""
Write-Host "============================================"
Write-Host "  Setup complete! Starting server..."
Write-Host "  Open: http://localhost:5000"
Write-Host "============================================"
Write-Host ""
Write-Host "Press Ctrl+C to stop the server."
Write-Host ""
& python (Join-Path $PSScriptRoot "run.py")
