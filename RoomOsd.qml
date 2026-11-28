import QtQuick
import Quickshell
import Quickshell.Wayland

// room: OSD райса Cozy Room (свой) — деревянная дощечка внизу по центру, 400 × 70: предмет комнаты ×4 (рог — звук,
// свеча — яркость, микрофон — микрофон; без звука — рог тусклый, свеча гаснет), шкала из 16 клеток светом лампы
// в углублении и число. Без шкалы — записка с сообщением. Мягко выплывает снизу. Клики не перехватывает.
PanelWindow {
  id: ro
  required property var osd
  property bool shown: false
  RoomPal { id: rp }

  readonly property string key: String(osd.iconKey || "")
  readonly property bool muted: /mute|off/.test(key)
  readonly property string thing: key.indexOf("bright") !== -1 || key.indexOf("display") !== -1 ? (muted ? "candle-off" : "candle")
    : key.indexOf("mic") !== -1 ? (muted ? "mic-off" : "mic") : "horn"
  readonly property real frac: osd.hasProgress ? Math.max(0, Math.min(1, osd.value / Math.max(1, osd.maxValue))) : 0

  property real t: 0
  onShownChanged: { if (shown) { closing.stop(); opening.from = t; opening.restart() } else { opening.stop(); closing.from = t; closing.restart() } }
  NumberAnimation { id: opening; target: ro; property: "t"; to: 1; duration: 260; easing.type: Easing.OutCubic }
  NumberAnimation { id: closing; target: ro; property: "t"; to: 0; duration: 200; easing.type: Easing.InCubic }

  visible: t > 0
  anchors { left: true; right: true; bottom: true }
  implicitHeight: 170
  color: "transparent"
  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.namespace: "omarchy-osd"
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
  mask: Region {}

  RoomWood {
    id: card
    visible: ro.osd.hasProgress
    pal: rp
    pad: 0
    plank: 0
    width: 420; height: 72
    anchors.horizontalCenter: parent.horizontalCenter
    y: ro.height - height - 70 + (1 - ro.t) * 40
    opacity: ro.t
    Image {
      x: 16; anchors.verticalCenter: parent.verticalCenter
      source: rp.sprite(ro.thing); smooth: false
      width: sourceSize.width * 4; height: sourceSize.height * 4
      opacity: ro.muted ? 0.45 : 1
    }
    Rectangle {
      x: 70; anchors.verticalCenter: parent.verticalCenter
      width: card.width - x - 70; height: 22
      color: rp.alpha(rp.ink, 0.6); radius: 3; antialiasing: false
      Row {
        x: 4; anchors.verticalCenter: parent.verticalCenter
        spacing: 3
        Repeater {
          model: 16
          Rectangle {
            required property int index
            width: (card.width - 140 - 8) / 16 - 3; height: 14; antialiasing: false
            color: !ro.muted && index < Math.round(ro.frac * 16) ? rp.lamp : rp.alpha(rp.text, 0.1)
          }
        }
      }
    }
    Text {
      anchors.right: parent.right; anchors.rightMargin: 16; anchors.verticalCenter: parent.verticalCenter
      text: ro.muted ? "тихо" : String(Math.round(ro.frac * 100))
      color: rp.onWood
      font.family: rp.font; font.pixelSize: 20; font.bold: true
    }
  }
  RoomNote {
    visible: !ro.osd.hasProgress
    pal: rp
    tilt: -1
    width: Math.min(560, Math.max(240, msg.implicitWidth + 40)); height: 58
    anchors.horizontalCenter: parent.horizontalCenter
    y: ro.height - height - 70 + (1 - ro.t) * 40
    opacity: ro.t
    Text { id: msg; anchors.centerIn: parent; text: String(ro.osd.message || ""); color: rp.paperink; font.family: rp.font; font.pixelSize: 18 }
  }
}
