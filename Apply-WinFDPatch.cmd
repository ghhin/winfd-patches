@echo off
setlocal
if "%~1"=="" (
 powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Apply-WinFDPatch.ps1"
) else (
 powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Apply-WinFDPatch.ps1" -Source "%~1"
)
set "patch_result=%errorlevel%"
echo.
pause
exit /b %patch_result%
