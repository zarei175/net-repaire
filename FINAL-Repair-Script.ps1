# ═══════════════════════════════════════════════════════════════════════════════
#                    اسکریپت نهایی تعمیر لپ‌تاپ - ISO تأیید شده
# ═══════════════════════════════════════════════════════════════════════════════

# بررسی دسترسی Administrator
if (-NOT ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {
    Write-Host "❌ خطا: این اسکریپت باید با دسترسی Administrator اجرا شود!" -ForegroundColor Red
    Write-Host "PowerShell را با Run as Administrator باز کنید و دوباره امتحان کنید." -ForegroundColor Yellow
    pause
    exit
}

Write-Host "═══════════════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host "          اسکریپت نهایی تعمیر لپ‌تاپ - ISO تأیید شده" -ForegroundColor Cyan
Write-Host "═══════════════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host ""

# متغیرهای اصلی
$IsoPath = "D:\win11\win11.ISO"
$WindowsIndex = 2  # Windows 11 Enterprise (تأیید شده)

Write-Host "📋 اطلاعات تعمیر:" -ForegroundColor Yellow
Write-Host "  - ISO: $IsoPath" -ForegroundColor White
Write-Host "  - Index: $WindowsIndex (Windows 11 Enterprise)" -ForegroundColor White
Write-Host "  - Build: 22621" -ForegroundColor White
Write-Host ""

# ───────────────────────────────────────────────────────────────────────────────
# مرحله 1: بررسی وجود ISO
# ───────────────────────────────────────────────────────────────────────────────

if (-not (Test-Path $IsoPath)) {
    Write-Host "❌ فایل ISO پیدا نشد: $IsoPath" -ForegroundColor Red
    Write-Host "لطفاً مسیر فایل را بررسی کنید." -ForegroundColor Yellow
    pause
    exit
}

Write-Host "✅ فایل ISO پیدا شد" -ForegroundColor Green
Write-Host ""

# ───────────────────────────────────────────────────────────────────────────────
# مرحله 2: Mount کردن ISO
# ───────────────────────────────────────────────────────────────────────────────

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

Write-Host ""

# ───────────────────────────────────────────────────────────────────────────────
# مرحله 3: بررسی وجود install.wim
# ───────────────────────────────────────────────────────────────────────────────

Write-Host "🔍 در حال بررسی فایل install.wim..." -ForegroundColor Yellow

$WimPath = "${DriveLetter}:\sources\install.wim"
if (-not (Test-Path $WimPath)) {
    Write-Host "❌ فایل install.wim پیدا نشد در مسیر: $WimPath" -ForegroundColor Red
    Dismount-DiskImage -ImagePath $IsoPath
    pause
    exit
}

Write-Host "✅ فایل install.wim پیدا شد" -ForegroundColor Green
Write-Host ""

# ───────────────────────────────────────────────────────────────────────────────
# مرحله 4: اجرای DISM Repair
# ───────────────────────────────────────────────────────────────────────────────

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

$DismSuccess = $false

try {
    $process = Start-Process -FilePath "cmd.exe" -ArgumentList "/c $DismCommand" -Wait -PassThru -NoNewWindow
    
    if ($process.ExitCode -eq 0) {
        Write-Host ""
        Write-Host "✅ DISM با موفقیت تکمیل شد!" -ForegroundColor Green
        $DismSuccess = $true
    } else {
        Write-Host ""
        Write-Host "❌ DISM با خطا مواجه شد (Exit Code: $($process.ExitCode))" -ForegroundColor Red
        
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
    $process = Start-Process -FilePath "cmd.exe" -ArgumentList "/c sfc /scannow" -Wait -PassThru -NoNewWindow
    
    if ($process.ExitCode -eq 0) {
        Write-Host ""
        Write-Host "✅ SFC با موفقیت تکمیل شد!" -ForegroundColor Green
    } else {
        Write-Host ""
        Write-Host "⚠️  SFC با exit code غیرصفر تمام شد: $($process.ExitCode)" -ForegroundColor Yellow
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
Write-Host "  1. DISM /RestoreHealth با Index 2 (Enterprise)" -ForegroundColor White
Write-Host "  2. SFC /scannow" -ForegroundColor White
Write-Host ""
Write-Host "🔄 مرحله بعدی:" -ForegroundColor Yellow
Write-Host "  1. سیستم را Restart کنید" -ForegroundColor White
Write-Host "  2. بعد از restart، تست‌های شبکه را انجام دهید:" -ForegroundColor White
Write-Host "     - ping google.com" -ForegroundColor Cyan
Write-Host "     - nslookup google.com" -ForegroundColor Cyan
Write-Host ""

if ($DismSuccess) {
    Write-Host "آیا می‌خواهید الان Restart کنید؟ (Y/N)" -ForegroundColor Yellow
    $restart = Read-Host

    if ($restart -eq "Y" -or $restart -eq "y") {
        Write-Host "🔄 سیستم در 10 ثانیه restart می‌شود..." -ForegroundColor Yellow
        shutdown /r /t 10
    } else {
        Write-Host "✅ لطفاً سیستم را به صورت دستی restart کنید" -ForegroundColor Green
    }
} else {
    Write-Host "⚠️  DISM موفق نبود. پیشنهاد می‌شود لاگ‌ها را بررسی کنید:" -ForegroundColor Yellow
    Write-Host "     C:\Windows\Logs\DISM\dism.log" -ForegroundColor White
}

Write-Host ""
pause
