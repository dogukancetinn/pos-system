@echo off
echo POS System Database Installation
echo ================================

REM Check if MySQL is running
net start | find /i "mysql" >nul
if errorlevel 1 (
    echo MySQL servisi bulunamadi. XAMPP'i baslatip tekrar deneyin.
    pause
    exit /b 1
)

echo MySQL servisi bulundu, veritabani kurulumu basliyor...

REM Set MySQL path (adjust for your XAMPP installation)
set MYSQL_PATH=C:\xampp\mysql\bin
set MYSQL_USER=root
set MYSQL_PASSWORD=

REM Prompt for MySQL root password
set /p MYSQL_PASSWORD=MySQL root sifresi (bos birakabilirsiniz): 

echo.
echo 1. Veritabani olusturuluyor...
"%MYSQL_PATH%\mysql.exe" -u %MYSQL_USER% -p%MYSQL_PASSWORD% < 01_create_database.sql
if errorlevel 1 (
    echo HATA: Veritabani olusturulamadi!
    pause
    exit /b 1
)

echo 2. Tablolar olusturuluyor...
"%MYSQL_PATH%\mysql.exe" -u %MYSQL_USER% -p%MYSQL_PASSWORD% < 02_create_tables.sql
if errorlevel 1 (
    echo HATA: Tablolar olusturulamadi!
    pause
    exit /b 1
)

echo 3. Baslangic verileri ekleniyor...
"%MYSQL_PATH%\mysql.exe" -u %MYSQL_USER% -p%MYSQL_PASSWORD% < 03_initial_data.sql
if errorlevel 1 (
    echo HATA: Baslangic verileri eklenemedi!
    pause
    exit /b 1
)

echo 4. Test verileri ekleniyor...
"%MYSQL_PATH%\mysql.exe" -u %MYSQL_USER% -p%MYSQL_PASSWORD% < 04_test_data.sql
if errorlevel 1 (
    echo UYARI: Test verileri eklenemedi, devam ediliyor...
)

echo 5. Indexler optimize ediliyor...
"%MYSQL_PATH%\mysql.exe" -u %MYSQL_USER% -p%MYSQL_PASSWORD% < 05_indexes_optimization.sql
if errorlevel 1 (
    echo UYARI: Index optimizasyonu tamamlanamadi, devam ediliyor...
)

echo 6. Stored procedure'lar olusturuluyor...
"%MYSQL_PATH%\mysql.exe" -u %MYSQL_USER% -p%MYSQL_PASSWORD% < 06_stored_procedures.sql
if errorlevel 1 (
    echo UYARI: Stored procedure'lar olusturulamadi, devam ediliyor...
)

echo.
echo ================================
echo Veritabani kurulumu tamamlandi!
echo ================================
echo.
echo Varsayilan kullanicilar:
echo - admin / admin123 (Yonetici)
echo - kasiyer1 / admin123 (Kasiyer)
echo.
echo Test urunleri ve ornek satislar eklendi.
echo.
pause
