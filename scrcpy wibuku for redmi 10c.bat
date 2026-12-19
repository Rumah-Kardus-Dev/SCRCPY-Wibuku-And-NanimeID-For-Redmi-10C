@echo off
set MISS=0

adb get-state 2>nul | findstr /b "device" >nul
if errorlevel 1 exit

adb shell wm size reset >nul 2>&1

start "" scrcpy --crop=720:1280:0:185 --fullscreen
timeout /t 5 >nul

:loop
adb get-state 2>nul | findstr /b "device" >nul
if errorlevel 1 goto selesai

tasklist /fi "imagename eq scrcpy.exe" 2>nul | find /i "scrcpy.exe" >nul
if errorlevel 1 (set /a MISS+=1) else (set MISS=0)
if %MISS% geq 2 goto selesai

timeout /t 1 >nul
goto loop

:selesai
taskkill /im scrcpy.exe >nul 2>&1
exit
