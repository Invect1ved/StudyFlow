@echo off
set FLUTTER=C:\Users\gta20\flutter\bin\flutter.bat
if not exist "%FLUTTER%" (
  echo Flutter SDK not found at C:\Users\gta20\flutter
  echo Install: https://docs.flutter.dev/get-started/install/windows
  exit /b 1
)

cd /d "%~dp0"

set CACHE_ROOT=G:\StudyFlowCache
set GRADLE_USER_HOME=%CACHE_ROOT%\gradle
set TEMP=%CACHE_ROOT%\temp
set TMP=%CACHE_ROOT%\temp
set FIREBASE_CPP_SDK_DIR=%CACHE_ROOT%\firebase_cpp_sdk_windows

if not exist "%GRADLE_USER_HOME%" mkdir "%GRADLE_USER_HOME%"
if not exist "%TEMP%" mkdir "%TEMP%"

if not exist "%FIREBASE_CPP_SDK_DIR%\CMakeLists.txt" (
  echo Preparing Firebase C++ SDK for Windows...
  powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\prepare_firebase_windows.ps1"
  if errorlevel 1 exit /b 1
)

if not exist android (
  "%FLUTTER%" create . --org com.studyflow --project-name studyflow
)

"%FLUTTER%" pub get
echo.
echo === Firebase ===
echo 1. Установите CLI (один раз):
echo    dart pub global activate flutterfire_cli
echo    npm install -g firebase-tools
echo.
echo 2. Добавьте в PATH (один раз):
echo    %LOCALAPPDATA%\Pub\Cache\bin
echo    (Панель управления - Система - Доп. параметры - Переменные среды)
echo.
echo 3. Войдите в Google-аккаунт Firebase:
echo    firebase login
echo.
echo 4. Из папки проекта StudyFlow:
echo    cd /d "%~dp0"
echo    flutterfire configure --project=studyflow-f8374
echo.
echo 5. Опубликуйте firestore.rules в Firebase Console
echo.
echo Ready! Run: run_windows.bat
echo        or: flutter run -d windows
echo.
echo For Windows builds, FIREBASE_CPP_SDK_DIR is set to:
echo %FIREBASE_CPP_SDK_DIR%
pause
