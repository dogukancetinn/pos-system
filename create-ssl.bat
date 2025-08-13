@echo off
echo ========================================
echo SSL CERTIFICATE CREATION
echo ========================================

set OPENSSL_PATH=C:\xampp\apache\bin\openssl.exe
set APACHE_CONF=C:\xampp\apache\conf
set SSL_DIR=%APACHE_CONF%\ssl.crt
set KEY_DIR=%APACHE_CONF%\ssl.key

echo Checking OpenSSL...
if not exist "%OPENSSL_PATH%" (
    echo ERROR: OpenSSL not found at %OPENSSL_PATH%
    echo Please check your XAMPP installation
    pause
    exit /b 1
)

echo Creating SSL directories...
if not exist "%SSL_DIR%" mkdir "%SSL_DIR%"
if not exist "%KEY_DIR%" mkdir "%KEY_KEY%"

echo Generating private key...
"%OPENSSL_PATH%" genrsa -out "%KEY_DIR%\pos-local.key" 2048

echo Generating certificate signing request...
"%OPENSSL_PATH%" req -new -key "%KEY_DIR%\pos-local.key" -out "%SSL_DIR%\pos-local.csr" -subj "/C=TR/ST=Istanbul/L=Istanbul/O=POS System/CN=pos-local.com"

echo Generating self-signed certificate...
"%OPENSSL_PATH%" x509 -req -days 365 -in "%SSL_DIR%\pos-local.csr" -signkey "%KEY_DIR%\pos-local.key" -out "%SSL_DIR%\pos-local.crt"

echo Cleaning up...
del "%SSL_DIR%\pos-local.csr"

echo ========================================
echo SSL Certificate created successfully!
echo ========================================
echo Certificate: %SSL_DIR%\pos-local.crt
echo Private Key: %KEY_DIR%\pos-local.key
echo ========================================

echo Restarting Apache to apply SSL configuration...
net stop Apache2.4 >nul 2>&1
net start Apache2.4 >nul 2>&1

if %errorlevel% equ 0 (
    echo Apache restarted successfully
) else (
    echo WARNING: Could not restart Apache automatically
    echo Please restart Apache manually from XAMPP Control Panel
)

echo.
echo You can now access the site via HTTPS:
echo https://pos-local.com/pos-system/
echo.
pause
