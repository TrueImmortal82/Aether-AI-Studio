<# :
@echo off
chcp 65001 >nul
title Aether AI Studio - Installer
powershell -NoProfile -ExecutionPolicy Bypass -Command "$m='#PS_'+'START#'; iex ((Get-Content -Raw -Encoding UTF8 '%~f0') -replace ('(?s)^.*?'+$m),'')"
if errorlevel 1 pause
exit /b
#>
#PS_START#
$ErrorActionPreference = 'Stop'
try {
  Clear-Host
  Write-Host ''
  Write-Host '  ================================================================' -ForegroundColor Cyan
  Write-Host '    ✦ AETHER AI STUDIO — Автоматическая установка (Windows)' -ForegroundColor White
  Write-Host '  ================================================================' -ForegroundColor Cyan
  Write-Host ''

  $url = 'https://github.com/TrueImmortal82/Aether-AI-Studio/releases/latest/download/AetherAIStudio_BlackBox.zip'
  $root = Join-Path $env:LOCALAPPDATA 'AetherAIStudio'
  $appDir = Join-Path $root 'BlogStudioAI'
  $zip = Join-Path $env:TEMP 'AetherAIStudio_BlackBox.zip'

  Write-Host '  [Шаг 1/6] Проверка Node.js...' -ForegroundColor Yellow
  if (-not (Get-Command node -ErrorAction SilentlyContinue)) {
    Write-Host '            Node.js не найден — устанавливаю Node.js LTS через winget...' -ForegroundColor Gray
    winget install -e --id OpenJS.NodeJS.LTS --accept-source-agreements --accept-package-agreements
    $env:Path = [System.Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [System.Environment]::GetEnvironmentVariable('Path','User')
  }
  if (-not (Get-Command node -ErrorAction SilentlyContinue)) {
    Start-Process 'https://nodejs.org/en/download'
    throw 'Требуется Node.js LTS. Установите его и запустите установщик снова.'
  }
  Write-Host ('            ✓ Node.js ' + (node -v) + ' готов.') -ForegroundColor Green
  Write-Host ''

  Write-Host '  [Шаг 2/6] Проверка FFmpeg (для монтажа Reels)...' -ForegroundColor Yellow
  if (-not (Get-Command ffmpeg -ErrorAction SilentlyContinue)) {
    Write-Host '            Устанавливаю FFmpeg через winget...' -ForegroundColor Gray
    winget install -e --id Gyan.FFmpeg --accept-source-agreements --accept-package-agreements | Out-Null
  }
  Write-Host '            ✓ FFmpeg проверен.' -ForegroundColor Green
  Write-Host ''

  Write-Host '  [Шаг 3/6] Скачивание защищённого BlackBox-контейнера...' -ForegroundColor Yellow
  & curl.exe -fL --progress-bar $url -o $zip
  if ($LASTEXITCODE -ne 0) { throw 'Не удалось скачать архив. Проверьте интернет.' }
  Write-Host '            ✓ Архив успешно скачан.' -ForegroundColor Green
  Write-Host ''

  Write-Host '  [Шаг 4/6] Распаковка и проверка цифровой подписи Ed25519...' -ForegroundColor Yellow
  if (Test-Path $appDir) { Remove-Item $appDir -Recurse -Force }
  New-Item -ItemType Directory -Path $root -Force | Out-Null
  Expand-Archive -Path $zip -DestinationPath $root -Force
  Remove-Item $zip -Force -ErrorAction SilentlyContinue
  Set-Location $appDir
  & node launcher.js --verify-only
  if ($LASTEXITCODE -ne 0) { throw 'Подпись контейнера Ed25519 недействительна!' }
  Write-Host '            ✓ Подлинность контейнера подтверждена (Ed25519).' -ForegroundColor Green
  Write-Host ''

  Write-Host '  [Шаг 5/6] Скачивание движка Electron (~110 МБ, 20-40 сек)...' -ForegroundColor Yellow
  & npm install --no-audit --no-fund --progress=true
  if ($LASTEXITCODE -ne 0) { throw 'Ошибка установки Electron (npm install).' }
  $exe = Join-Path $appDir 'node_modules\electron\dist\electron.exe'
  if (-not (Test-Path $exe)) {
    Write-Host '            Докачиваю бинарник Electron (обход npm allowScripts)...' -ForegroundColor Gray
    Push-Location (Join-Path $appDir 'node_modules\electron')
    try { & node install.js } finally { Pop-Location }
  }
  if (-not (Test-Path $exe)) {
    throw ('Не найден electron.exe по пути: ' + $exe + '. Проверьте интернет или антивирус.')
  }
  Write-Host '            ✓ Движок приложения установлен и проверен.' -ForegroundColor Green
  Write-Host ''

  Write-Host '  [Шаг 6/6] Создание ярлыка на Рабочем столе и запуск...' -ForegroundColor Yellow
  $desk = [Environment]::GetFolderPath('Desktop')
  $lnk = Join-Path $desk 'Aether AI Studio.lnk'
  $ws = New-Object -ComObject WScript.Shell
  $sc = $ws.CreateShortcut($lnk)
  $sc.TargetPath = $exe
  $sc.Arguments = '.'
  $sc.WorkingDirectory = $appDir
  $sc.IconLocation = $exe + ',0'
  $sc.Save()

  Write-Host ''
  Write-Host '  ================================================================' -ForegroundColor Green
  Write-Host '    ✅ УСТАНОВКА ЗАВЕРШЕНА! Ярлык создан на Рабочем столе.' -ForegroundColor Green
  Write-Host '    🚀 Запускаю Aether AI Studio...' -ForegroundColor Green
  Write-Host '  ================================================================' -ForegroundColor Green
  Start-Process -FilePath $exe -ArgumentList '.' -WorkingDirectory $appDir
  Start-Sleep -Seconds 2
} catch {
  Write-Host ''
  Write-Host ('  [ОШИБКА] ' + $_.Exception.Message) -ForegroundColor Red
  Read-Host '  Нажмите Enter, чтобы закрыть окно'
  exit 1
}
