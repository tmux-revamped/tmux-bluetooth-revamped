# Changelog

## [2.3.0](https://github.com/tmux-revamped/tmux-bluetooth-revamped/compare/v2.2.2...v2.3.0) (2026-12-29)

### Bug Fixes

* **ci:** keep node_modules out of coverage gate ([9596d57](https://github.com/tmux-revamped/tmux-bluetooth-revamped/commit/9596d5750c91fa268d25f846d7cb4e6a14aa1a5f))
* offer no file after a fish option's value ([f680db0](https://github.com/tmux-revamped/tmux-bluetooth-revamped/commit/f680db069f16b74d3f95376f311afa4379e496e9))

### Features

* add apply and drop details on narrow clients ([2c2a117](https://github.com/tmux-revamped/tmux-bluetooth-revamped/commit/2c2a1171dd841559b284762cd18337b2604cef7f))
* draw shorter device forms on narrow clients ([677217b](https://github.com/tmux-revamped/tmux-bluetooth-revamped/commit/677217b77886a7213a43db37207f06e853e146c6))

## [2.2.2](https://github.com/tmux-revamped/tmux-bluetooth-revamped/compare/v2.2.1...v2.2.2) (2026-12-01)

### Bug Fixes

* store the device cache on one line ([428220e](https://github.com/tmux-revamped/tmux-bluetooth-revamped/commit/428220e4f38722113307621cffa8c4873780a18b))

## [2.2.1](https://github.com/tmux-revamped/tmux-bluetooth-revamped/compare/v2.2.0...v2.2.1) (2026-11-29)

### Bug Fixes

* meet the family's lint and test rules ([12dd615](https://github.com/tmux-revamped/tmux-bluetooth-revamped/commit/12dd615a29832929bc518d4ec113ef7625f83f8e))

## [2.2.0](https://github.com/tmux-revamped/tmux-bluetooth-revamped/compare/v2.1.2...v2.2.0) (2026-11-19)

### Bug Fixes

* fold a table wider than the terminal ([dbfb97e](https://github.com/tmux-revamped/tmux-bluetooth-revamped/commit/dbfb97ecf4104098b8f25b7dbf605fd9b50af048))
* read the grep of macOS as bsd in doctor ([aadc777](https://github.com/tmux-revamped/tmux-bluetooth-revamped/commit/aadc7776186fe776d51b94761bef2e76d08a5827))
* stop a recording that hangs ([a472fde](https://github.com/tmux-revamped/tmux-bluetooth-revamped/commit/a472fde0a37152cbd7302fb37f2050a23191f330))

### Features

* name unknown setting values in doctor ([839898a](https://github.com/tmux-revamped/tmux-bluetooth-revamped/commit/839898af6d13ca7989e1bd90053b7699e56fbb38))

## [2.1.2](https://github.com/tmux-revamped/tmux-bluetooth-revamped/compare/v2.1.1...v2.1.2) (2026-11-18)

### Bug Fixes

* double a hash in a device name ([1a0e715](https://github.com/tmux-revamped/tmux-bluetooth-revamped/commit/1a0e71578eff965e37c28f4ae16bac689e2e2c9a)), closes [y-#S](https://github.com/y-/issues/S) [x#y-demo](https://github.com/x/issues/y-demo) [Desk#S](https://github.com/Desk/issues/S) [Desk#S](https://github.com/Desk/issues/S)
* stop counting some characters twice ([995d0e7](https://github.com/tmux-revamped/tmux-bluetooth-revamped/commit/995d0e748119da6cf57080b9ce4ba61004b5d993))

## [2.1.1](https://github.com/tmux-revamped/tmux-bluetooth-revamped/compare/v2.1.0...v2.1.1) (2026-11-17)

### Bug Fixes

* keep a hash in the path out of the popup ([ae4289d](https://github.com/tmux-revamped/tmux-bluetooth-revamped/commit/ae4289d79afb06223b89214b6d52a8b82e2a5cd3))

## [2.1.0](https://github.com/tmux-revamped/tmux-bluetooth-revamped/compare/v2.0.0...v2.1.0) (2026-11-16)

### Bug Fixes

* bind the popup key when tmux does not know it ([cb8f9f9](https://github.com/tmux-revamped/tmux-bluetooth-revamped/commit/cb8f9f975189a6c501ca54fd9d940da5f95182f2))
* find the popup key in the whole prefix table ([c8fb5bf](https://github.com/tmux-revamped/tmux-bluetooth-revamped/commit/c8fb5bfdcefc63d456831847e5365dd23b4061a9))

### Features

* connect, disconnect and power from a popup ([c3394ce](https://github.com/tmux-revamped/tmux-bluetooth-revamped/commit/c3394ce9e18e87d381113c1396e9fb9298a15beb))

## [2.0.0](https://github.com/tmux-revamped/tmux-bluetooth-revamped/compare/v1.2.1...v2.0.0) (2026-11-16)

* feat!: rewrite the plugin in POSIX sh ([7ecd4f4](https://github.com/tmux-revamped/tmux-bluetooth-revamped/commit/7ecd4f4a9cbf788ff2246c9af621a7d40d824e11))

### Bug Fixes

* escape JSON the same way on every awk ([3e9b9b9](https://github.com/tmux-revamped/tmux-bluetooth-revamped/commit/3e9b9b9b54ab1547550eaecc2189785efab4f5de))

### Features

* add a shared desktop notifier ([2feab6d](https://github.com/tmux-revamped/tmux-bluetooth-revamped/commit/2feab6dd3e5ff41045a8ac7ff127a18ec08ca03e))
* **family:** accept bot updates in the audit ([7f3f913](https://github.com/tmux-revamped/tmux-bluetooth-revamped/commit/7f3f913ae2afdb087dc513d68d1955bea2e2859c))

### BREAKING CHANGES

* the scripts moved from src/ to bin/ and lib/, so a
status line that called src/bluetooth.sh directly instead of through a
placeholder must call bin/bluetooth-revamped status device.

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [1.2.1] - 2026-10-27

### Fixed

* On Linux, only Bluetooth devices are listed. The upower dump is parsed one
  `Device:` block at a time and blocks that are not bluez devices, such as the
  laptop battery and the DisplayDevice, are skipped.
* On macOS, AirPods that report `Left`, `Right` and `Case Battery Level` lines
  are listed once under their name with the lower earbud level, instead of as
  extra entries with no name. The case level is used when no earbud reports.
* On macOS, a connected device whose name starts with a symbol or a
  non-ASCII character is listed instead of skipped.
* A non-numeric `@bluetooth_revamped_interval` falls back to 30 seconds
  instead of reaching shell arithmetic, where it could break the refresh or run
  a command substitution.
* The status line jobs quote the plugin path, so the plugin works when installed
  under a directory whose name contains a space or a single quote.

## [1.2.0] - 2026-06-29

### Added

* `#{bluetooth_count}` placeholder: the number of connected devices, for narrow
  status bars.
* `#{bluetooth_min}` placeholder: a single summary of the lowest-battery device,
  for users who do not want the full list.

### Fixed

* Connected devices that report no battery level are now listed by name instead
  of being dropped. The macOS parser also skips the "Not Connected" section so
  disconnected devices never appear.

## [1.1.1] - 2026-06-23

### Changed

* Self-audit for the family hardening pass. Device detection works on both macOS
  and Linux, and the segment colors are named colors that survive the tmux 3.7
  format-expansion change. No code change needed.

## [1.1.0] - 2026-06-20

### Added

* Enumerate every connected Bluetooth device, joined by a configurable separator,
  instead of only the first device.

## [1.0.0] - 2026-06-19

### Added

* Bluetooth placeholders: `#{bluetooth}` and `#{bluetooth_icon}`.
* Non-blocking design: the device query runs in a background worker and the value
  is read from a tmux user-option, with no temp files.
* macOS via `system_profiler`, Linux via `upower`.
* Empty output when no device is connected.
