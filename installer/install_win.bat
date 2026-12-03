@echo off
chcp 65001 >nul
title Aether AI Studio — Установщик (BlackBox)

set "DOWNLOAD_URL=https://github.com/TrueImmortal82/Aether-AI-Studio/releases/latest/download/AetherAIStudio_BlackBox.zip"
set "INSTALL_ROOT=%LOCALAPPDATA%\BlogStudioAI_App"
set "INSTALL_DIR=%INSTALL_ROOT%\BlogStudioAI"
set "TMP_ZIP=%TEMP%\BlogStudioAI_BlackBox_Dist.zip"

echo.
echo ======================================================
echo   ✦ AETHER AI STUDIO — Установщик для Windows (BlackBox)
echo ======================================================
echo.

:: 1. Проверка Node.js
where node >nul 2>&1
if errorlevel 1 (
  echo [1/5] Node.js не найден. Пробую установить через winget...
  winget install -e --id OpenJS.NodeJS.LTS --accept-source-agreements --accept-package-agreements
  if errorlevel 1 (
    echo Установите Node.js LTS с https://nodejs.org и запустите этот файл снова.
    start https://nodejs.org/en/download
    pause
    exit /b 1
  )
  set "PATH=%ProgramFiles%\nodejs;%PATH%"
)
for /f "delims=" %%v in ('node -v') do echo [1/5] Node.js: %%v OK

:: 2. Проверка FFmpeg
where ffmpeg >nul 2>&1
if errorlevel 1 (
  echo [2/5] Устанавливаю FFmpeg для монтажа Reels...
  winget install -e --id Gyan.FFmpeg --accept-source-agreements --accept-package-agreements >nul 2>&1
) else (
  echo [2/5] FFmpeg найден.
)

:: 3. Скачивание защищённого BlackBox-дистрибутива
echo [3/5] Скачиваю защищённый контейнер BlogStudioAI.bbx...
curl.exe -fL "%DOWNLOAD_URL%" -o "%TMP_ZIP%"
if errorlevel 1 (
  echo ОШИБКА: не удалось скачать дистрибутив с %DOWNLOAD_URL%
  pause
  exit /b 1
)

if exist "%INSTALL_DIR%" rmdir /s /q "%INSTALL_DIR%"
mkdir "%INSTALL_ROOT%" >nul 2>&1
powershell -NoProfile -Command "Expand-Archive -Path '%TMP_ZIP%' -DestinationPath '%INSTALL_ROOT%' -Force"
del /f /q "%TMP_ZIP%" >nul 2>&1

:: 4. Проверка Ed25519 подписи и установка Electron
echo [4/5] Проверяю криптографическую подпись Ed25519...
cd /d "%INSTALL_DIR%"
node launcher.js --verify-only
if errorlevel 1 (
  echo ОШИБКА: подпись контейнера недействительна! Установка остановлена.
  pause
  exit /b 1
)

echo [5/5] Устанавливаю зависимости (Electron)...
call npm install --no-audit --no-fund

echo.
echo Выберите движок ИИ (можно сменить позже в настройках):
echo   1) Установить бесплатный локальный FreeLLMAPI (рекомендуется)
echo   2) Введу свой API-ключ / OpenCode в настройках программы
set /p AI_CHOICE="Ваш выбор [1/2]: "
if "%AI_CHOICE%"=="1" (
  where git >nul 2>&1
  if not errorlevel 1 (
    echo Устанавливаю локальный FreeLLMAPI в %USERPROFILE%\freellmapi...
    if not exist "%USERPROFILE%\freellmapi\.git" git clone --depth 1 https://github.com/tashfeenahmed/freellmapi.git "%USERPROFILE%\freellmapi"
    if exist "%USERPROFILE%\freellmapi" (
      pushd "%USERPROFILE%\freellmapi"
      call npm install --workspace=shared --workspace=server --no-audit --no-fund
      call npm run build:server
      popd
      start /B "" cmd /c "cd /d %USERPROFILE%\freellmapi\server && node dist\index.js >nul 2>&1"
      timeout /t 2 /nobreak >nul
    )
  ) else (
    echo Git не найден — пропуск автоустановки FreeLLMAPI (можно выбрать Свой API в настройках).
  )
)

:: Создаём тихий VBS-лаунчер (без чёрного окна консоли!) и ярлык Aether AI Studio.lnk на Рабочем столе
(
  echo Set sh = CreateObject^("WScript.Shell"^)
  echo sh.CurrentDirectory = "%INSTALL_DIR%"
  echo If CreateObject^("Scripting.FileSystemObject"^).FileExists^("%USERPROFILE%\freellmapi\server\dist\index.js"^) Then
  echo   sh.Run "cmd /c netstat -ano | findstr "":3001 "" >nul || (cd /d ""%USERPROFILE%\freellmapi\server"" && node dist\index.js)", 0, False
  echo End If
  echo sh.Run """%INSTALL_DIR%\node_modules\electron\dist\electron.exe"" .", 0, False
) > "%INSTALL_DIR%\Launch-Silent.vbs"

powershell -NoProfile -Command "$s=(New-Object -ComObject WScript.Shell).CreateShortcut(([Environment]::GetFolderPath('Desktop')+'\Aether AI Studio.lnk')); $s.TargetPath='wscript.exe'; $s.Arguments='\"%INSTALL_DIR%\Launch-Silent.vbs\"'; $s.WorkingDirectory='%INSTALL_DIR%'; $s.IconLocation='%INSTALL_DIR%\node_modules\electron\dist\electron.exe,0'; $s.Save()"

echo.
echo ✅ Установка завершена! Ярлык создан на Рабочем столе: Aether AI Studio (запускается без консоли)
echo Запускаю Aether AI Studio...
start "" wscript.exe "%INSTALL_DIR%\Launch-Silent.vbs"
