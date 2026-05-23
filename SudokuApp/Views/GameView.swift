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

            if viewModel.screen == .game, viewModel.isComplete && !viewModel.isReviewingCompletedGame {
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
    @State private var showingCompletedGames = false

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

            if !viewModel.completedGames.isEmpty {
                Button {
                    showingCompletedGames = true
                } label: {
                    Label("Finished Games", systemImage: "clock.arrow.circlepath")
                }
                .buttonStyle(.bordered)
            }
        }
        .padding(42)
        .sheet(isPresented: $showingCompletedGames) {
            CompletedGamesView(isPresented: $showingCompletedGames)
                .environmentObject(viewModel)
        }
    }
}

private struct CompletedGamesView: View {
    @EnvironmentObject private var viewModel: GameViewModel
    @Binding var isPresented: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Finished Games")
                        .font(.title2.weight(.semibold))
                    Text("Last 5 completed boards")
                        .foregroundStyle(viewModel.settings.theme.secondaryText)
                }

                Spacer()

                Button {
                    isPresented = false
                } label: {
                    Image(systemName: "xmark")
                }
                .buttonStyle(.borderless)
            }

            VStack(spacing: 10) {
                ForEach(viewModel.completedGames) { game in
                    Button {
                        viewModel.openCompletedGame(game)
                        isPresented = false
                    } label: {
                        CompletedGameRow(game: game)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(24)
        .frame(width: 560)
        .background(AppBackground())
    }
}

private struct CompletedGameRow: View {
    @EnvironmentObject private var viewModel: GameViewModel
    let game: CompletedGame

    var body: some View {
        HStack(alignment: .center, spacing: 14) {
            Image(systemName: "checkmark.seal.fill")
                .font(.title2)
                .foregroundStyle(.green)

            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(game.puzzle.difficulty.title)
                        .font(.headline)
                    Spacer()
                    Text(game.completedAt, style: .date)
                        .font(.caption)
                        .foregroundStyle(viewModel.settings.theme.secondaryText)
                }

                HStack(spacing: 14) {
                    Label(GameViewModel.formattedTime(game.puzzle.elapsedSeconds), systemImage: "timer")
                    Label("\(game.puzzle.mistakeCount)", systemImage: "exclamationmark.triangle")
                    Label("\(game.puzzle.hintCount)", systemImage: "scope")
                    Label("\(game.puzzle.revealCount)", systemImage: "eye")
                }
                .font(.caption)
                .foregroundStyle(viewModel.settings.theme.secondaryText)
            }

            Image(systemName: "chevron.right")
                .foregroundStyle(viewModel.settings.theme.secondaryText)
        }
        .padding(14)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 8))
    }
}

private struct GamePlayView: View {
    @EnvironmentObject private var viewModel: GameViewModel

    var body: some View {
        GeometryReader { proxy in
            let playWidth = playColumnWidth(for: proxy.size)

            HStack(alignment: .top, spacing: 28) {
                VStack(alignment: .leading, spacing: 18) {
                    BoardControlsView()
                    BoardView()
                        .frame(width: playWidth, height: playWidth)
                    NumberPadView(layout: .strip)
                        .frame(width: playWidth)
                        .disabled(viewModel.isReviewingCompletedGame)
                }
                .frame(width: playWidth)

                SidePanelView()
                    .frame(width: 220)
            }
            .padding(32)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        }
    }

    private func playColumnWidth(for size: CGSize) -> CGFloat {
        let sidePanelWidth: CGFloat = 220
        let panelSpacing: CGFloat = 28
        let horizontalPadding: CGFloat = 64
        let verticalPadding: CGFloat = 64
        let controlsAndNumberPadHeight: CGFloat = 150
        let maximumBoardSize: CGFloat = 760
        let minimumBoardSize: CGFloat = 420

        let widthAvailable = size.width - sidePanelWidth - panelSpacing - horizontalPadding
        let heightAvailable = size.height - verticalPadding - controlsAndNumberPadHeight
        let available = min(widthAvailable, heightAvailable)

        return min(maximumBoardSize, max(minimumBoardSize, available))
    }
}

private struct GameMetaView: View {
    @EnvironmentObject private var viewModel: GameViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            StatLine(label: "Difficulty", value: viewModel.puzzle.difficulty.title)

            if viewModel.settings.showTimer {
                StatLine(label: "Time", value: GameViewModel.formattedTime(viewModel.puzzle.elapsedSeconds))
            }
        }
        .padding(14)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 8))
    }
}

private struct BoardControlsView: View {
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
            .disabled(viewModel.isReviewingCompletedGame)
            .keyboardShortcut("p", modifiers: .command)

            Spacer()

            Button {
                viewModel.hint()
            } label: {
                Label(viewModel.hintButtonTitle, systemImage: viewModel.hintButtonIcon)
            }
            .disabled(viewModel.isReviewingCompletedGame)
            .keyboardShortcut("h", modifiers: .command)
        }
        .buttonStyle(.bordered)
    }
}

private struct SidePanelView: View {
    @EnvironmentObject private var viewModel: GameViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            GameMetaView()

            Toggle(isOn: Binding(
                get: { viewModel.settings.notesMode },
                set: { _ in viewModel.toggleNotesMode() }
            )) {
                Label("Notes", systemImage: "pencil.and.list.clipboard")
            }
            .toggleStyle(.switch)
            .disabled(viewModel.isReviewingCompletedGame)
            .keyboardShortcut("n", modifiers: [])

            VStack(alignment: .leading, spacing: 8) {
                StatLine(label: "Mistakes", value: "\(viewModel.puzzle.mistakeCount)")
                StatLine(label: "Hints", value: "\(viewModel.puzzle.hintCount)")
                StatLine(label: "Reveals", value: "\(viewModel.puzzle.revealCount)")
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
                Label(viewModel.isReviewingCompletedGame ? "Home" : "New Game", systemImage: viewModel.isReviewingCompletedGame ? "house" : "plus")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .keyboardShortcut("n", modifiers: .command)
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
