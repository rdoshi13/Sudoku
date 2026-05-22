import SwiftUI

struct GameView: View {
    @EnvironmentObject private var viewModel: GameViewModel

    var body: some View {
        ZStack {
            AppBackground()

            switch viewModel.screen {
            case .home:
                HomeView()
                    .transition(.opacity.combined(with: .scale(scale: 0.98)))
            case .game:
                GamePlayView()
                    .transition(.opacity)
            }

            if viewModel.screen == .game, viewModel.puzzle.isPaused && !viewModel.isComplete {
                PauseOverlayView()
            }

            if viewModel.screen == .game, viewModel.isComplete {
                CompletionOverlayView()
            }
        }
        .animation(.easeInOut(duration: 0.22), value: viewModel.screen)
        .foregroundStyle(viewModel.settings.theme.primaryText)
        .background(KeyCaptureView { characters, keyCode, modifiers in
            viewModel.handleKey(characters, keyCode: keyCode, modifiers: modifiers)
        })
    }
}

private struct AppBackground: View {
    @EnvironmentObject private var viewModel: GameViewModel

    var body: some View {
        LinearGradient(
            colors: [
                viewModel.settings.theme.windowBackground,
                Color(nsColor: .underPageBackgroundColor)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()
    }
}

private struct HomeView: View {
    @EnvironmentObject private var viewModel: GameViewModel

    var body: some View {
        VStack(spacing: 34) {
            VStack(spacing: 8) {
                Text("Sudoku")
                    .font(.system(size: 58, weight: .semibold, design: .rounded))
                Text("Choose a difficulty and settle in.")
                    .font(.title3)
                    .foregroundStyle(viewModel.settings.theme.secondaryText)
            }

            VStack(spacing: 22) {
                Picker("Difficulty", selection: Binding(
                    get: { viewModel.settings.selectedDifficulty },
                    set: { viewModel.settings.selectedDifficulty = $0 }
                )) {
                    ForEach(SudokuDifficulty.allCases) { difficulty in
                        Text(difficulty.title).tag(difficulty)
                    }
                }
                .pickerStyle(.segmented)
                .frame(width: 430)

                Button {
                    viewModel.newGame(difficulty: viewModel.settings.selectedDifficulty)
                } label: {
                    Label("Start New Game", systemImage: "play.fill")
                        .font(.title3.weight(.semibold))
                        .frame(width: 260)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .keyboardShortcut(.defaultAction)
            }
            .padding(28)
            .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 12))

            if viewModel.puzzle.elapsedSeconds > 0 && !viewModel.isComplete {
                Button {
                    viewModel.continueGame()
                } label: {
                    Label("Continue \(viewModel.puzzle.difficulty.title) Game", systemImage: "arrow.right.circle")
                }
                .buttonStyle(.bordered)
            }
        }
        .padding(42)
    }
}

private struct GamePlayView: View {
    var body: some View {
        HStack(spacing: 28) {
            VStack(alignment: .leading, spacing: 18) {
                HeaderView()
                BoardView()
                FooterControlsView()
            }
            .frame(maxWidth: 620)

            SidePanelView()
                .frame(width: 220)
        }
        .padding(32)
    }
}

private struct HeaderView: View {
    @EnvironmentObject private var viewModel: GameViewModel

    var body: some View {
        HStack(alignment: .lastTextBaseline) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Sudoku")
                    .font(.system(size: 34, weight: .semibold, design: .rounded))
                Text(viewModel.puzzle.difficulty.title)
                    .font(.callout)
                    .foregroundStyle(viewModel.settings.theme.secondaryText)
            }

            Spacer()

            if viewModel.settings.showTimer {
                Text(GameViewModel.formattedTime(viewModel.puzzle.elapsedSeconds))
                    .font(.system(.title3, design: .monospaced, weight: .medium))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 8))
            }
        }
    }
}

private struct FooterControlsView: View {
    @EnvironmentObject private var viewModel: GameViewModel

    var body: some View {
        HStack(spacing: 10) {
            Button {
                viewModel.undo()
            } label: {
                Label("Undo", systemImage: "arrow.uturn.backward")
            }
            .disabled(!viewModel.canUndo)
            .keyboardShortcut("z", modifiers: .command)

            Button {
                viewModel.redo()
            } label: {
                Label("Redo", systemImage: "arrow.uturn.forward")
            }
            .disabled(!viewModel.canRedo)
            .keyboardShortcut("z", modifiers: [.command, .shift])

            Button {
                viewModel.togglePause()
            } label: {
                Label(viewModel.puzzle.isPaused ? "Resume" : "Pause", systemImage: viewModel.puzzle.isPaused ? "play.fill" : "pause.fill")
            }
            .keyboardShortcut("p", modifiers: .command)

            Spacer()

            Button {
                viewModel.hint()
            } label: {
                Label(viewModel.hintButtonTitle, systemImage: viewModel.hintButtonIcon)
            }
            .keyboardShortcut("h", modifiers: .command)
        }
        .buttonStyle(.bordered)
    }
}

private struct SidePanelView: View {
    @EnvironmentObject private var viewModel: GameViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            NumberPadView()

            Toggle(isOn: Binding(
                get: { viewModel.settings.notesMode },
                set: { _ in viewModel.toggleNotesMode() }
            )) {
                Label("Notes", systemImage: "pencil.and.list.clipboard")
            }
            .toggleStyle(.switch)
            .keyboardShortcut("n", modifiers: [])

            VStack(alignment: .leading, spacing: 8) {
                StatLine(label: "Mistakes", value: "\(viewModel.puzzle.mistakeCount)")
                StatLine(label: "Filled", value: "\(filledCount)/81")
            }
            .padding(14)
            .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 8))

            if let hintMessage = viewModel.hintMessage {
                Label(hintMessage, systemImage: viewModel.hintButtonIcon)
                    .font(.callout)
                    .foregroundStyle(viewModel.settings.theme.secondaryText)
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 8))
            }

            Button {
                viewModel.showHome()
            } label: {
                Label("New Game", systemImage: "plus")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .keyboardShortcut("n", modifiers: .command)

            Spacer()
        }
    }

    private var filledCount: Int {
        viewModel.puzzle.current.flatMap { $0 }.filter { $0 != 0 }.count
    }
}

private struct StatLine: View {
    @EnvironmentObject private var viewModel: GameViewModel
    var label: String
    var value: String

    var body: some View {
        HStack {
            Text(label)
                .foregroundStyle(viewModel.settings.theme.secondaryText)
            Spacer()
            Text(value)
                .font(.system(.body, design: .monospaced, weight: .medium))
        }
    }
}

private struct PauseOverlayView: View {
    @EnvironmentObject private var viewModel: GameViewModel

    var body: some View {
        VStack(spacing: 14) {
            Image(systemName: "pause.circle.fill")
                .font(.system(size: 46))
                .foregroundStyle(viewModel.settings.theme.secondaryText)
            Text("Paused")
                .font(.title2.weight(.semibold))
            Button("Resume") {
                viewModel.togglePause()
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(34)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
        .shadow(radius: 24)
    }
}

private struct CompletionOverlayView: View {
    @EnvironmentObject private var viewModel: GameViewModel

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 48))
                .foregroundStyle(.green)
            Text("Solved")
                .font(.title.weight(.semibold))
            Text("\(viewModel.puzzle.difficulty.title) in \(GameViewModel.formattedTime(viewModel.puzzle.elapsedSeconds))")
                .foregroundStyle(viewModel.settings.theme.secondaryText)
            Button("New Game") {
                viewModel.showHome()
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(34)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
        .shadow(radius: 24)
    }
}
