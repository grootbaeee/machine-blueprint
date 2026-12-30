const { contextBridge, ipcRenderer } = require('electron');
contextBridge.exposeInMainWorld('blueprint', {
  scan: up => ipcRenderer.invoke('scan', up), ram: () => ipcRenderer.invoke('ram'), speed: a => ipcRenderer.invoke('speed', a), pdf: () => ipcRenderer.invoke('pdf'), models: () => ipcRenderer.invoke('models'),
  custom: a => ipcRenderer.invoke('custom', a), ask: a => ipcRenderer.invoke('ask', a), version: () => ipcRenderer.invoke('version'), stop: () => ipcRenderer.invoke('stop'),
  onPiece: f => ipcRenderer.on('piece', (e, t) => f(t))
});
