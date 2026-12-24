@echo off
REM Build release\FastKeyboardScreenshot.zip with a signed exe.
setlocal
cd /d "%~dp0"

if exist bin rmdir /S /Q bin
if exist release rmdir /S /Q release
if exist bin goto :locked
if exist release goto :locked
mkdir bin
mkdir release

REM Copy RapidOCR files (exe and models)
xcopy "github_modules\RapidOCR-AutoHotkey\RapidOCR\Exe\*" "bin\" /E /I /H /Y
if errorlevel 1 (
    echo ERROR: could not copy RapidOCR. Run install.bat first.
    exit /b 1
)

"tools\Ahk2Exe.exe" /in FastKeyboardScreenshot.ahk
if not exist "bin\KeyboardScreenshot.exe" (
    echo ERROR: compiling FastKeyboardScreenshot.ahk failed.
    exit /b 1
)

REM Sign before zipping, so the signed exe ends up in the zip.
call tools\sign_exe.bat "%~dp0bin\KeyboardScreenshot.exe"
if errorlevel 1 exit /b 1

cd bin
call 7z a ..\release\FastKeyboardScreenshot.zip *
if errorlevel 1 (
    REM publish_release.bat treats an existing zip as a completed build.
    del ..\release\FastKeyboardScreenshot.zip 2>nul
    echo ERROR: creating the zip failed.
    exit /b 1
)
exit /b 0

:locked
echo ERROR: could not clear bin or release. Close KeyboardScreenshot.exe and try again.
exit /b 1
