# Viewer Server Startup Script
#
# Launches a local HTTP server on port 8080 to serve the viewer client.

Write-Host "Starting viewer web server on http://localhost:8080..." -ForegroundColor Green
Write-Host "Open http://localhost:8080/dbsm_geo_viewer.html in your browser." -ForegroundColor Cyan

python -m http.server 8080
