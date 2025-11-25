@echo off
setlocal EnableDelayedExpansion

set "SCRIPT_DIR=%~dp0"
cd /d "%SCRIPT_DIR%"

set "NO_PAUSE=%SETUP_VENV_NO_PAUSE%"
set "VENV_DIR=%SCRIPT_DIR%\.venv"
set "VENV_PY=%VENV_DIR%\Scripts\python.exe"
set "REQUIREMENTS_FILE=%SCRIPT_DIR%\requirements.txt"

if not exist "%REQUIREMENTS_FILE%" (
    echo [ERROR] requirements.txt not found at %REQUIREMENTS_FILE%.
    goto :pause_and_fail
)

set "NEEDS_BOOTSTRAP=1"
if exist "%VENV_PY%" (
    "%VENV_PY%" -c "import sys" >nul 2>&1
    if errorlevel 1 (
        echo [WARN] Existing virtual environment is broken and will be recreated.
    ) else (
        echo [INFO] Existing virtual environment detected at %VENV_DIR%.
        set "NEEDS_BOOTSTRAP=0"
    )
)

if "%NEEDS_BOOTSTRAP%"=="1" (
    if exist "%VENV_DIR%" (
        echo [INFO] Removing stale virtual environment at %VENV_DIR% ...
        rmdir /s /q "%VENV_DIR%"
        if errorlevel 1 (
            echo [ERROR] Failed to remove old virtual environment.
            goto :pause_and_fail
        )
    )
)

if "%NEEDS_BOOTSTRAP%"=="1" (
    set "BASE_PY="
    call :find_python
    if not defined BASE_PY (
        echo [ERROR] Could not locate a system Python interpreter ^(tried py, python3, python^).
        goto :pause_and_fail
    )

    echo [INFO] Creating virtual environment via !BASE_PY! ...
    "!BASE_PY!" -m venv "%VENV_DIR%"
    if errorlevel 1 (
        echo [ERROR] Failed to create virtual environment.
        goto :pause_and_fail
    )
)

if not exist "%VENV_PY%" (
    echo [ERROR] Virtual environment interpreter missing at %VENV_PY%.
    goto :pause_and_fail
)

echo [INFO] Upgrading pip/setuptools/wheel ...
"%VENV_PY%" -m pip install --upgrade pip setuptools wheel
if errorlevel 1 (
    echo [ERROR] pip upgrade failed.
    goto :pause_and_fail
)

echo [INFO] Installing/refreshing requirements from %REQUIREMENTS_FILE% ...
"%VENV_PY%" -m pip install --upgrade -r "%REQUIREMENTS_FILE%"
if errorlevel 1 (
    echo [ERROR] Failed to install project requirements.
    goto :pause_and_fail
)

echo [OK] Virtual environment is ready.
goto :pause_and_exit

:find_python
for %%P in (py.exe python.exe python3.exe) do (
    call :probe_python %%P
    if not errorlevel 1 goto :eof
)
goto :eof

:probe_python
set "CAND=%~1"
where %CAND% >nul 2>&1
if errorlevel 1 exit /b 1

for /f "delims=" %%I in ('where %CAND% 2^>nul') do (
    set "BASE_PY=%%I"
    goto :probe_python_test
)
set "BASE_PY=%CAND%"

:probe_python_test
"%BASE_PY%" -c "import sys" >nul 2>&1
if errorlevel 1 exit /b 1

echo [INFO] Using discovered interpreter: %BASE_PY%
exit /b 0

:pause_and_fail
set "EXIT_CODE=1"
goto :pause

:pause_and_exit
set "EXIT_CODE=0"

:pause
if /I "%NO_PAUSE%"=="1" (
    exit /b %EXIT_CODE%
)
echo.
pause
exit /b %EXIT_CODE%
