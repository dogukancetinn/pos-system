@echo off
setlocal enabledelayedexpansion

echo ========================================
echo POS SYSTEM - XAMPP KURULUM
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

REM Fixed paths to use current directory structure
set XAMPP_PATH=C:\xampp
set POS_PATH=%XAMPP_PATH%\htdocs\pos-system
set API_PATH=%POS_PATH%\api
set FRONTEND_PATH=%POS_PATH%\frontend
set BRIDGE_PATH=C:\POS\terminal-bridge
set CURRENT_DIR=%~dp0
set PROJECT_ROOT=%CURRENT_DIR%..

echo Kurulum baslaniyor...
echo XAMPP Path: %XAMPP_PATH%
echo POS Path: %POS_PATH%
echo Project Root: %PROJECT_ROOT%
echo.

REM Check if XAMPP is installed
if not exist "%XAMPP_PATH%" (
    echo HATA: XAMPP bulunamadi!
    echo Lutfen once XAMPP'i kurun: https://www.apachefriends.org/
    pause
    exit /b 1
)

echo [1/10] XAMPP bulundu, devam ediliyor...

REM Stop XAMPP services
echo [2/10] XAMPP servisleri durduruluyor...
net stop Apache2.4 >nul 2>&1
net stop mysql >nul 2>&1

REM Create POS directory structure
echo [3/10] Dizin yapisi olusturuluyor...
if exist "%POS_PATH%" rmdir /s /q "%POS_PATH%"
mkdir "%POS_PATH%"
mkdir "%API_PATH%"
mkdir "%FRONTEND_PATH%"
if not exist "%XAMPP_PATH%\logs\pos" mkdir "%XAMPP_PATH%\logs\pos"

REM Copy API files from correct source path
echo [4/10] API dosyalari kopyalaniyor...
if exist "%PROJECT_ROOT%\api" (
    xcopy /E /I /Y "%PROJECT_ROOT%\api\*" "%API_PATH%\"
    if errorlevel 1 (
        echo HATA: API dosyalari kopyalanamadi!
        pause
        exit /b 1
    )
) else (
    echo HATA: API kaynak dizini bulunamadi: %PROJECT_ROOT%\api
    pause
    exit /b 1
)

REM Copy Frontend files (Next.js build)
echo [5/10] Frontend dosyalari kopyalaniyor...
REM Copy Next.js app files
xcopy /E /I /Y "%PROJECT_ROOT%\app" "%FRONTEND_PATH%\app\"
xcopy /E /I /Y "%PROJECT_ROOT%\components" "%FRONTEND_PATH%\components\"
xcopy /E /I /Y "%PROJECT_ROOT%\contexts" "%FRONTEND_PATH%\contexts\"
xcopy /E /I /Y "%PROJECT_ROOT%\hooks" "%FRONTEND_PATH%\hooks\"
xcopy /E /I /Y "%PROJECT_ROOT%\lib" "%FRONTEND_PATH%\lib\"
xcopy /E /I /Y "%PROJECT_ROOT%\public" "%FRONTEND_PATH%\public\"
xcopy /E /I /Y "%PROJECT_ROOT%\styles" "%FRONTEND_PATH%\styles\"

REM Copy config files
copy /Y "%PROJECT_ROOT%\package.json" "%FRONTEND_PATH%\"
copy /Y "%PROJECT_ROOT%\next.config.mjs" "%FRONTEND_PATH%\"
copy /Y "%PROJECT_ROOT%\tsconfig.json" "%FRONTEND_PATH%\"
copy /Y "%PROJECT_ROOT%\postcss.config.mjs" "%FRONTEND_PATH%\"
copy /Y "%PROJECT_ROOT%\components.json" "%FRONTEND_PATH%\"

if errorlevel 1 (
    echo UYARI: Bazi frontend dosyalari kopyalanamamiş olabilir
)

REM Install Composer dependencies
echo [6/10] Composer bagimliliklari yukleniyor...
cd /d "%API_PATH%"
if exist "composer.json" (
    if exist "%XAMPP_PATH%\php\php.exe" (
        echo Composer indiriliyor...
        "%XAMPP_PATH%\php\php.exe" -r "copy('https://getcomposer.org/installer', 'composer-setup.php');"
        "%XAMPP_PATH%\php\php.exe" composer-setup.php --quiet
        "%XAMPP_PATH%\php\php.exe" -r "unlink('composer-setup.php');"
        if exist "composer.phar" (
            echo Composer bagimliliklari yukleniyor...
            "%XAMPP_PATH%\php\php.exe" composer.phar install --no-dev --optimize-autoloader --quiet
        )
        del composer-setup.php >nul 2>&1
    ) else (
        echo UYARI: PHP bulunamadi, Composer atlanıyor
    )
)

REM Configure Apache
echo [7/10] Apache konfigurasyonu yapiliyor...
call :configureApache

REM Configure PHP
echo [8/10] PHP konfigurasyonu yapiliyor...
call :configurePHP

REM Configure MySQL
echo [9/10] MySQL konfigurasyonu yapiliyor...
call :configureMySQL

REM Install database
echo [10/10] Veritabani kuruluyor...
call :installDatabase

REM Start XAMPP services
echo XAMPP servisleri baslatiliyor...
net start Apache2.4
timeout /t 3 /nobreak >nul
net start mysql
timeout /t 3 /nobreak >nul

REM Create .env file for API
echo API konfigurasyonu olusturuluyor...
cd /d "%API_PATH%"
if not exist ".env" (
    echo DB_HOST=localhost > .env
    echo DB_NAME=pos_system >> .env
    echo DB_USER=pos_user >> .env
    echo DB_PASS=pos_password_123 >> .env
    echo JWT_SECRET=your_jwt_secret_key_here_change_this >> .env
    echo WC_BASE_URL=https://your-woocommerce-site.com >> .env
    echo WC_CONSUMER_KEY=ck_your_consumer_key >> .env
    echo WC_CONSUMER_SECRET=cs_your_consumer_secret >> .env
    echo BRIDGE_SECRET=bridge_secret_key_here >> .env
)

echo.
echo ========================================
echo KURULUM TAMAMLANDI!
echo ========================================
echo.
echo POS Sistemi kuruldu:
echo - API: http://localhost/pos-system/api
echo - Frontend: http://localhost/pos-system/frontend
echo - Admin: admin / admin123
echo - Kasiyer: kasiyer1 / admin123
echo.
echo ONEMLI: Sonraki adimlar:
echo 1. %API_PATH%\.env dosyasini duzenleyin (WooCommerce ayarlari)
echo 2. Terminal Bridge kurun: %PROJECT_ROOT%\terminal-bridge\install.bat
echo 3. SSL sertifikasi: %PROJECT_ROOT%\install\create-ssl.bat
echo 4. Test: http://localhost/pos-system/api/health
echo.
echo Kurulum dizini: %POS_PATH%
pause
goto :eof

:configureApache
if exist "%CURRENT_DIR%config\httpd-vhosts.conf" (
    copy /Y "%CURRENT_DIR%config\httpd-vhosts.conf" "%XAMPP_PATH%\apache\conf\extra\httpd-vhosts.conf"
)
if exist "%CURRENT_DIR%config\httpd.conf" (
    copy /Y "%CURRENT_DIR%config\httpd.conf" "%XAMPP_PATH%\apache\conf\httpd.conf"
)
goto :eof

:configurePHP
if exist "%CURRENT_DIR%config\php.ini" (
    copy /Y "%CURRENT_DIR%config\php.ini" "%XAMPP_PATH%\php\php.ini"
)
goto :eof

:configureMySQL
if exist "%CURRENT_DIR%config\my.ini" (
    copy /Y "%CURRENT_DIR%config\my.ini" "%XAMPP_PATH%\mysql\bin\my.ini"
)
goto :eof

:installDatabase
if exist "%PROJECT_ROOT%\database\install_database.bat" (
    cd /d "%PROJECT_ROOT%\database"
    call install_database.bat
    cd /d "%CURRENT_DIR%"
) else (
    echo UYARI: Veritabani kurulum scripti bulunamadi
)
goto :eof
