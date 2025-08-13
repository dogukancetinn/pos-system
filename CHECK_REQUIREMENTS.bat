@echo off
color 0E
title POS System - System Requirements Check

echo ========================================
echo POS SYSTEM - SYSTEM REQUIREMENTS CHECK
echo ========================================
echo.

echo [1] Windows Version Check
echo ========================================
ver
echo.

echo [2] XAMPP Check
echo ========================================
if exist "C:\xampp\xampp-control.exe" (
    echo [OK] XAMPP installed: C:\xampp
    if exist "C:\xampp\apache\bin\httpd.exe" (
        echo [OK] Apache found
    ) else (
        echo [ERROR] Apache not found
    )
    if exist "C:\xampp\mysql\bin\mysqld.exe" (
        echo [OK] MySQL found
    ) else (
        echo [ERROR] MySQL not found
    )
    if exist "C:\xampp\php\php.exe" (
        echo [OK] PHP found
        C:\xampp\php\php.exe -v
    ) else (
        echo [ERROR] PHP not found
    )
) else (
    echo [ERROR] XAMPP not found!
    echo.
    echo To install XAMPP:
    echo 1. Go to https://www.apachefriends.org/download.html
    echo 2. Download XAMPP for Windows ^(PHP 8.0+^)
    echo 3. Run as Administrator
    echo 4. Install to C:\xampp directory
)
echo.

echo [3] Disk Space Check
echo ========================================
dir C:\ | findstr "bytes free"
echo.

echo [4] Administrator Rights Check
echo ========================================
net session >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Administrator rights required!
    echo Please run this script as Administrator
) else (
    echo [OK] Administrator rights available
)
echo.

echo [5] Port Check
echo ========================================
netstat -an | findstr ":80 " >nul
if errorlevel 1 (
    echo [OK] Port 80 is free
) else (
    echo [WARNING] Port 80 is in use ^(needed for Apache^)
)

netstat -an | findstr ":3306 " >nul
if errorlevel 1 (
    echo [OK] Port 3306 is free
) else (
    echo [WARNING] Port 3306 is in use ^(needed for MySQL^)
)
echo.

echo ========================================
echo If ready, run INSTALL_STEP_BY_STEP.bat
echo ========================================
pause
