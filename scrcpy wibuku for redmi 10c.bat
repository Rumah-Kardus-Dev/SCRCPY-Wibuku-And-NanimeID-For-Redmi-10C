@echo off
set LAST=x
set MISS=0

:loop
adb get-state 2>nul | findstr /b "device" >nul
if errorlevel 1 goto selesai

rem
if "%LAST%"=="x" goto baca
tasklist /fi "imagename eq scrcpy.exe" 2>nul | find /i "scrcpy.exe" >nul
if errorlevel 1 (set /a MISS+=1) else (set MISS=0)
rem
if %MISS% geq 2 goto selesai

:baca
set ROT=none
for /f "tokens=2 delims=: " %%a in ('adb shell dumpsys input ^| findstr /C:"SurfaceOrientation"') do (
    set ROT=%%a
    goto cek
)

:cek
if "%ROT%"=="none" goto tunggu
if "%ROT%"=="%LAST%" goto tunggu
set LAST=%ROT%
set MISS=0
taskkill /im scrcpy.exe >nul 2>&1
timeout /t 1 >nul
if "%ROT%"=="1" goto mendatar
if "%ROT%"=="3" goto mendatar
start "" scrcpy
goto mulai

:mendatar
start "" scrcpy --crop=720:1280:0:185 --fullscreen

:mulai
timeout /t 3 >nul

:tunggu
timeout /t 1 >nul
goto loop

:selesai
taskkill /im scrcpy.exe >nul 2>&1
exit