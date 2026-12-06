import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.Commons
import qs.Ui

// Shows while this bar's monitor has the scratchpad (special:scratchpad) open.
BarWidget {
  id: root
  moduleName: "mdmfernandes.scratchpad"

  readonly property var monitor: {
    var window = root.QsWindow.window
    var screen = window ? window.screen : null
    return screen ? Hyprland.monitorFor(screen) : Hyprland.focusedMonitor
  }
  readonly property var ipc: monitor ? monitor.lastIpcObject : null
  readonly property bool open: !!ipc && !!ipc.specialWorkspace && ipc.specialWorkspace.name === "special:scratchpad"

  visible: open
  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  // lastIpcObject only changes on a monitor refresh, so refresh on each toggle.
  Connections {
    target: Hyprland
    function onRawEvent(event) {
      if (event && String(event.name) === "activespecial") Hyprland.refreshMonitors()
    }
  }

  Translations { id: strings; directory: Qt.resolvedUrl("i18n") }

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: "\u{F0328}"
    tooltipText: strings.t("tooltip")
    onPressed: function(mouseButton) {
      Hyprland.dispatch('hl.dsp.workspace.toggle_special("scratchpad")')
    }
  }
}
