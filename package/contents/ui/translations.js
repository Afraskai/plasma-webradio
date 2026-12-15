.pragma library

const de = {
  "%1 kbit/s": "%1 kbit/s",
  "%1 · %2": "%1 · %2",
  "%1 · %2 · %3": "%1 · %2 · %3",
  "%1%": "%1 %",
  "+ Add station": "+ Sender hinzufügen",
  "Add": "Übernehmen",
  "Already in the list": "Schon in der Liste",
  "Animate during playback": "Animation bei Wiedergabe",
  "Audio output": "Audioausgabe",
  "Audio output: %1": "Audioausgabe: %1",
  "Classic": "Klassisch",
  "Close": "Schließen",
  "Connecting…": "Verbinde …",
  "Design": "Design",
  "Disable station": "Sender deaktivieren",
  "Each row contains a station name, stream URL and color. Checked stations appear in the widget. Use “Search for stations…” to add streams from Radio Browser.": "Jede Zeile enthält einen Sendernamen, eine Stream-URL und eine Farbe. Ein Haken bedeutet, dass der Sender im Widget erscheint. Über „Sender suchen …“ kannst du Streams aus Radio Browser übernehmen.",
  "Enable station": "Sender aktivieren",
  "Enter at least two characters to search for a station.": "Gib mindestens zwei Zeichen ein, um nach einem Sender zu suchen.",
  "Enter station name": "Sendername eingeben",
  "Error": "Fehler",
  "General": "Allgemein",
  "Glass": "Glas",
  "Glass follows your Plasma theme. Background blur and transparency depend on your Plasma theme and system settings.": "Glas nutzt die Farben deines Plasma-Stils. Hintergrundunschärfe und Transparenz hängen vom Plasma-Stil und den Systemeinstellungen ab.",
  "Glass transparency": "Glas-Transparenz",
  "Higher values reveal more of the background. Only the inner surfaces change; the outer Plasma frame and blur stay unchanged.": "Höhere Werte lassen den Hintergrund stärker durchscheinen. Nur die inneren Flächen ändern sich; der äußere Plasma-Rahmen und seine Unschärfe bleiben unverändert.",
  "LIVE": "LIVE",
  "Language": "Sprache",
  "Manage stations…": "Sender verwalten …",
  "Move station down": "Sender nach unten verschieben",
  "Move station up": "Sender nach oben verschieben",
  "Mute": "Stummschalten",
  "Name": "Name",
  "No active stations. Use the settings button to find, add or enable stations.": "Keine aktiven Sender. Über das Zahnrad kannst du Sender suchen, hinzufügen oder aktivieren.",
  "No audio devices found.": "Keine Audiogeräte gefunden.",
  "No matching stations found.": "Keine passenden Sender gefunden.",
  "No station": "Kein Sender",
  "Radio Browser is currently unavailable. Please try again later.": "Radio Browser ist gerade nicht erreichbar. Bitte versuche es später erneut.",
  "Ready": "Bereit",
  "Remove station": "Sender entfernen",
  "Search": "Suchen",
  "Search canceled.": "Suche abgebrochen.",
  "Search for stations": "Sender suchen",
  "Search for stations…": "Sender suchen …",
  "Searching…": "Suche läuft …",
  "Sort A–Z": "A–Z sortieren",
  "Source: Radio Browser": "Quelle: Radio Browser",
  "Station name": "Sendername",
  "Switch the widget UI between German and English.": "Schaltet die Oberfläche des Widgets zwischen Deutsch und Englisch um.",
  "System default": "Systemstandard",
  "Unmute": "Stummschaltung aufheben",
  "Volume is set directly in the widget and only affects this widget. If a stream URL changes, update it here.": "Die Lautstärke wird direkt im Widget eingestellt und gilt nur für dieses Widget. Wenn sich eine Stream-URL ändert, kannst du sie hier anpassen.",
  "Volume: %1": "Lautstärke: %1",
  "Plasma WebRadio": "Plasma WebRadio"
};

function t(lang, source) {
  var text = (lang === "de" && de[source]) ? de[source] : source;
  for (var i = 2; i < arguments.length; ++i) {
    text = text.replace("%" + (i - 1), arguments[i]);
  }
  return text;
}
