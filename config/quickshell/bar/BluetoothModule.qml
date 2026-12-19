import QtQuick
import Quickshell.Bluetooth

Module {
	id:									root
	fontSize:							20
	readonly property var btAdapter:	Bluetooth.defaultAdapter ?? null

	text:		btAdapter?.enabled ? "\u{F00AF}" : "\u{F00B2}"
	frontColor:	btAdapter?.enabled ? Qt.rgba(0, 130/255, 252/255, 1) : Qt.rgba(1, 50/255, 50/255)
}
