; FastKeyboardScreenshot - Windows installer.
;
; Built by build_release.bat, which passes VERSION, SRCDIR and OUTFILE
; as /D defines. The bat is the single place that knows the release version.

!ifndef VERSION
  !error "VERSION not defined - build via build_release.bat, not makensis directly"
!endif

!define APPNAME   "FastKeyboardScreenshot"
!define EXENAME   "KeyboardScreenshot.exe"
!define COMPANY   "XIDA GmbH"
!define REGKEY    "Software\Microsoft\Windows\CurrentVersion\Uninstall\FastKeyboardScreenshot"

Name "${APPNAME}"
OutFile "${OUTFILE}"
Unicode true
SetCompressor /SOLID lzma

; Per-user install, no admin, no UAC prompt. The app writes settings.ini and
; screenshots\ next to its exe, so the install folder must be writable.
RequestExecutionLevel user
InstallDir "$LOCALAPPDATA\FastKeyboardScreenshot"
InstallDirRegKey HKCU "${REGKEY}" "InstallLocation"

; VIProductVersion needs four numeric parts; the semver version has three.
VIProductVersion "${VERSION}.0"
VIAddVersionKey "ProductName"     "${APPNAME}"
VIAddVersionKey "CompanyName"     "${COMPANY}"
VIAddVersionKey "FileDescription" "${APPNAME} Setup"
VIAddVersionKey "FileVersion"     "${VERSION}"
VIAddVersionKey "LegalCopyright"  "${COMPANY}"

!include "MUI2.nsh"
!define MUI_ICON "..\icon.ico"
!insertmacro MUI_PAGE_LICENSE "..\LICENSE"
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_COMPONENTS
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "English"

; Overwriting a running exe fails with a locked-file error. /T also ends the child
; RapidOCR-json.exe. The wait lets Windows release the files. A non-zero taskkill exit just means it was not running.
!macro KillRunning
  DetailPrint "Closing any running ${EXENAME}..."
  nsExec::Exec 'taskkill /F /T /IM "${EXENAME}"'
  Pop $0
  Sleep 1000
!macroend

Section "${APPNAME}" SEC_APP
  SectionIn RO
  !insertmacro KillRunning

  SetOutPath "$INSTDIR"
  File /r "${SRCDIR}\*.*"

  CreateShortCut "$SMPROGRAMS\${APPNAME}.lnk" "$INSTDIR\${EXENAME}"
  WriteUninstaller "$INSTDIR\Uninstall.exe"

  WriteRegStr HKCU "${REGKEY}" "DisplayName"     "${APPNAME}"
  WriteRegStr HKCU "${REGKEY}" "DisplayVersion"  "${VERSION}"
  WriteRegStr HKCU "${REGKEY}" "Publisher"       "${COMPANY}"
  WriteRegStr HKCU "${REGKEY}" "DisplayIcon"     "$INSTDIR\${EXENAME}"
  WriteRegStr HKCU "${REGKEY}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKCU "${REGKEY}" "UninstallString" '"$INSTDIR\Uninstall.exe"'
  WriteRegDWORD HKCU "${REGKEY}" "NoModify" 1
  WriteRegDWORD HKCU "${REGKEY}" "NoRepair" 1
SectionEnd

Section /o "Desktop shortcut" SEC_DESKTOP
  CreateShortCut "$DESKTOP\${APPNAME}.lnk" "$INSTDIR\${EXENAME}"
SectionEnd

Section "Uninstall"
  !insertmacro KillRunning

  Delete "$SMPROGRAMS\${APPNAME}.lnk"
  Delete "$DESKTOP\${APPNAME}.lnk"
  Delete "$INSTDIR\Uninstall.exe"
  Delete "$INSTDIR\${EXENAME}"
  Delete "$INSTDIR\RapidOCR-json.exe"
  RMDir /r "$INSTDIR\models"
  ; Keeps settings.ini and screenshots\: without /r only an empty folder is removed.
  RMDir "$INSTDIR"

  DeleteRegKey HKCU "${REGKEY}"
SectionEnd
