@echo off
setlocal EnableExtensions
title Hype Play - build + save errors
cd /d "%~dp0"
if "%ANDROID_HOME%"=="" if exist "%LOCALAPPDATA%\Android\Sdk" set "ANDROID_HOME=%LOCALAPPDATA%\Android\Sdk"
where java >nul 2>nul
if errorlevel 1 (
  if exist "%ProgramFiles%\Android\Android Studio\jbr\bin\java.exe" (
    set "JAVA_HOME=%ProgramFiles%\Android\Android Studio\jbr"
    set "PATH=%ProgramFiles%\Android\Android Studio\jbr\bin;%PATH%"
  )
)
call fix_native.bat nopause
if errorlevel 1 ( echo Could not prepare moonlight-common-c. & pause & exit /b 1 )
echo Building... the full log is saved in build_log.txt (nothing scrolls away).
echo This can take several minutes. Please wait.
call gradlew.bat assembleDebug --console=plain > build_log.txt 2>&1
if errorlevel 1 (
  findstr /i /c:"error:" /c:"e: " /c:"What went wrong" /c:"FAILED" /c:"not found" /c:"No such" build_log.txt > errors_only.txt
  echo.
  echo BUILD FAILED. Opening errors_only.txt - send that file's text to Claude.
  start notepad errors_only.txt
  pause
  exit /b 1
)
if not exist dist mkdir dist
copy /y "app\build\outputs\apk\debug\app-debug.apk" "dist\HypePlay.apk" >nul
echo.
echo DONE: %~dp0dist\HypePlay.apk
pause
