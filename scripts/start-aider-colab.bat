@echo off
setlocal EnableDelayedExpansion
set "COLAB_URL=%~1"
set "COLAB_KEY=%~2"
if "%COLAB_URL%"=="" (
  set /p "COLAB_URL=Colab URL (e.g. https://xxxx.trycloudflare.com): "
)
if "%COLAB_URL%"=="" (
  echo Error: URL cannot be empty.
  exit /b 1
)
if "%COLAB_KEY%"=="" (
  set /p "COLAB_KEY=API Key (press Enter for 'local'): "
)
if "%COLAB_KEY%"=="" set "COLAB_KEY=local"

:strip_slash
if "!COLAB_URL:~-1!"=="/" (
  set "COLAB_URL=!COLAB_URL:~0,-1!"
  goto strip_slash
)
if /I not "!COLAB_URL:~-3!"=="/v1" (
  set "COLAB_BASE=!COLAB_URL!/v1"
) else (
  set "COLAB_BASE=!COLAB_URL!"
)

set "EXTRA_ARGS="
if "%~1"=="" goto run_aider
shift
if "%~1"=="" goto run_aider
shift
set "EXTRA_ARGS=%1 %2 %3 %4 %5 %6 %7 %8 %9"

:run_aider
echo Connecting to: !COLAB_BASE!
aider --openai-api-base "!COLAB_BASE!" --openai-api-key "!COLAB_KEY!" --model openai/qwen3.8-27b-colab !EXTRA_ARGS!
endlocal
