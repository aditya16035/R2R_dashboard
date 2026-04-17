@echo off
echo ========================================
echo R2R Period Close Dashboard - Local Version
echo ========================================
echo.

echo Installing dependencies...
pip install -r requirements.txt
if %errorlevel% neq 0 (
    echo Error installing dependencies. Please check your Python installation.
    pause
    exit /b 1
)

echo.
echo Starting web interface...
echo Open your browser to: http://localhost:5000
echo Press Ctrl+C to stop the server
echo.

python web_app.py