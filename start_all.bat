@echo off
setlocal EnableExtensions

set "PROJECT_ROOT=%~dp0"
if "%PROJECT_ROOT:~-1%"=="\" set "PROJECT_ROOT=%PROJECT_ROOT:~0,-1%"
set "SETUP_BAT=%PROJECT_ROOT%\setup_first_time.bat"
set "BACKEND_BAT=%PROJECT_ROOT%\start_backend.bat"
set "FRONTEND_BAT=%PROJECT_ROOT%\start_frontend.bat"
set "VENV_PYTHON=%PROJECT_ROOT%\.venv\Scripts\python.exe"

if not exist "%BACKEND_BAT%" (
    echo Required script missing: start_backend.bat
    exit /b 1
)
if not exist "%FRONTEND_BAT%" (
    echo Required script missing: start_frontend.bat
    exit /b 1
)

if not exist "%VENV_PYTHON%" (
    echo First-time setup is required. Running setup_first_time.bat...
    if not exist "%SETUP_BAT%" (
        echo setup_first_time.bat not found in project root.
        exit /b 1
    )
    call "%SETUP_BAT%"
    if errorlevel 1 exit /b 1
)

start "Backend" cmd /k call "%BACKEND_BAT%"
start "Frontend" cmd /k call "%FRONTEND_BAT%"

echo Started backend and frontend in separate command windows.
echo Backend:  http://localhost:8000
echo Frontend: http://localhost:8501

endlocal
