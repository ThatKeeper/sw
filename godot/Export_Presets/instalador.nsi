; Instalador de Windows (NSIS 3). Lo compila exporta.sh; a mano: makensis -DORIGEN=<carpeta con el exe> -DSALIDA=<instalador.exe> instalador.nsi
Unicode true
!include "MUI2.nsh"
!include "x64.nsh"
!define NOMBRE "Deadwood Gospel"
!define VERSION "1.0.0"
!define CLAVE "Software\Microsoft\Windows\CurrentVersion\Uninstall\DeadwoodGospel"
Name "${NOMBRE}"
OutFile "${SALIDA}"
; Se instala para el usuario actual: no pide permisos de administrador
RequestExecutionLevel user
InstallDir "$LOCALAPPDATA\Programs\${NOMBRE}"
InstallDirRegKey HKCU "Software\DeadwoodGospel" "Carpeta"
SetCompressor /SOLID lzma
VIProductVersion "${VERSION}.0"
VIAddVersionKey "ProductName" "${NOMBRE}"
VIAddVersionKey "FileDescription" "Instalador de ${NOMBRE}"
VIAddVersionKey "FileVersion" "${VERSION}"
VIAddVersionKey "ProductVersion" "${VERSION}"
VIAddVersionKey "LegalCopyright" ""
!define MUI_ICON "${ICONO}"
!define MUI_UNICON "${ICONO}"
!define MUI_FINISHPAGE_RUN "$INSTDIR\DeadwoodGospel.exe"
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_COMPONENTS
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "Spanish"
!insertmacro MUI_LANGUAGE "English"
LangString JUEGO ${LANG_SPANISH} "Juego"
LangString JUEGO ${LANG_ENGLISH} "Game"
LangString ESCRITORIO ${LANG_SPANISH} "Acceso directo en el escritorio"
LangString ESCRITORIO ${LANG_ENGLISH} "Desktop shortcut"
LangString SOLO64 ${LANG_SPANISH} "Deadwood Gospel necesita Windows 10 u 11 de 64 bits."
LangString SOLO64 ${LANG_ENGLISH} "Deadwood Gospel needs 64-bit Windows 10 or 11."

Function .onInit
  ${IfNot} ${RunningX64}
    MessageBox MB_ICONSTOP "$(SOLO64)"
    Abort
  ${EndIf}
FunctionEnd

Section "$(JUEGO)" juego
  SectionIn RO
  SetOutPath "$INSTDIR"
  File "${ORIGEN}/DeadwoodGospel.exe"
  File "${ORIGEN}/DeadwoodGospel.pck"
  File "${ORIGEN}/LICENCIAS.txt"
  File "${ORIGEN}/LEEME.txt"
  WriteUninstaller "$INSTDIR\Desinstalar.exe"
  CreateShortcut "$SMPROGRAMS\${NOMBRE}.lnk" "$INSTDIR\DeadwoodGospel.exe"
  WriteRegStr HKCU "Software\DeadwoodGospel" "Carpeta" "$INSTDIR"
  WriteRegStr HKCU "${CLAVE}" "DisplayName" "${NOMBRE}"
  WriteRegStr HKCU "${CLAVE}" "DisplayVersion" "${VERSION}"
  WriteRegStr HKCU "${CLAVE}" "Publisher" "${NOMBRE}"
  WriteRegStr HKCU "${CLAVE}" "DisplayIcon" "$INSTDIR\DeadwoodGospel.exe"
  WriteRegStr HKCU "${CLAVE}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKCU "${CLAVE}" "UninstallString" '"$INSTDIR\Desinstalar.exe"'
  WriteRegDWORD HKCU "${CLAVE}" "NoModify" 1
  WriteRegDWORD HKCU "${CLAVE}" "NoRepair" 1
  WriteRegDWORD HKCU "${CLAVE}" "EstimatedSize" 141000
SectionEnd

Section "$(ESCRITORIO)" escritorio
  CreateShortcut "$DESKTOP\${NOMBRE}.lnk" "$INSTDIR\DeadwoodGospel.exe"
SectionEnd

; Las partidas viven en %APPDATA%, fuera de esta carpeta, y la desinstalación no las toca
Section "Uninstall"
  Delete "$INSTDIR\DeadwoodGospel.exe"
  Delete "$INSTDIR\DeadwoodGospel.pck"
  Delete "$INSTDIR\LICENCIAS.txt"
  Delete "$INSTDIR\LEEME.txt"
  Delete "$INSTDIR\Desinstalar.exe"
  RMDir "$INSTDIR"
  Delete "$SMPROGRAMS\${NOMBRE}.lnk"
  Delete "$DESKTOP\${NOMBRE}.lnk"
  DeleteRegKey HKCU "${CLAVE}"
  DeleteRegKey HKCU "Software\DeadwoodGospel"
SectionEnd
