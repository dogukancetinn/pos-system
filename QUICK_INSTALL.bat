@echo off
echo ========================================
echo POS SYSTEM - HIZLI KURULUM
echo ========================================
echo.
echo Bu script POS sistemini otomatik olarak kuracak.
echo XAMPP'in kurulu olduguna emin olun!
echo.
pause

REM Check admin rights
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo Yonetici yetkileri gerekli. Script yeniden baslatiliyor...
    powershell -Command "Start-Process '%~f0' -Verb RunAs"
    exit /b
)

REM Run installation
cd /d "%~dp0install"
call install-xampp.bat

echo.
echo Kurulum tamamlandi! Tarayicinizda test edin:
echo http://localhost/pos-system/api/health
echo.
pause
