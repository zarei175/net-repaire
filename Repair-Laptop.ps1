# ═══════════════════════════════════════════════════════════════════════════════
#                    اسکریپت تعمیر خودکار لپ‌تاپ
# ═══════════════════════════════════════════════════════════════════════════════
# 
# نحوه استفاده:
# 1. این اسکریپت را به لپ‌تاپ منتقل کنید
# 2. فایل ISO را هم به لپ‌تاپ منتقل کنید
# 3. PowerShell را با دسترسی Administrator باز کنید
# 4. دستور زیر را اجرا کنید:
#    Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
# 5. سپس اسکریپت را اجرا کنید:
#    .\Repair-Laptop.ps1
#
# ═══════════════════════════════════════════════════════════════════════════════

# بررسی دسترسی Administrator
if (-NOT ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {
    Write-Host "❌ خطا: این اسکریپت باید با دسترسی Administrator اجرا شود!" -ForegroundColor Red
    Write-Host "PowerShell را با Run as Administrator باز کنید و دوباره امتحان کنید." -ForegroundColor Yellow
    pause
    exit
}

Write-Host "═══════════════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host "          اسکریپت تعمیر لپ‌تاپ - DISM & SFC Repair" -ForegroundColor Cyan
Write-Host "═══════════════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host ""

# متغیرهای اصلی
$IsoFileName = "en-us_windows_11_business_editions_version_22h2_updated_dec_2022_x64_dvd_af9b9aaf.iso"
$WindowsIndex = 3  # Windows 11 Enterprise

# ───────────────────────────────────────────────────────────────────────────────
# مرحله 1: پیدا کردن فایل ISO
# ───────────────────────────────────────────────────────────────────────────────
Write-Host "🔍 در حال جستجوی فایل ISO..." -ForegroundColor Yellow

$PossiblePaths = @(
    "D:\$IsoFileName",
    "E:\$IsoFileName",
    "C:\Temp\$IsoFileName",
    "C:\$IsoFileName"
)

$IsoPath = $null
foreach ($path in $PossiblePaths) {
    if (Test-Path $path) {
        $IsoPath = $path
        Write-Host "✅ فایل ISO پیدا شد: $IsoPath" -ForegroundColor Green
        break
    }
}

if (-not $IsoPath) {
    Write-Host "❌ فایل ISO پیدا نشد!" -ForegroundColor Red
    Write-Host "لطفاً فایل زیر را در یکی از این مسیرها قرار دهید:" -ForegroundColor Yellow
    Write-Host "  - D:\" -ForegroundColor Yellow
    Write-Host "  - E:\" -ForegroundColor Yellow
    Write-Host "  - C:\Temp\" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "نام فایل: $IsoFileName" -ForegroundColor White
    pause
    exit
}

# ───────────────────────────────────────────────────────────────────────────────
# مرحله 2: Mount کردن ISO
# ───────────────────────────────────────────────────────────────────────────────
Write-Host ""
Write-Host "📀 در حال mount کردن ISO..." -ForegroundColor Yellow

try {
    $MountResult = Mount-DiskImage -ImagePath $IsoPath -PassThru
    $DriveLetter = ($MountResult | Get-Volume).DriveLetter
    
    if (-not $DriveLetter) {
        throw "Mount شد اما حرف درایو پیدا نشد"
    }
    
    Write-Host "✅ ISO با موفقیت mount شد روی درایو: ${DriveLetter}:" -ForegroundColor Green
} catch {
    Write-Host "❌ خطا در mount کردن ISO: $_" -ForegroundColor Red
    pause
    exit
}

# ───────────────────────────────────────────────────────────────────────────────
# مرحله 3: بررسی وجود install.wim
# ───────────────────────────────────────────────────────────────────────────────
Write-Host ""
Write-Host "🔍 در حال بررسی فایل install.wim..." -ForegroundColor Yellow

$WimPath = "${DriveLetter}:\sources\install.wim"
if (-not (Test-Path $WimPath)) {
    Write-Host "❌ فایل install.wim پیدا نشد در مسیر: $WimPath" -ForegroundColor Red
    Dismount-DiskImage -ImagePath $IsoPath
    pause
    exit
}

Write-Host "✅ فایل install.wim پیدا شد" -ForegroundColor Green

# ───────────────────────────────────────────────────────────────────────────────
# مرحله 4: اجرای DISM Repair
# ───────────────────────────────────────────────────────────────────────────────
Write-Host ""
Write-Host "═══════════════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host "          شروع تعمیر با DISM" -ForegroundColor Cyan
Write-Host "═══════════════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host ""
Write-Host "⚠️  این مرحله ممکن است 10-30 دقیقه طول بکشد" -ForegroundColor Yellow
Write-Host "⚠️  لطفاً صبر کنید و سیستم را خاموش نکنید" -ForegroundColor Yellow
Write-Host ""

$DismCommand = "DISM /Online /Cleanup-Image /RestoreHealth /Source:WIM:${WimPath}:${WindowsIndex} /LimitAccess"
Write-Host "🔧 دستور اجرا: $DismCommand" -ForegroundColor Cyan
Write-Host ""

try {
    $DismResult = cmd /c $DismCommand
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host ""
        Write-Host "✅ DISM با موفقیت تکمیل شد!" -ForegroundColor Green
    } else {
        Write-Host ""
        Write-Host "❌ DISM با خطا مواجه شد (Exit Code: $LASTEXITCODE)" -ForegroundColor Red
        Write-Host "خروجی کامل:" -ForegroundColor Yellow
        Write-Host $DismResult -ForegroundColor White
        
        Write-Host ""
        Write-Host "آیا می‌خواهید به مرحله SFC بروید؟ (Y/N)" -ForegroundColor Yellow
        $continue = Read-Host
        if ($continue -ne "Y" -and $continue -ne "y") {
            Dismount-DiskImage -ImagePath $IsoPath
            pause
            exit
        }
    }
} catch {
    Write-Host "❌ خطای غیرمنتظره: $_" -ForegroundColor Red
    Dismount-DiskImage -ImagePath $IsoPath
    pause
    exit
}

# ───────────────────────────────────────────────────────────────────────────────
# مرحله 5: اجرای SFC
# ───────────────────────────────────────────────────────────────────────────────
Write-Host ""
Write-Host "═══════════════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host "          شروع تعمیر با SFC" -ForegroundColor Cyan
Write-Host "═══════════════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host ""
Write-Host "⚠️  این مرحله ممکن است 15-30 دقیقه طول بکشد" -ForegroundColor Yellow
Write-Host ""

try {
    $SfcResult = cmd /c "sfc /scannow"
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host ""
        Write-Host "✅ SFC با موفقیت تکمیل شد!" -ForegroundColor Green
    } else {
        Write-Host ""
        Write-Host "⚠️  SFC با exit code غیرصفر تمام شد: $LASTEXITCODE" -ForegroundColor Yellow
    }
} catch {
    Write-Host "❌ خطا در اجرای SFC: $_" -ForegroundColor Red
}

# ───────────────────────────────────────────────────────────────────────────────
# مرحله 6: Unmount کردن ISO
# ───────────────────────────────────────────────────────────────────────────────
Write-Host ""
Write-Host "📀 در حال unmount کردن ISO..." -ForegroundColor Yellow

try {
    Dismount-DiskImage -ImagePath $IsoPath | Out-Null
    Write-Host "✅ ISO با موفقیت unmount شد" -ForegroundColor Green
} catch {
    Write-Host "⚠️  خطا در unmount کردن ISO (می‌توانید دستی eject کنید)" -ForegroundColor Yellow
}

# ───────────────────────────────────────────────────────────────────────────────
# خلاصه نتیجه
# ───────────────────────────────────────────────────────────────────────────────
Write-Host ""
Write-Host "═══════════════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host "          تعمیر تکمیل شد!" -ForegroundColor Green
Write-Host "═══════════════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host ""
Write-Host "✅ مراحل انجام شده:" -ForegroundColor Green
Write-Host "  1. DISM /RestoreHealth" -ForegroundColor White
Write-Host "  2. SFC /scannow" -ForegroundColor White
Write-Host ""
Write-Host "🔄 مرحله بعدی:" -ForegroundColor Yellow
Write-Host "  1. سیستم را Restart کنید" -ForegroundColor White
Write-Host "  2. بعد از restart، تست‌های شبکه را انجام دهید:" -ForegroundColor White
Write-Host "     - ping google.com" -ForegroundColor Cyan
Write-Host "     - nslookup google.com" -ForegroundColor Cyan
Write-Host ""
Write-Host "آیا می‌خواهید الان Restart کنید؟ (Y/N)" -ForegroundColor Yellow
$restart = Read-Host

if ($restart -eq "Y" -or $restart -eq "y") {
    Write-Host "🔄 سیستم در 10 ثانیه restart می‌شود..." -ForegroundColor Yellow
    shutdown /r /t 10
} else {
    Write-Host "✅ لطفاً سیستم را به صورت دستی restart کنید" -ForegroundColor Green
}

Write-Host ""
pause
