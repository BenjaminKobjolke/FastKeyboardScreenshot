@echo off
setlocal
REM Machine-specific paths are kept out of git: config.bat is a local copy of config_example.bat.
if not exist "%~dp0config.bat" (
  echo ERROR: tools\config.bat not found. Copy tools\config_example.bat to tools\config.bat and adjust it.
  exit /b 1
)
call "%~dp0config.bat"
if not exist "%RELEASE_TOOL_DIR%\pyproject.toml" (
  echo ERROR: RELEASE_TOOL_DIR in tools\config.bat is not a release-tool checkout: "%RELEASE_TOOL_DIR%"
  exit /b 1
)
if not exist "%~dp0publish_settings.ini" (
  echo ERROR: "%~dp0publish_settings.ini" is missing. Copy publish_settings_example.ini and configure it.
  exit /b 1
)
if not exist "%RELEASE_TOOL_DIR%\ftp_profiles.ini" (
  echo ERROR: "%RELEASE_TOOL_DIR%\ftp_profiles.ini" is missing. Copy examples\ftp_profiles.ini and add the FTP profile.
  exit /b 1
)
cd /d "%RELEASE_TOOL_DIR%"
call uv run python -m release_tool create "%~dp0release_create.ini" --project-root "%~dp0.." --yes %*
set "RELEASE_EXIT_CODE=%ERRORLEVEL%"
cd /d "%~dp0"
endlocal & exit /b %RELEASE_EXIT_CODE%
