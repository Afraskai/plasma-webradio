# Changelog

## 0.3.0 - 2026-12-15

- Added a language switch in the settings to toggle the whole widget between
  German and English manually.

## 0.2.0 - 2026-12-02

- Added a system-adaptive glass design as the default for desktop and panel views.
  The original dark appearance remains available as Classic.
- Added adjustable transparency for inner glass surfaces and rounder glass
  corners while preserving the native Plasma background and blur.
- Changed the playing note icon, glow, and LIVE status to use the Plasma accent
  color in Glass mode instead of green.

## 0.1.0 - 2026-11-28

- Initial public release of Plasma WebRadio for KDE Plasma 6.
- Added a device selector behind the speaker icon: choose System default or any
  available audio output (e.g. a Bluetooth speaker). The choice is persisted and
  applied to the running stream. Mute moved into the same menu.
- Fixed device IDs being compared as JS objects, which always fell back to the
  system default output.
- Added English and German localization for the widget, settings and station search.
- Added manual and alphabetical station ordering in the settings.
