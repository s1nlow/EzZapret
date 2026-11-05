@echo off
setlocal EnableExtensions
cd /d "%~dp0"

set "APP_NAME=EzZapret"

echo [EzZapret] Checking virtual environment...
if not exist ".venv\Scripts\python.exe" (
    py -3 -m venv .venv
    if errorlevel 1 (
        echo [ERROR] Python 3.10+ was not found. Install Python 3.10+ to build EzZapret.
        pause
        exit /b 1
    )
)

call ".venv\Scripts\activate.bat"
python -m pip install --upgrade pip
python -m pip install -r requirements.txt
if errorlevel 1 (
    echo [ERROR] Failed to install build dependencies.
    pause
    exit /b 1
)

if not exist "assets\EzZapret.ico" (
    echo [ERROR] assets\EzZapret.ico was not found.
    pause
    exit /b 1
)
if not exist "main.py" (
    echo [ERROR] main.py was not found.
    pause
    exit /b 1
)

for /f "delims=" %%I in ('python -c "import os, customtkinter; print(os.path.dirname(customtkinter.__file__))"') do set "CTK_DIR=%%I"
if not defined CTK_DIR (
    echo [ERROR] Could not locate CustomTkinter package data.
    pause
    exit /b 1
)

if exist "build" rmdir /s /q "build"
if exist "dist" rmdir /s /q "dist"
if exist "EzZapret.spec" del /q "EzZapret.spec"

echo [EzZapret] Building onedir application...
pyinstaller --noconfirm --clean --onedir --windowed --uac-admin --noupx --name "%APP_NAME%" --icon "%~dp0assets\EzZapret.ico" --add-data "%CTK_DIR%;customtkinter" --add-data "%~dp0assets\EzZapret.ico;assets" main.py
if errorlevel 1 (
    echo [ERROR] PyInstaller build failed.
    pause
    exit /b 1
)

if not exist "dist\EzZapret\EzZapret.exe" (
    echo [ERROR] dist\EzZapret\EzZapret.exe was not created.
    pause
    exit /b 1
)

echo.
echo [OK] Application: dist\EzZapret\EzZapret.exe
echo [OK] Application folder: dist\EzZapret
echo.
echo IMPORTANT: Distribute the complete EzZapret folder, not EzZapret.exe alone.
echo The _internal folder is required. End users do not need Python.
pause
endlocal
