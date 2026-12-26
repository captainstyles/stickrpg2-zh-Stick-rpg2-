@echo off
setlocal
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0tools\install_hd.ps1" %*
set "rc=%ERRORLEVEL%"
echo.
if not "%rc%"=="0" echo Installation failed (exit %rc%).
pause
exit /b %rc%
