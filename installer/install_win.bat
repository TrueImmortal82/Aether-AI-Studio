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

  Write-Host '  [Шаг 1/7] Подготовка портативного Node.js v22.14.0...' -ForegroundColor Yellow
  $nodeDir = Join-Path $root 'runtime\node'
  $nodeExe = Join-Path $nodeDir 'node.exe'
  $npmCmd = Join-Path $nodeDir 'npm.cmd'
  if (-not (Test-Path $nodeExe)) {
    Write-Host '            Скачиваю официальный Node.js v22.14.0 (win-x64)...' -ForegroundColor Gray
    $nodeZip = Join-Path $env:TEMP 'node-v22.14.0-win-x64.zip'
    & curl.exe -fL --progress-bar 'https://nodejs.org/dist/v22.14.0/node-v22.14.0-win-x64.zip' -o $nodeZip
    if ($LASTEXITCODE -ne 0) { throw 'Не удалось скачать Node.js v22.14.0. Проверьте интернет.' }
    $runtimeRoot = Join-Path $root 'runtime'
    New-Item -ItemType Directory -Path $runtimeRoot -Force | Out-Null
    $extractedNode = Join-Path $runtimeRoot 'node-v22.14.0-win-x64'
    if (Test-Path $extractedNode) { Remove-Item $extractedNode -Recurse -Force }
    if (Test-Path $nodeDir) { Remove-Item $nodeDir -Recurse -Force }
    Expand-Archive -Path $nodeZip -DestinationPath $runtimeRoot -Force
    Remove-Item $nodeZip -Force -ErrorAction SilentlyContinue
    Rename-Item -Path $extractedNode -NewName 'node'
  }
  if (-not (Test-Path $nodeExe)) { throw 'Не удалось развернуть Node.js v22.14.0.' }
  $env:Path = $nodeDir + ';' + $env:Path
  Write-Host ('            ✓ Портативный Node.js ' + (& $nodeExe -v) + ' готов.') -ForegroundColor Green
  Write-Host ''

  Write-Host '  [Шаг 2/7] Проверка FFmpeg (для монтажа Reels)...' -ForegroundColor Yellow
  if (-not (Get-Command ffmpeg -ErrorAction SilentlyContinue)) {
    Write-Host '            Устанавливаю FFmpeg через winget...' -ForegroundColor Gray
    winget install -e --id Gyan.FFmpeg --accept-source-agreements --accept-package-agreements | Out-Null
  }
  Write-Host '            ✓ FFmpeg проверен.' -ForegroundColor Green
  Write-Host ''

  Write-Host '  [Шаг 3/7] Скачивание защищённого BlackBox-контейнера...' -ForegroundColor Yellow
  & curl.exe -fL --progress-bar $url -o $zip
  if ($LASTEXITCODE -ne 0) { throw 'Не удалось скачать архив. Проверьте интернет.' }
  Write-Host '            ✓ Архив успешно скачан.' -ForegroundColor Green
  Write-Host ''

  Write-Host '  [Шаг 4/7] Распаковка и проверка цифровой подписи Ed25519...' -ForegroundColor Yellow
  if (Test-Path $appDir) { Remove-Item $appDir -Recurse -Force }
  New-Item -ItemType Directory -Path $root -Force | Out-Null
  Expand-Archive -Path $zip -DestinationPath $root -Force
  Remove-Item $zip -Force -ErrorAction SilentlyContinue
  Set-Location $appDir
  & $nodeExe launcher.js --verify-only
  if ($LASTEXITCODE -ne 0) { throw 'Подпись контейнера Ed25519 недействительна!' }
  Write-Host '            ✓ Подлинность контейнера подтверждена (Ed25519).' -ForegroundColor Green
  Write-Host ''

  Write-Host '  [Шаг 5/7] Скачивание движка Electron v33 (~110 МБ)...' -ForegroundColor Yellow
  $elDir = Join-Path $root 'electron'
  $exe = Join-Path $elDir 'electron.exe'
  if (-not (Test-Path $exe)) {
    $elZip = Join-Path $env:TEMP 'electron-v33.4.11-win32-x64.zip'
    $elUrl = 'https://github.com/electron/electron/releases/download/v33.4.11/electron-v33.4.11-win32-x64.zip'
    & curl.exe -fL --progress-bar $elUrl -o $elZip
    if ($LASTEXITCODE -ne 0) { throw 'Не удалось скачать движок Electron. Проверьте интернет.' }
    Write-Host '            Распаковываю движок Electron...' -ForegroundColor Gray
    if (Test-Path $elDir) { Remove-Item $elDir -Recurse -Force }
    New-Item -ItemType Directory -Path $elDir -Force | Out-Null
    Expand-Archive -Path $elZip -DestinationPath $elDir -Force
    Remove-Item $elZip -Force -ErrorAction SilentlyContinue
  }
  if (-not (Test-Path $exe)) {
    throw ('Не найден electron.exe по пути: ' + $exe + '. Проверьте антивирус.')
  }
  Write-Host '            ✓ Движок приложения установлен и проверен.' -ForegroundColor Green
  Write-Host ''

  Write-Host '  [Шаг 6/7] Установка локального ИИ-роутера FreeLLMAPI...' -ForegroundColor Yellow
  $flmDir = Join-Path $root 'freellmapi'
  $flmEntry = Join-Path $flmDir 'server\dist\index.js'
  $flmNeedInstall = (-not (Test-Path $flmEntry)) -or (-not (Test-Path (Join-Path $flmDir 'node_modules\better-sqlite3\build\Release\better_sqlite3.node')))
  if ($flmNeedInstall) {
    $flmZip = Join-Path $env:TEMP 'freellmapi-main.zip'
    & curl.exe -fL --progress-bar 'https://github.com/tashfeenahmed/freellmapi/archive/refs/heads/main.zip' -o $flmZip
    if ($LASTEXITCODE -ne 0) { throw 'Не удалось скачать FreeLLMAPI.' }
    if (Test-Path $flmDir) { Remove-Item $flmDir -Recurse -Force }
    $flmMain = Join-Path $root 'freellmapi-main'
    if (Test-Path $flmMain) { Remove-Item $flmMain -Recurse -Force }
    Expand-Archive -Path $flmZip -DestinationPath $root -Force
    Remove-Item $flmZip -Force -ErrorAction SilentlyContinue
    Rename-Item -Path $flmMain -NewName 'freellmapi'
    $encKey = (& $nodeExe -e "console.log(require('crypto').randomBytes(32).toString('hex'))").Trim()
    [System.IO.File]::WriteAllText((Join-Path $flmDir '.env'), ("ENCRYPTION_KEY=$encKey`nPORT=3001`nHOST=127.0.0.1`n"), [System.Text.UTF8Encoding]::new($false))
    Push-Location $flmDir
    try {
      & $npmCmd install --workspace=shared --workspace=server --no-audit --no-fund
      if ($LASTEXITCODE -ne 0) { throw 'Ошибка npm install для FreeLLMAPI.' }
      & $npmCmd run build:server
      if ($LASTEXITCODE -ne 0) { throw 'Ошибка сборки FreeLLMAPI.' }
    } finally { Pop-Location }
  }
  $portOpen = $false
  try { $tc = New-Object System.Net.Sockets.TcpClient('127.0.0.1', 3001); $portOpen = $true; $tc.Close() } catch {}
  if (-not $portOpen -and (Test-Path $flmEntry)) {
    Remove-Item Env:FREEAPI_CONFIG_PATH -ErrorAction SilentlyContinue
    Remove-Item Env:FREEAPI_CONFIG_JSON -ErrorAction SilentlyContinue
    Remove-Item Env:FREEAPI_DB_PATH -ErrorAction SilentlyContinue
    $flmLog = Join-Path $root 'freellmapi.log'
    Start-Process -FilePath $nodeExe -ArgumentList 'dist\index.js' -WorkingDirectory (Join-Path $flmDir 'server') -RedirectStandardOutput $flmLog -RedirectStandardError (Join-Path $root 'freellmapi.err.log') -WindowStyle Hidden
    for ($i = 0; $i -lt 12; $i++) {
      Start-Sleep -Seconds 1
      try { $tc = New-Object System.Net.Sockets.TcpClient('127.0.0.1', 3001); $portOpen = $true; $tc.Close(); break } catch {}
    }
  }
  if ($portOpen) {
    Write-Host '            ✓ Локальный FreeLLMAPI запущен на 127.0.0.1:3001.' -ForegroundColor Green
  } else {
    Write-Host '            ⚠ FreeLLMAPI ещё запускается в фоне (порт 3001).' -ForegroundColor Yellow
  }
  Write-Host ''

  Write-Host '  [Шаг 7/7] Создание ярлыка на Рабочем столе и запуск...' -ForegroundColor Yellow
  $desk = [Environment]::GetFolderPath('Desktop')
  $lnk = Join-Path $desk 'Aether AI Studio.lnk'
  $ws = New-Object -ComObject WScript.Shell
  $sc = $ws.CreateShortcut($lnk)
  $sc.TargetPath = $exe
  $sc.Arguments = '.'
  $sc.WorkingDirectory = $appDir
  $customIcon = Join-Path $appDir 'app-icon.ico'
  if (Test-Path $customIcon) { $sc.IconLocation = $customIcon + ',0' } else { $sc.IconLocation = $exe + ',0' }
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
