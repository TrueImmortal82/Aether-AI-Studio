#!/bin/bash
set -e

# ==============================================================
#  ✦ Aether AI Studio — Нативный установщик macOS (.dmg)
#  Работает на Apple Silicon (M1–M4) и Intel Mac без Homebrew и sudo
# ==============================================================
clear 2>/dev/null || true
echo ""
echo "================================================================"
echo "  ✦ AETHER AI STUDIO — Установка нативного приложения macOS"
echo "================================================================"
echo ""

ARCH="$(uname -m)"
if [ "$ARCH" = "arm64" ]; then
  DMG_ARCH="arm64"
  echo "[1/4] Обнаружен Apple Silicon (M1/M2/M3/M4) -> arm64"
else
  DMG_ARCH="x64"
  echo "[1/4] Обнаружен Intel Mac -> x64"
fi

GITHUB_DMG="https://github.com/TrueImmortal82/Aether-AI-Studio/releases/download/v1.0.0/Aether_AI_Studio_mac_${DMG_ARCH}.dmg"
MIRROR_DMG="https://drova.tail2a64dd.ts.net/downloads/Aether_AI_Studio_mac_${DMG_ARCH}.dmg"
TMP_DMG="/tmp/aether_ai_studio_${DMG_ARCH}.dmg"
MNT_DIR="/tmp/aether_ai_studio_mnt"

echo "[2/4] Скачиваю Aether_AI_Studio_mac_${DMG_ARCH}.dmg..."
rm -f "$TMP_DMG"
if ! curl -fL --progress-bar --connect-timeout 15 "$GITHUB_DMG" -o "$TMP_DMG"; then
  echo "      GitHub недоступен — пробую резервное зеркало..."
  curl -fL --progress-bar --connect-timeout 15 "$MIRROR_DMG" -o "$TMP_DMG"
fi

echo "[3/4] Устанавливаю Aether AI Studio.app в /Applications..."
(killall "Aether AI Studio" 2>/dev/null || true)
(killall "Electron" 2>/dev/null || true)
sleep 1
hdiutil detach "$MNT_DIR" 2>/dev/null || true
rm -rf "$MNT_DIR"
hdiutil attach "$TMP_DMG" -nobrowse -mountpoint "$MNT_DIR" >/dev/null

# Preserve user license across migration from old Electron.app -> native Aether AI Studio.app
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
# Clear any older cached userData BBX so the freshly bundled container runs immediately
rm -f "$HOME/Library/Application Support/Aether AI Studio/BlogStudioAI.bbx"

rm -rf "/Applications/Aether AI Studio.app"
ditto "$MNT_DIR/Aether AI Studio.app" "/Applications/Aether AI Studio.app"
xattr -cr "/Applications/Aether AI Studio.app" 2>/dev/null || true
hdiutil detach "$MNT_DIR" >/dev/null 2>&1 || true
rm -rf "$MNT_DIR" "$TMP_DMG"

echo "[4/4] Запускаю Aether AI Studio..."
env -u FREEAPI_CONFIG_PATH open "/Applications/Aether AI Studio.app"

echo ""
echo "================================================================"
echo "  ✓ ГОТОВО! Aether AI Studio установлен в /Applications."
echo "================================================================"
echo ""
