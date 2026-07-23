@echo off
title Flutter Web Server

echo Starting server on port 4567...
start http://localhost:4567

python -m http.server 4567

pause