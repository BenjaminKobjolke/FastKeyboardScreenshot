@echo off
REM Build the signed installer release\FastKeyboardScreenshotSetup.exe.
setlocal
cd /d "%~dp0"

set "MAKENSIS=%ProgramFiles(x86)%\NSIS\makensis.exe"
if not exist "%MAKENSIS%" set "MAKENSIS=%ProgramFiles%\NSIS\makensis.exe"
if not exist "%MAKENSIS%" for %%I in (makensis.exe) do set "MAKENSIS=%%~$PATH:I"
if not exist "%MAKENSIS%" (
    echo ERROR: makensis.exe not found. Install NSIS: https://nsis.sourceforge.io/
    exit /b 1
)
set "VERSION="
for /f "usebackq delims=" %%I in (`call tools\version_get.bat`) do set "VERSION=%%I"
if not defined VERSION exit /b 1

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

REM Sign before packing, so the signed exe ends up in the installer.
call tools\sign_exe.bat "%~dp0bin\KeyboardScreenshot.exe"
if errorlevel 1 exit /b 1

set "INSTALLER=%~dp0release\FastKeyboardScreenshotSetup.exe"
"%MAKENSIS%" /DVERSION=%VERSION% /DSRCDIR="%~dp0bin" /DOUTFILE="%INSTALLER%" installer\setup.nsi
if errorlevel 1 goto :failed
call tools\sign_exe.bat "%INSTALLER%"
if errorlevel 1 goto :failed
exit /b 0

:failed
REM publish_release.bat treats an existing installer as a completed build.
if exist "%INSTALLER%" del "%INSTALLER%"
echo ERROR: creating the installer failed.
exit /b 1

:locked
echo ERROR: could not clear bin or release. Close KeyboardScreenshot.exe and try again.
exit /b 1
