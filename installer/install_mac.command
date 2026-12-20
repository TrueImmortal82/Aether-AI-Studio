#!/bin/bash
set -e

# ==============================================================
#  ✦ AILI Studio — Нативный установщик macOS (.tar.gz) + FreeLLMAPI
#  Работает на Apple Silicon (M1–M4) и Intel Mac без Homebrew, sudo и hdiutil
# ==============================================================
clear 2>/dev/null || true
echo ""
echo "================================================================"
echo "  ✦ AILI STUDIO — Установка нативного приложения + FreeLLM"
echo "================================================================"
echo ""

INSTALL_DIR="$HOME/Applications/AetherAIStudio"
RUNTIME_DIR="$INSTALL_DIR/runtime"
NODE_DIR="$RUNTIME_DIR/node"
FLM_DIR="$INSTALL_DIR/freellmapi"
NODE_VER="v22.14.0"
APP_DST="/Applications/AILI Studio.app"
OLD_APP="/Applications/Aether AI Studio.app"

ARCH="$(uname -m)"
if [ "$ARCH" = "arm64" ]; then
  PKG_ARCH="arm64"
  NODE_ARCH="darwin-arm64"
  echo "[1/5] Обнаружен Apple Silicon (M1/M2/M3/M4) -> arm64"
else
  PKG_ARCH="x64"
  NODE_ARCH="darwin-x64"
  echo "[1/5] Обнаружен Intel Mac -> x64"
fi

# Шаг 2/5 — Портативный Node.js v22 + FreeLLMAPI
echo "[2/5] Проверка и установка FreeLLMAPI (бесплатные ИИ-модели)..."
mkdir -p "$RUNTIME_DIR"
if [ ! -x "$NODE_DIR/bin/node" ]; then
  echo "      Скачиваю портативный Node.js ${NODE_VER}..."
  TMP_NODE="/tmp/aether_node_${NODE_ARCH}.tar.gz"
  curl -fL --progress-bar --retry 3 "https://nodejs.org/dist/${NODE_VER}/node-${NODE_VER}-${NODE_ARCH}.tar.gz" -o "$TMP_NODE"
  rm -rf "$NODE_DIR" && mkdir -p "$NODE_DIR"
  tar -xzf "$TMP_NODE" -C "$NODE_DIR" --strip-components=1
  rm -f "$TMP_NODE"
fi
export PATH="$NODE_DIR/bin:/opt/homebrew/bin:/usr/local/bin:$PATH"

if [ ! -f "$FLM_DIR/server/dist/index.js" ]; then
  echo "      Устанавливаю FreeLLMAPI..."
  TMP_FLM="/tmp/freellmapi_main.tar.gz"
  curl -fL --progress-bar --retry 3 "https://github.com/tashfeenahmed/freellmapi/archive/refs/heads/main.tar.gz" -o "$TMP_FLM"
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
  mkdir -p "$HOME/Library/Application Support/AILI Studio"
  (cd "$FLM_DIR/server" && nohup env -u FREEAPI_CONFIG_PATH -u FREEAPI_CONFIG_JSON -u FREEAPI_DB_PATH "$NODE_DIR/bin/node" "$FLM_DIR/server/dist/index.js" >> "$HOME/Library/Application Support/AILI Studio/freellmapi.log" 2>&1 &)
  echo "      ✓ FreeLLMAPI запущен на http://127.0.0.1:3001"
fi

# Шаг 3/5 — Скачивание нативного архива AILI Studio (.tar.gz — без проблем hdiutil!)
MIRROR_TGZ="https://drova.tail2a64dd.ts.net/releases/AILI_Studio_mac_${PKG_ARCH}.tar.gz"
GITHUB_TGZ="https://github.com/TrueImmortal82/Aether-AI-Studio/releases/download/v1.0.0/AILI_Studio_mac_${PKG_ARCH}.tar.gz"
TMP_TGZ="/tmp/aili_studio_mac_${PKG_ARCH}.tar.gz"

echo "[3/5] Скачиваю AILI Studio (${PKG_ARCH})..."
rm -f "$TMP_TGZ"
download_tgz() {
  local url="$1"
  curl -fL --progress-bar --connect-timeout 15 --speed-time 30 --speed-limit 10240 --retry 3 --retry-delay 2 -C - "$url" -o "$TMP_TGZ"
}
is_valid_tgz() {
  [ -f "$TMP_TGZ" ] && [ "$(wc -c < "$TMP_TGZ" | tr -d ' ')" -gt 50000000 ] && gzip -t "$TMP_TGZ" >/dev/null 2>&1
}
if ! download_tgz "$MIRROR_TGZ" || ! is_valid_tgz; then
  echo "      Зеркало недоступно или архив неполный — скачиваю с GitHub..."
  rm -f "$TMP_TGZ"
  if ! download_tgz "$GITHUB_TGZ" || ! is_valid_tgz; then
    echo "      ❌ Не удалось скачать архив AILI Studio. Проверьте интернет и запустите установщик ещё раз."
    rm -f "$TMP_TGZ"
    exit 1
  fi
fi

echo "[4/5] Устанавливаю AILI Studio.app в /Applications и свежий контейнер..."
(killall "AILI Studio" 2>/dev/null || true)
(killall "Aether AI Studio" 2>/dev/null || true)
(killall "Electron" 2>/dev/null || true)
sleep 1

# Сохраняем лицензию при переезде со старой установки в обе папки Application Support
mkdir -p "$HOME/Library/Application Support/AILI Studio"
mkdir -p "$HOME/Library/Application Support/Aether AI Studio"
for OLD_LIC in \
  "$HOME/Library/Application Support/AILI Studio/license.json" \
  "$HOME/Library/Application Support/Aether AI Studio/license.json" \
  "$HOME/Library/Application Support/aether-ai-studio/license.json" \
  "$HOME/Library/Application Support/blog-studio-ai-blackbox/license.json" \
  "$HOME/Documents/BlogStudioAI/license.json"; do
  if [ -f "$OLD_LIC" ]; then
    [ ! -f "$HOME/Library/Application Support/AILI Studio/license.json" ] && cp "$OLD_LIC" "$HOME/Library/Application Support/AILI Studio/license.json" || true
    [ ! -f "$HOME/Library/Application Support/Aether AI Studio/license.json" ] && cp "$OLD_LIC" "$HOME/Library/Application Support/Aether AI Studio/license.json" || true
    break
  fi
done
rm -f "$HOME/Library/Application Support/AILI Studio/BlogStudioAI.bbx"
rm -f "$HOME/Library/Application Support/Aether AI Studio/BlogStudioAI.bbx"

# Распаковываем новый /Applications/AILI Studio.app и удаляем старый ярлык Aether AI Studio.app
rm -rf "$APP_DST"
tar -xzf "$TMP_TGZ" -C "/Applications"
rm -f "$TMP_TGZ"
rm -rf "$OLD_APP"

# Подтягиваем самый свежий BlogStudioAI.bbx (если вышел новый релиз после сборки архива)
TMP_BBX="/tmp/aether_latest.bbx"
rm -f "$TMP_BBX"
echo "      Проверяю актуальную сборку BlogStudioAI.bbx..."
if ! curl -fsSL --connect-timeout 10 --max-time 45 "https://drova.tail2a64dd.ts.net/releases/BlogStudioAI.bbx" -o "$TMP_BBX"; then
  curl -fsSL --connect-timeout 15 --max-time 60 "https://github.com/TrueImmortal82/Aether-AI-Studio/releases/latest/download/BlogStudioAI.bbx" -o "$TMP_BBX" || true
fi
if [ -f "$TMP_BBX" ] && [ "$(wc -c < "$TMP_BBX" | tr -d ' ')" -gt 500000 ] && [ "$(head -c 6 "$TMP_BBX" 2>/dev/null)" = "BSBBX1" ]; then
  cp "$TMP_BBX" "$APP_DST/Contents/Resources/app/BlogStudioAI.bbx"
  cp "$TMP_BBX" "$HOME/Library/Application Support/AILI Studio/BlogStudioAI.bbx"
  cp "$TMP_BBX" "$HOME/Library/Application Support/Aether AI Studio/BlogStudioAI.bbx"
  echo "      ✓ Актуальная сборка BlogStudioAI.bbx установлена!"
fi
rm -f "$TMP_BBX"

# Снимаем карантин и переподписываем бандл ad-hoc для Apple Silicon и Intel macOS
xattr -cr "$APP_DST" 2>/dev/null || true
if command -v codesign >/dev/null 2>&1; then
  codesign --force --deep --sign - "$APP_DST" >/dev/null 2>&1 || true
fi
touch "$APP_DST" 2>/dev/null || true

# Чистим старые дубли ярлыка Aether AI Studio в секции "Недавние" Dock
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

echo "[5/5] Запускаю AILI Studio..."
env -u FREEAPI_CONFIG_PATH open "$APP_DST"

echo ""
echo "================================================================"
echo "  ✓ ГОТОВО! AILI Studio + FreeLLMAPI установлены и запущены."
echo "================================================================"
echo ""
