@echo off
REM Upload the last completed build (build_release.bat) to the website via release-tool.
REM   %1  previous ONLINE version: names the remote archive folder versions\<version>\.
REM       Default: tools\previous_version.txt (written by tools\release_create.bat).
setlocal
if not exist "%~dp0publish_settings.ini" (
    echo ERROR: tools\publish_settings.ini is missing. Copy publish_settings_example.ini and configure it.
    exit /b 1
)
if not exist "%~dp0config.bat" (
    echo ERROR: tools\config.bat not found. Copy tools\config_example.bat to tools\config.bat and adjust it.
    exit /b 1
)
call "%~dp0config.bat"

set "PREV=%~1"
if not defined PREV if exist "%~dp0previous_version.txt" set /p "PREV="<"%~dp0previous_version.txt"

for %%I in ("%~dp0..\release\FastKeyboardScreenshotSetup.exe") do set "ARTIFACT=%%~fI"
if not exist "%ARTIFACT%" (
    echo ERROR: %ARTIFACT% not found. Run build_release.bat first.
    exit /b 1
)

cd /d "%RELEASE_TOOL_DIR%" || exit /b 1
call uv run python -m release_tool "%ARTIFACT%" "%~dp0publish_settings.ini" --previous-version "%PREV%" --verbose
exit /b %ERRORLEVEL%
