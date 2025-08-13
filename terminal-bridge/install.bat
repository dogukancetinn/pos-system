@echo off
echo POS Terminal Bridge Installation
echo ================================

REM Check if Node.js is installed
node --version >nul 2>&1
if errorlevel 1 (
    echo Node.js bulunamadi. Lutfen Node.js kurun:
    echo https://nodejs.org/
    pause
    exit /b 1
)

echo Node.js bulundu, kurulum basliyor...

REM Install npm dependencies
echo NPM paketleri yukleniyor...
call npm install
if errorlevel 1 (
    echo NPM paket yukleme hatasi!
    pause
    exit /b 1
)

REM Create logs directory
if not exist "logs" mkdir logs

REM Copy config file if it doesn't exist
if not exist "config\bridge-config.json" (
    echo Konfigurasyon dosyasi olusturuluyor...
    copy "config\bridge-config.example.json" "config\bridge-config.json"
    echo UYARI: config\bridge-config.json dosyasini duzenleyin!
)

REM Install as Windows service
echo Windows servisi kuruluyor...
node windows-service.js install
if errorlevel 1 (
    echo Servis kurulum hatasi!
    pause
    exit /b 1
)

echo.
echo ================================
echo Kurulum tamamlandi!
echo ================================
echo.
echo Terminal Bridge servisi kuruldu ve baslatildi.
echo.
echo Servis yonetimi:
echo - Baslat: node windows-service.js start
echo - Durdur: node windows-service.js stop
echo - Kaldir: node windows-service.js uninstall
echo.
echo Konfigurasyon: config\bridge-config.json
echo Loglar: Windows Event Viewer veya logs\ klasoru
echo.
pause
