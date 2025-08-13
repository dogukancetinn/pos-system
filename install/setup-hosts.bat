@echo off
echo ========================================
echo POS SYSTEM - HOSTS DOSYASI GUNCELLEME
echo ========================================
echo.

REM Check if running as administrator
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo HATA: Bu script yonetici olarak calistirilmalidir!
    echo Sag tiklayip "Yonetici olarak calistir" seciniz.
    pause
    exit /b 1
)

set HOSTS_FILE=%SystemRoot%\System32\drivers\etc\hosts

echo Hosts dosyasi guncelleniyor...
echo %HOSTS_FILE%
echo.

REM Backup hosts file
copy "%HOSTS_FILE%" "%HOSTS_FILE%.backup.%date:~-4,4%%date:~-10,2%%date:~-7,2%" >nul

REM Check if entries already exist
findstr /C:"pos-local.com" "%HOSTS_FILE%" >nul
if %errorlevel% equ 0 (
    echo POS System girisleri zaten mevcut.
    echo Mevcut girisleri gormek icin hosts dosyasini kontrol edin.
) else (
    echo.
    echo # POS System Local Development >> "%HOSTS_FILE%"
    echo 127.0.0.1 pos-local.com >> "%HOSTS_FILE%"
    echo 127.0.0.1 www.pos-local.com >> "%HOSTS_FILE%"
    echo # End POS System >> "%HOSTS_FILE%"
    echo.
    echo Hosts dosyasi guncellendi!
)

echo.
echo Eklenen girişler:
echo 127.0.0.1 pos-local.com
echo 127.0.0.1 www.pos-local.com
echo.
echo Artik şu adresleri kullanabilirsiniz:
echo - http://pos-local.com
echo - https://pos-local.com
echo.
pause
