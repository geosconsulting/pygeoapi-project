# Viewer Server Startup Script
#
# Launches a local HTTP server on port 8081 to serve the viewer client.

Write-Host "Starting viewer web server on http://localhost:8081..." -ForegroundColor Green
Write-Host "Open http://localhost:8081/ in your browser to see the landing page." -ForegroundColor Cyan

python -m http.server 8081
