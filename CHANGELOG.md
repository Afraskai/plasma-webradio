# Changelog

## 0.1.0 - 2026-11-28

- Initial public release of Plasma WebRadio for KDE Plasma 6.
- Added a device selector behind the speaker icon: choose System default or any
  available audio output (e.g. a Bluetooth speaker). The choice is persisted and
  applied to the running stream. Mute moved into the same menu.
- Fixed device IDs being compared as JS objects, which always fell back to the
  system default output.
- Added English and German localization for the widget, settings and station search.
- Added manual and alphabetical station ordering in the settings.
