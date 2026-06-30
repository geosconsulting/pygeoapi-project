@echo off
echo Starting viewer web server on http://localhost:8081...
echo Open http://localhost:8081/ in your browser to see the landing page.

python -m http.server 8081
