# 🔧 پکیج تعمیر لپ‌تاپ با DISM و SFC

این پکیج شامل تمام فایل‌ها و دستورات لازم برای تعمیر Windows 11 Enterprise است.

---

## 📋 محتویات پکیج

### 1. **repair.txt**
راهنمای اصلی و جامع از مایکروسافت که تمام مراحل تعمیر را شرح می‌دهد.

### 2. **laptop_repair_steps.txt**
راهنمای گام به گام کامل با توضیحات فارسی شامل:
- مراحل دقیق تعمیر
- دستورات آماده copy-paste
- راهنمای عیب‌یابی
- نکات مهم

### 3. **Repair-Laptop.ps1** ⭐ پیشنهادی
اسکریپت PowerShell خودکار که:
- ✅ به صورت خودکار ISO را پیدا و mount می‌کند
- ✅ Index صحیح را شناسایی می‌کند
- ✅ DISM و SFC را به ترتیب اجرا می‌کند
- ✅ پیام‌های رنگی و واضح نشان می‌دهد
- ✅ در صورت خطا، راهنمایی می‌دهد

### 4. **Repair-Laptop.cmd**
اسکریپت CMD ساده‌تر برای کسانی که PowerShell ندارند یا ترجیح می‌دهند از Command Prompt استفاده کنند.

### 5. **Quick-Commands.txt**
فقط دستورات اصلی بدون توضیحات اضافی برای copy-paste سریع.

### 6. **README.md** (این فایل)
راهنمای کلی پکیج.

---

## 🎯 روش‌های تعمیر (از ساده به پیشرفته)

### روش 1: استفاده از اسکریپت خودکار (آسان‌ترین) ⭐

1. فایل ISO و `Repair-Laptop.ps1` را به لپ‌تاپ منتقل کنید
2. PowerShell را با **Run as Administrator** باز کنید
3. این دستور را اجرا کنید:
   ```powershell
   Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
   ```
4. سپس اسکریپت را اجرا کنید:
   ```powershell
   .\Repair-Laptop.ps1
   ```
5. اسکریپت خودکار همه کار را انجام می‌دهد!

### روش 2: استفاده از CMD اسکریپت (ساده)

1. فایل ISO و `Repair-Laptop.cmd` را به لپ‌تاپ منتقل کنید
2. روی `Repair-Laptop.cmd` راست‌کلیک کنید
3. **Run as Administrator** را انتخاب کنید
4. اسکریپت خودکار همه کار را انجام می‌دهد!

### روش 3: دستی (با راهنما)

اگر می‌خواهید خودتان دستورات را اجرا کنید:

1. فایل `laptop_repair_steps.txt` را باز کنید
2. مراحل را دنبال کنید
3. دستورات را از بخش "خلاصه دستورات" copy-paste کنید

### روش 4: سریع (فقط دستورات)

اگر تجربه دارید و فقط دستورات را می‌خواهید:

1. فایل `Quick-Commands.txt` را باز کنید
2. دستورات را به ترتیب copy-paste کنید

---

## 📦 فایل‌های مورد نیاز

### ISO فایل
- **نام**: `en-us_windows_11_business_editions_version_22h2_updated_dec_2022_x64_dvd_af9b9aaf.iso`
- **مکان**: این کامپیوتر (Desktop) در `D:\`
- **باید منتقل شود به**: لپ‌تاپ

### Index مورد نیاز
- **Index 3** = Windows 11 Enterprise

---

## ⚠️ نکات مهم

### قبل از شروع
- ✅ اطمینان حاصل کنید لپ‌تاپ به برق وصل است
- ✅ حداقل 20 GB فضای خالی روی درایو C: داشته باشید
- ✅ تمام برنامه‌های مهم را ببندید
- ✅ Backup از فایل‌های مهم بگیرید (احتیاطی)

### در حین اجرا
- ⏱️ DISM: 10-30 دقیقه طول می‌کشد
- ⏱️ SFC: 15-30 دقیقه طول می‌کشد
- 🚫 سیستم را خاموش نکنید
- 🚫 برنامه‌های سنگین اجرا نکنید

### بعد از تعمیر
- 🔄 حتماً سیستم را Restart کنید
- 🧪 تست‌های شبکه را انجام دهید:
  - `ping google.com`
  - `nslookup google.com`
  - `Resolve-DnsName google.com` (PowerShell)

---

## 🔍 عیب‌یابی

### اگر DISM خطا داد:
1. بررسی کنید Index درست است (باید 3 باشد)
2. بررسی کنید حرف درایو mount شده را درست وارد کردید
3. بررسی کنید CMD/PowerShell با Administrator اجرا شده
4. بررسی کنید فضای کافی روی درایو C: دارید

### اگر ISO mount نمی‌شود:
1. به صورت دستی روی ISO راست‌کلیک کنید و Mount را بزنید
2. اگر Mount نداشت، Windows 8 به بالا نیاز است
3. از نرم‌افزارهایی مثل 7-Zip یا WinRAR استفاده کنید

### اگر باز هم حل نشد:
از روش رسمی مایکروسافت استفاده کنید:
1. Settings > System > Recovery
2. Fix problems using Windows Update
3. Reinstall now (این کار files و apps را حفظ می‌کند)

---

## 📊 مشخصات لپ‌تاپ

```
OS Name:                Microsoft Windows 11 Enterprise
OS Version:             10.0.26200 N/A Build 26200
System Type:            x64-based PC
Current Edition:        Enterprise
Language:               en-US
System Locale:          fa-IR
```

---

## ✅ چک‌لیست نهایی

قبل از انتقال به لپ‌تاپ:

- [ ] فایل ISO دانلود شده
- [ ] یکی از اسکریپت‌ها (PS1 یا CMD) آماده است
- [ ] فایل راهنما (laptop_repair_steps.txt) کپی شده
- [ ] فضای کافی روی USB یا هارد external برای انتقال

روی لپ‌تاپ:

- [ ] فایل ISO کپی شده
- [ ] اسکریپت یا دستورات آماده است
- [ ] PowerShell/CMD با Administrator باز شده
- [ ] لپ‌تاپ به برق وصل است

بعد از تعمیر:

- [ ] سیستم Restart شده
- [ ] تست‌های شبکه انجام شده
- [ ] مشکل حل شده یا بهبود یافته

---

## 📞 منابع

- [Microsoft Learn - DISM Image Management](https://learn.microsoft.com/en-us/windows-hardware/manufacture/desktop/dism-image-management-command-line-options-s14)
- [Microsoft Support - Use DISM to repair Windows](https://support.microsoft.com/en-us/windows/repair-a-windows-image-5f7d9e7e-1c0c-4a8e-8e8f-2f8c8f8c8f8c)
- [Download Windows 11](https://www.microsoft.com/software-download/windows11)

---

## 📅 اطلاعات پکیج

- **تاریخ ایجاد**: تولید شده توسط Kiro
- **نسخه**: 1.0
- **سازگاری**: Windows 11 Enterprise Build 26200
- **زبان**: فارسی و انگلیسی

---

**موفق باشید! 🎉**
