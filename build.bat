@echo off
setlocal EnableExtensions
title Hype Play - build APK
cd /d "%~dp0"

echo ==================================================
echo  Hype Play Android - build APK
echo ==================================================
echo.
echo You need once: Android Studio (it installs the Android SDK), JDK 17 and Git.
echo In Android Studio: SDK Manager - install "Android SDK Platform 35" and, under SDK Tools, "NDK (Side by side) 27.2.12479018".
echo.

rem ---------- 1. Android SDK location
if "%ANDROID_HOME%"=="" if exist "%LOCALAPPDATA%\Android\Sdk" set "ANDROID_HOME=%LOCALAPPDATA%\Android\Sdk"
if "%ANDROID_HOME%"=="" (
  echo [ERROR] Android SDK not found. Install Android Studio, or set ANDROID_HOME.
  goto :fail
)
echo SDK: %ANDROID_HOME%
if not exist local.properties (
  set "SDKDIR=%ANDROID_HOME:\=/%"
  > local.properties echo sdk.dir=%SDKDIR%
)

rem ---------- 2. Java 17
where java >nul 2>nul
if errorlevel 1 (
  if exist "%ProgramFiles%\Android\Android Studio\jbr\bin\java.exe" (
    set "JAVA_HOME=%ProgramFiles%\Android\Android Studio\jbr"
    set "PATH=%ProgramFiles%\Android\Android Studio\jbr\bin;%PATH%"
  ) else (
    echo [ERROR] Java not found. Install JDK 17 or Android Studio.
    goto :fail
  )
)

rem ---------- 3. Moonlight native core (pinned to the exact version this app needs)
call fix_native.bat nopause
if errorlevel 1 goto :fail

rem ---------- 4. Gradle wrapper
if not exist gradlew.bat (
  where gradle >nul 2>nul
  if errorlevel 1 (
    echo [ERROR] No Gradle wrapper yet. Easiest: open this folder once in Android Studio ^(File - Open^) and let it sync, then run build.bat again.
    echo         Or install Gradle 8.9 and run:  gradle wrapper --gradle-version 8.9
    goto :fail
  )
  call gradle wrapper --gradle-version 8.9
  if errorlevel 1 goto :fail
)

rem ---------- 5. Build
echo.
echo Building ... this takes several minutes the first time.
call gradlew.bat assembleDebug
if errorlevel 1 goto :fail

if not exist dist mkdir dist
copy /y "app\build\outputs\apk\debug\app-debug.apk" "dist\HypePlay.apk" >nul
echo.
echo ==================================================
echo  DONE:  %~dp0dist\HypePlay.apk
echo  Copy it to your phone and install it.
echo ==================================================
pause
exit /b 0

:fail
echo.
echo BUILD FAILED - read the message above.
pause
exit /b 1
