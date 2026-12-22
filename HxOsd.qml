import QtQuick
import Quickshell
import Quickshell.Wayland

// hex: OSD райса HEX — строка сообщения терминала, вплотную к нижнему краю экрана по центру:
// «vol [##########----------] 50%»; без звука — «vol [------- muted --------]», клавиша плеера и прочее — «[*] сообщение».
// Шкала добегает до нового значения по знаку, свыше 100 % и «muted» — тревожным цветом роли. Клики не перехватывает.
PanelWindow {
  id: ho
  required property var osd
  property bool shown: false
  HxPal { id: pal }

  readonly property string key: String(osd.iconKey || "")
  readonly property bool gauge: osd.hasProgress === true
  readonly property bool muted: /mute|off/.test(key)
  readonly property string label: key.indexOf("keyboard") !== -1 ? "kbd" : /bright|display/.test(key) ? "bri" : key.indexOf("mic") === 0 ? "mic" : "vol"
  readonly property real percent: gauge ? osd.value * 100 / Math.max(1, osd.maxValue) : 0
  readonly property color tint: muted ? pal.alert : percent > 100 ? pal.warn : pal.accent
  readonly property int cells: 32
  property real run: Math.min(100, percent)
  Behavior on run { enabled: ho.shown; NumberAnimation { duration: 140 } }
  readonly property int full: muted ? 0 : Math.round(run / 100 * cells)
  function muteLine() { var w = " muted ", l = Math.floor((cells - w.length) / 2); return "-".repeat(l) + w + "-".repeat(cells - w.length - l) }

  // сообщение проступает через шестнадцатеричные цифры
  readonly property string message: gauge ? "" : String(osd.message || "")
  property real k: 1
  NumberAnimation { id: reveal; target: ho; property: "k"; from: 0; to: 1; duration: 260 }
  function appear() { if (shown && !gauge && pal.decode !== "off") reveal.restart(); else { reveal.stop(); k = 1 } }
  onShownChanged: appear()
  onMessageChanged: appear()

  property real lift: shown ? 1 : 0
  Behavior on lift { NumberAnimation { duration: ho.shown ? 90 : 120 } }
  visible: lift > 0.01
  anchors { left: true; right: true; bottom: true }
  implicitHeight: 48
  color: "transparent"
  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.namespace: "omarchy-osd"
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
  mask: Region {}

  component T: Text {
    font.family: pal.font; font.pixelSize: pal.size
    textFormat: Text.PlainText
    color: pal.fg
  }
  TextMetrics { id: ch; font.family: pal.font; font.pixelSize: pal.size; text: "0" }

  Rectangle {
    id: strip
    anchors.horizontalCenter: parent.horizontalCenter
    height: pal.size + 16
    y: parent.height - Math.round(height * ho.lift)
    width: Math.round((ho.gauge ? gaugeRow.width : note.width) + ch.advanceWidth * 4)
    color: pal.panel
    Rectangle { width: parent.width; height: 1; color: ho.gauge ? ho.tint : pal.accent }
    Rectangle { width: 1; height: parent.height; color: pal.line }
    Rectangle { x: parent.width - 1; width: 1; height: parent.height; color: pal.line }
    Row {
      id: gaugeRow
      visible: ho.gauge
      anchors.centerIn: parent
      T { text: ho.label + " "; color: pal.bright; font.bold: true }
      T { text: "["; color: pal.dim }
      T { text: ho.muted ? ho.muteLine() : "#".repeat(ho.full); color: ho.tint }
      T { text: ho.muted ? "" : "-".repeat(ho.cells - ho.full); color: pal.dim }
      T { text: "]"; color: pal.dim }
      T { text: ("    " + Math.round(ho.percent) + "%").slice(-5); color: ho.muted ? pal.dim : pal.bright }
    }
    Row {
      id: note
      visible: !ho.gauge
      anchors.centerIn: parent
      T { text: "[*] "; color: pal.accent; font.bold: true }
      T {
        width: Math.min(ho.width * 0.6, Math.ceil(tm.advanceWidth) + 1); elide: Text.ElideRight
        text: pal.scramble(ho.message, ho.k, "")
        TextMetrics { id: tm; font.family: pal.font; font.pixelSize: pal.size; text: ho.message }
      }
    }
  }
}
