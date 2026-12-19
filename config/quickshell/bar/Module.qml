import QtQuick

Rectangle {
	id: root

	property alias	text:		label.text
	property alias	fontSize:	label.font.pixelSize
	property color	frontColor:	"white"
	property string fontFamily:	"Monocraft"

	implicitHeight:		35
	implicitWidth:		Math.max(implicitHeight, label.implicitWidth + 20)
	radius:				25

	color:				Qt.rgba(20/255, 20/255, 50/255, 1)

	Text {
		id:					label
		anchors.centerIn:	parent
		font.family:		root.fontFamily
		font.pixelSize: 	15
		font.bold:			true
		color:				root.frontColor
	}
}
