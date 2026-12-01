import QtQuick
import Quickshell
import Quickshell.Wayland

// angelos: OSD райса AngelOS (порт angelOS by MixaDoDs, MIT) — его же карточка OSD (PxBox, значок, десять сердечек,
// проценты; адаптер modules/osd/AngOsdCard.qml в ~/.local/share/omarchy-angelos/shell) внизу по центру, как у него
// (Config.osd.position bottom-center). Значения — от стокового OSD. Нет его кода — окно пустое. Клики не перехватывает.
PanelWindow {
  id: ao
  required property var osd
  property bool shown: false

  readonly property string key: String(osd.iconKey || "")
  readonly property string kind: key.indexOf("bright") !== -1 || key.indexOf("display") !== -1 ? "brightness"
    : key.indexOf("keyboard") !== -1 && osd.hasProgress ? "kbd" : key.indexOf("mic") !== -1 ? "mic"
    : osd.hasProgress ? "volume" : "message"
  readonly property bool muted: /mute|off/.test(key)
  readonly property real frac: osd.hasProgress ? Math.max(0, osd.value / Math.max(1, osd.maxValue)) : 0

  visible: shown || (card.item && card.item.opacity > 0)
  anchors { left: true; right: true; bottom: true }
  implicitHeight: 120
  color: "transparent"
  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.namespace: "omarchy-osd"
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
  mask: Region {}

  Loader {
    id: card
    anchors.horizontalCenter: parent.horizontalCenter
    anchors.bottom: parent.bottom
    anchors.bottomMargin: 52
    active: ao.shown || !!item
    source: "file://" + Quickshell.env("HOME") + "/.local/share/omarchy-angelos/shell/modules/osd/AngOsdCard.qml"
    Binding { target: card.item; property: "kind"; value: ao.kind; when: !!card.item }
    Binding { target: card.item; property: "meter"; value: ao.frac; when: !!card.item }
    Binding { target: card.item; property: "muted"; value: ao.muted; when: !!card.item }
    Binding { target: card.item; property: "label"; value: String(ao.osd.message || ""); when: !!card.item }
    Binding { target: card.item; property: "shown"; value: ao.shown; when: !!card.item }
  }
}
