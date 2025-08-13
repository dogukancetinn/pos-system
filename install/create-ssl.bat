@echo off
echo ========================================
echo POS SYSTEM - SSL SERTIFIKASI OLUSTURMA
echo ========================================
echo.

REM Check if OpenSSL exists
if not exist "C:\xampp\apache\bin\openssl.exe" (
    echo HATA: OpenSSL bulunamadi!
    echo XAMPP kurulumunuzu kontrol edin.
    pause
    exit /b 1
)

set OPENSSL_PATH=C:\xampp\apache\bin
set SSL_DIR=C:\xampp\apache\conf\ssl
set CRT_DIR=%SSL_DIR%\crt
set KEY_DIR=%SSL_DIR%\key
set CSR_DIR=%SSL_DIR%\csr

REM Create SSL directories
echo SSL dizinleri olusturuluyor...
if not exist "%CRT_DIR%" mkdir "%CRT_DIR%"
if not exist "%KEY_DIR%" mkdir "%KEY_DIR%"
if not exist "%CSR_DIR%" mkdir "%CSR_DIR%"

echo.
echo Self-signed SSL sertifikasi olusturuluyor...
echo Domain: pos-local.com
echo.

REM Create private key
echo [1/3] Private key olusturuluyor...
"%OPENSSL_PATH%\openssl.exe" genrsa -out "%KEY_DIR%\pos-local.key" 2048
if errorlevel 1 (
    echo HATA: Private key olusturulamadi!
    pause
    exit /b 1
)

REM Create certificate signing request
echo [2/3] Certificate signing request olusturuluyor...
"%OPENSSL_PATH%\openssl.exe" req -new -key "%KEY_DIR%\pos-local.key" -out "%CSR_DIR%\pos-local.csr" -config "%~dp0config\openssl.cnf" -subj "/C=TR/ST=Istanbul/L=Istanbul/O=POS System/OU=IT Department/CN=pos-local.com/emailAddress=admin@pos-local.com"
if errorlevel 1 (
    echo HATA: CSR olusturulamadi!
    pause
    exit /b 1
)

REM Create self-signed certificate
echo [3/3] Self-signed certificate olusturuluyor...
"%OPENSSL_PATH%\openssl.exe" x509 -req -days 365 -in "%CSR_DIR%\pos-local.csr" -signkey "%KEY_DIR%\pos-local.key" -out "%CRT_DIR%\pos-local.crt" -extensions v3_req -extfile "%~dp0config\openssl.cnf"
if errorlevel 1 (
    echo HATA: Certificate olusturulamadi!
    pause
    exit /b 1
)

echo.
echo ========================================
echo SSL SERTIFIKASI OLUSTURULDU!
echo ========================================
echo.
echo Dosyalar:
echo - Certificate: %CRT_DIR%\pos-local.crt
echo - Private Key: %KEY_DIR%\pos-local.key
echo - CSR: %CSR_DIR%\pos-local.csr
echo.
echo Sonraki adimlar:
echo 1. Apache'yi yeniden baslatın
echo 2. https://pos-local.com adresini test edin
echo 3. Tarayicida guvenlik uyarisi cikacak, "Devam et" deyin
echo.
echo Windows hosts dosyasina ekleyin:
echo 127.0.0.1 pos-local.com
echo 127.0.0.1 www.pos-local.com
echo.
pause
