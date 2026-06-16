@echo off
echo Starting viewer web server on http://localhost:8080...
echo Open http://localhost:8080/dbsm_geo_viewer.html in your browser.

python -m http.server 8080
