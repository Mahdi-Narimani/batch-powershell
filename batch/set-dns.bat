@echo off
setlocal enabledelayedexpansion
title DNS Selector & Setter (Loop Mode)

:main_menu
cls
echo ============================
echo Available Network Adapters:
echo ============================

:: Reset variables
set index=0
for /f "tokens=1,2,3,* skip=3" %%a in ('netsh interface show interface') do (
    set /a index+=1
    set "adapter[!index!]=%%d"
    echo   !index! - %%d
)

if %index%==0 (
    echo No adapters found.
    pause
    exit /b
)

echo   0 - Exit
echo ============================

set /p selectedAdapter=Enter the number of the adapter you want to configure: 
if "%selectedAdapter%"=="0" exit /b

set "adapterName=!adapter[%selectedAdapter%]!"
if not defined adapterName (
    echo Invalid selection. Press any key to return...
    pause >nul
    goto main_menu
)

:dns_menu
cls
echo ============================
echo Configure DNS for: !adapterName!
echo ============================
echo  1 - Google      (8.8.8.8 , 8.8.4.4)
echo  2 - Cloudflare  (1.1.1.1 , 1.0.0.1)
echo  3 - OpenDNS     (208.67.222.222 , 208.67.220.220)
echo  4 - Shecan      (178.22.122.100 , 185.51.200.2)
echo  5 - Reset to DHCP (Automatic)
echo  0 - Back to adapter list
echo ============================

set /p dnsChoice=Enter your choice: 

if "%dnsChoice%"=="0" goto main_menu

:: Try applying DNS
cls
echo Applying DNS to: !adapterName!
echo -----------------------------

if "%dnsChoice%"=="1" (
    netsh interface ip set dns name="!adapterName!" static 8.8.8.8 || echo Error setting primary DNS
    netsh interface ip add dns name="!adapterName!" 8.8.4.4 index=2 || echo Error setting secondary DNS
    echo Google DNS applied.
) else if "%dnsChoice%"=="2" (
    netsh interface ip set dns name="!adapterName!" static 1.1.1.1 || echo Error setting primary DNS
    netsh interface ip add dns name="!adapterName!" 1.0.0.1 index=2 || echo Error setting secondary DNS
    echo Cloudflare DNS applied.
) else if "%dnsChoice%"=="3" (
    netsh interface ip set dns name="!adapterName!" static 208.67.222.222 || echo Error setting primary DNS
    netsh interface ip add dns name="!adapterName!" 208.67.220.220 index=2 || echo Error setting secondary DNS
    echo OpenDNS applied.
) else if "%dnsChoice%"=="4" (
    netsh interface ip set dns name="!adapterName!" static 178.22.122.100 || echo Error setting primary DNS
    netsh interface ip add dns name="!adapterName!" 185.51.200.2 index=2 || echo Error setting secondary DNS
    echo Shecan DNS applied.
) else if "%dnsChoice%"=="5" (
    netsh interface ip set dns name="!adapterName!" source=dhcp || echo Error resetting DNS to DHCP
    echo DNS reset to automatic.
) else (
    echo Invalid DNS selection.
)

echo.
echo ✅ Done. Press any key to continue...
pause >nul
goto dns_menu