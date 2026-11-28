import QtQuick

Item {
    id: root

    property string streamUrl: ""
    property string title: ""
    property var request: null
    property bool supported: true

    onStreamUrlChanged: {
        finishRequest()
        title = ""
        supported = true
        if (/^https?:\/\//i.test(streamUrl)) {
            fetchTitle()
        }
    }
    Component.onDestruction: finishRequest()

    Timer {
        interval: 30000
        repeat: true
        running: root.supported && /^https?:\/\//i.test(root.streamUrl)
        onTriggered: root.fetchTitle()
    }

    Timer {
        id: timeout
        interval: 5000
        onTriggered: root.finishRequest()
    }

    function finishRequest() {
        timeout.stop()
        if (request) {
            const pending = request
            request = null
            pending.onreadystatechange = null
            pending.abort()
        }
    }

    function fetchTitle() {
        if (request) {
            return
        }

        const pending = new XMLHttpRequest()
        request = pending
        try {
            pending.open("GET", streamUrl)
            pending.responseType = "arraybuffer"
            pending.setRequestHeader("Icy-MetaData", "1")
            pending.onreadystatechange = () => root.readResponse(pending)
            timeout.start()
            pending.send()
        } catch (error) {
            finishRequest()
        }
    }

    function readResponse(pending) {
        if (pending !== request || pending.readyState < XMLHttpRequest.HEADERS_RECEIVED) {
            return
        }

        if (pending.status !== 200) {
            if (pending.readyState === XMLHttpRequest.DONE) {
                finishRequest()
            }
            return
        }

        const interval = Number(pending.getResponseHeader("icy-metaint"))
        if (!Number.isInteger(interval) || interval <= 0 || interval > 131072) {
            supported = false
            finishRequest()
            return
        }

        if (pending.readyState >= XMLHttpRequest.LOADING) {
            const bytes = new Uint8Array(pending.response)
            const streamTitle = parseTitle(bytes, interval)
            if (streamTitle !== null) {
                const stationName = pending.getResponseHeader("icy-name") || ""
                const description = pending.getResponseHeader("icy-description") || ""
                title = [stationName, description].some(value => value.trim().toLowerCase() === streamTitle.toLowerCase())
                    ? "" : streamTitle
                finishRequest()
            } else if (bytes.length >= 262144 || pending.readyState === XMLHttpRequest.DONE) {
                finishRequest()
            }
        }
    }

    function parseTitle(bytes, interval) {
        // Each audio interval is followed by a length byte and a padded metadata block.
        for (let offset = interval; offset < bytes.length;) {
            const start = offset + 1
            const end = start + bytes[offset] * 16
            if (end > bytes.length) {
                break
            }
            if (end > start) {
                let encoded = ""
                for (let index = start; index < end && bytes[index] !== 0; ++index) {
                    encoded += "%" + bytes[index].toString(16).padStart(2, "0")
                }
                let metadata
                try {
                    metadata = decodeURIComponent(encoded)
                } catch (error) {
                    metadata = unescape(encoded)
                }
                const match = /(?:^|;)StreamTitle='(.*?)';/i.exec(metadata)
                if (match) {
                    return match[1].trim()
                }
            }
            offset = end + interval
        }
        return null
    }
}
