@echo off
setlocal
chcp 65001 >nul
cd /d "%~dp0"

rem ---------------------------------------------------------------
rem  bilingual_book_maker  ->  local llama.cpp (Ornith-1.5-9B, 127.0.0.1:9931)
rem  usage:  translate-local.bat "D:\books\some_book.epub"
rem          translate-local.bat "D:\books\some_book.epub" fr
rem  extra:  workers=3  (parallel chapter workers, default 1)
rem ---------------------------------------------------------------

set "BOOK=%~1"
set "LANG=%~2"
if "%LANG%"=="" set "LANG=zh-hans"
if "%BOOK%"=="" (
  echo Usage: translate-local.bat "path\to\book.epub" [language]
  exit /b 1
)
if not exist "%BOOK%" (
  echo Book not found: %BOOK%
  exit /b 1
)

set "WORKERS=1"
if not "%workers%"=="" set "WORKERS=%workers%"

rem --- check the local model server ---
curl.exe -s -f -o NUL --max-time 3 http://127.0.0.1:9931/v1/models
if errorlevel 1 (
  echo [!] No llama.cpp server on 127.0.0.1:9931.
  echo     Start it first:
  echo       pwsh -File "C:\Users\ye\Doubao\chats\2026-12-19\new-chat\ornith-serve.ps1" -Profile translate -Extra '--reasoning','off'
  exit /b 1
)

echo [*] book   : %BOOK%
echo [*] target : %LANG%
echo [*] model  : ornith-1.5-9b @ http://127.0.0.1:9931/v1
echo [*] prompt : prompt_ornith.json   workers: %WORKERS%
echo.

".venv\Scripts\python.exe" make_book.py ^
  --book_name "%BOOK%" ^
  --model chatgptapi ^
  --ollama_model ornith-1.5-9b ^
  --api_base http://127.0.0.1:9931/v1 ^
  --language %LANG% ^
  --temperature 0.7 ^
  --prompt prompt_ornith.json ^
  --parallel-workers %WORKERS%

set "RC=%ERRORLEVEL%"
echo.
echo ------------------------------------------------------------
echo finished, exit code %RC%
pause
