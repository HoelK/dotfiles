import QtQuick
import Quickshell.Networking

Module {
	id:									root
	readonly property var wifiDevice:	Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null		

	text:		wifiDevice?.connected ?  "" : "\u{F16C5}"
	frontColor:	wifiDevice?.connected ?  Qt.rgba(57/255, 1, 20/255, 1) : Qt.rgba(1, 50/255, 50/255)
}
