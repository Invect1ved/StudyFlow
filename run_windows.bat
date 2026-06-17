@echo off
setlocal

set FLUTTER=C:\Users\gta20\flutter\bin\flutter.bat
if not exist "%FLUTTER%" (
  echo Flutter SDK not found at C:\Users\gta20\flutter
  exit /b 1
)

cd /d "%~dp0"

set GRADLE_USER_HOME=G:\StudyFlowCache\gradle
set TEMP=G:\StudyFlowCache\temp
set TMP=G:\StudyFlowCache\temp
set FIREBASE_CPP_SDK_DIR=G:\StudyFlowCache\firebase_cpp_sdk_windows

if not exist "%FIREBASE_CPP_SDK_DIR%\CMakeLists.txt" (
  echo Firebase C++ SDK not found. Run setup.bat first.
  exit /b 1
)

echo FIREBASE_CPP_SDK_DIR=%FIREBASE_CPP_SDK_DIR%
echo.

"%FLUTTER%" run -d windows %*
