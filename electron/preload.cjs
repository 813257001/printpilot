const { contextBridge } = require("electron");

// Expose only narrowly-scoped, reviewed desktop capabilities here.
// Printer/network access will be added through validated IPC handlers.
contextBridge.exposeInMainWorld("printPilot", {
  appVersion: "0.1.0",
  platform: process.platform
});