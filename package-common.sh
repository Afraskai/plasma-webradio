#!/usr/bin/env bash

stage_package() {
    local source_dir="$1"
    local locale_dir

    if ! command -v msgfmt >/dev/null 2>&1; then
        echo "Fehler: msgfmt nicht gefunden (gettext installieren)" >&2
        return 1
    fi

    STAGED_PACKAGE_DIR="$(mktemp -d)"
    trap 'rm -r -- "$STAGED_PACKAGE_DIR"' EXIT
    cp -R "$source_dir/package/." "$STAGED_PACKAGE_DIR/"

    locale_dir="$STAGED_PACKAGE_DIR/contents/locale/de/LC_MESSAGES"
    mkdir -p "$locale_dir"
    msgfmt --check -o "$locale_dir/plasma_applet_org.webradio.plasmoid.mo" \
        "$source_dir/translations/de.po"
}
