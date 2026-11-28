.pragma library

const palette = ["#f59e0b", "#ef4444", "#22c55e", "#00d4ff", "#a78bfa"]

function defaultColor(index) {
    return palette[index % palette.length]
}

function normalizeColor(value, index) {
    const color = String(value || "").trim()
    return /^#[0-9a-fA-F]{6}$/.test(color) ? color : defaultColor(index)
}

function parseStations(text, includeIncomplete) {
    const stations = []
    for (const row of String(text || "").split("\n")) {
        const line = row.trim()
        if (!line) {
            continue
        }
        const fields = line.split("|")
        const name = (fields[0] || "").trim()
        const url = (fields[1] || "").trim()
        if (!includeIncomplete && (!name || !url)) {
            continue
        }
        stations.push({ name: name, url: url, color: normalizeColor(fields[2], stations.length) })
    }
    return stations
}

function serializeStation(station, index) {
    const name = String(station.name || "").trim()
    const url = String(station.url || "").trim()
    return name || url ? [name, url, normalizeColor(station.color, index)].join("|") : ""
}
