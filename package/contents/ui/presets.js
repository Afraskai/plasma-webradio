// Zentrale Liste der mitgelieferten Sender. Wird von main.qml und vom
// Einstellungsdialog genutzt, damit beide immer dieselben Vorgaben sehen.
function stations() {
    return [
        { name: "SWR1 BW", url: "https://liveradio.swr.de/sw282p3/swr1bw/play.mp3", color: "#f59e0b" },
        { name: "SWR3", url: "https://liveradio.swr.de/sw282p3/swr3/play.mp3", color: "#ef4444" },
        { name: "SWR4 BW", url: "https://liveradio.swr.de/sw282p3/swr4bw/play.mp3", color: "#22c55e" },
        { name: "SWR Kultur", url: "https://liveradio.swr.de/sw282p3/swr2/play.mp3", color: "#a78bfa" },
        { name: "Radio Seefunk", url: "https://webradio.radio-seefunk.de/live", color: "#00d4ff" }
    ]
}
