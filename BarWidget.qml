import QtQuick
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "Towns.js" as Towns

BarWidget {
  id: root
  moduleName: "io.github.xxkrpmkxx.krpmk"
  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  property bool popupOpen: false
  // "asking", "missing" (not installed), "asleep" (not running) or "here"
  property string app: "asking"
  property var towns: []

  function close() { popupOpen = false }
  function openApp() {
    close()
    // The app installs into ~/.local/bin, which the shell may not have on its path.
    root.bar.run("PATH=\"$HOME/.local/bin:$PATH\" krpmk open")
  }
  function answered(code, text) {
    var found = code === 0 ? Towns.read(text) : null
    root.app = code === 9 ? "missing" : found ? "here" : "asleep"
    root.towns = found || []
  }

  // Asks only the app on this computer, and only when the card is opened.
  onPopupOpenChanged: if (popupOpen && !ask.running) ask.running = true

  Process {
    id: ask
    command: ["sh", "-c", "PATH=\"$HOME/.local/bin:$PATH\"; command -v krpmk >/dev/null || exit 9; exec curl -sf --max-time 3 --max-filesize 1000000 http://127.0.0.1:47808/api/places"]
    stdout: StdioCollector { id: out; waitForEnd: true }
    onExited: function(code) { root.answered(code, out.text) }
  }

  Translations { id: strings; directory: Qt.resolvedUrl("i18n") }

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: "󰐷"
    tooltipText: root.popupOpen ? "" : "KRP.MK"
    onPressed: function(mouseButton) {
      if (mouseButton === Qt.RightButton) root.openApp()
      else root.popupOpen = !root.popupOpen
    }
  }

  component PlainText: Text {
    textFormat: Text.PlainText
    color: Commons.Color.popups.text
    font.family: Style.font.family
    font.pixelSize: Style.font.body
  }

  PopupCard {
    id: popup
    anchorItem: root
    bar: root.bar
    owner: root
    open: root.popupOpen
    contentWidth: popup.fittedContentWidth(Style.space(340))
    contentHeight: popup.fittedContentHeight(column.implicitHeight)

    Column {
      id: column
      width: parent.width
      spacing: Style.space(12)

      PlainText { text: "KRP.MK"; font.pixelSize: Style.font.subtitle; font.bold: true }

      PlainText {
        width: parent.width
        wrapMode: Text.WordWrap
        opacity: 0.75
        visible: text !== ""
        text: root.app === "missing" ? strings.t("missing") : root.app === "asleep" ? strings.t("asleep") : root.app === "here" && !root.towns.length ? strings.t("empty") : ""
      }

      Repeater {
        model: root.towns
        Column {
          id: town
          required property var modelData
          width: column.width
          spacing: Style.space(2)
          Item {
            width: parent.width
            height: name.implicitHeight
            PlainText { id: name; anchors.left: parent.left; text: town.modelData.name; font.bold: true }
            PlainText {
              anchors.right: parent.right
              visible: town.modelData.fresh > 0
              color: Commons.Color.accent
              text: strings.tn("new", town.modelData.fresh).arg(Commons.I18n.formatNumber(town.modelData.fresh))
            }
          }
          PlainText { width: parent.width; visible: text !== ""; text: town.modelData.latest; wrapMode: Text.WordWrap; maximumLineCount: 2; elide: Text.ElideRight; opacity: 0.8 }
        }
      }

      Button {
        bordered: true
        text: root.app === "missing" ? strings.t("get") : strings.t("open")
        onClicked: {
          if (root.app !== "missing") return root.openApp()
          root.close()
          Qt.openUrlExternally("https://github.com/xxkrpmkxx/krp.mk")
        }
      }
    }
  }
}
