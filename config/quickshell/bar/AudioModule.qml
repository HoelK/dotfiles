import QtQuick
import Quickshell.Services.Pipewire

Module {
	id:									root

	PwObjectTracker { objects: [ Pipewire.defaultAudioSink ] }
	readonly property var audio:		Pipewire.defaultAudioSink?.audio ?? null
	readonly property var audioPercent:	Math.round(audio?.volume * 100)

	text:   !audio ? "?"
	:		audio.muted  ? "\ueee8 muted"
	:		Math.round(audio.volume * 100) + "% \uf028"

	WheelHandler {
		acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
		onWheel: (wheel) => {
			const audio = root.audio
			if (!audio) return

			const change = wheel.angleDelta.y / 120 * 0.01
			audio.volume = Math.max(0, Math.min(1, audio.volume + change))
		}
	}
}
