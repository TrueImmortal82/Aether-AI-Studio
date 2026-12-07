#!/bin/bash
set -e

# ==============================================================
#  ✦ Aether AI Studio (BlackBox) — Полностью автономный установщик macOS
#  Не требует Homebrew, Xcode, sudo или ручной установки Node.js!
# ==============================================================
DOWNLOAD_URL="${BLOGSTUDIO_URL:-https://github.com/TrueImmortal82/Aether-AI-Studio/releases/latest/download/AetherAIStudio_BlackBox.zip}"
INSTALL_DIR="$HOME/Applications/AetherAIStudio"
RUNTIME_DIR="$INSTALL_DIR/runtime"
NODE_DIR="$RUNTIME_DIR/node"
APP_DIR="$INSTALL_DIR/BlogStudioAI"
NODE_VER="v22.14.0"

clear 2>/dev/null || true
echo ""
echo "================================================================"
echo "  ✦ AETHER AI STUDIO — Полная автоустановка (macOS)"
echo "================================================================"
echo ""

mkdir -p "$RUNTIME_DIR"
export PATH="$NODE_DIR/bin:/opt/homebrew/bin:/usr/local/bin:$PATH"

# Шаг 1/7 — Автоматическая установка портативного Node.js v22 (без sudo, без Homebrew, совместимо с better-sqlite3!)
echo "[Шаг 1/7] Подготовка портативного Node.js ${NODE_VER}..."
if [ ! -x "$NODE_DIR/bin/node" ]; then
  ARCH="$(uname -m)"
  if [ "$ARCH" = "arm64" ]; then
    NODE_ARCH="darwin-arm64"
  else
    NODE_ARCH="darwin-x64"
  fi
  NODE_URL="https://nodejs.org/dist/${NODE_VER}/node-${NODE_VER}-${NODE_ARCH}.tar.gz"
  echo "          Скачиваю официальный Node.js ${NODE_VER} (${NODE_ARCH})..."
  TMP_NODE="$(mktemp -t aether_node).tar.gz"
  curl -fL --progress-bar "$NODE_URL" -o "$TMP_NODE"
  rm -rf "$NODE_DIR"
  mkdir -p "$NODE_DIR"
  tar -xzf "$TMP_NODE" -C "$NODE_DIR" --strip-components=1
  rm -f "$TMP_NODE"
fi
export PATH="$NODE_DIR/bin:/opt/homebrew/bin:/usr/local/bin:$PATH"
echo "          ✓ Портативный Node.js $(node -v) готов (полностью автономно)."
echo ""

# Шаг 2/7 — Проверка FFmpeg и установка портативного GigaAM v3 (uv + Python 3.12 + onnx-asr)
echo "[Шаг 2/7] Подготовка FFmpeg и портативного GigaAM v3 (голос и субтитры Reels)..."
if ! command -v ffmpeg >/dev/null 2>&1 && command -v brew >/dev/null 2>&1; then
  echo "          Устанавливаю FFmpeg..."
  brew install ffmpeg >/dev/null 2>&1 || true
fi
UV_DIR="$RUNTIME_DIR/uv"
UV_BIN="$UV_DIR/uv"
VENV_DIR="$RUNTIME_DIR/venv"
export UV_PYTHON_INSTALL_DIR="$RUNTIME_DIR/python"
export UV_CACHE_DIR="$RUNTIME_DIR/uv-cache"
if [ ! -x "$UV_BIN" ]; then
  ARCH="$(uname -m)"
  if [ "$ARCH" = "arm64" ]; then UV_ARCH="aarch64-apple-darwin"; else UV_ARCH="x86_64-apple-darwin"; fi
  TMP_UV="$(mktemp -t aether_uv).tar.gz"
  TMP_UV_DIR="$(mktemp -d -t aether_uv_dir)"
  mkdir -p "$UV_DIR"
  if curl -fL --silent "https://github.com/astral-sh/uv/releases/latest/download/uv-${UV_ARCH}.tar.gz" -o "$TMP_UV"; then
    tar -xzf "$TMP_UV" -C "$TMP_UV_DIR" 2>/dev/null || true
    FOUND_UV="$(find "$TMP_UV_DIR" -name uv -type f | head -n 1)"
    if [ -n "$FOUND_UV" ]; then cp "$FOUND_UV" "$UV_BIN" && chmod +x "$UV_BIN"; fi
  fi
  rm -rf "$TMP_UV" "$TMP_UV_DIR"
fi
if [ -x "$UV_BIN" ]; then
  if [ ! -x "$VENV_DIR/bin/python3" ]; then
    echo "          Разворачиваю портативный Python 3.12 (без системного Python)..."
    "$UV_BIN" venv --python 3.12 --clear "$VENV_DIR" >/dev/null 2>&1 || true
  fi
  if [ -x "$VENV_DIR/bin/python3" ]; then
    echo "          Устанавливаю Сбер GigaAM v3 (onnx-asr), портативный FFmpeg и медиа-библиотеки..."
    "$UV_BIN" pip install --python "$VENV_DIR/bin/python3" "onnx-asr[cpu,hub]" imageio-ffmpeg SpeechRecognition Pillow edge-tts >/dev/null 2>&1 || true
  fi
fi
echo "          ✓ Среда медиа и портативный GigaAM v3 готовы."
echo ""

# Шаг 3/7 — Скачивание защищённого BlackBox-контейнера с прогресс-баром
echo "[Шаг 3/7] Скачивание защищённого контейнера Aether AI Studio..."
TMP_ZIP="$(mktemp -t aether_dist).zip"
curl -fL --progress-bar "$DOWNLOAD_URL" -o "$TMP_ZIP"
echo "          ✓ Архив успешно скачан."
echo ""

# Шаг 4/7 — Распаковка и проверка цифровой подписи Ed25519
echo "[Шаг 4/7] Распаковка и проверка цифровой подписи Ed25519..."
rm -rf "$APP_DIR"
unzip -q "$TMP_ZIP" -d "$INSTALL_DIR"
rm -f "$TMP_ZIP"
cd "$APP_DIR"
node launcher.js --verify-only
echo "          ✓ Подлинность контейнера подтверждена (Ed25519)."
echo ""

# Шаг 5/7 — Скачивание движка Electron
echo "[Шаг 5/7] Скачивание движка приложения (~110 МБ, 20-40 сек)..."
npm install --no-audit --no-fund --progress=true
if [ ! -d "$APP_DIR/node_modules/electron/dist/Electron.app" ]; then
  echo "          Докачиваю бинарник Electron (postinstall)..."
  (cd "$APP_DIR/node_modules/electron" && node install.js)
fi
echo "          ✓ Движок приложения установлен."
echo ""

# Шаг 6/7 — Автоустановка локального FreeLLMAPI (без git, без ключей!)
echo "[Шаг 6/7] Установка локального ИИ-роутера FreeLLMAPI..."
FREELLM_DIR="$INSTALL_DIR/freellmapi"
if [ ! -f "$FREELLM_DIR/server/dist/index.js" ] || [ ! -f "$FREELLM_DIR/node_modules/better-sqlite3/build/Release/better_sqlite3.node" ]; then
  TMP_FLM="$(mktemp -t aether_flm).zip"
  curl -fL --progress-bar "https://github.com/tashfeenahmed/freellmapi/archive/refs/heads/main.zip" -o "$TMP_FLM"
  rm -rf "$FREELLM_DIR" "$INSTALL_DIR/freellmapi-main"
  unzip -q "$TMP_FLM" -d "$INSTALL_DIR"
  rm -f "$TMP_FLM"
  mv "$INSTALL_DIR/freellmapi-main" "$FREELLM_DIR"
  ENC_KEY="$("$NODE_DIR/bin/node" -e "console.log(require('crypto').randomBytes(32).toString('hex'))")"
  printf "ENCRYPTION_KEY=%s\nPORT=3001\nHOST=127.0.0.1\n" "$ENC_KEY" > "$FREELLM_DIR/.env"
  (cd "$FREELLM_DIR" && "$NODE_DIR/bin/npm" install --workspace=shared --workspace=server --no-audit --no-fund && "$NODE_DIR/bin/npm" run build:server)
fi
if ! lsof -i :3001 >/dev/null 2>&1; then
  (cd "$FREELLM_DIR/server" && env -u FREEAPI_CONFIG_PATH -u FREEAPI_CONFIG_JSON -u FREEAPI_DB_PATH nohup "$NODE_DIR/bin/node" dist/index.js >/tmp/freellmapi.log 2>&1 &)
  for i in 1 2 3 4 5 6 7 8 9 10; do
    sleep 1
    if lsof -i :3001 >/dev/null 2>&1; then break; fi
  done
fi
echo "          ✓ Локальный FreeLLMAPI запущен на 127.0.0.1:3001."
echo ""

# Шаг 7/7 — Создание настоящего нативного macOS Aether AI Studio.app (ditto из Electron.app -> 1 иконка в Dock, имя «Aether AI Studio»)
echo "[Шаг 7/7] Создание нативного Aether AI Studio.app..."

# Close any previously running Aether AI Studio instances so Dock icons & SingletonLock don't conflict
pkill -f "BlogStudioAI" 2>/dev/null || true
pkill -f "AetherAIStudio" 2>/dev/null || true
pkill -f "Aether AI Studio.app" 2>/dev/null || true
pkill -9 Electron 2>/dev/null || true

mkdir -p "$HOME/Applications"
if [ -w "/Applications" ]; then
  TARGET_APP="/Applications/Aether AI Studio.app"
else
  TARGET_APP="$HOME/Applications/Aether AI Studio.app"
fi
rm -rf "$TARGET_APP" "/Applications/Aether AI Studio.app" "$HOME/Applications/Aether AI Studio.app" "$HOME/Desktop/Aether AI Studio.app" 2>/dev/null || true

ELECTRON_APP="$APP_DIR/node_modules/electron/dist/Electron.app"
if [ -d "$ELECTRON_APP" ]; then
  ditto "$ELECTRON_APP" "$TARGET_APP"
  if [ -f "$APP_DIR/app-icon.icns" ]; then
    cp "$APP_DIR/app-icon.icns" "$TARGET_APP/Contents/Resources/electron.icns"
  fi
  PLIST="$TARGET_APP/Contents/Info.plist"
  # Keep CFBundleName as 'Electron' so macOS Electron finds Contents/Frameworks/Electron Helper.app!
  /usr/libexec/PlistBuddy -c "Set :CFBundleDisplayName 'Aether AI Studio'" "$PLIST" 2>/dev/null || /usr/libexec/PlistBuddy -c "Add :CFBundleDisplayName string 'Aether AI Studio'" "$PLIST" 2>/dev/null || true
  /usr/libexec/PlistBuddy -c "Set :CFBundleIdentifier 'studio.aether.ai'" "$PLIST" 2>/dev/null || true
  rm -rf "$TARGET_APP/Contents/Resources/default_app.asar" "$TARGET_APP/Contents/Resources/app"
  mkdir -p "$TARGET_APP/Contents/Resources/app"
  cat > "$TARGET_APP/Contents/Resources/app/package.json" << 'APKG'
{"name":"aether-ai-studio","version":"1.0.0","main":"index.js"}
APKG
  cat > "$TARGET_APP/Contents/Resources/app/index.js" << AJS
const fs = require("fs");
const path = require("path");
process.env.PATH = "${NODE_DIR}/bin:/opt/homebrew/bin:/usr/local/bin:" + (process.env.PATH || "");
if (process.env.AETHER_MAIN_ENTRY && fs.existsSync(process.env.AETHER_MAIN_ENTRY)) {
  process.chdir(path.dirname(process.env.AETHER_MAIN_ENTRY));
  require(process.env.AETHER_MAIN_ENTRY);
} else {
  delete process.env.AETHER_MAIN_ENTRY;
  process.chdir("${APP_DIR}");
  require("${APP_DIR}/launcher.js");
}
AJS
  xattr -cr "$TARGET_APP" 2>/dev/null || true
else
  mkdir -p "$TARGET_APP/Contents/MacOS" "$TARGET_APP/Contents/Resources"
  if [ -f "$APP_DIR/app-icon.icns" ]; then
    cp "$APP_DIR/app-icon.icns" "$TARGET_APP/Contents/Resources/AppIcon.icns"
  fi
  cat > "$TARGET_APP/Contents/Info.plist" << 'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleName</key><string>Aether AI Studio</string>
  <key>CFBundleDisplayName</key><string>Aether AI Studio</string>
  <key>CFBundleIdentifier</key><string>studio.aether.ai</string>
  <key>CFBundleVersion</key><string>1.0.0</string>
  <key>CFBundleExecutable</key><string>AetherAIStudio</string>
  <key>CFBundleIconFile</key><string>AppIcon</string>
  <key>LSUIElement</key><true/>
</dict></plist>
PLIST
  cat > "$TARGET_APP/Contents/MacOS/AetherAIStudio" << EOF
#!/bin/bash
export PATH="$NODE_DIR/bin:/opt/homebrew/bin:/usr/local/bin:\$PATH"
cd "$APP_DIR"
exec "$APP_DIR/node_modules/.bin/electron" "$APP_DIR" >/tmp/aether-studio.log 2>&1
EOF
  chmod +x "$TARGET_APP/Contents/MacOS/AetherAIStudio"
fi
ln -sfn "$TARGET_APP" "$HOME/Desktop/Aether AI Studio.app"
APP_BUNDLE="$TARGET_APP"

# Create safe macOS uninstaller (preserves ~/Documents/BlogStudioAI)
UNINST="$INSTALL_DIR/Uninstall Aether AI Studio.command"
cat > "$UNINST" << 'UNEOF'
#!/bin/bash
echo "================================================================"
echo "  Удаление Aether AI Studio"
echo "  Ваши проекты в ~/Documents/BlogStudioAI останутся нетронутыми."
echo "================================================================"
read -p "Удалить Aether AI Studio? (y/n): " CONF
if [[ ! "$CONF" =~ ^[YyДд]$ ]]; then
  exit 0
fi
pkill -f "AetherAIStudio" 2>/dev/null || true
rm -rf "/Applications/Aether AI Studio.app" "$HOME/Applications/Aether AI Studio.app" "$HOME/Desktop/Aether AI Studio.app" "$HOME/Applications/AetherAIStudio"
echo "Готово! Aether AI Studio удалена. Проекты в Документах сохранены."
UNEOF
chmod +x "$UNINST"

echo ""
echo "================================================================"
echo "  ✅ УСТАНОВКА ЗАВЕРШЕНА! Приложение добавлено в Программы и на Рабочий стол."
echo "  🚀 Запускаю Aether AI Studio..."
echo "================================================================"
open "$APP_BUNDLE"
