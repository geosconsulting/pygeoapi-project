@echo off
set PYGEOAPI_CONFIG=%USERPROFILE%\PythonProjects\pygeoapi-project\my-config.yml
set PYGEOAPI_OPENAPI=%USERPROFILE%\PythonProjects\pygeoapi-project\my-openapi.yml
set PROJ_LIB=C:/Users/User/miniforge3/envs/geo/Library/share/proj
set PROJ_DATA=C:/Users/User/miniforge3/envs/geo/Library/share/proj

echo Generating OpenAPI documentation...
call "C:\Users\User\miniforge3\envs\geo\Scripts\pygeoapi.exe" openapi generate "%PYGEOAPI_CONFIG%" --output-file "%PYGEOAPI_OPENAPI%"
if %ERRORLEVEL% NEQ 0 (
    echo Failed to generate OpenAPI documentation.
    exit /b %ERRORLEVEL%
)

echo Starting pygeoapi via Waitress on http://0.0.0.0:5000...
"C:\Users\User\miniforge3\envs\geo\Scripts\waitress-serve.exe" --listen=0.0.0.0:5000 pygeoapi.flask_app:APP
