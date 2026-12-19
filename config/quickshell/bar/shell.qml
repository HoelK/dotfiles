import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Networking
import Quickshell.Services.Pipewire

PanelWindow {
	implicitHeight: 50
	color: "transparent"

	margins {
		top:	10
		left:	10
		right:	10
	}

	anchors {
		top:	true
		left:	true
		right:	true
	}

	Item {
		anchors.fill:	parent
		opacity:		0.85
		layer.enabled:	true

		Rectangle {
			anchors.fill:	parent
			radius:			15
			color:			Qt.rgba(15/255, 15/255, 30/255, 1)
		}

		Rectangle {
			anchors.fill:			parent
			anchors.rightMargin:	content.anchors.rightMargin
			anchors.bottomMargin:	content.anchors.bottomMargin
			radius:					15
			color:					Qt.rgba(35/255, 35/255, 61/255, 1)
		}
	}


	Item {
		id:						content
		anchors.fill:			parent
		anchors.rightMargin:	4
		anchors.bottomMargin:	6
	}

	//Left modules
	Row {
		id:						leftModules
		anchors.left:			content.left
		anchors.verticalCenter:	content.verticalCenter
		anchors.leftMargin:		20
		spacing:				20

		Repeater {
			model: Math.max(3, ...Hyprland.workspaces.values
			.filter(w => w.id > 0)
			.map(w => w.id))

			Text {
				id:						ws
				required property int	index
				readonly property int	wsId:		index + 1
				readonly property bool	isActive:	Hyprland.focusedWorkspace?.id === wsId

				font.pixelSize: 20
				color:			"white"
				font.family:	"MesloLGM Nerd Font Propo"
				text:			isActive ? "" : ""

				MouseArea {
					anchors.fill:	parent
					cursorShape:	Qt.PointingHandCursor
					onClicked:		Hyprland.dispatch(`hl.dsp.focus({ workspace = ${ws.wsId} })`)
				}
			}
		}
	}

	//Middle module
	Module {
		id:						middleModules
		anchors.centerIn:       content

		SystemClock { id: clock; precision: SystemClock.Minutes }

		text:					Qt.formatDateTime(clock.date, "hh:mm")
		frontColor:				Qt.rgba(5/255, 220/255, 220/255, 1)
	}

	//Right modules
	Row {
		PwObjectTracker { objects: [ Pipewire.defaultAudioSink ] }
		id:						rightModules

		anchors.right:			content.right
		anchors.verticalCenter:	content.verticalCenter
		anchors.rightMargin:	10

		spacing:				10
		layoutDirection:		Qt.RightToLeft

	
		MenuModule		{ }
		WifiModule		{ }
		BluetoothModule	{ }
		AudioModule		{ frontColor: Qt.rgba(150/255, 100/255, 190/255, 1); }
	}
}
