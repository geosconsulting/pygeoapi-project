# pg_featureserv Server Startup Script
#
# This script sets up the database connection URL with the correct credentials
# and launches the pg_featureserv executable.

$env:DATABASE_URL = "postgresql://postgres:antarone@localhost:5432/dbsm"

Write-Host "Starting pg_featureserv from C:\Users\User\PythonProjects\pg_featureserv..." -ForegroundColor Green
cd "$HOME\PythonProjects\pg_featureserv"
.\pg_featureserv.exe
