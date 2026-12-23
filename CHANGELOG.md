# Changelog

English | [简体中文](CHANGELOG_ZH-CN.md)

## [Unreleased]

### Removed

- Removed the **Container cache cleaner** from Tools.

## [2.0.1] - 2026-12-23

Build `12232204`.

### Fixed

- Fixed certificate and App Group data loss when GestaltX runs inside
  LiveContainer. On iOS 27.3 and later protected containers are refused (sign
  LiveContainer with an extra unused App Group or install GestaltX standalone);
  iOS 27.2 and earlier may use the legacy `Library/Caches`-only route.
- Made MobileGestalt cache container-root swaps crash-recoverable and removed the
  destructive verify-miss container orphaning path.
- Fixed MobileGestalt token acquisition failing on iOS 27.3.1 after the App Group
  container path switches to another UUID.
- Improved LiveContainer handling: an additional empty App Group is usable on
  iOS 27.3 and later while active and protected containers stay blocked.
- Removed the ineffective legacy fallback after iOS 27.3+ race failures.

## [2.0.0] - 2026-12-22

Build `11181333`.

### Added

- Merged upstream [huamidev/GestaltX](https://github.com/huamidev/GestaltX) up to
  1.2.1: the hotd0g/splork MobileGestalt token route (an ordinary signed App
  Group, no private entitlements), Sandbox Token (blobswap) import, iOS 26.0–27.4
  support, Dialer Themer, wallpaper videos and Clear Collections.
- VPN-free loopback diagnostics, pairing and extended probe tools.
- Wired unix_diag and syslog framing into the Rust device console.
- Localized all new UI strings.

## [1.3.0] - 2026-11-18

Build `11181333`.

### Added

- Merged upstream [huamidev/GestaltX](https://github.com/huamidev/GestaltX) up to 1.1.1:
  **Customization** in Tools (System Settings lock screen text, Wallpaper Settings
  with `.tendies` and `.zip` packs, App Launch Images, App Audio Library with
  notification-sound capture), **Pairing & Device Connection**, the **Siri AI Mode**
  preset, **Restore Hardware Identity** for backups (repairs Face ID and dictation
  after a hardware spoof), and Spanish, Japanese and Turkish localizations.

### Changed

- Adopted upstream fixes: shared and Files imports are read away from the main
  thread and retried after temporary failures, restoring an unchanged backup skips
  the device write, temporary export files are removed after sharing, explicit
  field edits take precedence over layout presets, and the Internal Build flag asks
  for confirmation.
- Corrected mixed-language strings in the Persian, Russian, Vietnamese and
  Traditional Chinese translations.
- Imports are still not verified. Restore Hardware Identity accepts device backups,
  including confirmed imports, and checks them against the kernel-reported hardware.

## [1.2.0] - 2026-11-10

Build `11101441`.

### Added

- **Rebuild Factory Cache** in the Backups tab deletes the device MobileGestalt
  file, after saving a backup of it, so iOS regenerates the original factory
  cache from the mainboard on the next boot. It fully reverts every change, even
  when no backup matches, as a send-for-service fallback. Restart the device
  afterward. Inspired by [Erosion-CN](https://github.com/Kianuni/Erosion-CN).
- **Container cache cleaner** in Tools scans application caches by size and
  cleans a single container or a batch, using the app's existing signed App
  Group access. Only `Library/Caches`, `tmp` and WebKit CacheStorage are
  targeted. Inspired by [Erosion-CN](https://github.com/Kianuni/Erosion-CN).
- Presets for features this device already has are hidden, based on the
  device's real model identifier. **Show Built-in Features** lists them all.
- **Model Number** lists the US (LL/A) model number of this hardware.
- **Check Unofficial Settings** also covers Collision SOS, the boot chime and
  PWM. The boot chime and PWM lists have no Apple reference, so they are
  reported as possibly not official.
- The reference table now lists the iPhone 18 lineup, iPad Air (M4) and
  iPad Pro (M5).
- The device lists and US model numbers are adapted from
  [Erosion-CN](https://github.com/Kianuni/Erosion-CN) (GPL-3.0).

## [1.0.4] - 2026-11-10

Build `11101436`.

### Added

- WAPI preset under **Device → Presets**: disable the WAPI regulatory flag or
  restore the recorded original value. The cached Boolean is resolved from the
  device's own MobileGestalt image instead of a hard-coded slot (#30).
- Per-device originals for the WAPI flag. The value survives edits, app
  restarts, journal migration, and is restored together with the other cached
  options (#30).
- New display presets: high-luminance Always-On Display, AOD flipbook and its
  entry count, HDR photo display, wallpaper parallax control, and experimental
  PWM and DisplayPort capability flags.
- New device presets: Collision SOS, Audio Mix, and Spatial FaceTime audio.
- New intelligence presets: on-device Siri, Audio Intelligence, Personal
  Translator, Photos Clean Up, Handwriting Synthesis, and always-listening Hey
  Siri. These remain capability flags; hardware and region still decide what
  actually runs.
- Korean localization, bringing the app to eight supported languages (#24).
- CI now builds an ad-hoc signed IPA automatically and uploads it as an
  artifact; tag and release runs also attach it to the matching release.

### Changed

- Additional Options and the WAPI row are shown directly in
  **Device → Presets**. The hidden ten-tap unlock on the About version string
  was removed.
- Restore and open actions are disabled while the current document has staged
  edits. Save or discard them first instead of silently losing the changes
  (#37).
- Version bumped to 1.0.4 (`CURRENT_PROJECT_VERSION` 11101436). README version
  badges and the build date were updated.
- All new user-facing strings are localized in the eight supported languages
  (English, Simplified Chinese, Traditional Chinese for Taiwan and Hong Kong,
  Vietnamese, Russian, Persian, and Korean) (#30, #38).

### Fixed

- Device access now falls back across every signed App Group instead of
  trusting the first one. This fixes the `MobileGestalt access was denied`
  error on builds signed with a certificate that carries multiple App Groups
  (#47).
- Field editing preserves exact 64-bit integers, including unsigned values
  above `Int64.max`. Read-back comparison no longer aliases `UInt64.max` with
  `-1` (#31).
- Opening a field and applying it unchanged no longer re-parses its display
  text, preserving sub-millisecond `Date` precision and nested values in
  arrays and dictionaries (#34).
- Malformed `ArtworkTraits` values are no longer replaced or lost when a model
  name or Dynamic Island layout preset is applied. The UI explains that the
  field must be fixed in MG Control first (#38).
- Device backup restores reject a different `CacheUUID`, `CacheVersion`, or
  `CacheData` length before any write, instead of restoring an incompatible
  cache layout (#32).
- Saved backups are verified against their recorded size and SHA-256 digest
  before reuse. Legacy backups without a digest remain readable (#33).
- Shared plist imports reject FIFOs, sockets, directories, and symlinks instead
  of blocking on them, while still accepting regular files (#35).
- File Provider imports coordinate their reads, so placeholders are
  materialized and concurrent changes cannot corrupt the read (#39).
- Cancelling the share extension now resumes a stalled provider continuation
  and cancels the underlying `Progress`, instead of hanging the extension
  (#36).
- Rejecting or confirming one shared plist no longer leaves later queued
  imports waiting for another foreground event. Invalid entries are skipped
  and the queue continues in order (#40).
- Backup restore now validates the saved layout before creating a recovery
  backup or journal entry, so a rejected restore has no side effects (#32).

### Security

- Backup integrity uses a persisted SHA-256 digest. A same-size replacement
  with another valid plist is detected (#33).
- Inbox scans and imports open files with `O_NOFOLLOW` and require a regular
  file descriptor, preventing named-pipe and symlink tricks (#35).

**Full Changelog**: https://github.com/huamidev/GestaltX/compare/v1.0.3...v1.0.4

[1.0.4]: https://github.com/huamidev/GestaltX/releases/tag/v1.0.4
