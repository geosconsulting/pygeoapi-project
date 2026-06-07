# pygeoapi Server Startup Script
#
# This script sets up the environment and launches the pygeoapi app
# using waitress-serve inside the 'pygeoapi' conda environment.

$env:PYGEOAPI_CONFIG = "$HOME\PythonProjects\pygeoapi-project\my-config.yml"
$env:PYGEOAPI_OPENAPI = "$HOME\PythonProjects\pygeoapi-project\my-openapi.yml"

# Generate the OpenAPI document from the configuration
Write-Host "Generating OpenAPI documentation..." -ForegroundColor Cyan
& "C:\Users\User\.local\share\mamba\envs\pygeoapi\Scripts\pygeoapi.exe" openapi generate $env:PYGEOAPI_CONFIG --output-file $env:PYGEOAPI_OPENAPI

if ($LASTEXITCODE -ne 0) {
    Write-Error "Failed to generate OpenAPI documentation."
    exit $LASTEXITCODE
}

# Serve the application using Waitress
Write-Host "Starting pygeoapi via Waitress on http://0.0.0.0:5000..." -ForegroundColor Green
& "C:\Users\User\.local\share\mamba\envs\pygeoapi\Scripts\waitress-serve.exe" --listen=0.0.0.0:5000 pygeoapi.flask_app:APP
