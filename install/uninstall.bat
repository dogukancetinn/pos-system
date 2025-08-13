@echo off
echo ========================================
echo POS SYSTEM - KALDIRMA
echo ========================================
echo.

set /p CONFIRM=POS Sistemini tamamen kaldirmak istediginizden emin misiniz? (Y/N): 
if /i not "%CONFIRM%"=="Y" (
    echo Kaldirma islemi iptal edildi.
    pause
    exit /b 0
)

echo.
echo POS Sistemi kaldiriliyor...

REM Stop services
echo [1/6] Servisler durduruluyor...
net stop Apache2.4 >nul 2>&1
net stop mysql >nul 2>&1

REM Remove files
echo [2/6] Dosyalar siliniyor...
if exist "C:\xampp\htdocs\pos-system" (
    rmdir /s /q "C:\xampp\htdocs\pos-system"
    echo OK: POS dosyalari silindi
)

REM Remove database
echo [3/6] Veritabani siliniyor...
C:\xampp\mysql\bin\mysql.exe -u root -e "DROP DATABASE IF EXISTS pos_system;" >nul 2>&1
if errorlevel 1 (
    echo UYARI: Veritabani silinemedi
) else (
    echo OK: Veritabani silindi
)

REM Restore Apache config
echo [4/6] Apache konfigurasyonu geri yukleniyor...
if exist "C:\xampp\apache\conf\httpd.conf.backup" (
    copy "C:\xampp\apache\conf\httpd.conf.backup" "C:\xampp\apache\conf\httpd.conf" >nul
    echo OK: Apache konfigurasyonu geri yuklendi
)

REM Remove SSL certificates
echo [5/6] SSL sertifikalari siliniyor...
if exist "C:\xampp\apache\conf\ssl.crt\pos-local.crt" (
    del "C:\xampp\apache\conf\ssl.crt\pos-local.*" >nul 2>&1
    echo OK: SSL sertifikalari silindi
)

REM Remove hosts entries
echo [6/6] Hosts dosyasi temizleniyor...
findstr /v "pos-local.com" %SystemRoot%\System32\drivers\etc\hosts > %TEMP%\hosts_temp
move %TEMP%\hosts_temp %SystemRoot%\System32\drivers\etc\hosts >nul 2>&1
echo OK: Hosts dosyasi temizlendi

REM Start services
echo Servisler baslatiliyor...
net start Apache2.4 >nul 2>&1
net start mysql >nul 2>&1

echo.
echo ========================================
echo POS SISTEMI KALDIRILDI!
echo ========================================
echo.
echo Kaldirilan bilesenler:
echo - POS System dosyalari
echo - pos_system veritabani
echo - Apache virtual hosts
echo - SSL sertifikalari
echo - Hosts dosyasi girisleri
echo.
echo XAMPP kurulumu korundu.
echo.
pause
