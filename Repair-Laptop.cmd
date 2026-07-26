@echo off
REM ═══════════════════════════════════════════════════════════════════════════════
REM                    اسکریپت تعمیر لپ‌تاپ - نسخه CMD
REM ═══════════════════════════════════════════════════════════════════════════════
REM 
REM نحوه استفاده:
REM 1. این فایل و ISO را به لپ‌تاپ منتقل کنید
REM 2. روی این فایل راست‌کلیک کنید
REM 3. "Run as Administrator" را انتخاب کنید
REM
REM ═══════════════════════════════════════════════════════════════════════════════

title Laptop Repair Script - DISM and SFC
color 0A

echo ═══════════════════════════════════════════════════════════════
echo           اسکریپت تعمیر لپ‌تاپ - DISM ^& SFC Repair
echo ═══════════════════════════════════════════════════════════════
echo.

REM بررسی دسترسی Administrator
net session >nul 2>&1
if %errorLevel% neq 0 (
    color 0C
    echo ❌ خطا: این اسکریپت باید با دسترسی Administrator اجرا شود!
    echo.
    echo روی این فایل راست‌کلیک کنید و "Run as Administrator" را انتخاب کنید.
    echo.
    pause
    exit /b 1
)

echo ✅ دسترسی Administrator تأیید شد
echo.

REM ───────────────────────────────────────────────────────────────────────────────
REM مرحله 1: تعیین مسیر ISO و Index
REM ───────────────────────────────────────────────────────────────────────────────

set ISO_NAME=en-us_windows_11_business_editions_version_22h2_updated_dec_2022_x64_dvd_af9b9aaf.iso
set WIN_INDEX=3

echo 📋 اطلاعات تعمیر:
echo   - نام ISO: %ISO_NAME%
echo   - Index: %WIN_INDEX% (Windows 11 Enterprise)
echo.

REM ───────────────────────────────────────────────────────────────────────────────
REM مرحله 2: پیدا کردن و Mount کردن ISO
REM ───────────────────────────────────────────────────────────────────────────────

echo 🔍 در حال جستجوی فایل ISO...
echo.

set ISO_PATH=
if exist "D:\%ISO_NAME%" set ISO_PATH=D:\%ISO_NAME%
if exist "E:\%ISO_NAME%" set ISO_PATH=E:\%ISO_NAME%
if exist "C:\Temp\%ISO_NAME%" set ISO_PATH=C:\Temp\%ISO_NAME%
if exist "C:\%ISO_NAME%" set ISO_PATH=C:\%ISO_NAME%

if "%ISO_PATH%"=="" (
    color 0C
    echo ❌ فایل ISO پیدا نشد!
    echo.
    echo لطفاً فایل زیر را در یکی از این مسیرها قرار دهید:
    echo   - D:\
    echo   - E:\
    echo   - C:\Temp\
    echo   - C:\
    echo.
    echo نام فایل: %ISO_NAME%
    echo.
    pause
    exit /b 1
)

echo ✅ فایل ISO پیدا شد: %ISO_PATH%
echo.

echo 📀 در حال mount کردن ISO...
echo    (لطفاً صبر کنید...)
echo.

powershell -Command "Mount-DiskImage -ImagePath '%ISO_PATH%'" >nul 2>&1
if %errorLevel% neq 0 (
    color 0C
    echo ❌ خطا در mount کردن ISO!
    echo.
    echo لطفاً به صورت دستی ISO را mount کنید:
    echo   1. روی فایل ISO راست‌کلیک کنید
    echo   2. گزینه "Mount" را انتخاب کنید
    echo   3. حرف درایو mount شده را یادداشت کنید
    echo   4. دوباره این اسکریپت را اجرا کنید
    echo.
    pause
    exit /b 1
)

echo ✅ ISO با موفقیت mount شد
echo.

REM ───────────────────────────────────────────────────────────────────────────────
REM مرحله 3: پیدا کردن درایو mount شده
REM ───────────────────────────────────────────────────────────────────────────────

echo 🔍 در حال پیدا کردن درایو mount شده...
echo.

set MOUNT_DRIVE=
for %%d in (D E F G H I J K) do (
    if exist "%%d:\sources\install.wim" (
        set MOUNT_DRIVE=%%d
        goto :found_drive
    )
)

:found_drive
if "%MOUNT_DRIVE%"=="" (
    color 0C
    echo ❌ درایو mount شده یا فایل install.wim پیدا نشد!
    echo.
    echo لطفاً به صورت دستی بررسی کنید که ISO mount شده است
    echo و فایل install.wim در پوشه sources وجود دارد.
    echo.
    pause
    exit /b 1
)

echo ✅ درایو پیدا شد: %MOUNT_DRIVE%:
echo ✅ فایل install.wim موجود است: %MOUNT_DRIVE%:\sources\install.wim
echo.

REM ───────────────────────────────────────────────────────────────────────────────
REM مرحله 4: اجرای DISM Repair
REM ───────────────────────────────────────────────────────────────────────────────

echo ═══════════════════════════════════════════════════════════════
echo           شروع تعمیر با DISM
echo ═══════════════════════════════════════════════════════════════
echo.
echo ⚠️  این مرحله ممکن است 10-30 دقیقه طول بکشد
echo ⚠️  لطفاً صبر کنید و سیستم را خاموش نکنید
echo.
echo 🔧 دستور: DISM /Online /Cleanup-Image /RestoreHealth /Source:WIM:%MOUNT_DRIVE%:\sources\install.wim:%WIN_INDEX% /LimitAccess
echo.

DISM /Online /Cleanup-Image /RestoreHealth /Source:WIM:%MOUNT_DRIVE%:\sources\install.wim:%WIN_INDEX% /LimitAccess

if %errorLevel% equ 0 (
    echo.
    echo ✅ DISM با موفقیت تکمیل شد!
    echo.
) else (
    color 0E
    echo.
    echo ⚠️  DISM با exit code غیرصفر تمام شد: %errorLevel%
    echo.
    echo آیا می‌خواهید به مرحله SFC بروید؟ (Y/N)
    set /p continue=
    if /i not "%continue%"=="Y" (
        echo.
        echo 📀 در حال unmount کردن ISO...
        powershell -Command "Dismount-DiskImage -ImagePath '%ISO_PATH%'" >nul 2>&1
        pause
        exit /b %errorLevel%
    )
)

REM ───────────────────────────────────────────────────────────────────────────────
REM مرحله 5: اجرای SFC
REM ───────────────────────────────────────────────────────────────────────────────

echo ═══════════════════════════════════════════════════════════════
echo           شروع تعمیر با SFC
echo ═══════════════════════════════════════════════════════════════
echo.
echo ⚠️  این مرحله ممکن است 15-30 دقیقه طول بکشد
echo.

sfc /scannow

if %errorLevel% equ 0 (
    echo.
    echo ✅ SFC با موفقیت تکمیل شد!
    echo.
) else (
    echo.
    echo ⚠️  SFC با exit code غیرصفر تمام شد: %errorLevel%
    echo.
)

REM ───────────────────────────────────────────────────────────────────────────────
REM مرحله 6: Unmount کردن ISO
REM ───────────────────────────────────────────────────────────────────────────────

echo 📀 در حال unmount کردن ISO...
powershell -Command "Dismount-DiskImage -ImagePath '%ISO_PATH%'" >nul 2>&1
if %errorLevel% equ 0 (
    echo ✅ ISO با موفقیت unmount شد
) else (
    echo ⚠️  خطا در unmount کردن ISO (می‌توانید دستی eject کنید)
)
echo.

REM ───────────────────────────────────────────────────────────────────────────────
REM خلاصه نتیجه
REM ───────────────────────────────────────────────────────────────────────────────

color 0A
echo ═══════════════════════════════════════════════════════════════
echo           تعمیر تکمیل شد!
echo ═══════════════════════════════════════════════════════════════
echo.
echo ✅ مراحل انجام شده:
echo   1. DISM /RestoreHealth
echo   2. SFC /scannow
echo.
echo 🔄 مرحله بعدی:
echo   1. سیستم را Restart کنید
echo   2. بعد از restart، تست‌های شبکه را انجام دهید:
echo      - ping google.com
echo      - nslookup google.com
echo.
echo آیا می‌خواهید الان Restart کنید؟ (Y/N)
set /p restart=

if /i "%restart%"=="Y" (
    echo.
    echo 🔄 سیستم در 10 ثانیه restart می‌شود...
    shutdown /r /t 10
) else (
    echo.
    echo ✅ لطفاً سیستم را به صورت دستی restart کنید
)

echo.
pause
