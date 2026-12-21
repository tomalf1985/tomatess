// Tomatess desktop app: shows ../index.html (copied to app/ at build time) in its own window.
// Installed and updated with Velopack: new versions come from the GitHub Releases of the project.
const { VelopackApp, UpdateManager, GithubSource, FileSource } = require('velopack');

// Velopack must run first: during install/update it may handle a hook and quit the process.
VelopackApp.build().run();

const { app, BrowserWindow, Menu, shell, dialog } = require('electron');
const path = require('path');

const REPO = 'https://github.com/tomalf1985/tomatess';
let win = null;
let readyUpdate = null; // downloaded update that is applied when the game is closed

function createWindow() {
  win = new BrowserWindow({
    width: 920,
    height: 1000,
    minWidth: 420,
    minHeight: 640,
    title: 'Tomatess',
    backgroundColor: '#16131d',
    icon: path.join(__dirname, 'build', 'icon.ico'),
    autoHideMenuBar: true,
    webPreferences: { contextIsolation: true, nodeIntegration: false, sandbox: true }
  });
  win.loadFile(path.join(__dirname, 'app', 'index.html'));

  // Links (if any) open in the normal browser, never inside the game window.
  win.webContents.setWindowOpenHandler(({ url }) => {
    if (url.startsWith('https://')) shell.openExternal(url);
    return { action: 'deny' };
  });
  win.webContents.on('will-navigate', (e, url) => {
    if (!url.startsWith('file://')) { e.preventDefault(); if (url.startsWith('https://')) shell.openExternal(url); }
  });
}

// Look for a newer version in the background. Offline or not installed via Velopack (e.g. `npm start`): stay quiet.
// TOMATESS_UPDATE_DIR points at a local Releases folder instead of GitHub, for testing.
async function checkForUpdate() {
  try {
    const src = process.env.TOMATESS_UPDATE_DIR ? new FileSource(process.env.TOMATESS_UPDATE_DIR) : new GithubSource(REPO);
    const um = new UpdateManager(src);
    const current = um.getCurrentVersion();
    const info = await um.checkForUpdatesAsync();
    if (!info || info.IsDowngrade) return;
    await um.downloadUpdateAsync(info);
    readyUpdate = { um, info };
    const v = info.TargetFullRelease.Version;
    const { response } = await dialog.showMessageBox(win, {
      type: 'info',
      title: 'Tomatess-Update',
      message: `Tomatess ${v} ist da!`,
      detail: `Du spielst gerade Version ${current}. Das Update ist schon heruntergeladen.\n\n` +
        'Starte jetzt neu, oder es wird installiert, sobald du Tomatess schließt.',
      buttons: ['Jetzt neu starten', 'Später'],
      defaultId: 0,
      cancelId: 1,
      noLink: true
    });
    if (response === 0) {
      readyUpdate = null;
      um.waitExitThenApplyUpdate(info, false, true);
      app.quit();
    }
  } catch (e) {
    console.log('Update-Prüfung übersprungen:', e && e.message ? e.message : e);
  }
}

// Let the game's menu music start without waiting for a click.
app.commandLine.appendSwitch('autoplay-policy', 'no-user-gesture-required');
Menu.setApplicationMenu(null);
app.whenReady().then(() => {
  createWindow();
  setTimeout(checkForUpdate, 3000);
});
app.on('window-all-closed', () => app.quit());
// "Später": install quietly when the game is closed, without restarting it.
app.on('will-quit', () => {
  if (!readyUpdate) return;
  const { um, info } = readyUpdate;
  readyUpdate = null;
  try { um.waitExitThenApplyUpdate(info, true, false); } catch (e) { /* next start tries again */ }
});
