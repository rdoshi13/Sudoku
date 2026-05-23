# Sudoku

A premium native Sudoku app for macOS, built with SwiftUI.

Sudoku is designed to feel calm, fast, and at home on the Mac: a polished board, keyboard-first controls, gentle validation, notes, hints, themes, and automatic active-game resume.

![App Icon](SudokuApp/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon-256x256@2x.png)

## How to open the app

- Download the app from releases.
- Unzip and double click on Sudoku app.
- Mac will probably mark it as malware as I don't have a paid certificate. Click Done.
- Go to Settings > Privacy and Security > Scroll down and find the app > Click Open anyways
- It will again prompt to delete. Click Open and enter password/fingerprint.
- Enjoy! 




## Features

- Native macOS SwiftUI app
- Generated Sudoku puzzles with unique solutions
- Easy, Medium, Hard, and Expert difficulties
- Mouse and keyboard input
- Notes mode / pencil marks
- Undo and redo
- Staged hints: focus a cell, show candidates, then reveal
- Timer with pause support
- Gentle conflict highlighting without failing the player
- Active-game resume
- Settings persistence
- Multiple themes: Graphite, Paper, Midnight, Sage, and Rosewood
- Native macOS menus and keyboard shortcuts
- App sandbox entitlement and hardened-runtime project setting
- Full macOS app icon asset set

## Requirements

- macOS 14 or later
- Xcode 16 or later recommended
- [XcodeGen](https://github.com/yonaskolb/XcodeGen)

Install XcodeGen with Homebrew:

```bash
brew install xcodegen
```

## Getting Started

Generate the Xcode project:

```bash
xcodegen generate
```

Open the project:

```bash
open Sudoku.xcodeproj
```

Run the app from Xcode with the `Sudoku` scheme.

## Build And Test

Run tests:

```bash
xcodebuild test -project Sudoku.xcodeproj -scheme Sudoku -destination 'platform=macOS'
```

Build locally:

```bash
xcodebuild build -project Sudoku.xcodeproj -scheme Sudoku -destination 'platform=macOS'
```

## Release / Sharing

For informal sharing with family or friends:

1. Build the app in Xcode.
2. Find `Sudoku.app` in the build products folder.
3. Compress `Sudoku.app` into a `.zip`.
4. Share the `.zip`.

Because this is not Developer ID notarized, macOS may show a Gatekeeper warning on another Mac. The recipient can usually open it with right-click > Open.

For polished public distribution outside the App Store, use Developer ID signing and notarization from Xcode Archive.

Do not commit built `.app`, `.dmg`, `.zip`, or archive files to the repository. Upload distributable builds to GitHub Releases instead.

## Signing

To archive a release build:

1. Open `Sudoku.xcodeproj`.
2. Select the `Sudoku` target.
3. Open Signing & Capabilities.
4. Choose your Apple Developer Team.
5. Use Product > Archive.

The project includes a sandbox entitlement and hardened-runtime setting. Hardened runtime is only active for properly signed distribution builds, not local ad-hoc builds.

## Keyboard Shortcuts

- `1-9`: Enter number or toggle note
- `Delete` / `Backspace`: Clear selected cell
- Arrow keys: Move selection
- `N`: Toggle notes mode
- `Command+N`: New game / home
- `Command+Z`: Undo
- `Shift+Command+Z`: Redo
- `Command+P`: Pause / resume
- `Command+H`: Hint
- `Command+,`: Settings

## Project Structure

```text
SudokuApp/
  Engine/          Solver, generator, validator, difficulty rater
  Models/          Puzzle, theme, settings, moves, difficulty
  Persistence/     Saved game and settings stores
  Resources/       Asset catalog and app icon
  ViewModels/      Game state and input handling
  Views/           SwiftUI app, board, cells, controls, settings

SudokuTests/       XCTest coverage for engine, persistence, and gameplay state
project.yml        XcodeGen project definition
```

## Current Scope

This is a polished playable MVP. It does not currently include stats, streaks, daily puzzles, iCloud sync, printing, or App Store metadata/screenshots.
