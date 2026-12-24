@echo off
REM Print the version from version.txt.
if not exist "%~dp0..\version.txt" (
    echo ERROR: version.txt not found. 1>&2
    exit /b 1
)
type "%~dp0..\version.txt"
