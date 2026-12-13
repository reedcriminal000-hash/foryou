@echo off
setlocal EnableExtensions
cd /d "%~dp0"
set "NATIVE=moonlight\src\main\jni\moonlight-core\moonlight-common-c"
set "PIN=874ac9548f1bd6f095ef2b435c42cdde460e7821"

rem already the right version (put there by HypePlayAndroid-fix4.zip, or by this script earlier)
if exist "%NATIVE%\PINNED_874ac95.txt" (
  echo moonlight-common-c is already the right version.
  goto :ok
)

git --version >nul 2>nul
if errorlevel 1 (
  echo.
  echo Git is not installed, so the right moonlight-common-c cannot be downloaded here.
  echo FIX: delete the folder  %NATIVE%
  echo      then copy the "moonlight" folder from HypePlayAndroid-fix4.zip into this project folder.
  goto :fail
)
if not exist "%NATIVE%\.git" (
  echo Downloading moonlight-common-c ...
  if exist "%NATIVE%" rmdir /s /q "%NATIVE%"
  git clone https://github.com/moonlight-stream/moonlight-common-c.git "%NATIVE%"
  if errorlevel 1 goto :fail
)
echo Setting moonlight-common-c to the version this app needs ...
git -C "%NATIVE%" fetch -q origin
git -C "%NATIVE%" checkout -q -f %PIN%
if errorlevel 1 goto :fail
git -C "%NATIVE%" submodule update --init --recursive
if errorlevel 1 goto :fail
echo pinned > "%NATIVE%\PINNED_874ac95.txt"
:ok
echo moonlight-common-c OK
if /i not "%~1"=="nopause" pause
exit /b 0
:fail
echo.
echo FAILED to prepare moonlight-common-c - read the message above.
if /i not "%~1"=="nopause" pause
exit /b 1
