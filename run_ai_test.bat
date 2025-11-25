@echo off
setlocal

set "SCRIPT_DIR=%~dp0"
cd /d "%SCRIPT_DIR%"

set "PY_CMD=%SCRIPT_DIR%\.venv\Scripts\python.exe"
set "TEST_SCRIPT=%SCRIPT_DIR%\scripts\run_ai_test.py"

if not exist "%PY_CMD%" (
    echo [ERROR] Virtual environment not found. Run setup_venv.bat first.
    goto :pause_and_fail
)

if not exist "%TEST_SCRIPT%" (
    echo [ERROR] scripts\run_ai_test.py is missing.
    goto :pause_and_fail
)

echo [INFO] Using Python interpreter: %PY_CMD%
echo [INFO] Executing test script: %TEST_SCRIPT%
"%PY_CMD%" "%TEST_SCRIPT%"
if errorlevel 1 (
    echo [ERROR] Test failed.
    goto :pause_and_fail
)

echo [OK] AI test completed successfully.
goto :pause_and_exit

:pause_and_fail
set "EXIT_CODE=1"
goto :pause

:pause_and_exit
set "EXIT_CODE=0"

:pause
echo.
pause
exit /b %EXIT_CODE%
