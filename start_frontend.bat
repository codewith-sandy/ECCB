@echo off
setlocal EnableExtensions

set "PROJECT_ROOT=%~dp0"
if "%PROJECT_ROOT:~-1%"=="\" set "PROJECT_ROOT=%PROJECT_ROOT:~0,-1%"
set "SETUP_BAT=%PROJECT_ROOT%\setup_first_time.bat"
set "VENV_PYTHON=%PROJECT_ROOT%\.venv\Scripts\python.exe"
set "VENV_VERSION="

if not exist "%VENV_PYTHON%" (
    echo Virtual environment not found. Running setup_first_time.bat...
    if not exist "%SETUP_BAT%" (
        echo setup_first_time.bat is missing in project root.
        pause
        exit /b 1
    )
    call "%SETUP_BAT%"
    if errorlevel 1 (
        echo Setup failed.
        pause
        exit /b 1
    )
)

for /f "tokens=2" %%v in ('"%VENV_PYTHON%" -V 2^>nul') do (
    for /f "tokens=1,2 delims=." %%a in ("%%v") do set "VENV_VERSION=%%a.%%b"
)
if defined VENV_VERSION (
    if not "%VENV_VERSION%"=="3.10" if not "%VENV_VERSION%"=="3.11" (
        echo Detected .venv Python %VENV_VERSION% ^(unsupported^). Running setup_first_time.bat...
        call "%SETUP_BAT%"
        if errorlevel 1 (
            echo Setup failed.
            pause
            exit /b 1
        )
    )
)

cd /d "%PROJECT_ROOT%"

"%VENV_PYTHON%" -c "import streamlit" >nul 2>nul
if errorlevel 1 (
    echo Missing frontend dependencies. Running setup_first_time.bat...
    call "%SETUP_BAT%"
    if errorlevel 1 (
        echo Setup failed.
        pause
        exit /b 1
    )
)

if "%BACKEND_URL%"=="" set "BACKEND_URL=http://localhost:8000"

echo Starting frontend at http://localhost:8501
echo Using BACKEND_URL=%BACKEND_URL%
"%VENV_PYTHON%" -m streamlit run chatbot_backend/services/v1/streamlit_app/app.py
if errorlevel 1 (
    echo Frontend exited with an error.
    pause
    exit /b 1
)

endlocal
