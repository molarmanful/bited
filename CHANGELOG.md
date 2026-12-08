# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to
[Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.4.4] - 2026-12-08

### Added

- Add layer decompose functionality

### Changed

- Tweak editor layout

## [0.4.3] - 2026-12-07

### Added

- Add more layer presets via decompositions

### Changed

- Replace "filter dwidth" with dwidth finder queries

### Fixed

- Make paste behavior consistent irrespective of internal table types

## [0.4.2] - 2026-12-06

### Added

- Add parent/ancestor/child/descendant layer finder queries

### Changed

- Rework layer presets to Cartesian product based on glyph "synonyms"

### Fixed

- Fix "next glyph" controls going OOB

## [0.4.1] - 2026-11-30

### Changed

- Update Nerd Fonts data

## [0.4.0] - 2026-11-30

### Added

- **Breaking**: add the layer system
    - Existing saves should auto-migrate without further user action needed
- Begin adding Finder queries for font info

### Changed

- Rework generators to now use the new layer system
- **Breaking**: rework undo/redo to apply across the font session
- **Breaking**: make transforms operate based on glyph BBX instead of canvas
- Migrate large parts of the code to Rust/SQLite for some perf gains

### Removed

- **Breaking**: remove old "stamp" system

## [0.3.0] - 2026-10-25

### Changed

- Tune Godot project settings for applications
- Migrate internal pixel representation to Rust-based bitmap
- Rework preview with dynamically generated font
- Migrate docs to Zensical

### Fixed

- Fix Braillegen

## [0.2.5] - 2026-10-15

### Changed

- Update to Godot 4.7.2

## [0.2.4] - 2026-09-15

### Changed

- Reduce CPU/GPU usage when idle (thanks @AdrianTheFrog!)

### Fixed

- Fix preview window scaling after relaunches (thanks @AdrianTheFrog!)
- Fix theme selection (thanks @AdrianTheFrog!)

## [0.2.3] - 2026-04-19

### Fixed

- Fix BDF parser error messages

## [0.2.2] - 2026-01-31

### Added

- Add display scale setting

### Changed

- Change default corners to sharp on Windows 11

### Fixed

- Fix README (thanks to @Oplexitie!)

## [0.2.1] - 2025-12-28

### Added

- Add debouncing to Finder to prevent delays

### Changed

- Optimize Unicode DB with `WITHOUT ROWID`
- Tweak `variad` font
- Condense table fetch to a single query
- Greatly simplify scroll position calculations

## [0.2.0] - 2025-12-24

### Changed

- Migrate themes to ThemeGen for better inheritance-based theming

## [0.1.1] - 2025-10-18

### Changed

- Update deps

## [0.1.0] - 2025-05-20

### Added

- Add `fontconfig` to Nix deps -- potentially unnecessary?
- Add experimental stamp layers -- needs further experimentation before
  stabilizing
- Add sexify, sepsexify, octify
    - Add corresponding Ants pages
- Add FQL NOT operator

### Changed

- Make bited-generated `glyph.toml` auto-formatted

### Fixed

- Properly handle escaping doublequotes when parsing BDF prop strings

## [0.0.0] - 2025-03-30

### Added

- Initial release!

[0.0.0]: https://github.com/molarmanful/bited/releases/tag/v0.0.0
[0.1.0]: https://github.com/molarmanful/bited/compare/v0.0.0...v0.1.0
[0.1.1]: https://github.com/molarmanful/bited/compare/v0.1.0...v0.1.1
[0.2.0]: https://github.com/molarmanful/bited/compare/v0.1.1...v0.2.0
[0.2.1]: https://github.com/molarmanful/bited/compare/v0.2.0...v0.2.1
[0.2.2]: https://github.com/molarmanful/bited/compare/v0.2.1...v0.2.2
[0.2.3]: https://github.com/molarmanful/bited/compare/v0.2.2...v0.2.3
[0.2.4]: https://github.com/molarmanful/bited/compare/v0.2.3...v0.2.4
[0.2.5]: https://github.com/molarmanful/bited/compare/v0.2.4...v0.2.5
[0.3.0]: https://github.com/molarmanful/bited/compare/v0.2.5...v0.3.0
[0.4.0]: https://github.com/molarmanful/bited/compare/v0.3.0...v0.4.0
[0.4.1]: https://github.com/molarmanful/bited/compare/v0.4.0...v0.4.1
[0.4.2]: https://github.com/molarmanful/bited/compare/v0.4.1...v0.4.2
[0.4.3]: https://github.com/molarmanful/bited/compare/v0.4.2...v0.4.3
[0.4.4]: https://github.com/molarmanful/bited/compare/v0.4.3...v0.4.4
[unreleased]: https://github.com/molarmanful/bited/compare/v0.4.4...HEAD
