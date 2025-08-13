@echo off
echo ========================================
echo POS SYSTEM - KURULUM TESTI
echo ========================================
echo.

set FAILED=0

echo [1/8] XAMPP servisleri kontrol ediliyor...
sc query Apache2.4 | find "RUNNING" >nul
if errorlevel 1 (
    echo HATA: Apache servisi calısmiyor!
    set FAILED=1
) else (
    echo OK: Apache servisi calisiyor
)

sc query mysql | find "RUNNING" >nul
if errorlevel 1 (
    echo HATA: MySQL servisi calısmiyor!
    set FAILED=1
) else (
    echo OK: MySQL servisi calisiyor
)

echo.
echo [2/8] Dosya yapisi kontrol ediliyor...
if not exist "C:\xampp\htdocs\pos-system\api\index.php" (
    echo HATA: API dosyalari bulunamadi!
    set FAILED=1
) else (
    echo OK: API dosyalari mevcut
)

if not exist "C:\xampp\htdocs\pos-system\frontend\index.html" (
    echo HATA: Frontend dosyalari bulunamadi!
    set FAILED=1
) else (
    echo OK: Frontend dosyalari mevcut
)

echo.
echo [3/8] Veritabani baglantisi test ediliyor...
C:\xampp\mysql\bin\mysql.exe -u root -e "USE pos_system; SELECT COUNT(*) FROM users;" >nul 2>&1
if errorlevel 1 (
    echo HATA: Veritabani baglantisi basarisiz!
    set FAILED=1
) else (
    echo OK: Veritabani baglantisi basarili
)

echo.
echo [4/8] PHP konfigurasyonu kontrol ediliyor...
C:\xampp\php\php.exe -m | find "mysqli" >nul
if errorlevel 1 (
    echo HATA: PHP mysqli extension bulunamadi!
    set FAILED=1
) else (
    echo OK: PHP mysqli extension mevcut
)

echo.
echo [5/8] Apache konfigurasyonu kontrol ediliyor...
if not exist "C:\xampp\apache\conf\extra\httpd-vhosts.conf" (
    echo HATA: Virtual hosts konfigurasyonu bulunamadi!
    set FAILED=1
) else (
    echo OK: Virtual hosts konfigurasyonu mevcut
)

echo.
echo [6/8] SSL sertifikasi kontrol ediliyor...
if not exist "C:\xampp\apache\conf\ssl.crt\pos-local.crt" (
    echo UYARI: SSL sertifikasi bulunamadi
    echo create-ssl.bat scriptini calistirin
) else (
    echo OK: SSL sertifikasi mevcut
)

echo.
echo [7/8] Hosts dosyasi kontrol ediliyor...
findstr /C:"pos-local.com" %SystemRoot%\System32\drivers\etc\hosts >nul
if errorlevel 1 (
    echo UYARI: Hosts dosyasinda POS girisleri bulunamadi
    echo setup-hosts.bat scriptini yonetici olarak calistirin
) else (
    echo OK: Hosts dosyasi konfigurasyonu mevcut
)

echo.
echo [8/8] HTTP baglantisi test ediliyor...
curl -s -o nul -w "%%{http_code}" http://localhost/pos-system/api/ | find "200" >nul
if errorlevel 1 (
    echo UYARI: HTTP baglantisi test edilemedi
    echo Manuel olarak http://localhost/pos-system/api/ adresini kontrol edin
) else (
    echo OK: HTTP baglantisi basarili
)

echo.
echo ========================================
if %FAILED% equ 0 (
    echo KURULUM TESTI BASARILI!
    echo ========================================
    echo.
    echo POS Sistemi hazir:
    echo - Frontend: http://pos-local.com
    echo - API: http://pos-local.com/api
    echo - HTTPS: https://pos-local.com (SSL sertifikasi gerekli)
    echo.
    echo Test kullanicilari:
    echo - admin / admin123 (Yonetici)
    echo - kasiyer1 / admin123 (Kasiyer)
) else (
    echo KURULUM TESTI BASARISIZ!
    echo ========================================
    echo.
    echo Yukarıdaki hatalari duzeltin ve tekrar test edin.
)

echo.
pause
