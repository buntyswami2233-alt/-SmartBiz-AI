# setup_mysql.py
# Run this AFTER resetting MySQL root password.
# Usage: python setup_mysql.py [password]
# Default password: SmartBiz2024!

import sys
import os
import subprocess

MYSQL = r"C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe"
PASSWORD = sys.argv[1] if len(sys.argv) > 1 else "SmartBiz2024!"
SCHEMA  = os.path.join(os.path.dirname(__file__), "schema.sql")
ENV_EXAMPLE = os.path.join(os.path.dirname(__file__), ".env.example")

def run_mysql(sql=None, file=None):
    args = [MYSQL, "-u", "root", f"--password={PASSWORD}"]
    if file:
        args += ["--execute", f"source {file}"]
    stdin_data = None
    if sql:
        stdin_data = sql.encode()
    r = subprocess.run(args, input=stdin_data, capture_output=True)
    out = r.stdout.decode(errors="replace")
    err = r.stderr.decode(errors="replace")
    return r.returncode, out, err

print("=" * 50)
print(" Smart Business AI — MySQL Setup")
print("=" * 50)

# 1. Test connection
print("\n[1/4] Testing MySQL connection...")
code, out, err = run_mysql(sql=b"SELECT VERSION();")
if code != 0:
    clean_err = "\n".join(l for l in err.splitlines() if "Warning" not in l)
    print(f"  FAILED: {clean_err}")
    print(f"\n  Could not connect as root with password: {PASSWORD}")
    print("  Run the password reset first (see README or reset_mysql_password.ps1)")
    sys.exit(1)
version = [l for l in out.splitlines() if l.strip() and "VERSION" not in l]
print(f"  Connected! MySQL {version[0] if version else out.strip()}")

# 2. Run schema
print("\n[2/4] Creating database and tables...")
schema_sql = open(SCHEMA, encoding="utf-8").read()
code, out, err = run_mysql(sql=schema_sql.encode("utf-8"))
clean_err = "\n".join(l for l in err.splitlines() if "Warning" not in l).strip()
if code != 0 and clean_err:
    print(f"  WARNING: {clean_err}")
else:
    print("  Database 'smart_business_ai' and all tables created OK")

# 3. Write .env file
print("\n[3/4] Writing .env file...")
env_path = os.path.join(os.path.dirname(__file__), ".env")
env_content = f"""FLASK_APP=run.py
FLASK_ENV=development
SECRET_KEY=SmartBizAI-secret-{os.urandom(6).hex()}

DB_TYPE=mysql
SQLITE_FILE=smart_business.db

DB_HOST=localhost
DB_PORT=3306
DB_USER=root
DB_PASSWORD={PASSWORD}
DB_NAME=smart_business_ai

LOW_STOCK_THRESHOLD=10
REORDER_LEAD_DAYS=7
"""
open(env_path, "w", encoding="utf-8").write(env_content)
print(f"  Written: {env_path}")
print(f"  DB_PASSWORD={PASSWORD}")

# 4. Verify DB URI loads
print("\n[4/4] Verifying config loads MySQL URI...")
# Force reload of env
from dotenv import load_dotenv
load_dotenv(env_path, override=True)
import importlib
import config as cfg_mod
importlib.reload(cfg_mod)
uri = cfg_mod.config["default"].SQLALCHEMY_DATABASE_URI
print(f"  URI: {uri}")

print("\n" + "=" * 50)
print(" Setup complete! Now run:")
print("   python seed.py")
print("   python run.py")
print("=" * 50)
