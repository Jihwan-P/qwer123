@echo off
setlocal

set "SCRIPT_DIR=%~dp0"
cd /d "%SCRIPT_DIR%"

set "PYTHON=%SCRIPT_DIR%\.venv\Scripts\python.exe"
set "ENTRY=%SCRIPT_DIR%\ingest\run_news_collector.py"
set "ENTRY_MODULE=ingest.run_news_collector"
set "SETUP_VENV=%SCRIPT_DIR%setup_venv.bat"

call :ensure_python_ready
if errorlevel 1 goto :pause_and_fail

if not exist "%ENTRY%" (
    echo [ERROR] Ingestion entrypoint not found at %ENTRY%.
    goto :pause_and_fail
)

echo [INFO] Using Python interpreter: %PYTHON%
echo [INFO] Starting news collector module: %ENTRY_MODULE%
"%PYTHON%" -m %ENTRY_MODULE% %*
if errorlevel 1 (
    echo [ERROR] News collector exited with failure.
    goto :pause_and_fail
)

echo [OK] News collector stopped normally.
goto :pause_and_exit

:ensure_python_ready
if exist "%PYTHON%" (
    "%PYTHON%" -c "import sys" >nul 2>&1
    if not errorlevel 1 exit /b 0
    echo [WARN] Virtual environment interpreter failed to start. Attempting repair...
) else (
    echo [WARN] Virtual environment not found at %PYTHON%. Bootstrapping...
)

call :run_setup_venv
if errorlevel 1 exit /b 1

if not exist "%PYTHON%" (
    echo [ERROR] Virtual environment still missing after running setup_venv.bat.
    exit /b 1
)

"%PYTHON%" -c "import sys" >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Virtual environment interpreter is still unusable after repair.
    exit /b 1
)
exit /b 0

:run_setup_venv
if not exist "%SETUP_VENV%" (
    echo [ERROR] setup_venv.bat not found at %SETUP_VENV%.
    exit /b 1
)

set "SETUP_VENV_NO_PAUSE=1"
call "%SETUP_VENV%"
set "RESULT=%ERRORLEVEL%"
set "SETUP_VENV_NO_PAUSE="
exit /b %RESULT%

:pause_and_fail
set "EXIT_CODE=1"
goto :pause

:pause_and_exit
set "EXIT_CODE=0"

:pause
echo.
pause
exit /b %EXIT_CODE%
