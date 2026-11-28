import QtQuick
import Quickshell
import Quickshell.Wayland

// fantasy: OSD райса Fantasy (свой) — окно редактора FxWin 440 × 74 внизу по центру: в красной строке — «VOL» /
// «MUTE» / «LIGHT» / «MIC» и число, ниже шкала из 16 клеток — каждая своим цветом палитры (0…F); без шкалы — сообщение.
// Появляется рывком. Клики не перехватывает.
PanelWindow {
  id: ho
  required property var osd
  property bool shown: false
  FxPal { id: hp }

  readonly property string key: String(osd.iconKey || "")
  readonly property bool muted: /mute|off/.test(key)
  readonly property string label: key.indexOf("bright") !== -1 || key.indexOf("display") !== -1 ? "LIGHT"
    : key.indexOf("mic") !== -1 ? (muted ? "MIC OFF" : "MIC") : muted ? "MUTE" : "VOL"
  readonly property real frac: osd.hasProgress ? Math.max(0, Math.min(1, osd.value / Math.max(1, osd.maxValue))) : 0

  visible: shown
  anchors { left: true; right: true; bottom: true }
  implicitHeight: 150
  color: "transparent"
  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.namespace: "omarchy-osd"
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
  mask: Region {}

  FxWin {
    id: card
    pal: hp
    width: ho.osd.hasProgress ? 440 : Math.min(560, Math.max(240, msg.implicitWidth + 40)); height: 74
    anchors.horizontalCenter: parent.horizontalCenter
    anchors.bottom: parent.bottom; anchors.bottomMargin: 50
    shadow: 5; pad: 10
    title: ho.label + (ho.osd.hasProgress ? "  " + (ho.muted ? "--" : String(Math.round(ho.frac * 100))) : "")
    Row {
      visible: ho.osd.hasProgress
      anchors.verticalCenter: parent.verticalCenter
      spacing: 3
      Repeater {
        model: 16
        Rectangle { required property int index; width: (card.width - 24) / 16 - 3; height: 26; antialiasing: false; color: !ho.muted && index < Math.round(ho.frac * 16) ? hp.col(index) : hp.panel }
      }
    }
    Text { id: msg; visible: !ho.osd.hasProgress; anchors.verticalCenter: parent.verticalCenter; text: String(ho.osd.message || ""); color: hp.fg; font.family: hp.mono; font.pixelSize: 16 }
  }
}
