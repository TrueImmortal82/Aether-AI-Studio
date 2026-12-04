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
  const r = await fetch(`${base}/api/activate`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({
      key: String(key || "").trim(),
      machineId: getMachineId(),
      deviceName: `${os.hostname()} (${os.platform()})`,
    }),
    signal: AbortSignal.timeout(20000),
  });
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

function ensureLocalFreeLlm() {
  try {
    const candidates = [
      path.resolve(__dirname, "..", "freellmapi", "server", "dist", "index.js"),
      path.join(os.homedir(), "freellmapi", "server", "dist", "index.js"),
    ];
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
        path.resolve(__dirname, "..", "runtime", "node", "node.exe"),
        path.resolve(__dirname, "..", "runtime", "node", "bin", "node"),
        "node",
      ].find((b) => b === "node" || fs.existsSync(b));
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

function launchDecryptedStudio(sessionDir, serverUrl, activeKey = "") {
  ensureLocalFreeLlm();
  const appEntry = path.join(sessionDir, "blog-studio-browser", "main.js");
  const childEnv = {
    ...process.env,
    LICENSE_SERVER_URL: serverUrl,
    AETHER_ACTIVE_KEY: activeKey,
  };
  delete childEnv.ELECTRON_RUN_AS_NODE;

  let stdio = "ignore";
  try {
    const logDir = app.getPath("userData");
    fs.mkdirSync(logDir, { recursive: true });
    const logFd = fs.openSync(path.join(logDir, "studio.log"), "a");
    stdio = ["ignore", logFd, logFd];
  } catch (_) {}

  const child = spawn(process.execPath, [appEntry], {
    cwd: path.join(sessionDir, "blog-studio-browser"),
    env: childEnv,
    stdio,
    windowsHide: false,
  });

  const cleanup = () => {
    try { fs.rmSync(sessionDir, { recursive: true, force: true }); } catch (_) {}
  };
  child.on("error", () => {
    cleanup();
    app.exit(1);
  });
  child.on("exit", (code) => {
    cleanup();
    app.exit(code || 0);
  });
  process.on("SIGINT", () => { cleanup(); process.exit(0); });
  process.on("SIGTERM", () => { cleanup(); process.exit(0); });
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

// Keep launcher process alive after gateWin closes while decrypted studio child runs!
app.on("window-all-closed", (e) => {
  e.preventDefault();
});

app.whenReady().then(async () => {
  let parsed;
  try {
    parsed = verifyAndParseContainer(BBX_PATH);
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
        const sessionDir = decryptContainerToSession(parsed, res.containerKey);
        launchDecryptedStudio(sessionDir, res.serverUrl, saved.key);
        return;
      }
    } catch (_) {}
  }

  if (process.platform === "darwin" && app.dock) {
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

  ipcMain.handle("bbx:activate", async (_, { key, serverUrl }) => {
    try {
      const cleanKey = String(key || "").trim().toUpperCase();
      const res = await activateOnline(cleanKey, serverUrl);
      if (!res.ok) return res;
      saveLauncherLicense(app, { key: cleanKey, serverUrl: res.serverUrl });
      const sessionDir = decryptContainerToSession(parsed, res.containerKey);
      launchDecryptedStudio(sessionDir, res.serverUrl, cleanKey);
      setTimeout(() => { try { if (!gateWin.isDestroyed()) gateWin.close(); } catch (_) {} }, 250);
      return { ok: true };
    } catch (err) {
      return { ok: false, error: err.message };
    }
  });
});
