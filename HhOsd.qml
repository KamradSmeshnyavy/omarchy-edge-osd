import QtQuick
import Quickshell
import Quickshell.Wayland

// handheld: OSD райса Handheld (свой) — экран HhBox 400 × 64 внизу по центру: «VOL» / «MUTE» / «LIGHT» / «MIC» и шкала
// из 16 клеток в тонах экрана, число справа; без шкалы — сообщение. Появляется рывком (ступенька, без плавности),
// как экран консоли. Клики не перехватывает.
PanelWindow {
  id: ho
  required property var osd
  property bool shown: false
  HhPal { id: hp }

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

  HhBox {
    id: card
    pal: hp
    width: ho.osd.hasProgress ? 420 : Math.min(560, Math.max(240, msg.implicitWidth + 60)); height: 64
    anchors.horizontalCenter: parent.horizontalCenter
    anchors.bottom: parent.bottom; anchors.bottomMargin: 50
    thick: 3; shadow: 5; pad: 0
    Text { id: lab; x: 16; anchors.verticalCenter: parent.verticalCenter; width: 86; text: ho.label; color: hp.ink; font.family: hp.title; font.pixelSize: 8 }
    Row {
      visible: ho.osd.hasProgress
      x: lab.x + lab.width; anchors.verticalCenter: parent.verticalCenter
      spacing: 3
      Repeater {
        model: 16
        Rectangle { required property int index; width: (card.width - 190) / 16 - 3; height: 18; antialiasing: false; color: !ho.muted && index < Math.round(ho.frac * 16) ? hp.ink : hp.soft }
      }
    }
    Text {
      visible: ho.osd.hasProgress
      anchors.right: parent.right; anchors.rightMargin: 16; anchors.verticalCenter: parent.verticalCenter
      text: ho.muted ? "--" : String(Math.round(ho.frac * 100))
      color: hp.ink; font.family: hp.title; font.pixelSize: 8
    }
    Text { id: msg; visible: !ho.osd.hasProgress; x: lab.x + lab.width; anchors.verticalCenter: parent.verticalCenter; text: String(ho.osd.message || ""); color: hp.ink; font.family: hp.mono; font.pixelSize: 16 }
    HhGrid { anchors.fill: parent; pal: hp }
  }
}
