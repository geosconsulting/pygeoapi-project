@echo off
echo Starting a simple static web server for FlatGeobuf testing...
echo -------------------------------------------------------------
echo Once the server starts, open your browser and go to:
echo http://localhost:8000/fgb_viewer.html
echo -------------------------------------------------------------
echo Press Ctrl+C to stop the server when you are done.
echo.

python -m http.server 8000
