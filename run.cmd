@echo off
setlocal
cd /d "%~dp0"
if not exist api_keys.local.json (
    echo Create api_keys.local.json and set API_NINJAS_KEY. See README.md.
    exit /b 1
)
call flutter run -d chrome --release --web-hostname=127.0.0.1 --dart-define-from-file=api_keys.local.json
exit /b %errorlevel%
