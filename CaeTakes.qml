import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

// Райс Caelestia: громкость и яркость — его ползунки из кромки рамки, остальные OSD — его тосты. Событие передаётся
// целиком файлом $XDG_RUNTIME_DIR/caelestia-osd.json. Протокол — из omacale (AyushKr2003, GPL-3.0, scripts/osd-handover).
// Берёт, только пока бар Caelestia жив в этом же процессе (заявка caelestia-osd-claim.json с нашим pid), его OSD включён
// и нет полноэкранного окна: рамка лежит под ним. Иначе рисует этот плагин.
Item {
  id: root

  readonly property string runtime: Quickshell.env("XDG_RUNTIME_DIR") || ""
  property int seq: 0

  function read(view) {
    if (view.path === "") return null
    try {
      view.reload()
      view.waitForJob()
      var v = JSON.parse(view.text())
      return v && typeof v === "object" ? v : null
    } catch (e) {
      return null
    }
  }
  function setting(s, path, def) {
    var node = s, keys = path.split(".")
    for (var i = 0; i < keys.length; i++) {
      if (!node || typeof node !== "object" || !(keys[i] in node)) return def
      node = node[keys[i]]
    }
    return typeof node === typeof def ? node : def
  }
  function fullscreen() {
    var ws = Hyprland.focusedMonitor ? Hyprland.focusedMonitor.activeWorkspace : null
    if (!ws || !ws.toplevels) return false
    return ws.toplevels.values.some(function(w) { return w && w.lastIpcObject && w.lastIpcObject.fullscreen > 1 })
  }
  function claimed() {
    var c = read(claim)
    return !!c && c.pid === Quickshell.processId
  }

  // «volume», «brightness», «microphone» — ползунки; «toast»; «output» — вывод звука (тост на саму смену); "" — наше
  function kindOf(next, s) {
    var key = String(next.iconKey || ""), toasts = setting(s, "osd.toasts", true)
    if (key.indexOf("volume") === 0 && next.hasProgress) return "volume"
    if ((key === "brightness" || key === "display") && next.hasProgress && setting(s, "osd.enableBrightness", true)) return "brightness"
    if (key.indexOf("microphone") === 0 && setting(s, "osd.enableMicrophone", false)) return "microphone"
    if (key.indexOf("volume") === 0) return toasts ? "toast" : setting(s, "utilities.toasts.audioOutputChanged", true) ? "output" : ""
    return toasts && (next.message !== "" || next.hasProgress) ? "toast" : ""
  }
  function send(p) {
    if (forward.path === "") return
    seq++
    p.seq = seq
    p.at = Date.now()
    forward.setText(JSON.stringify(p))
  }
  function takes(next) {
    if (!claimed()) return false
    var s = read(settings) || ({})
    if (!setting(s, "osd.enabled", true) || fullscreen()) return false
    var kind = kindOf(next, s)
    if (kind === "") return false
    send({ kind: kind, iconKey: String(next.iconKey || ""), message: String(next.message || ""), hasProgress: !!next.hasProgress,
      value: next.value, max: next.maxValue, duration: next.duration })
    return true
  }
  function closed() { if (claimed()) send({ kind: "close" }) }

  FileView { id: forward; path: root.runtime === "" ? "" : root.runtime + "/caelestia-osd.json"; atomicWrites: true; printErrors: false }
  FileView { id: claim; path: root.runtime === "" ? "" : root.runtime + "/caelestia-osd-claim.json"; blockLoading: true; printErrors: false }
  FileView { id: settings; path: Quickshell.env("HOME") + "/.config/omarchy/caelestia/settings.json"; blockLoading: true; printErrors: false }
}
