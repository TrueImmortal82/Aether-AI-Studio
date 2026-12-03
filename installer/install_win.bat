@echo off
chcp 65001 >nul
color 0B
title ✦ Aether AI Studio — Установщик (BlackBox)

set "DOWNLOAD_URL=https://github.com/TrueImmortal82/Aether-AI-Studio/releases/latest/download/AetherAIStudio_BlackBox.zip"
set "INSTALL_ROOT=%LOCALAPPDATA%\AetherAIStudio"
set "INSTALL_DIR=%INSTALL_ROOT%\BlogStudioAI"
set "TMP_ZIP=%TEMP%\AetherAIStudio_BlackBox.zip"

cls
echo.
echo  ================================================================
echo    ✦ AETHER AI STUDIO — Автоматическая установка (Windows)
echo  ================================================================
echo.

:: Шаг 1/6 — Node.js
echo  [Шаг 1/6] Проверка среды Node.js...
where node >nul 2>&1
if errorlevel 1 (
  echo            Node.js не найден — скачиваю и устанавливаю Node.js LTS...
  winget install -e --id OpenJS.NodeJS.LTS --accept-source-agreements --accept-package-agreements
  if errorlevel 1 (
    color 0C
    echo  [ОШИБКА] Не удалось поставить Node.js автоматически.
    echo           Откроется сайт nodejs.org — установите LTS и запустите файл снова.
    start https://nodejs.org/en/download
    pause
    exit /b 1
  )
  set "PATH=%ProgramFiles%\nodejs;%PATH%"
)
for /f "delims=" %%v in ('node -v') do echo            ✓ Node.js %%v готов.
echo.

:: Шаг 2/6 — FFmpeg
echo  [Шаг 2/6] Проверка FFmpeg (для монтажа Reels)...
where ffmpeg >nul 2>&1
if errorlevel 1 (
  echo            Устанавливаю FFmpeg в фоне...
  winget install -e --id Gyan.FFmpeg --accept-source-agreements --accept-package-agreements >nul 2>&1
  echo            ✓ FFmpeg установлен.
) else (
  echo            ✓ FFmpeg уже установлен.
)
echo.

:: Шаг 3/6 — Скачивание защищённого BlackBox-контейнера с прогресс-баром
echo  [Шаг 3/6] Скачивание защищённого контейнера Aether AI Studio...
echo            Источник: GitHub Releases (AetherAIStudio_BlackBox.zip)
echo.
curl.exe -fL --progress-bar "%DOWNLOAD_URL%" -o "%TMP_ZIP%"
if errorlevel 1 (
  color 0C
  echo.
  echo  [ОШИБКА] Не удалось скачать дистрибутив. Проверьте интернет-соединение.
  pause
  exit /b 1
)
echo            ✓ Архив успешно скачан.
echo.

:: Шаг 4/6 — Распаковка и криптографическая проверка Ed25519
echo  [Шаг 4/6] Распаковка и проверка цифровой подписи Ed25519...
if exist "%INSTALL_DIR%" rmdir /s /q "%INSTALL_DIR%"
mkdir "%INSTALL_ROOT%" >nul 2>&1
powershell -NoProfile -Command "Expand-Archive -Path '%TMP_ZIP%' -DestinationPath '%INSTALL_ROOT%' -Force"
del /f /q "%TMP_ZIP%" >nul 2>&1
cd /d "%INSTALL_DIR%"
node launcher.js --verify-only
if errorlevel 1 (
  color 0C
  echo  [ОШИБКА] Подпись контейнера повреждена! Установка прервана.
  pause
  exit /b 1
)
echo            ✓ Подлинность контейнера подтверждена (Ed25519).
echo.

:: Шаг 5/6 — Скачивание движка Electron
echo  [Шаг 5/6] Скачивание и настройка движка приложения (~110 МБ, 20–40 сек)...
call npm install --no-audit --no-fund --progress=true
if errorlevel 1 (
  color 0C
  echo  [ОШИБКА] Ошибка при установке Electron.
  pause
  exit /b 1
)
echo            ✓ Движок приложения установлен.
echo.

:: Шаг 6/6 — Создание тихого ярлыка (без чёрной консоли) и автозапуск
echo  [Шаг 6/6] Создание ярлыка на Рабочем столе и запуск Aether AI Studio...
(
  echo Set sh = CreateObject^("WScript.Shell"^)
  echo sh.CurrentDirectory = "%INSTALL_DIR%"
  echo If CreateObject^("Scripting.FileSystemObject"^).FileExists^("%USERPROFILE%\freellmapi\server\dist\index.js"^) Then
  echo   sh.Run "cmd /c netstat -ano | findstr "":3001 "" >nul || (cd /d ""%USERPROFILE%\freellmapi\server"" && node dist\index.js)", 0, False
  echo End If
  echo sh.Run """%INSTALL_DIR%\node_modules\electron\dist\electron.exe"" .", 0, False
) > "%INSTALL_DIR%\Launch-Silent.vbs"

powershell -NoProfile -Command "$s=(New-Object -ComObject WScript.Shell).CreateShortcut(([Environment]::GetFolderPath('Desktop')+'\Aether AI Studio.lnk')); $s.TargetPath='wscript.exe'; $s.Arguments='\"%INSTALL_DIR%\Launch-Silent.vbs\"'; $s.WorkingDirectory='%INSTALL_DIR%'; $s.IconLocation='%INSTALL_DIR%\node_modules\electron\dist\electron.exe,0'; $s.Save()"

color 0A
echo.
echo  ================================================================
echo    ✅ УСТАНОВКА ЗАВЕРШЕНА! Ярлык создан на Рабочем столе.
echo    🚀 Запускаю Aether AI Studio...
echo  ================================================================
start "" wscript.exe "%INSTALL_DIR%\Launch-Silent.vbs"
timeout /t 2 /nobreak >nul
exit /b 0
