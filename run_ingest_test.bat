@echo off
setlocal
set "REPO_DIR=%~dp0"
set "PYTHONPATH=%REPO_DIR%;%PYTHONPATH%"

set "OUTPUT=%REPO_DIR%ingest_sample.txt"
set "LOG_LEVEL=%LOG_LEVEL%"
if "%LOG_LEVEL%"=="" set "LOG_LEVEL=INFO"

echo [NewsInsight] Collecting sample articles into %OUTPUT% ...
python "%REPO_DIR%scripts\dump_articles_to_json.py" --output "%OUTPUT%" --limit-per-pipeline 3 --log-level %LOG_LEVEL%
set "EXITCODE=%ERRORLEVEL%"
if not "%EXITCODE%"=="0" (
  echo [NewsInsight] Ingest test failed with exit code %EXITCODE%.
  goto :done
)

echo [NewsInsight] Ingest test completed. Output ready at %OUTPUT%.

:done
echo.
echo Press any key to close this window...
pause >nul
endlocal & exit /b %EXITCODE%
