@echo off
cd /d "%~dp0"

if not exist ".env" (
    echo Missing .env file. Copy .env.example to .env and set NGROK_DOMAIN.
    pause
    exit /b 1
)

for /f "usebackq tokens=1,* delims==" %%a in (".env") do (
    if /i "%%a"=="NGROK_DOMAIN" set "NGROK_DOMAIN=%%b"
)

if not defined NGROK_DOMAIN (
    echo NGROK_DOMAIN is not set in .env
    pause
    exit /b 1
)

:loop
ngrok http --url=%NGROK_DOMAIN% 5678
timeout /t 5 >nul
goto loop