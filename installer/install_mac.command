#!/bin/bash
set -e

# ==============================================================
#  ✦ Aether AI Studio — Нативный установщик macOS (.dmg) + FreeLLMAPI
#  Работает на Apple Silicon (M1–M4) и Intel Mac без Homebrew и sudo
# ==============================================================
clear 2>/dev/null || true
echo ""
echo "================================================================"
echo "  ✦ AETHER AI STUDIO — Установка нативного приложения + FreeLLM"
echo "================================================================"
echo ""

INSTALL_DIR="$HOME/Applications/AetherAIStudio"
RUNTIME_DIR="$INSTALL_DIR/runtime"
NODE_DIR="$RUNTIME_DIR/node"
FLM_DIR="$INSTALL_DIR/freellmapi"
NODE_VER="v22.14.0"

ARCH="$(uname -m)"
if [ "$ARCH" = "arm64" ]; then
  DMG_ARCH="arm64"
  NODE_ARCH="darwin-arm64"
  echo "[1/5] Обнаружен Apple Silicon (M1/M2/M3/M4) -> arm64"
else
  DMG_ARCH="x64"
  NODE_ARCH="darwin-x64"
  echo "[1/5] Обнаружен Intel Mac -> x64"
fi

# Шаг 2/5 — Портативный Node.js v22 + FreeLLMAPI (установка или обновление каталога моделей)
echo "[2/5] Проверка и установка FreeLLMAPI (бесплатные ИИ-модели)..."
mkdir -p "$RUNTIME_DIR"
if [ ! -x "$NODE_DIR/bin/node" ]; then
  echo "      Скачиваю портативный Node.js ${NODE_VER}..."
  TMP_NODE="/tmp/aether_node_${NODE_ARCH}.tar.gz"
  curl -fL --progress-bar "https://nodejs.org/dist/${NODE_VER}/node-${NODE_VER}-${NODE_ARCH}.tar.gz" -o "$TMP_NODE"
  rm -rf "$NODE_DIR" && mkdir -p "$NODE_DIR"
  tar -xzf "$TMP_NODE" -C "$NODE_DIR" --strip-components=1
  rm -f "$TMP_NODE"
fi
export PATH="$NODE_DIR/bin:/opt/homebrew/bin:/usr/local/bin:$PATH"

if [ ! -f "$FLM_DIR/server/dist/index.js" ]; then
  echo "      Устанавливаю FreeLLMAPI..."
  TMP_FLM="/tmp/freellmapi_main.tar.gz"
  curl -fL --progress-bar "https://github.com/tashfeenahmed/freellmapi/archive/refs/heads/main.tar.gz" -o "$TMP_FLM"
  rm -rf "$FLM_DIR" && mkdir -p "$FLM_DIR"
  tar -xzf "$TMP_FLM" -C "$FLM_DIR" --strip-components=1
  rm -f "$TMP_FLM"
  (cd "$FLM_DIR/server" && npm install --no-audit --no-fund >/dev/null 2>&1 && npm run build >/dev/null 2>&1) || true
elif command -v git >/dev/null 2>&1 && [ -d "$FLM_DIR/.git" ]; then
  echo "      Обновляю FreeLLMAPI..."
  (cd "$FLM_DIR" && git pull --ff-only >/dev/null 2>&1 && cd server && npm install --no-audit --no-fund >/dev/null 2>&1 && npm run build >/dev/null 2>&1) || true
fi

# Перезапуск FreeLLMAPI на порту 3001 с чистым окружением
if [ -f "$FLM_DIR/server/dist/index.js" ]; then
  pkill -f "freellmapi/server/dist/index.js" 2>/dev/null || true
  sleep 1
  mkdir -p "$HOME/Library/Application Support/Aether AI Studio"
  (cd "$FLM_DIR/server" && nohup env -u FREEAPI_CONFIG_PATH -u FREEAPI_CONFIG_JSON -u FREEAPI_DB_PATH "$NODE_DIR/bin/node" "$FLM_DIR/server/dist/index.js" >> "$HOME/Library/Application Support/Aether AI Studio/freellmapi.log" 2>&1 &)
  echo "      ✓ FreeLLMAPI запущен на http://127.0.0.1:3001"
fi

# Шаг 3/5 — Скачивание нативного .dmg
GITHUB_DMG="https://github.com/TrueImmortal82/Aether-AI-Studio/releases/download/v1.0.0/Aether_AI_Studio_mac_${DMG_ARCH}.dmg"
MIRROR_DMG="https://drova.tail2a64dd.ts.net/releases/Aether_AI_Studio_mac_${DMG_ARCH}.dmg"
TMP_DMG="/tmp/aether_ai_studio_${DMG_ARCH}.dmg"
MNT_DIR="/tmp/aether_ai_studio_mnt"

echo "[3/5] Скачиваю Aether_AI_Studio_mac_${DMG_ARCH}.dmg..."
rm -f "$TMP_DMG"
if ! curl -fL --progress-bar --connect-timeout 10 --max-time 180 "$MIRROR_DMG" -o "$TMP_DMG"; then
  echo "      Зеркало недоступно — скачиваю с GitHub..."
  curl -fL --progress-bar --connect-timeout 15 "$GITHUB_DMG" -o "$TMP_DMG"
fi

echo "[4/5] Устанавливаю Aether AI Studio.app в /Applications и свежий контейнер..."
(killall "Aether AI Studio" 2>/dev/null || true)
(killall "Electron" 2>/dev/null || true)
sleep 1
hdiutil detach "$MNT_DIR" 2>/dev/null || true
rm -rf "$MNT_DIR"
hdiutil attach "$TMP_DMG" -nobrowse -mountpoint "$MNT_DIR" >/dev/null

# Сохраняем лицензию при переезде со старой установки
mkdir -p "$HOME/Library/Application Support/Aether AI Studio"
if [ ! -f "$HOME/Library/Application Support/Aether AI Studio/license.json" ]; then
  for OLD_LIC in \
    "$HOME/Library/Application Support/aether-ai-studio/license.json" \
    "$HOME/Library/Application Support/blog-studio-ai-blackbox/license.json" \
    "$HOME/Documents/BlogStudioAI/license.json"; do
    if [ -f "$OLD_LIC" ]; then
      cp "$OLD_LIC" "$HOME/Library/Application Support/Aether AI Studio/license.json"
      break
    fi
  done
fi
rm -f "$HOME/Library/Application Support/Aether AI Studio/BlogStudioAI.bbx"

rm -rf "/Applications/Aether AI Studio.app"
ditto "$MNT_DIR/Aether AI Studio.app" "/Applications/Aether AI Studio.app"

# Сразу подтягиваем актуальный 3.3 МБ BlogStudioAI.bbx (без VPN и без зависаний на обновлении!)
TMP_BBX="/tmp/aether_latest.bbx"
rm -f "$TMP_BBX"
echo "      Загружаю свежую сборку BlogStudioAI.bbx (~3.3 МБ)..."
if ! curl -fsSL --connect-timeout 10 --max-time 45 "https://drova.tail2a64dd.ts.net/releases/BlogStudioAI.bbx" -o "$TMP_BBX"; then
  curl -fsSL --connect-timeout 15 --max-time 60 "https://github.com/TrueImmortal82/Aether-AI-Studio/releases/latest/download/BlogStudioAI.bbx" -o "$TMP_BBX" || true
fi
if [ -f "$TMP_BBX" ] && [ "$(wc -c < "$TMP_BBX" | tr -d ' ')" -gt 500000 ] && [ "$(head -c 6 "$TMP_BBX" 2>/dev/null)" = "BSBBX1" ]; then
  cp "$TMP_BBX" "/Applications/Aether AI Studio.app/Contents/Resources/app/BlogStudioAI.bbx"
  cp "$TMP_BBX" "$HOME/Library/Application Support/Aether AI Studio/BlogStudioAI.bbx"
  echo "      ✓ Актуальная сборка BlogStudioAI.bbx установлена!"
fi
rm -f "$TMP_BBX"
# Подтягиваем свежую иконку AILI Studio в бандл .app
TMP_ICNS="/tmp/aili_icon.icns"
rm -f "$TMP_ICNS"
if ! curl -fsSL --connect-timeout 6 --max-time 20 "https://drova.tail2a64dd.ts.net/releases/app-icon.icns" -o "$TMP_ICNS"; then
  curl -fsSL --connect-timeout 8 --max-time 25 "https://github.com/TrueImmortal82/Aether-AI-Studio/releases/latest/download/app-icon.icns" -o "$TMP_ICNS" || true
fi
if [ -f "$TMP_ICNS" ] && [ "$(wc -c < "$TMP_ICNS" | tr -d ' ')" -gt 10000 ]; then
  cp "$TMP_ICNS" "/Applications/Aether AI Studio.app/Contents/Resources/electron.icns" 2>/dev/null || true
  cp "$TMP_ICNS" "/Applications/Aether AI Studio.app/Contents/Resources/app-icon.icns" 2>/dev/null || true
fi
rm -f "$TMP_ICNS"
touch "/Applications/Aether AI Studio.app" 2>/dev/null || true

xattr -cr "/Applications/Aether AI Studio.app" 2>/dev/null || true
# Чистим старые дубли ярлыка в секции "Недавние" Dock (только если установлен python3 без триггера Xcode CLI)
if xcode-select -p >/dev/null 2>&1; then
  python3 - << 'PY' 2>/dev/null || true
import os, plistlib, subprocess
p = os.path.expanduser("~/Library/Preferences/com.apple.dock.plist")
if os.path.exists(p):
    with open(p, "rb") as f:
        d = plistlib.load(f)
    ra = d.get("recent-apps", [])
    cleaned = [x for x in ra if (x.get("tile-data") or {}).get("file-label") != "Aether AI Studio"]
    if len(cleaned) != len(ra):
        d["recent-apps"] = cleaned
        with open(p, "wb") as f:
            plistlib.dump(d, f)
        subprocess.run(["killall", "Dock"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
PY
fi
hdiutil detach "$MNT_DIR" >/dev/null 2>&1 || true
rm -rf "$MNT_DIR" "$TMP_DMG"

echo "[5/5] Запускаю Aether AI Studio..."
env -u FREEAPI_CONFIG_PATH open "/Applications/Aether AI Studio.app"

echo ""
echo "================================================================"
echo "  ✓ ГОТОВО! Aether AI Studio + FreeLLMAPI установлены и запущены."
echo "================================================================"
echo ""
