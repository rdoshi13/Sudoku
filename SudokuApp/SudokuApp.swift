import SwiftUI

@main
struct SudokuApp: App {
    @StateObject private var gameViewModel = GameViewModel()

    var body: some Scene {
        WindowGroup {
            GameView()
                .environmentObject(gameViewModel)
                .frame(minWidth: 1080, minHeight: 800)
        }
        .defaultSize(width: 1240, height: 900)
        .windowStyle(.hiddenTitleBar)
        .commands {
            CommandGroup(replacing: .newItem) {
                Button(gameViewModel.screen == .home ? "Start New Game" : "New Game...") {
                    if gameViewModel.screen == .home {
                        gameViewModel.newGame()
                    } else {
                        gameViewModel.showHome()
                    }
                }
                .keyboardShortcut("n", modifiers: .command)
            }

            CommandGroup(replacing: .undoRedo) {
                Button("Undo") {
                    gameViewModel.undo()
                }
                .disabled(!gameViewModel.canUndo)
                .keyboardShortcut("z", modifiers: .command)

                Button("Redo") {
                    gameViewModel.redo()
                }
                .disabled(!gameViewModel.canRedo)
                .keyboardShortcut("z", modifiers: [.command, .shift])
            }

            CommandMenu("Game") {
                Button(gameViewModel.puzzle.isPaused ? "Resume" : "Pause") {
                    gameViewModel.togglePause()
                }
                .disabled(gameViewModel.screen != .game)
                .keyboardShortcut("p", modifiers: .command)

                Button(gameViewModel.hintButtonTitle) {
                    gameViewModel.hint()
                }
                .disabled(gameViewModel.screen != .game)
                .keyboardShortcut("h", modifiers: .command)

                Toggle("Notes Mode", isOn: Binding(
                    get: { gameViewModel.settings.notesMode },
                    set: { _ in gameViewModel.toggleNotesMode() }
                ))
                .disabled(gameViewModel.screen != .game)
                .keyboardShortcut("n", modifiers: [])

                Divider()

                Button("Continue Game") {
                    gameViewModel.continueGame()
                }
                .disabled(!gameViewModel.canContinueSavedGame)

                Menu("New Game Difficulty") {
                    ForEach(SudokuDifficulty.allCases) { difficulty in
                        Button(difficulty.title) {
                            gameViewModel.newGame(difficulty: difficulty)
                        }
                    }
                }
            }

            CommandMenu("Difficulty") {
                ForEach(SudokuDifficulty.allCases) { difficulty in
                    Button(difficulty.title) {
                        gameViewModel.settings.selectedDifficulty = difficulty
                    }
                    .disabled(gameViewModel.screen == .game)
                }
            }

            CommandMenu("Theme") {
                ForEach(SudokuTheme.allCases) { theme in
                    Button(theme.title) {
                        gameViewModel.settings.theme = theme
                    }
                }
            }
        }

        Settings {
            SettingsView()
                .environmentObject(gameViewModel)
        }
    }
}
