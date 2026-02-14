@echo off
echo ============================================
echo   Cloud Hotel Sync - Startup Script
echo ============================================
echo.

cd /d "%~dp0"

echo Current directory: %CD%
echo.

REM Check if node_modules exists
if not exist "node_modules\" (
    echo [1/2] Installing dependencies...
    echo This may take a few minutes...
    echo.
    call npm install --legacy-peer-deps
    if errorlevel 1 (
        echo.
        echo ERROR: npm install failed
        echo Try running manually: npm install --legacy-peer-deps
        pause
        exit /b 1
    )
    echo.
    echo Dependencies installed successfully!
    echo.
) else (
    echo [1/2] Dependencies already installed (node_modules found)
    echo.
)

echo [2/2] Starting development server...
echo Server will start on port 3000
echo.
echo Press Ctrl+C to stop the server
echo ============================================
echo.

call npm run dev

pause
