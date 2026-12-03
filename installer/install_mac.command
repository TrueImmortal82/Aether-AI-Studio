#!/bin/bash
set -e

# ==============================================================
#  ✦ Aether AI Studio (BlackBox) — 1-клик установщик для macOS
# ==============================================================
DOWNLOAD_URL="${BLOGSTUDIO_URL:-https://github.com/TrueImmortal82/Aether-AI-Studio/releases/latest/download/AetherAIStudio_BlackBox.zip}"
INSTALL_DIR="$HOME/Applications/AetherAIStudio"
APP_DIR="$INSTALL_DIR/BlogStudioAI"

clear 2>/dev/null || true
echo ""
echo "================================================================"
echo "  ✦ AETHER AI STUDIO — Автоматическая установка (macOS)"
echo "================================================================"
echo ""

# Шаг 1/6 — Node.js
echo "[Шаг 1/6] Проверка среды Node.js..."
export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"
if ! command -v node >/dev/null 2>&1; then
  echo "          Node.js не найден — устанавливаю через Homebrew..."
  if command -v brew >/dev/null 2>&1; then
    brew install node
  else
    echo "⚠️ Установите Node.js LTS с https://nodejs.org и запустите установщик снова."
    open "https://nodejs.org/en/download" || true
    exit 1
  fi
fi
echo "          ✓ Node.js $(node -v) готов."
echo ""

# Шаг 2/6 — FFmpeg
echo "[Шаг 2/6] Проверка FFmpeg (для монтажа Reels)..."
if ! command -v ffmpeg >/dev/null 2>&1 && command -v brew >/dev/null 2>&1; then
  echo "          Устанавливаю FFmpeg..."
  brew install ffmpeg || true
fi
echo "          ✓ FFmpeg проверен."
echo ""

# Шаг 3/6 — Скачивание защищённого BlackBox-контейнера с живым прогресс-баром
echo "[Шаг 3/6] Скачивание защищённого контейнера Aether AI Studio..."
echo "          Источник: GitHub Releases (AetherAIStudio_BlackBox.zip)"
TMP_ZIP="$(mktemp -t aether_dist).zip"
curl -fL --progress-bar "$DOWNLOAD_URL" -o "$TMP_ZIP"
echo "          ✓ Архив успешно скачан."
echo ""

# Шаг 4/6 — Распаковка и криптографическая проверка Ed25519
echo "[Шаг 4/6] Распаковка и проверка цифровой подписи Ed25519..."
rm -rf "$INSTALL_DIR"
mkdir -p "$INSTALL_DIR"
unzip -q "$TMP_ZIP" -d "$INSTALL_DIR"
rm -f "$TMP_ZIP"
cd "$APP_DIR"
node launcher.js --verify-only
echo "          ✓ Подлинность контейнера подтверждена (Ed25519)."
echo ""

# Шаг 5/6 — Установка Electron
echo "[Шаг 5/6] Скачивание и настройка движка приложения (~110 МБ, 20–40 сек)..."
npm install --no-audit --no-fund --progress=true
if [ ! -d "$APP_DIR/node_modules/electron/dist/Electron.app" ]; then
  echo "          Докачиваю бинарник Electron (обход npm allowScripts)..."
  (cd "$APP_DIR/node_modules/electron" && node install.js)
fi
echo "          ✓ Движок приложения установлен."
echo ""

# Шаг 6/6 — Создание macOS .app бандла на Рабочем столе (без окна Терминала!) и мгновенный запуск
echo "[Шаг 6/6] Создание приложения Aether AI Studio.app на Рабочем столе..."
APP_BUNDLE="$HOME/Desktop/Aether AI Studio.app"
rm -rf "$APP_BUNDLE"
mkdir -p "$APP_BUNDLE/Contents/MacOS"
cat > "$APP_BUNDLE/Contents/Info.plist" << 'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleName</key><string>Aether AI Studio</string>
  <key>CFBundleDisplayName</key><string>Aether AI Studio</string>
  <key>CFBundleIdentifier</key><string>studio.aether.ai</string>
  <key>CFBundleVersion</key><string>1.0.0</string>
  <key>CFBundleExecutable</key><string>AetherAIStudio</string>
  <key>LSUIElement</key><false/>
</dict></plist>
PLIST
cat > "$APP_BUNDLE/Contents/MacOS/AetherAIStudio" << EOF
#!/bin/bash
export PATH="/opt/homebrew/bin:/usr/local/bin:\$PATH"
if [ -f "$HOME/freellmapi/server/dist/index.js" ]; then
  if ! lsof -i :3001 >/dev/null 2>&1; then
    (cd "$HOME/freellmapi/server" && nohup node dist/index.js >/tmp/freellmapi.log 2>&1 &)
    sleep 1
  fi
fi
cd "$APP_DIR"
exec "$APP_DIR/node_modules/.bin/electron" . >/tmp/aether-studio.log 2>&1
EOF
chmod +x "$APP_BUNDLE/Contents/MacOS/AetherAIStudio"

echo ""
echo "================================================================"
echo "  ✅ УСТАНОВКА ЗАВЕРШЕНА! Приложение на Рабочем столе."
echo "  🚀 Запускаю Aether AI Studio..."
echo "================================================================"
open "$APP_BUNDLE"
