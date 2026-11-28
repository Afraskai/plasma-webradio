import QtQuick
import QtQuick.Layouts
import QtMultimedia
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
import "presets.js" as Presets

PlasmoidItem {
    id: root

    property var stations: []
    property int currentIndex: 0
    property string trackTitle: ""
    property string errorText: ""
    property bool animations: Plasmoid.configuration.animations

    readonly property bool onDesktop: Plasmoid.formFactor === PlasmaCore.Types.Planar
    property bool stationsLoaded: false

    Layout.preferredWidth: root.onDesktop ? 320 : -1

    function resizeDesktopHeight() {
        if (!root.onDesktop || !root.fullRepresentationItem) {
            return
        }

        // Plasma bestimmt die Geometrie über den Container, nicht das Applet.
        for (let container = root.parent; container; container = container.parent) {
            if (container.applet === root) {
                container.height = root.fullRepresentationItem.preferredAppletHeight
                    + container.topPadding + container.bottomPadding
                return
            }
        }
    }

    readonly property bool playing: player.playbackState === MediaPlayer.PlayingState
    readonly property bool connecting: player.playbackState !== MediaPlayer.StoppedState &&
                                       player.mediaStatus === MediaPlayer.LoadingMediaStatus

    readonly property string statusText: {
        if (root.errorText !== "") {
            return "Fehler";
        }
        if (root.connecting) {
            return "Verbinde …";
        }
        if (root.playing) {
            return "LIVE";
        }
        return "Bereit";
    }

    Plasmoid.title: i18n("Webradio")
    toolTipMainText: i18n("Webradio")
    toolTipSubText: {
        var name = (root.stations.length > root.currentIndex && root.currentIndex >= 0)
                ? root.stations[root.currentIndex].name : "Kein Sender";
        return name + " · " + root.statusText + " · " + Plasmoid.configuration.volume + " %";
    }

    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground

    preferredRepresentation: root.onDesktop
                             ? fullRepresentation : compactRepresentation

    MediaPlayer {
        id: player
        audioOutput: AudioOutput {
            id: audio
            volume: Plasmoid.configuration.volume / 100
            muted: Plasmoid.configuration.muted
        }

        onPlaybackStateChanged: {
            if (player.playbackState === MediaPlayer.PlayingState) {
                root.errorText = "";
            }
        }
        onErrorChanged: {
            if (player.error !== MediaPlayer.NoError) {
                root.errorText = player.errorString;
            }
        }
        onMetaDataChanged: root.updateTitle()
    }

    Component.onCompleted: {
        root.reloadStations()
        root.stationsLoaded = true
    }

    Connections {
        target: Plasmoid.configuration

        function onStationsChanged() {
            root.reloadStations()
        }
        function onAnimationsChanged() {
            root.animations = Plasmoid.configuration.animations
        }
        function onDisabledPresetsChanged() {
            root.reloadStations()
        }
        function onLastStationChanged() {
            if (player.playing || root.connecting) {
                return
            }
            var idx = Number(Plasmoid.configuration.lastStation) || 0
            root.currentIndex = Math.max(0, Math.min(idx, root.stations.length - 1))
        }
    }

    function defaultStations() {
        return Presets.stations()
    }

    function disabledUrls() {
        return String(Plasmoid.configuration.disabledPresets || "").split("\n")
    }

    function parseStations(raw) {
        var result = []
        var lines = String(raw || "").split("\n")
        for (var i = 0; i < lines.length; ++i) {
            var line = lines[i].trim()
            if (!line) {
                continue
            }
            var parts = line.split("|")
            var name = (parts[0] || "").trim()
            var url = (parts[1] || "").trim()
            var color = (parts[2] || "").trim()
            if (!name || !url) {
                continue
            }
            if (!/^#[0-9a-fA-F]{6}$/.test(color)) {
                color = ["#f59e0b", "#ef4444", "#22c55e", "#00d4ff", "#a78bfa"][result.length % 5]
            }
            result.push({ name: name, url: url, color: color })
        }
        return result
    }

    function reloadStations() {
        var raw = Plasmoid.configuration.stations
        var disabled = disabledUrls()
        // Eine bewusst leere Liste bleibt leer (alle Sender entfernt).
        // Nur wenn der Key selber fehlt, werden die Vorgaben eingesetzt.
        var list = (raw === undefined || raw === null)
            ? defaultStations()
            : parseStations(raw)
        list = list.filter(function (s) {
            return disabled.indexOf(s.url) === -1
        })
        root.stations = list
        var idx = Number(Plasmoid.configuration.lastStation) || 0
        root.currentIndex = Math.max(0, Math.min(idx, root.stations.length - 1))
    }

    function updateTitle() {
        const metadata = player.metaData
        const title = metadata.stringValue(MediaMetaData.Title).trim()
        const artist = metadata.stringValue(MediaMetaData.ContributingArtist).trim()
        root.trackTitle = artist && title && artist !== title
            ? artist + " – " + title
            : title || artist
    }

    function toggle(index) {
        if (index < 0 || index >= root.stations.length) {
            return
        }
        root.errorText = ""
        if (index === root.currentIndex && (player.playing || root.connecting)) {
            player.stop()
            return
        }
        root.currentIndex = index
        Plasmoid.configuration.lastStation = index
        root.trackTitle = ""
        root.errorText = ""
        player.stop()
        player.source = root.stations[index].url
        player.play()
    }

    function selectOnly(index) {
        root.currentIndex = index
        Plasmoid.configuration.lastStation = index
        root.trackTitle = ""
        root.errorText = ""
        player.stop()
    }

    function cycle(delta) {
        if (root.stations.length === 0) {
            return
        }
        var next = (root.currentIndex + delta + root.stations.length) % root.stations.length
        if (player.playing || root.connecting) {
            toggle(next)
        } else {
            selectOnly(next)
        }
    }

    function setVolume(value) {
        var v = Math.max(0, Math.min(100, Math.round(Number(value) || 0)))
        Plasmoid.configuration.volume = v
        audio.volume = v / 100
    }

    function toggleMute() {
        Plasmoid.configuration.muted = !Plasmoid.configuration.muted
    }

    compactRepresentation: CompactRepresentation {
        stations: root.stations
        currentIndex: root.currentIndex
        playing: root.playing
        connecting: root.connecting
        animations: root.animations
        trackTitle: root.trackTitle
        onToggleRequested: root.toggle(root.currentIndex)
        onCycleRequested: function (delta) { root.cycle(delta) }
    }

    fullRepresentation: FullRepresentation {
        autoPreferredHeight: !root.onDesktop
        stations: root.stations
        onPreferredAppletHeightChanged: {
            // Erst das aktualisierte Layout kennt die Höhe der neuen Liste.
            if (root.onDesktop && root.stationsLoaded) {
                Qt.callLater(root.resizeDesktopHeight)
            }
        }
        currentIndex: root.currentIndex
        playing: root.playing
        connecting: root.connecting
        animations: root.animations
        trackTitle: root.trackTitle
        statusText: root.statusText
        volume: Plasmoid.configuration.volume
        muted: Plasmoid.configuration.muted
        onToggleRequested: function (index) { root.toggle(index) }
        onSetVolumeRequested: function (value) { root.setVolume(value) }
        onMuteToggled: root.toggleMute()
        onConfigureRequested: {
            var action = Plasmoid.internalAction("configure")
            if (action) {
                action.trigger()
            }
        }
    }
}
