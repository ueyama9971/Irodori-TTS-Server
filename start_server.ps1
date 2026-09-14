# Irodori-TTS OpenAI-compatible Server Launcher
Set-Location -Path $PSScriptRoot
$env:PYTHONUTF8 = "1"
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Irodori OpenAI TTS Server" -ForegroundColor Green
Write-Host "  API Endpoint: http://localhost:8088/v1" -ForegroundColor Yellow
Write-Host "  Health Check: http://localhost:8088/health" -ForegroundColor Yellow
Write-Host "========================================" -ForegroundColor Cyan
uv run --no-sync python -m irodori_openai_tts --host 127.0.0.1 --port 8088
