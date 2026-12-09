/**
 * Blog-Studio AI — Fail-Closed BlackBox Launcher (BSBBX1)
 * Verifies Ed25519 publisher signature, activates online against License Server,
 * decrypts BlogStudioAI.bbx into a volatile session dir, and wipes it on exit.
 */
const crypto = require("crypto");
const fs = require("fs");
const os = require("os");
const path = require("path");
const zlib = require("zlib");
const { spawn } = require("child_process");

const DEFAULT_LICENSE_SERVER = (process.env.LICENSE_SERVER_URL || "https://drova.tail2a64dd.ts.net").replace(/\/+$/, "");
const PUB_KEY_PEM = Buffer.from("LS0tLS1CRUdJTiBQVUJMSUMgS0VZLS0tLS0KTUNvd0JRWURLMlZ3QXlFQUdDUDlhbm5kSlJOU1JFWjJzd2F6NVV1dXNXbVZRRnlNbm0wUFJ6K2Ztc0k9Ci0tLS0tRU5EIFBVQkxJQyBLRVktLS0tLQo=", "base64").toString("utf8");
const MAGIC = Buffer.from("BSBBX1\0\0", "ascii");
const BBX_PATH = path.join(__dirname, "BlogStudioAI.bbx");

function getMachineId() {
  const raw = [os.hostname(), os.platform(), os.arch(), (os.cpus()[0] || {}).model || "", os.userInfo().username].join("|");
  return crypto.createHash("sha256").update(raw).digest("hex").slice(0, 24);
}

function getLicensePaths(appRef) {
  const out = [];
  if (appRef) {
    try {
      const ud = appRef.getPath("userData");
      fs.mkdirSync(ud, { recursive: true });
      out.push(path.join(ud, "license.json"));
    } catch (_) {}
  }
  // Legacy macOS/Windows userData folders for seamless key migration (never ask key twice!)
  try {
    const appData = appRef ? appRef.getPath("appData") : (process.platform === "darwin" ? path.join(os.homedir(), "Library", "Application Support") : (process.env.APPDATA || ""));
    if (appData) {
      for (const legacy of ["Aether AI Studio", "aether-ai-studio", "blog-studio-ai-blackbox", "Electron"]) {
        const lp = path.join(appData, legacy, "license.json");
        if (!out.includes(lp)) out.push(lp);
      }
    }
  } catch (_) {}
  try {
    const docs = appRef ? appRef.getPath("documents") : path.join(os.homedir(), "Documents");
    const dir = path.join(docs, "BlogStudioAI");
    fs.mkdirSync(dir, { recursive: true });
    out.push(path.join(dir, "license.json"));
  } catch (_) {}
  return out;
}

function loadSavedLauncherLicense(appRef) {
  for (const p of getLicensePaths(appRef)) {
    try {
      if (fs.existsSync(p)) {
        const d = JSON.parse(fs.readFileSync(p, "utf8"));
        if (d && d.key) return d;
      }
    } catch (_) {}
  }
  return null;
}

function saveLauncherLicense(appRef, data) {
  for (const p of getLicensePaths(appRef)) {
    try {
      fs.mkdirSync(path.dirname(p), { recursive: true });
      fs.writeFileSync(p, JSON.stringify(data, null, 2), "utf8");
    } catch (_) {}
  }
}

function verifyAndParseContainer(bbxPath) {
  if (!fs.existsSync(bbxPath)) throw new Error("Контейнер BlogStudioAI.bbx не найден.");
  const buf = fs.readFileSync(bbxPath);
  if (buf.length < 100 || !buf.subarray(0, 8).equals(MAGIC)) {
    throw new Error("Повреждённый формат контейнера (.bbx).");
  }
  const sig = buf.subarray(8, 72);
  const iv = buf.subarray(72, 84);
  const authTag = buf.subarray(84, 100);
  const ciphertext = buf.subarray(100);
  const signedBody = Buffer.concat([MAGIC, iv, authTag, ciphertext]);
  const valid = crypto.verify(null, signedBody, PUB_KEY_PEM, sig);
  if (!valid) {
    throw new Error("НАРУШЕНИЕ ЦЕЛОСТНОСТИ: подпись Ed25519 контейнера BlogStudioAI.bbx недействительна!");
  }
  return { iv, authTag, ciphertext };
}

function decryptContainerToSession(parsed, containerKeyHex) {
  const keyBuf = Buffer.from(String(containerKeyHex || "").trim(), "hex");
  if (keyBuf.length !== 32) throw new Error("Некорректный ключ расшифровки контейнера.");
  const decipher = crypto.createDecipheriv("aes-256-gcm", keyBuf, parsed.iv);
  decipher.setAuthTag(parsed.authTag);
  const gz = Buffer.concat([decipher.update(parsed.ciphertext), decipher.final()]);
  const payload = JSON.parse(zlib.gunzipSync(gz).toString("utf8"));

  const sessionDir = fs.mkdtempSync(path.join(os.tmpdir(), "bsai-bbx-"));
  for (const f of payload.files || []) {
    const dest = path.join(sessionDir, f.path);
    fs.mkdirSync(path.dirname(dest), { recursive: true });
    fs.writeFileSync(dest, Buffer.from(f.b64, "base64"));
  }
  return sessionDir;
}

async function activateOnline(key, serverUrl) {
  const base = (serverUrl || DEFAULT_LICENSE_SERVER).replace(/\/+$/, "");
  const payload = JSON.stringify({
    key: String(key || "").trim(),
    machineId: getMachineId(),
    deviceName: `${os.hostname()} (${os.platform()})`,
  });
  const url = `${base}/api/activate`;
  const reqInit = {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: payload,
  };
  let r = null;
  let lastErr = null;
  // 1. Prefer Electron Chromium net.fetch — respects macOS/Windows system proxy & V2Ray/VPN!
  try {
    const { net: electronNet } = require("electron");
    if (electronNet && typeof electronNet.fetch === "function") {
      r = await Promise.race([
        electronNet.fetch(url, reqInit),
        new Promise((_, rej) => setTimeout(() => rej(new Error("Таймаут подключения (20 сек)")), 20000)),
      ]);
    }
  } catch (e) {
    lastErr = e;
  }
  // 2. Fallback to Node.js native fetch (direct connection)
  if (!r) {
    try {
      r = await fetch(url, { ...reqInit, signal: AbortSignal.timeout(20000) });
    } catch (e) {
      lastErr = e;
    }
  }
  if (!r) {
    throw new Error(`Нет связи с сервером активации (${lastErr?.message || "сеть"}). Если включён VPN/V2Ray — попробуйте переключить режим или нажать ещё раз.`);
  }
  const j = await r.json().catch(() => ({}));
  if (!r.ok || !j.ok || !j.containerKey) {
    return { ok: false, error: j.error || `HTTP ${r.status}` };
  }
  return { ok: true, containerKey: j.containerKey, license: j.license, serverUrl: base };
}

// CLI verify-only mode (just like UniPlag — works with pure Node.js, no Electron needed!)
if (process.argv.includes("--verify-only")) {
  try {
    verifyAndParseContainer(BBX_PATH);
    console.log("BSBBX1_VERIFY_OK: Ed25519 publisher signature is 100% VALID.");
    process.exit(0);
  } catch (e) {
    console.error("BSBBX1_VERIFY_FAIL:", e.message);
    process.exit(1);
  }
}

const { app, BrowserWindow, ipcMain, Menu } = require("electron");
app.commandLine.appendSwitch("autoplay-policy", "no-user-gesture-required");

const gotLauncherLock = app.requestSingleInstanceLock();
if (!gotLauncherLock) {
  app.quit();
  process.exit(0);
}

let studioStarted = false;
let activeSessionDir = "";

function cleanupSessionDir() {
  if (!activeSessionDir) return;
  const dir = activeSessionDir;
  activeSessionDir = "";
  try { fs.rmSync(dir, { recursive: true, force: true }); } catch (_) {}
}

function cleanupStaleSessions() {
  try {
    const tmp = os.tmpdir();
    const cutoff = Date.now() - 2 * 3600 * 1000;
    for (const name of fs.readdirSync(tmp)) {
      if (!name.startsWith("bsai-bbx-")) continue;
      const full = path.join(tmp, name);
      try {
        const st = fs.statSync(full);
        if (st.isDirectory() && st.mtimeMs < cutoff) {
          fs.rmSync(full, { recursive: true, force: true });
        }
      } catch (_) {}
    }
  } catch (_) {}
}

function ensureLocalFreeLlm() {
  try {
    const candidates = [
      path.join(os.homedir(), "Applications", "AetherAIStudio", "freellmapi", "server", "dist", "index.js"),
      process.env.LOCALAPPDATA ? path.join(process.env.LOCALAPPDATA, "AetherAIStudio", "freellmapi", "server", "dist", "index.js") : "",
      path.resolve(__dirname, "..", "freellmapi", "server", "dist", "index.js"),
      path.join(os.homedir(), "freellmapi", "server", "dist", "index.js"),
    ].filter(Boolean);
    const entry = candidates.find((p) => fs.existsSync(p));
    if (!entry) return;
    const net = require("net");
    let started = false;
    const sock = net.createConnection({ host: "127.0.0.1", port: 3001 });
    sock.setTimeout(600);
    sock.on("connect", () => {
      started = true;
      sock.destroy();
    });
    const startIt = () => {
      if (started) return;
      started = true;
      try { sock.destroy(); } catch (_) {}
      const nodeBin = [
        path.join(os.homedir(), "Applications", "AetherAIStudio", "runtime", "node", "bin", "node"),
        path.join(os.homedir(), "Applications", "AetherAIStudio", "node", "bin", "node"),
        process.env.LOCALAPPDATA ? path.join(process.env.LOCALAPPDATA, "AetherAIStudio", "runtime", "node", "node.exe") : "",
        path.resolve(__dirname, "..", "runtime", "node", "node.exe"),
        path.resolve(__dirname, "..", "runtime", "node", "bin", "node"),
        "/opt/homebrew/bin/node",
        "/usr/local/bin/node",
        "node",
      ].filter(Boolean).find((b) => b === "node" || fs.existsSync(b));
      let flmStdio = "ignore";
      try {
        const logDir = app.getPath("userData");
        fs.mkdirSync(logDir, { recursive: true });
        const fd = fs.openSync(path.join(logDir, "freellmapi.log"), "a");
        flmStdio = ["ignore", fd, fd];
      } catch (_) {}
      const flmEnv = { ...process.env };
      delete flmEnv.FREEAPI_CONFIG_PATH;
      delete flmEnv.FREEAPI_CONFIG_JSON;
      delete flmEnv.FREEAPI_DB_PATH;
      const p = spawn(nodeBin, [entry], {
        cwd: path.dirname(path.dirname(entry)),
        env: flmEnv,
        detached: true,
        stdio: flmStdio,
        windowsHide: true,
      });
      p.unref();
    };
    sock.on("error", startIt);
    sock.on("timeout", startIt);
  } catch (_) {}
}

function launchDecryptedStudio(sessionDir, serverUrl, activeKey = "", activeBbxPath = "") {
  studioStarted = true;
  activeSessionDir = sessionDir;
  ensureLocalFreeLlm();
  const appDir = path.join(sessionDir, "blog-studio-browser");
  const appEntry = path.join(appDir, "main.js");

  process.env.LICENSE_SERVER_URL = serverUrl;
  process.env.AETHER_ACTIVE_KEY = activeKey;
  process.env.AETHER_IN_PROCESS = "1";
  process.env.AETHER_INSTALL_DIR = __dirname;
  if (activeBbxPath) process.env.AETHER_BBX_PATH = activeBbxPath;
  delete process.env.AETHER_MAIN_ENTRY;

  app.on("will-quit", cleanupSessionDir);
  process.on("exit", cleanupSessionDir);
  process.on("SIGINT", () => { cleanupSessionDir(); process.exit(0); });
  process.on("SIGTERM", () => { cleanupSessionDir(); process.exit(0); });

  process.chdir(appDir);
  require(appEntry);
}

const GATE_HTML = `<!DOCTYPE html>
<html lang="ru"><head><meta charset="UTF-8"><title>Aether AI Studio — Активация</title>
<style>
  *{box-sizing:border-box;margin:0;padding:0;font-family:-apple-system,BlinkMacSystemFont,"Segoe UI",Inter,sans-serif;}
  body{height:100vh;display:flex;align-items:center;justify-content:center;background:radial-gradient(circle at 50% 25%,rgba(124,92,255,.22),#0b0d12 65%);color:#f1f5f9;}
  .card{width:420px;background:#12151e;border:1px solid rgba(255,255,255,.12);border-radius:20px;padding:28px;box-shadow:0 24px 60px rgba(0,0,0,.6);}
  .badge{display:inline-block;background:rgba(124,92,255,.2);color:#c4b5fd;font-size:12px;font-weight:700;padding:4px 10px;border-radius:999px;margin-bottom:10px;}
  h2{font-size:20px;margin-bottom:6px;} p{font-size:13px;color:#94a3b8;margin-bottom:18px;line-height:1.45;}
  label{display:block;font-size:12px;color:#94a3b8;margin-bottom:5px;}
  input{width:100%;height:38px;border-radius:10px;border:1px solid rgba(255,255,255,.14);background:#0b0d12;color:#fff;padding:0 12px;font-size:14px;margin-bottom:12px;outline:none;}
  input:focus{border-color:#7c5cff;}
  button{width:100%;height:40px;border:none;border-radius:10px;background:linear-gradient(135deg,#7c5cff,#5b6cff);color:#fff;font-weight:600;font-size:14px;cursor:pointer;}
  button:disabled{opacity:.5;cursor:wait;}
  .err{color:#f87171;font-size:12.5px;min-height:18px;margin-bottom:10px;}
</style></head><body>
<div class="card">
  <div class="badge">BlackBox · Защищённый запуск</div>
  <h2>✦ Aether AI Studio</h2>
  <p>Введите персональный ключ активации для расшифровки и запуска студии.</p>
  <label>Ключ активации</label>
  <input id="k" placeholder="Введите ключ, например: XXXX-XXXX-2026" autofocus />
  <label>Сервер активации</label>
  <input id="s" value="${DEFAULT_LICENSE_SERVER}" />
  <div id="e" class="err"></div>
  <button id="b">Активировать и запустить</button>
</div>
<script>
  const { ipcRenderer } = require("electron");
  const k = document.getElementById("k"), s = document.getElementById("s"), e = document.getElementById("e"), b = document.getElementById("b");
  async function go(){
    e.textContent = ""; b.disabled = true; b.textContent = "Проверка ключа…";
    const r = await ipcRenderer.invoke("bbx:activate", { key: k.value.trim(), serverUrl: s.value.trim() });
    if (!r.ok) { e.textContent = r.error || "Ошибка активации"; b.disabled = false; b.textContent = "Активировать и запустить"; }
  }
  b.onclick = go; k.addEventListener("keydown", ev => { if (ev.key === "Enter") go(); });
</script></body></html>`;

function sealOfflineKey(containerKeyHex) {
  try {
    const k = crypto.createHash("sha256").update(getMachineId() + ":aether-grace-v1").digest();
    const iv = crypto.randomBytes(12);
    const cipher = crypto.createCipheriv("aes-256-gcm", k, iv);
    const enc = Buffer.concat([cipher.update(String(containerKeyHex), "utf8"), cipher.final()]);
    const tag = cipher.getAuthTag();
    return Buffer.concat([iv, tag, enc]).toString("base64");
  } catch (_) {
    return "";
  }
}

function unsealOfflineKey(sealedB64) {
  try {
    const raw = Buffer.from(String(sealedB64 || ""), "base64");
    if (raw.length < 29) return "";
    const k = crypto.createHash("sha256").update(getMachineId() + ":aether-grace-v1").digest();
    const decipher = crypto.createDecipheriv("aes-256-gcm", k, raw.subarray(0, 12));
    decipher.setAuthTag(raw.subarray(12, 28));
    return Buffer.concat([decipher.update(raw.subarray(28)), decipher.final()]).toString("utf8");
  } catch (_) {
    return "";
  }
}

// Only prevent premature exit while transitioning from activation gate to studio
app.on("window-all-closed", (e) => {
  if (!studioStarted) e.preventDefault();
});

app.whenReady().then(async () => {
  cleanupStaleSessions();
  if (process.platform === "darwin" && app.dock) {
    const dockIcon = path.join(__dirname, "app-icon.png");
    if (fs.existsSync(dockIcon)) {
      try { app.dock.setIcon(dockIcon); } catch (_) {}
    }
  }
  let parsed;
  let activeBbxPath = BBX_PATH;
  try {
    const userBbx = path.join(app.getPath("userData"), "BlogStudioAI.bbx");
    if (fs.existsSync(userBbx) && fs.statSync(userBbx).size > 50000) {
      const bundledMtime = fs.existsSync(BBX_PATH) ? fs.statSync(BBX_PATH).mtimeMs : 0;
      if (fs.statSync(userBbx).mtimeMs >= bundledMtime) {
        try {
          parsed = verifyAndParseContainer(userBbx);
          activeBbxPath = userBbx;
        } catch (_) {
          parsed = null;
        }
      }
    }
    if (!parsed) {
      parsed = verifyAndParseContainer(BBX_PATH);
      activeBbxPath = BBX_PATH;
    }
  } catch (e) {
    console.error(e.message);
    app.quit();
    return;
  }

  // Try saved license automatically first (checks AppData/userData + Documents!)
  const saved = loadSavedLauncherLicense(app);
  if (saved && saved.key) {
    try {
      const res = await activateOnline(saved.key, saved.serverUrl || DEFAULT_LICENSE_SERVER);
      if (res.ok) {
        saveLauncherLicense(app, {
          key: saved.key,
          serverUrl: res.serverUrl,
          sealedKey: sealOfflineKey(res.containerKey),
          sealedAt: Date.now(),
        });
        const sessionDir = decryptContainerToSession(parsed, res.containerKey);
        launchDecryptedStudio(sessionDir, res.serverUrl, saved.key, activeBbxPath);
        return;
      }
      // Explicit server rejection (revoked/expired): clear offline cache
      saveLauncherLicense(app, { key: saved.key, serverUrl: saved.serverUrl || DEFAULT_LICENSE_SERVER });
    } catch (_) {
      // Network/VPN temporarily unavailable: allow 72-hour machine-bound offline grace launch!
      const ageMs = Date.now() - Number(saved.sealedAt || 0);
      if (saved.sealedKey && ageMs >= 0 && ageMs < 72 * 3600 * 1000) {
        const offlineKey = unsealOfflineKey(saved.sealedKey);
        if (offlineKey) {
          const sessionDir = decryptContainerToSession(parsed, offlineKey);
          launchDecryptedStudio(sessionDir, saved.serverUrl || DEFAULT_LICENSE_SERVER, saved.key, activeBbxPath);
          return;
        }
      }
    }
  }

  if (process.platform === "darwin" && app.dock) {
    try { app.dock.show(); } catch (_) {}
    const dockIcon = path.join(__dirname, "app-icon.png");
    if (fs.existsSync(dockIcon)) {
      try { app.dock.setIcon(dockIcon); } catch (_) {}
    }
  }

  const gateIcon = path.join(__dirname, process.platform === "win32" ? "app-icon.ico" : "app-icon.png");
  const gateWin = new BrowserWindow({
    width: 520,
    height: 440,
    resizable: false,
    center: true,
    title: "Aether AI Studio — Активация",
    icon: fs.existsSync(gateIcon) ? gateIcon : undefined,
    backgroundColor: "#0b0d12",
    autoHideMenuBar: true,
    webPreferences: { nodeIntegration: true, contextIsolation: false },
  });
  gateWin.setMenuBarVisibility(false);
  gateWin.webContents.on("context-menu", (_, params) => {
    Menu.buildFromTemplate([
      { label: "Вырезать / Cut", role: "cut", enabled: params.editFlags.canCut },
      { label: "Копировать / Copy", role: "copy", enabled: params.editFlags.canCopy },
      { label: "Вставить / Paste", role: "paste", enabled: params.editFlags.canPaste },
      { type: "separator" },
      { label: "Выделить всё / Select All", role: "selectAll" },
    ]).popup();
  });
  gateWin.loadURL("data:text/html;charset=utf-8," + encodeURIComponent(GATE_HTML));
  gateWin.on("closed", () => {
    if (!studioStarted) app.quit();
  });

  ipcMain.handle("bbx:activate", async (_, { key, serverUrl }) => {
    try {
      const cleanKey = String(key || "").trim().toUpperCase();
      const res = await activateOnline(cleanKey, serverUrl);
      if (!res.ok) return res;
      saveLauncherLicense(app, {
        key: cleanKey,
        serverUrl: res.serverUrl,
        sealedKey: sealOfflineKey(res.containerKey),
        sealedAt: Date.now(),
      });
      const sessionDir = decryptContainerToSession(parsed, res.containerKey);
      launchDecryptedStudio(sessionDir, res.serverUrl, cleanKey, activeBbxPath);
      setTimeout(() => { try { if (!gateWin.isDestroyed()) gateWin.close(); } catch (_) {} }, 500);
      return { ok: true };
    } catch (err) {
      return { ok: false, error: err.message };
    }
  });
});
