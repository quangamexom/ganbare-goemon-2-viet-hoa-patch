@echo off
chcp 65001 >nul
title Viet hoa Ganbare Goemon 2 - Quan Game Xom

if not exist "%~dp0data\patcher.ps1" (
    echo.
    echo ==============================================================
    echo   BAN CHUA GIAI NEN THU MUC!
    echo ==============================================================
    echo.
    echo   Hay bam chuot phai vao file .zip vua tai ve,
    echo   chon "Extract All..." ^(hoac "Giai nen o day"^)
    echo   roi moi bam vao file nay trong thu muc da giai nen nhe!
    echo.
    pause
    exit /b 1
)

powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0data\patcher.ps1" -WorkDir "%~dp0" -InputFile "%~1"
exit /b %ERRORLEVEL%
