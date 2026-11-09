# Barly - AGENTS.md

## Project Overview
Barly - macOS status bar management utility

## Guides (MANDATORY)
Read `~/Agents/Guides/xcode-project-guide.md` in full before planning or editing anything.

Read these in full before touching the matching code:
- Swift style (`.swift`): `~/Agents/Style/swift-swiftui-style-guide.md`
- Accessibility (UI code, XIBs, storyboards): `~/Agents/Guides/accessibility-guide.md`

## Dependencies
Before implementing, it is **mandatory** to get a quick overview of the local frameworks this project links (sources in `~/GIT/Libraries/` and `~/GIT/Epics/Libraries/`).

**Always ask before modifying framework code** — changes can affect other apps.

## Naming Convention
- **Menu Bar**: The left side of the top bar showing app menus (App Name, File, Edit, View, etc.)
- **Status Bar**: The right side of the top bar where icons live (system icons, third-party app icons)

## Testing (MANDATORY)
No test targets exist in this project.

## Architecture
Barly is a macOS status bar management app that hides/shows status bar items. It uses a native AppKit lifecycle (`main.swift` + `NSApplication`) with SwiftUI for views only (hosted via `NSHostingController`).

### Status Bar Hide/Show Mechanism

The app uses two `NSStatusItem`s:
- **Arrow item** - Toggle button (right side), handles click events
- **Separator item** - Pipe icon that expands to hide items (left side)

Collapse works by setting the separator's length to 10,000 pixels, pushing other status bar items off-screen. The separator must be positioned to the LEFT of the arrow for this to work (validated via `isSeparatorValidPosition`). If the separator is in the wrong position, an alert is shown to the user explaining how to fix it.

### Notch Support

`DeviceInformation.swift` contains a hardcoded list of notched MacBook Air and MacBook Pro model identifiers; it is the source of truth for which Macs are supported. Add new models there.

The notch hide feature uses `DisplayModeManager` to switch to a 16:10 display mode that doesn't use the notch area.

### Localization

- All user-facing strings must be localized into every language the project supports

## Tools
### Clutter (`tools/Clutter/`)

Helper app for testing Barly with many menu bar and status bar items. Provides buttons to dynamically add/remove:
- Menu bar items ("Menu Item 1", "Menu Item 2", etc.) - adds to the app's main menu
- Status bar items (ladybug SF Symbol icons) - adds to the status bar

```bash
xcodebuild -project tools/Clutter/Clutter.xcodeproj -scheme Clutter -configuration Debug build
```
