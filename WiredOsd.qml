import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

// wired: OSD райса Wired (по мотивам erdajt/hyprdots, своё) — карточка как на дашборде Wired внизу по центру:
// «volume ······ ▮▮▮▮▮▯▯▯ 80%» и тег «[ node 05 ]»; яркость — gold, звук — iris, «mute» — love; без шкалы — «> сообщение».
// CaskaydiaCove, цвета — роли палитры темы (wired.json). Значения — от стокового OSD. Клики не перехватывает.
PanelWindow {
  id: wo
  required property var osd
  property bool shown: false

  readonly property string key: String(osd.iconKey || "")
  readonly property bool bright: key.indexOf("bright") !== -1 || key.indexOf("display") !== -1
  readonly property string label: bright ? "brightness" : key.indexOf("keyboard") !== -1 ? "kbd light"
    : key.indexOf("mic") !== -1 ? "microphone" : "volume"
  readonly property bool muted: /mute|off/.test(key)
  readonly property real frac: osd.hasProgress ? Math.max(0, Math.min(1, osd.value / Math.max(1, osd.maxValue))) : 0
  function blocks(v, n) { var k = Math.round(v * n); return "▮".repeat(k) + "▯".repeat(n - k) }

  property var roles: ({})
  FileView {
    path: Quickshell.env("HOME") + "/.local/state/omarchy/current/theme/wired.json"
    watchChanges: true; printErrors: false
    onFileChanged: reload()
    onLoaded: { try { wo.roles = JSON.parse(text()).roles || {} } catch (e) { wo.roles = {} } }
  }
  function role(n) {
    var fb = { base: "#191724", love: "#eb6f92", gold: "#f6c177", iris: "#c4a7e7", rose: "#ebbcba", text: "#e0def4",
               muted: "#6e6a86", subtle: "#908caa", highlight_med: "#403d52", highlight_high: "#524f67" }
    return roles[n] || fb[n] || "#ffffff"
  }
  function alpha(c, a) { var q = Qt.color(c); return Qt.rgba(q.r, q.g, q.b, a) }

  property real k: shown ? 1 : 0
  Behavior on k { NumberAnimation { duration: wo.shown ? 180 : 240; easing.type: wo.shown ? Easing.OutCubic : Easing.InCubic } }
  visible: k > 0.01
  anchors { left: true; right: true; bottom: true }
  implicitHeight: 130
  color: "transparent"
  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.namespace: "omarchy-osd"
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
  mask: Region {}

  Rectangle {
    id: card
    anchors.horizontalCenter: parent.horizontalCenter
    y: parent.height - height - 56 + (1 - wo.k) * 12
    opacity: wo.k
    width: row.implicitWidth + 32
    height: 48
    radius: 6
    color: wo.alpha(wo.role("base"), 0.95)
    border.width: 1; border.color: wo.role("highlight_med")
    Row {
      id: row
      anchors.centerIn: parent
      spacing: 12
      readonly property color tint: wo.muted ? wo.role("love") : wo.bright ? wo.role("gold") : wo.role("iris")
      Text {
        visible: wo.osd.hasProgress
        text: wo.label
        color: wo.role("text"); font.family: "CaskaydiaCove Nerd Font"; font.pixelSize: 14
      }
      Text {
        visible: wo.osd.hasProgress
        text: wo.muted ? "mute" + " ".repeat(16) : wo.blocks(wo.frac, 20)
        color: row.tint; font.family: "CaskaydiaCove Nerd Font"; font.pixelSize: 14
      }
      Text {
        visible: wo.osd.hasProgress
        text: ("  " + Math.round(wo.frac * 100)).slice(-3) + "%"
        color: wo.role("subtle"); font.family: "CaskaydiaCove Nerd Font"; font.pixelSize: 14
      }
      Text {
        visible: !wo.osd.hasProgress
        text: "> " + String(wo.osd.message || "").toLowerCase()
        color: wo.role("text"); font.family: "CaskaydiaCove Nerd Font"; font.pixelSize: 14
      }
      Text {
        text: "[ node 05 ]"
        color: wo.role("love"); font.family: "CaskaydiaCove Nerd Font"; font.pixelSize: 14
      }
    }
  }
}
