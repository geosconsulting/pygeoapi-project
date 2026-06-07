# pg_tileserv Server Startup Script
#
# This script sets up the database connection URL with the correct credentials
# and launches the pg_tileserv executable.

$env:DATABASE_URL = "postgresql://postgres:antarone@localhost:5432/dbsm"

Write-Host "Starting pg_tileserv from C:\Users\User\PythonProjects\pg_tileserv..." -ForegroundColor Green
cd "$HOME\PythonProjects\pg_tileserv"
.\pg_tileserv.exe
