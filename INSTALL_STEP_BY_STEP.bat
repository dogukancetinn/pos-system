@echo off
color 0A
title POS System - Step by Step Installation

REM Set working directory to script location
cd /d "%~dp0"

echo ========================================
echo POS SYSTEM - STEP BY STEP INSTALLATION
echo ========================================
echo.
echo Script location: %~dp0
echo Current directory: %CD%
echo.

:STEP1
echo [STEP 1/6] XAMPP Check
echo ========================================
if not exist "C:\xampp\xampp-control.exe" (
    echo [ERROR] XAMPP not found!
    echo.
    echo Please install XAMPP first:
    echo 1. Go to https://www.apachefriends.org/download.html
    echo 2. Download XAMPP for Windows
    echo 3. Run as Administrator and install to C:\xampp
    echo 4. Run this script again
    echo.
    echo Do you want to continue anyway? (Y/N)
    set /p choice=
    if /i not "%choice%"=="Y" goto END
) else (
    echo [OK] XAMPP found: C:\xampp
)
echo.
pause

:STEP2
echo [STEP 2/6] Starting XAMPP Services
echo ========================================
echo Starting Apache and MySQL services...

net stop Apache2.4 >nul 2>&1
net stop mysql >nul 2>&1
net stop MySQL >nul 2>&1

echo Starting Apache...
net start Apache2.4
if errorlevel 1 (
    echo [ERROR] Could not start Apache!
    echo Try opening XAMPP Control Panel and start manually
    start "" "C:\xampp\xampp-control.exe"
    echo.
    echo Do you want to continue? (Y/N)
    set /p choice=
    if /i not "%choice%"=="Y" goto STEP2
) else (
    echo [OK] Apache started
)

echo Starting MySQL...
REM Try different MySQL service names
net start mysql >nul 2>&1
if errorlevel 1 (
    net start MySQL >nul 2>&1
    if errorlevel 1 (
        net start mysqld >nul 2>&1
        if errorlevel 1 (
            echo [WARNING] Could not start MySQL service automatically
            echo.
            echo This is normal for XAMPP - MySQL might not be installed as Windows service
            echo Opening XAMPP Control Panel for manual start...
            start "" "C:\xampp\xampp-control.exe"
            echo.
            echo Please:
            echo 1. Click START button next to MySQL in XAMPP Control Panel
            echo 2. Wait for MySQL to show green "Running" status
            echo 3. Come back here and press any key to continue
            echo.
            pause
            
            REM Test if MySQL is running by trying to connect
            C:\xampp\mysql\bin\mysql.exe -u root -e "SELECT 1;" >nul 2>&1
            if errorlevel 1 (
                echo [ERROR] MySQL still not running!
                echo.
                echo Do you want to continue anyway? (Y/N)
                set /p choice=
                if /i not "%choice%"=="Y" goto STEP2
            ) else (
                echo [OK] MySQL is now running
            )
        ) else (
            echo [OK] MySQL started (mysqld service)
        )
    ) else (
        echo [OK] MySQL started (MySQL service)
    )
) else (
    echo [OK] MySQL started (mysql service)
)

echo.
pause

:STEP3
echo [STEP 3/6] Copying Files
echo ========================================

REM Ensure we're in the right directory
set "TARGET_DIR=C:\xampp\htdocs\pos-system"
set "CURRENT_DIR=%CD%"

echo Working from: %CURRENT_DIR%
echo Target directory: %TARGET_DIR%
echo.

REM If we're already in the target directory, skip copying
if /i "%CURRENT_DIR%"=="%TARGET_DIR%" (
    echo [INFO] Already in target directory - skipping file copy
    echo [OK] Files are already in the correct location
    goto STEP4
)

REM Create POS directory if it doesn't exist
if not exist "%TARGET_DIR%" (
    mkdir "%TARGET_DIR%"
    echo [OK] POS directory created
)

echo Checking for required files in current directory...
echo.

REM Copy API files
if exist "api" (
    echo [OK] API folder found
    echo Copying API files...
    xcopy /E /I /Y "api" "%TARGET_DIR%\api" >nul 2>&1
    if errorlevel 1 (
        echo [ERROR] Failed to copy API files
        echo Do you want to continue? (Y/N)
        set /p choice=
        if /i not "%choice%"=="Y" goto END
    ) else (
        echo [OK] API files copied successfully
    )
) else (
    echo [ERROR] API folder not found!
    echo.
    echo Current directory contents:
    dir /b
    echo.
    echo Do you want to continue without API files? (Y/N)
    set /p choice=
    if /i not "%choice%"=="Y" goto END
)

REM Copy frontend files
echo.
echo Copying Frontend files...

if exist "app" (
    xcopy /E /I /Y "app" "%TARGET_DIR%\app" >nul 2>&1
    if not errorlevel 1 echo [OK] App folder copied
)
if exist "components" (
    xcopy /E /I /Y "components" "%TARGET_DIR%\components" >nul 2>&1
    if not errorlevel 1 echo [OK] Components folder copied
)
if exist "contexts" (
    xcopy /E /I /Y "contexts" "%TARGET_DIR%\contexts" >nul 2>&1
    if not errorlevel 1 echo [OK] Contexts folder copied
)
if exist "lib" (
    xcopy /E /I /Y "lib" "%TARGET_DIR%\lib" >nul 2>&1
    if not errorlevel 1 echo [OK] Lib folder copied
)
if exist "hooks" (
    xcopy /E /I /Y "hooks" "%TARGET_DIR%\hooks" >nul 2>&1
    if not errorlevel 1 echo [OK] Hooks folder copied
)
if exist "public" (
    xcopy /E /I /Y "public" "%TARGET_DIR%\public" >nul 2>&1
    if not errorlevel 1 echo [OK] Public folder copied
)

REM Copy config files
if exist "package.json" (
    copy "package.json" "%TARGET_DIR%\" >nul 2>&1
    if not errorlevel 1 echo [OK] package.json copied
)
if exist "next.config.mjs" (
    copy "next.config.mjs" "%TARGET_DIR%\" >nul 2>&1
    if not errorlevel 1 echo [OK] next.config.mjs copied
)
if exist "tailwind.config.js" (
    copy "tailwind.config.js" "%TARGET_DIR%\" >nul 2>&1
    if not errorlevel 1 echo [OK] tailwind.config.js copied
)
if exist "tsconfig.json" (
    copy "tsconfig.json" "%TARGET_DIR%\" >nul 2>&1
    if not errorlevel 1 echo [OK] tsconfig.json copied
)

REM Copy Database scripts
if exist "database" (
    xcopy /E /I /Y "database" "%TARGET_DIR%\database" >nul 2>&1
    if errorlevel 1 (
        echo [WARNING] Could not copy database scripts
        echo Do you want to continue? (Y/N)
        set /p choice=
        if /i not "%choice%"=="Y" goto END
    ) else (
        echo [OK] Database scripts copied
    )
) else (
    echo [WARNING] Database folder not found!
    echo Do you want to continue? (Y/N)
    set /p choice=
    if /i not "%choice%"=="Y" goto END
)

REM Copy terminal bridge if exists
if exist "terminal-bridge" (
    xcopy /E /I /Y "terminal-bridge" "%TARGET_DIR%\terminal-bridge" >nul 2>&1
    if not errorlevel 1 echo [OK] Terminal bridge copied
)

echo.
pause

:STEP4
echo [STEP 4/6] Database Setup
echo ========================================

REM Ensure we're working with the correct database path
set "DB_PATH=%TARGET_DIR%\database"
if not exist "%DB_PATH%" set "DB_PATH=%CD%\database"

echo Using database scripts from: %DB_PATH%
echo.

echo Checking MySQL root password...
C:\xampp\mysql\bin\mysql.exe -u root -e "SELECT 1;" >nul 2>&1
if errorlevel 1 (
    echo [ERROR] MySQL root password exists or connection problem!
    echo In XAMPP, root password is usually empty
    echo If password exists, run database scripts manually
    pause
) else (
    echo [OK] MySQL connection successful
)

echo Creating database...
if exist "%DB_PATH%\01_create_database.sql" (
    C:\xampp\mysql\bin\mysql.exe -u root < "%DB_PATH%\01_create_database.sql" >nul 2>&1
    if errorlevel 1 (
        echo [ERROR] Could not create database!
        pause
    ) else (
        echo [OK] Database created
    )
) else (
    echo [WARNING] Database creation script not found
)

echo Creating tables...
if exist "%DB_PATH%\02_create_tables.sql" (
    C:\xampp\mysql\bin\mysql.exe -u root pos_system < "%DB_PATH%\02_create_tables.sql" >nul 2>&1
    if errorlevel 1 (
        echo [ERROR] Could not create tables!
        pause
    ) else (
        echo [OK] Tables created
    )
) else (
    echo [WARNING] Table creation script not found
)

echo Adding initial data...
if exist "%DB_PATH%\03_initial_data.sql" (
    C:\xampp\mysql\bin\mysql.exe -u root pos_system < "%DB_PATH%\03_initial_data.sql" >nul 2>&1
    if errorlevel 1 (
        echo [ERROR] Could not add initial data!
        pause
    ) else (
        echo [OK] Initial data added
    )
) else (
    echo [WARNING] Initial data script not found
)

echo.
pause

:STEP5
echo [STEP 5/6] Configuration
echo ========================================

REM Create .env file
echo Creating .env file...
set "ENV_PATH=%TARGET_DIR%\api\.env"
if not exist "%TARGET_DIR%\api" mkdir "%TARGET_DIR%\api"

(
echo # POS System Configuration
echo DB_HOST=localhost
echo DB_NAME=pos_system
echo DB_USER=root
echo DB_PASS=
echo JWT_SECRET=pos_system_jwt_secret_key_2024
echo WC_BASE_URL=https://your-woocommerce-site.com
echo WC_CONSUMER_KEY=ck_your_consumer_key
echo WC_CONSUMER_SECRET=cs_your_consumer_secret
echo BRIDGE_SECRET=bridge_secret_key_2024
) > "%ENV_PATH%"
echo [OK] .env file created at %ENV_PATH%

REM Update hosts file
echo Updating hosts file...
findstr /C:"127.0.0.1 pos-local.com" C:\Windows\System32\drivers\etc\hosts >nul
if errorlevel 1 (
    echo 127.0.0.1 pos-local.com >> C:\Windows\System32\drivers\etc\hosts
    echo [OK] Hosts file updated
) else (
    echo [OK] Hosts file already updated
)

echo.
pause

:STEP6
echo [STEP 6/6] Testing and Validation
echo ========================================

echo Testing HTTP connection...
curl -s http://localhost/pos-system/api/health >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Cannot access API
    echo Manual check: http://localhost/pos-system/api/
) else (
    echo [OK] API accessible
)

echo Testing Frontend...
if exist "C:\xampp\htdocs\pos-system\app\page.tsx" (
    echo [OK] Frontend files available
    echo Manual check: http://localhost/pos-system/
) else (
    echo [ERROR] Frontend files missing
)

echo.
echo ========================================
echo INSTALLATION COMPLETED!
echo ========================================
echo.
echo Access URLs:
echo - POS System: http://localhost/pos-system/
echo - API: http://localhost/pos-system/api/
echo - phpMyAdmin: http://localhost/phpmyadmin/
echo.
echo Test Users:
echo - admin / admin123 (Administrator)
echo - kasiyer1 / admin123 (Cashier)
echo.
echo WooCommerce Integration:
echo 1. Edit .env file: %TARGET_DIR%\api\.env
echo 2. Set WC_BASE_URL, WC_CONSUMER_KEY, WC_CONSUMER_SECRET values
echo.
echo If you have problems:
echo • Check services in XAMPP Control Panel
echo • Test http://localhost/pos-system/api/health
echo • Check C:\xampp\apache\logs\error.log
echo.
pause

echo Do you want to open POS system in browser? (Y/N)
set /p choice=
if /i "%choice%"=="Y" (
    start http://localhost/pos-system/
)

echo.
echo Installation completed! Enjoy using the system.
pause

:END
echo.
echo Installation script ended.
pause
