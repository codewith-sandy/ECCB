@echo off
setlocal enabledelayedexpansion

set "PROJECT_ROOT=%~dp0"
if "%PROJECT_ROOT:~-1%"=="\" set "PROJECT_ROOT=%PROJECT_ROOT:~0,-1%"

set "VENV_PATH=%PROJECT_ROOT%\.venv"
set "VENV_PYTHON=%VENV_PATH%\Scripts\python.exe"
set "PYTHON_EXE="
set "PYTHON_VERSION="
set "VENV_VERSION="

if exist "C:\Program Files\Python311\python.exe" call :TryPython "C:\Program Files\Python311\python.exe"
if not defined PYTHON_EXE if exist "C:\Program Files\Python310\python.exe" call :TryPython "C:\Program Files\Python310\python.exe"
if not defined PYTHON_EXE if exist "%LocalAppData%\Programs\Python\Python311\python.exe" call :TryPython "%LocalAppData%\Programs\Python\Python311\python.exe"
if not defined PYTHON_EXE if exist "%LocalAppData%\Programs\Python\Python310\python.exe" call :TryPython "%LocalAppData%\Programs\Python\Python310\python.exe"

if not defined PYTHON_EXE (
    for %%v in (3.11 3.10) do (
        if not defined PYTHON_EXE (
            for /f "delims=" %%i in ('py -%%v -c "import sys; print(sys.executable)" 2^>nul') do call :TryPython "%%i"
        )
    )
)

if not defined PYTHON_EXE (
    for /f "delims=" %%i in ('where python 2^>nul') do (
        if not defined PYTHON_EXE call :TryPython "%%i"
    )
)

if not defined PYTHON_EXE (
    echo Python 3.10/3.11 was not found.
    echo Install Python 3.10 or 3.11 and make sure it is available via py launcher or PATH.
    exit /b 1
)

echo Using Python interpreter: %PYTHON_EXE% ^(version %PYTHON_VERSION%^)

if exist "%VENV_PYTHON%" (
    for /f "tokens=2" %%v in ('"%VENV_PYTHON%" -V 2^>nul') do (
        for /f "tokens=1,2 delims=." %%a in ("%%v") do set "VENV_VERSION=%%a.%%b"
    )
    if defined VENV_VERSION (
        if not "!VENV_VERSION!"=="3.10" if not "!VENV_VERSION!"=="3.11" (
            echo Existing virtual environment uses Python !VENV_VERSION!, which is incompatible.
            echo Recreating virtual environment with Python %PYTHON_VERSION%...
            rmdir /s /q "%VENV_PATH%"
        )
    )
)

if not exist "%VENV_PYTHON%" (
    echo Creating virtual environment at %VENV_PATH%
    "%PYTHON_EXE%" -m venv "%VENV_PATH%"
    if errorlevel 1 exit /b 1
)

echo Installing base dependencies...
"%VENV_PYTHON%" -m pip install --upgrade pip setuptools wheel
if errorlevel 1 exit /b 1
"%VENV_PYTHON%" -m pip install -r "%PROJECT_ROOT%\requirements.txt"
if errorlevel 1 exit /b 1
"%VENV_PYTHON%" -m pip install -r "%PROJECT_ROOT%\chatbot_backend\services\v1\streamlit_app\requirements.txt"
if errorlevel 1 exit /b 1

echo Installing Graph-RAG and backend extras...
"%VENV_PYTHON%" -m pip install langchain==0.2.16 langchain-community==0.2.16 langchain-core==0.2.41 langchain-openai==0.1.23 langchain-ollama==0.1.3 langchain-experimental==0.0.65 yfiles_jupyter_graphs
if errorlevel 1 exit /b 1

echo Installing runtime web dependencies...
"%VENV_PYTHON%" -m pip install fastapi==0.115.6 uvicorn==0.34.0 "streamlit>=1.31.0" "requests>=2.31.0" "python-dotenv>=1.0.0"
if errorlevel 1 exit /b 1

echo First-time setup complete.
echo Next steps:
echo 1^) Run start_backend.bat
echo 2^) Run start_frontend.bat

endlocal
exit /b 0

:TryPython
set "CANDIDATE=%~1"
set "CANDIDATE_VERSION="
for /f "tokens=2" %%v in ('"%CANDIDATE%" -V 2^>nul') do (
    for /f "tokens=1,2 delims=." %%a in ("%%v") do set "CANDIDATE_VERSION=%%a.%%b"
)

if "!CANDIDATE_VERSION!"=="3.10" (
    set "PYTHON_EXE=%CANDIDATE%"
    set "PYTHON_VERSION=!CANDIDATE_VERSION!"
)
if "!CANDIDATE_VERSION!"=="3.11" (
    set "PYTHON_EXE=%CANDIDATE%"
    set "PYTHON_VERSION=!CANDIDATE_VERSION!"
)
exit /b 0
