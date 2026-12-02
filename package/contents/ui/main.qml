import QtQuick
import QtQuick.Layouts
import QtMultimedia
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
import "stationStorage.js" as StationStorage

PlasmoidItem {
    id: root

    property var stations: []
    property int currentIndex: 0
    property string qtTrackTitle: ""
    readonly property string trackTitle: root.playing ? (icyMetadata.title || root.qtTrackTitle) : ""
    property string errorText: ""
    property bool animations: Plasmoid.configuration.animations
    property string audioDeviceId: Plasmoid.configuration.audioDevice || ""
    readonly property bool glassStyle: Plasmoid.configuration.visualStyle !== "classic"
    readonly property int glassTransparency: {
        const configuredValue = Number(Plasmoid.configuration.glassTransparency)
        return Number.isFinite(configuredValue)
            ? Math.max(0, Math.min(100, Math.round(configuredValue)))
            : 30
    }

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
            return i18n("Error");
        }
        if (root.connecting) {
            return i18n("Connecting…");
        }
        if (root.playing) {
            return i18n("LIVE");
        }
        return i18n("Ready");
    }

    MediaDevices {
        id: mediaDevices
    }

    // Gespeichert wird nur die ID. Ist das Gerät (z. B. Bluetooth) gerade nicht
    // erreichbar, wird automatisch das Systemstandardgerät verwendet.
    function audioDeviceById(id) {
        const outputs = mediaDevices.audioOutputs
        for (let i = 0; i < outputs.length; ++i) {
            // id ist in manchen Qt-Versionen ein JS-Objekt, daher als String vergleichen.
            if (String(outputs[i].id) === String(id)) {
                return outputs[i]
            }
        }
        return mediaDevices.defaultAudioOutput
    }

    readonly property var selectedAudioDevice: root.audioDeviceById(root.audioDeviceId)
    readonly property bool audioDeviceAvailable: root.audioDeviceId === "" ||
        (!!root.selectedAudioDevice &&
         String(root.selectedAudioDevice.id) === String(root.audioDeviceId))
    readonly property string activeAudioDeviceId: root.audioDeviceAvailable ? root.audioDeviceId : ""
    readonly property string audioDeviceLabel: {
        if (!root.audioDeviceAvailable || root.audioDeviceId === "") {
            return i18n("System default")
        }
        return String(root.selectedAudioDevice.description || root.selectedAudioDevice.id)
    }

    readonly property var audioDeviceModel: {
        const devices = [{ id: "", name: i18n("System default") }]
        const outputs = mediaDevices.audioOutputs
        for (let i = 0; i < outputs.length; ++i) {
            const device = outputs[i]
            devices.push({
                id: String(device.id),
                name: String(device.description || device.id)
            })
        }
        return devices
    }

    Plasmoid.title: i18n("Plasma WebRadio")
    toolTipMainText: i18n("Plasma WebRadio")
    toolTipSubText: {
        var name = (root.stations.length > root.currentIndex && root.currentIndex >= 0)
                ? root.stations[root.currentIndex].name : i18n("No station");
        const volumeText = i18n("%1%", Plasmoid.configuration.volume);
        return i18n("%1 · %2 · %3", name, root.statusText, volumeText);
    }

    Plasmoid.backgroundHints: root.onDesktop && root.glassStyle
                              ? PlasmaCore.Types.StandardBackground
                              : PlasmaCore.Types.NoBackground

    onGlassStyleChanged: {
        if (root.onDesktop && root.stationsLoaded) {
            Qt.callLater(root.resizeDesktopHeight)
        }
    }

    preferredRepresentation: root.onDesktop
                             ? fullRepresentation : compactRepresentation

    MediaPlayer {
        id: player
        audioOutput: AudioOutput {
            id: audio
            device: root.selectedAudioDevice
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

    IcyMetadata {
        id: icyMetadata
        streamUrl: root.playing ? player.source.toString() : ""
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

    function disabledUrls() {
        return String(Plasmoid.configuration.disabledPresets || "").split("\n")
    }

    function reloadStations() {
        const previousStation = root.stations[root.currentIndex]
        const disabled = disabledUrls()
        root.stations = StationStorage.parseStations(Plasmoid.configuration.stations, false)
            .filter(station => !disabled.includes(station.url))

        const savedIndex = Number(Plasmoid.configuration.lastStation) || 0
        let selectedIndex = -1
        if (previousStation) {
            selectedIndex = root.stations.findIndex(station =>
                station.url === previousStation.url && station.name === previousStation.name)
            if (selectedIndex < 0) {
                selectedIndex = root.stations.findIndex(station => station.url === previousStation.url)
            }
            if (selectedIndex < 0) {
                player.stop()
                root.qtTrackTitle = ""
                root.errorText = ""
            }
        }
        root.currentIndex = selectedIndex >= 0
            ? selectedIndex
            : Math.max(0, Math.min(savedIndex, root.stations.length - 1))
        if (previousStation && root.currentIndex !== savedIndex) {
            Plasmoid.configuration.lastStation = root.currentIndex
        }
    }

    function updateTitle() {
        const metadata = player.metaData
        const title = metadata.stringValue(MediaMetaData.Title).trim()
        const artist = metadata.stringValue(MediaMetaData.ContributingArtist).trim()
        root.qtTrackTitle = artist && title && artist !== title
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
        root.qtTrackTitle = ""
        root.errorText = ""
        player.stop()
        player.source = root.stations[index].url
        player.play()
    }

    function selectOnly(index) {
        root.currentIndex = index
        Plasmoid.configuration.lastStation = index
        root.qtTrackTitle = ""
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

    function selectAudioDevice(id) {
        const nextId = String(id || "")
        if (nextId === root.audioDeviceId) {
            return
        }
        // AudioOutput öffnet bei deviceChanged den Stream auf dem neuen Gerät,
        // ein zusätzliches Stop/Play ist dafür nicht nötig.
        Plasmoid.configuration.audioDevice = nextId
    }

    compactRepresentation: CompactRepresentation {
        stations: root.stations
        currentIndex: root.currentIndex
        playing: root.playing
        connecting: root.connecting
        animations: root.animations
        glassStyle: root.glassStyle
        glassTransparency: root.glassTransparency
        trackTitle: root.trackTitle
        statusText: root.statusText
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
        glassStyle: root.glassStyle
        glassTransparency: root.glassTransparency
        trackTitle: root.trackTitle
        statusText: root.statusText
        volume: Plasmoid.configuration.volume
        muted: Plasmoid.configuration.muted
        onToggleRequested: function (index) { root.toggle(index) }
        onSetVolumeRequested: function (value) { root.setVolume(value) }
        onMuteToggled: root.toggleMute()
        audioDevices: root.audioDeviceModel
        audioDeviceId: root.activeAudioDeviceId
        audioDeviceLabel: root.audioDeviceLabel
        onAudioDeviceSelected: function (id) { root.selectAudioDevice(id) }
        onConfigureRequested: {
            var action = Plasmoid.internalAction("configure")
            if (action) {
                action.trigger()
            }
        }
    }
}
