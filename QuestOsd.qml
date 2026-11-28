import QtQuick
import Quickshell
import Quickshell.Wayland

// quest: OSD райса Quest (свой) — окно-диалог ролевой игры внизу по центру, 400 × 64: подпись «ЗВУК» / «СВЕТ» /
// «ГОЛОС» золотом курсора, шкала из 20 клеток цветом MP (звук) или HP (свет), показание справа; без звука — «ТИШИНА»
// и пустая шкала красным. Без шкалы — сообщение в окне. Раскрывается по вертикали из середины. Клики не перехватывает.
PanelWindow {
  id: qo
  required property var osd
  property bool shown: false
  QuestPal { id: qp }

  readonly property string key: String(osd.iconKey || "")
  readonly property bool muted: /mute|off/.test(key)
  readonly property string label: key.indexOf("volume") === 0 || key.indexOf("audio") === 0 ? (muted ? "ТИШИНА" : "ЗВУК")
    : key.indexOf("bright") !== -1 || key.indexOf("display") !== -1 ? "СВЕТ"
    : key.indexOf("mic") !== -1 ? (muted ? "НЕМОТА" : "ГОЛОС") : "ВЕСТЬ"
  readonly property real frac: osd.hasProgress ? Math.max(0, Math.min(1, osd.value / Math.max(1, osd.maxValue))) : 0
  readonly property color fill: muted ? qp.red : label === "СВЕТ" ? qp.hi : label === "ГОЛОС" ? qp.hp : qp.mp

  property real t: 0
  onShownChanged: { if (shown) { closing.stop(); opening.from = t; opening.restart() } else { opening.stop(); closing.from = t; closing.restart() } }
  NumberAnimation { id: opening; target: qo; property: "t"; to: 1; duration: 160; easing.type: Easing.OutBack }
  NumberAnimation { id: closing; target: qo; property: "t"; to: 0; duration: 140; easing.type: Easing.InCubic }

  visible: t > 0
  anchors { left: true; right: true; bottom: true }
  implicitHeight: 150
  color: "transparent"
  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.namespace: "omarchy-osd"
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
  mask: Region {}

  QuestWin {
    id: card
    pal: qp
    pad: 0
    width: qo.osd.hasProgress ? 420 : Math.min(560, Math.max(260, 120 + msg.implicitWidth))
    height: 64
    anchors.horizontalCenter: parent.horizontalCenter
    anchors.bottom: parent.bottom
    anchors.bottomMargin: 48
    transform: Scale { origin.y: card.height / 2; yScale: Math.max(0, qo.t) }

    Text {
      id: lab
      x: 14; anchors.verticalCenter: parent.verticalCenter
      width: 96
      text: qo.label
      color: qo.muted ? qp.red : qp.hi
      font.family: qp.font(8); font.pixelSize: qp.size(8)
    }
    Rectangle {
      visible: qo.osd.hasProgress
      x: lab.x + lab.width + 6
      width: card.width - x - 80; height: 16
      anchors.verticalCenter: parent.verticalCenter
      color: qp.ink; border.width: 1; border.color: qp.frame2; antialiasing: false
      Row {
        x: 2; y: 2; spacing: 2
        Repeater {
          model: 20
          Rectangle {
            required property int index
            width: (card.width - lab.width - 100 - 4) / 20 - 2; height: 12; antialiasing: false
            color: !qo.muted && index < Math.round(qo.frac * 20) ? qo.fill : "transparent"
            border.width: qo.muted ? 1 : 0; border.color: qp.alpha(qp.red, 0.4)
          }
        }
      }
    }
    Text {
      visible: qo.osd.hasProgress
      anchors.right: parent.right; anchors.rightMargin: 14
      anchors.verticalCenter: parent.verticalCenter
      text: qo.muted ? "—" : String(Math.round(qo.frac * 100))
      color: qp.text
      font.family: qp.font(8); font.pixelSize: qp.size(8)
    }
    Text {
      id: msg
      visible: !qo.osd.hasProgress
      x: lab.x + lab.width + 6; anchors.verticalCenter: parent.verticalCenter
      text: String(qo.osd.message || "")
      color: qp.text
      font.family: qp.body; font.pixelSize: 18
    }
  }
}
