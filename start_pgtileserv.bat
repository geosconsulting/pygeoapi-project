@echo off
set DATABASE_URL=postgresql://postgres:antarone@localhost:5432/dbsm

echo Starting pg_tileserv from C:\Users\User\PythonProjects\pg_tileserv...
cd /d "%USERPROFILE%\PythonProjects\pg_tileserv"
.\pg_tileserv.exe
