@echo off
chcp 65001 >nul
title Aether AI Studio - Installer
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
"$ErrorActionPreference = 'Stop'; ^
try { ^
  Clear-Host; ^
  Write-Host ''; ^
  Write-Host '  ================================================================' -ForegroundColor Cyan; ^
  Write-Host '    AETHER AI STUDIO - Automatic Installer (Windows BlackBox)' -ForegroundColor White; ^
  Write-Host '  ================================================================' -ForegroundColor Cyan; ^
  Write-Host ''; ^
  $url = 'https://github.com/TrueImmortal82/Aether-AI-Studio/releases/latest/download/AetherAIStudio_BlackBox.zip'; ^
  $root = Join-Path $env:LOCALAPPDATA 'AetherAIStudio'; ^
  $appDir = Join-Path $root 'BlogStudioAI'; ^
  $zip = Join-Path $env:TEMP 'AetherAIStudio_BlackBox.zip'; ^
  Write-Host '  [Step 1/6] Checking Node.js...' -ForegroundColor Yellow; ^
  if (-not (Get-Command node -ErrorAction SilentlyContinue)) { ^
    Write-Host '             Node.js not found - installing Node.js LTS via winget...' -ForegroundColor Gray; ^
    winget install -e --id OpenJS.NodeJS.LTS --accept-source-agreements --accept-package-agreements; ^
    $env:Path = [System.Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [System.Environment]::GetEnvironmentVariable('Path','User'); ^
  }; ^
  if (-not (Get-Command node -ErrorAction SilentlyContinue)) { throw 'Node.js is required. Please install from https://nodejs.org and re-run.' }; ^
  Write-Host ('             OK: Node.js ' + (node -v)) -ForegroundColor Green; ^
  Write-Host ''; ^
  Write-Host '  [Step 2/6] Checking FFmpeg (for Reels)...' -ForegroundColor Yellow; ^
  if (-not (Get-Command ffmpeg -ErrorAction SilentlyContinue)) { ^
    Write-Host '             Installing FFmpeg via winget...' -ForegroundColor Gray; ^
    winget install -e --id Gyan.FFmpeg --accept-source-agreements --accept-package-agreements | Out-Null; ^
  }; ^
  Write-Host '             OK: FFmpeg checked.' -ForegroundColor Green; ^
  Write-Host ''; ^
  Write-Host '  [Step 3/6] Downloading protected BlackBox container...' -ForegroundColor Yellow; ^
  & curl.exe -fL --progress-bar $url -o $zip; ^
  if ($LASTEXITCODE -ne 0) { throw 'Download failed. Check internet connection.' }; ^
  Write-Host '             OK: Archive downloaded.' -ForegroundColor Green; ^
  Write-Host ''; ^
  Write-Host '  [Step 4/6] Extracting and verifying Ed25519 signature...' -ForegroundColor Yellow; ^
  if (Test-Path $appDir) { Remove-Item $appDir -Recurse -Force }; ^
  New-Item -ItemType Directory -Path $root -Force | Out-Null; ^
  Expand-Archive -Path $zip -DestinationPath $root -Force; ^
  Remove-Item $zip -Force -ErrorAction SilentlyContinue; ^
  Set-Location $appDir; ^
  & node launcher.js --verify-only; ^
  if ($LASTEXITCODE -ne 0) { throw 'Ed25519 container signature verification failed!' }; ^
  Write-Host '             OK: Container authenticity verified.' -ForegroundColor Green; ^
  Write-Host ''; ^
  Write-Host '  [Step 5/6] Downloading Electron engine (~110 MB, 20-40 sec)...' -ForegroundColor Yellow; ^
  & npm install --no-audit --no-fund --progress=true; ^
  if ($LASTEXITCODE -ne 0) { throw 'npm install failed.' }; ^
  Write-Host '             OK: Engine ready.' -ForegroundColor Green; ^
  Write-Host ''; ^
  Write-Host '  [Step 6/6] Creating silent Desktop shortcut and launching...' -ForegroundColor Yellow; ^
  $vbs = Join-Path $appDir 'Launch-Silent.vbs'; ^
  $exe = Join-Path $appDir 'node_modules\electron\dist\electron.exe'; ^
  $vbsBody = \"Set sh = CreateObject(`\"WScript.Shell`\")`r`nsh.CurrentDirectory = `\"$appDir`\"`r`nsh.Run `\"`\"\"$exe`\"`\" .`\", 0, False`r`n\"; ^
  [System.IO.File]::WriteAllText($vbs, $vbsBody, [System.Text.UTF8Encoding]::new($false)); ^
  $desk = [Environment]::GetFolderPath('Desktop'); ^
  $lnk = Join-Path $desk 'Aether AI Studio.lnk'; ^
  $ws = New-Object -ComObject WScript.Shell; ^
  $sc = $ws.CreateShortcut($lnk); ^
  $sc.TargetPath = 'wscript.exe'; ^
  $sc.Arguments = \"`\"$vbs`\"\"; ^
  $sc.WorkingDirectory = $appDir; ^
  $sc.IconLocation = \"$exe,0\"; ^
  $sc.Save(); ^
  Write-Host ''; ^
  Write-Host '  ================================================================' -ForegroundColor Green; ^
  Write-Host '    DONE! Desktop shortcut created. Launching Aether AI Studio...' -ForegroundColor Green; ^
  Write-Host '  ================================================================' -ForegroundColor Green; ^
  Start-Process 'wscript.exe' -ArgumentList \"`\"$vbs`\"\"; ^
  Start-Sleep -Seconds 2; ^
} catch { ^
  Write-Host ''; ^
  Write-Host ('  [ERROR] ' + $_.Exception.Message) -ForegroundColor Red; ^
  Read-Host '  Press Enter to close'; ^
  exit 1; ^
}"
if errorlevel 1 pause
