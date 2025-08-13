@echo off
echo ========================================
echo POS SYSTEM - INSTALLATION TEST
echo ========================================
echo.

set XAMPP_PATH=C:\xampp
set POS_PATH=%XAMPP_PATH%\htdocs\pos-system
set API_URL=http://localhost/pos-system/api
set SITE_URL=http://localhost/pos-system

echo [1/9] XAMPP services check...
sc query Apache2.4 | find "RUNNING" >nul
if %errorlevel% equ 0 (
    echo OK: Apache service is running
) else (
    echo ERROR: Apache service is not running
)

sc query mysql | find "RUNNING" >nul
if %errorlevel% equ 0 (
    echo OK: MySQL service is running
) else (
    echo ERROR: MySQL service is not running
)

echo.
echo [2/9] File structure check...
if exist "%POS_PATH%\api\index.php" (
    echo OK: API files exist
) else (
    echo ERROR: API files not found!
)

if exist "%POS_PATH%\index.php" (
    echo OK: Frontend files exist
) else (
    echo ERROR: Frontend files not found!
)

echo.
echo [3/9] Database connection test...
php -r "
try {
    \$pdo = new PDO('mysql:host=localhost;dbname=pos_system', 'pos_user', 'pos123');
    echo 'OK: Database connection successful' . PHP_EOL;
} catch (Exception \$e) {
    echo 'ERROR: Database connection failed - ' . \$e->getMessage() . PHP_EOL;
}
"

echo.
echo [4/9] PHP configuration check...
php -m | find "mysqli" >nul
if %errorlevel% equ 0 (
    echo OK: PHP mysqli extension available
) else (
    echo ERROR: PHP mysqli extension not found
)

echo.
echo [5/9] API health check...
curl -s "%API_URL%/health" >nul 2>&1
if %errorlevel% equ 0 (
    echo OK: API health check passed
    curl -s "%API_URL%/health"
) else (
    echo ERROR: API health check failed
    echo Trying alternative URL...
    curl -s "http://localhost/pos-system/api/health" 2>&1
)

echo.
echo [6/9] Apache configuration check...
if exist "%XAMPP_PATH%\apache\conf\extra\httpd-vhosts.conf" (
    echo OK: Virtual hosts configuration exists
) else (
    echo WARNING: Virtual hosts configuration not found
)

echo.
echo [7/9] SSL certificate check...
if exist "%XAMPP_PATH%\apache\conf\ssl.crt\pos-local.crt" (
    echo OK: SSL certificate exists
) else (
    echo WARNING: SSL certificate not found
    echo Run create-ssl.bat to create SSL certificate
)

echo.
echo [8/9] Hosts file check...
find "pos-local.com" C:\Windows\System32\drivers\etc\hosts >nul 2>&1
if %errorlevel% equ 0 (
    echo OK: Hosts file configuration exists
) else (
    echo WARNING: Hosts file not configured
    echo Run setup-hosts.bat to configure hosts file
)

echo.
echo [9/9] HTTP connection test...
curl -s -o nul -w "%%{http_code}" "%SITE_URL%" | find "200" >nul
if %errorlevel% equ 0 (
    echo OK: HTTP connection successful
) else (
    echo WARNING: HTTP connection test failed
)

echo.
echo ========================================
echo Test users:
echo - admin / admin123 (Administrator)
echo - kasiyer1 / admin123 (Cashier)
echo ========================================
echo.
echo Access URLs:
echo HTTP:  %SITE_URL%
echo HTTPS: https://pos-local.com/pos-system/ (if SSL configured)
echo API:   %API_URL%/health
echo ========================================
echo.
pause
