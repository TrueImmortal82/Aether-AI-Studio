#!/bin/bash
set -e

# ==============================================================
#  Блог-Студия ИИ (BlackBox) — 1-клик установщик для macOS
# ==============================================================
DOWNLOAD_URL="${BLOGSTUDIO_URL:-https://github.com/TrueImmortal82/Aether-AI-Studio/releases/latest/download/AetherAIStudio_BlackBox.zip}"
INSTALL_DIR="$HOME/Applications/BlogStudioAI"

echo ""
echo "======================================================"
echo "  ✦ AETHER AI STUDIO — Установщик для macOS (BlackBox)"
echo "======================================================"
echo ""

# 1. Проверка Node.js
if ! command -v node >/dev/null 2>&1; then
  echo "[1/5] Node.js не найден. Пробую установить через Homebrew..."
  if command -v brew >/dev/null 2>&1; then
    brew install node
  else
    echo "Установите Node.js LTS с https://nodejs.org и запустите этот скрипт снова."
    open "https://nodejs.org/en/download" || true
    exit 1
  fi
fi
echo "[1/5] Node.js: $(node -v) OK"

# 2. Проверка FFmpeg (для Reels)
if ! command -v ffmpeg >/dev/null 2>&1 && command -v brew >/dev/null 2>&1; then
  echo "[2/5] Устанавливаю FFmpeg для монтажа Reels..."
  brew install ffmpeg || true
else
  echo "[2/5] FFmpeg проверен."
fi

# 3. Скачивание защищённого BlackBox-дистрибутива
echo "[3/5] Скачиваю защищённый контейнер BlogStudioAI.bbx..."
TMP_ZIP="$(mktemp -t bsai_dist).zip"
curl -fL --progress-bar "$DOWNLOAD_URL" -o "$TMP_ZIP"

mkdir -p "$HOME/Applications"
rm -rf "$INSTALL_DIR"
unzip -q "$TMP_ZIP" -d "$HOME/Applications"
rm -f "$TMP_ZIP"

# 4. Проверка Ed25519 подписи контейнера и установка Electron
echo "[4/5] Проверяю криптографическую подпись Ed25519..."
cd "$INSTALL_DIR"
node launcher.js --verify-only

echo "[5/5] Устанавливаю зависимости (Electron)..."
npm install --no-audit --no-fund

# Выбор режима ИИ
echo ""
echo "Выберите движок ИИ (можно сменить позже в настройках ⚙️):"
echo "  1) Установить бесплатный локальный FreeLLMAPI (рекомендуется)"
echo "  2) Я введу свой API-ключ (OpenRouter / DeepSeek / OpenAI) в программе"
echo "  3) Пропустить сейчас"
read -r -p "Ваш выбор [1/2/3]: " AI_CHOICE

if [ "$AI_CHOICE" = "1" ]; then
  echo "Устанавливаю локальный FreeLLMAPI Router в ~/freellmapi..."
  if [ ! -d "$HOME/freellmapi/.git" ]; then
    git clone --depth 1 https://github.com/tashfeenahmed/freellmapi.git "$HOME/freellmapi" || true
  fi
  if [ -d "$HOME/freellmapi" ]; then
    (cd "$HOME/freellmapi" && npm install --workspace=shared --workspace=server --no-audit --no-fund && npm run build:server) || true
    echo "FreeLLMAPI установлен! Запускаю в фоне на 127.0.0.1:3001..."
    (cd "$HOME/freellmapi/server" && nohup node dist/index.js >/tmp/freellmapi.log 2>&1 &)
    sleep 2
  fi
fi

# Создаём настоящий macOS .app бандл на Рабочем столе (запуск без окна Терминала!)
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
cd "$INSTALL_DIR"
exec "$INSTALL_DIR/node_modules/.bin/electron" . >/tmp/aether-studio.log 2>&1
EOF
chmod +x "$APP_BUNDLE/Contents/MacOS/AetherAIStudio"

echo ""
echo "✅ Установка завершена! Приложение создано на Рабочем столе: Aether AI Studio.app (без окна Терминала)"
echo "Запускаю Aether AI Studio..."
open "$APP_BUNDLE"
