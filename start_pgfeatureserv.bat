@echo off
set DATABASE_URL=postgresql://postgres:antarone@localhost:5432/dbsm

echo Starting pg_featureserv from C:\Users\User\PythonProjects\pg_featureserv...
cd /d "%USERPROFILE%\PythonProjects\pg_featureserv"
.\pg_featureserv.exe
