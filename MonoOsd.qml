import QtQuick
import Quickshell
import Quickshell.Wayland

// mono: OSD райса Mono (по мотивам agridyne/dotfiles-dt, своё) — остров его панелей (тёмная плитка, стальные полосы
// 3 px сверху и снизу) внизу по центру, над нижней панелью Mono: строка HUD «AUDIO_OUT : [|||||||.......]  50%»,
// у сообщений без шкалы — «> СООБЩЕНИЕ». JetBrains Mono, только серый. Значения — от стокового OSD. Клики не перехватывает.
PanelWindow {
  id: mo
  required property var osd
  property bool shown: false

  readonly property string key: String(osd.iconKey || "")
  readonly property string label: key.indexOf("bright") !== -1 || key.indexOf("display") !== -1 ? "DISPLAY"
    : key.indexOf("keyboard") !== -1 ? "KBD_LIGHT" : key.indexOf("mic") !== -1 ? "MIC_INPUT" : "AUDIO_OUT"
  readonly property bool muted: /mute|off/.test(key)
  readonly property real frac: osd.hasProgress ? Math.max(0, Math.min(1, osd.value / Math.max(1, osd.maxValue))) : 0
  function bars(v, n) { var k = Math.round(v * n); return "[" + "|".repeat(k) + ".".repeat(n - k) + "]" }

  property real k: shown ? 1 : 0
  Behavior on k { NumberAnimation { duration: mo.shown ? 180 : 260; easing.type: mo.shown ? Easing.OutCubic : Easing.InCubic } }
  visible: k > 0.01
  anchors { left: true; right: true; bottom: true }
  implicitHeight: 130
  color: "transparent"
  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.namespace: "omarchy-osd"
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
  mask: Region {}

  Item {
    id: card
    anchors.horizontalCenter: parent.horizontalCenter
    y: parent.height - height - 62 + (1 - mo.k) * 12
    opacity: mo.k
    width: line.implicitWidth + 40
    height: 46
    Rectangle { width: parent.width; height: 3; color: "#1f4163" }
    Rectangle { y: parent.height - 3; width: parent.width; height: 3; color: "#1f4163" }
    Rectangle {
      y: 4; width: parent.width; height: parent.height - 8; radius: 4
      color: Qt.rgba(0.118, 0.118, 0.125, 0.95); border.width: 1; border.color: Qt.rgba(1, 1, 1, 0.1)
    }
    Text {
      id: line
      anchors.centerIn: parent
      text: mo.osd.hasProgress
        ? mo.label + " : " + (mo.muted ? "[ MUTED ]" + " ".repeat(15) : mo.bars(mo.frac, 24)) + ("   " + Math.round(mo.frac * 100)).slice(-4) + "%"
        : "> " + String(mo.osd.message || "").toUpperCase()
      color: "#f2f2f3"
      font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 13
    }
  }
}
