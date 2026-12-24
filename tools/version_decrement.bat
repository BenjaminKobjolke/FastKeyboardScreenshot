@echo off
REM Undo one bump of the last number in version.txt and print the result.
setlocal
set "PATCH="
for /f "usebackq tokens=1-3 delims=." %%a in ("%~dp0..\version.txt") do set "BASE=%%a.%%b" & set "PATCH=%%c"
if not defined PATCH (
    echo ERROR: version.txt must contain X.Y.Z. 1>&2
    exit /b 1
)
set /a PATCH=PATCH-1
>"%~dp0..\version.txt" echo %BASE%.%PATCH%
if errorlevel 1 exit /b 1
echo %BASE%.%PATCH%
