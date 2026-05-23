import AppKit
import Combine
import Foundation

@MainActor
final class GameViewModel: ObservableObject {
    enum Screen: Equatable {
        case home
        case game
    }

    enum HintStage: Equatable {
        case idle
        case candidates(SudokuPosition, [Int])
    }

    @Published private(set) var puzzle: SudokuPuzzle
    @Published var settings: GameSettings {
        didSet {
            settingsStore.save(settings)
        }
    }
    @Published var screen: Screen = .home
    @Published var selectedPosition = SudokuPosition(row: 0, column: 0)
    @Published private(set) var isComplete = false
    @Published private(set) var isReviewingCompletedGame = false
    @Published private(set) var hintStage: HintStage = .idle
    @Published private(set) var completedGames: [CompletedGame]

    private let settingsStore: SettingsStore
    private let savedGameStore: SavedGameStore
    private let completedGameStore: CompletedGameStore
    private var undoStack: [SudokuMove] = []
    private var redoStack: [SudokuMove] = []
    private var timerCancellable: AnyCancellable?

    init(
        settingsStore: SettingsStore = SettingsStore(),
        savedGameStore: SavedGameStore = SavedGameStore(),
        completedGameStore: CompletedGameStore = CompletedGameStore()
    ) {
        self.settingsStore = settingsStore
        self.savedGameStore = savedGameStore
        self.completedGameStore = completedGameStore
        let loadedSettings = settingsStore.load()
        self.settings = loadedSettings
        self.completedGames = completedGameStore.load()
        if let savedPuzzle = savedGameStore.load(),
           !SudokuValidator.isComplete(current: savedPuzzle.current, solution: savedPuzzle.solution) {
            self.puzzle = savedPuzzle
        } else {
            savedGameStore.clear()
            self.puzzle = SudokuGenerator.generate(difficulty: loadedSettings.selectedDifficulty)
        }
        self.isComplete = SudokuValidator.isComplete(current: puzzle.current, solution: puzzle.solution)
        startTimer()
    }

    var conflictPositions: Set<SudokuPosition> {
        settings.liveChecking ? SudokuValidator.wrongPositions(current: puzzle.current, solution: puzzle.solution) : []
    }

    var selectedValue: Int {
        puzzle.current[selectedPosition.row][selectedPosition.column]
    }

    func count(of value: Int) -> Int {
        puzzle.current.flatMap { $0 }.filter { $0 == value }.count
    }

    func canUseNumber(_ value: Int) -> Bool {
        count(of: value) < 9
    }

    var canUndo: Bool { !undoStack.isEmpty }
    var canRedo: Bool { !redoStack.isEmpty }
    var canContinueSavedGame: Bool { puzzle.elapsedSeconds > 0 && !isComplete && !isReviewingCompletedGame }

    var hintButtonTitle: String {
        switch hintStage {
        case .idle:
            "Hint"
        case .candidates:
            "Reveal"
        }
    }

    var hintButtonIcon: String {
        switch hintStage {
        case .idle:
            "scope"
        case .candidates:
            "eye"
        }
    }

    var hintedPosition: SudokuPosition? {
        switch hintStage {
        case .idle:
            nil
        case .candidates(let position, _):
            position
        }
    }

    var hintedCandidates: [Int] {
        if case .candidates(_, let candidates) = hintStage {
            return candidates
        }
        return []
    }

    var hintMessage: String? {
        switch hintStage {
        case .idle:
            nil
        case .candidates(_, let candidates):
            "Possible values: \(candidates.map(String.init).joined(separator: ", "))"
        }
    }

    func newGame(difficulty: SudokuDifficulty? = nil) {
        let nextDifficulty = difficulty ?? settings.selectedDifficulty
        settings.selectedDifficulty = nextDifficulty
        puzzle = SudokuGenerator.generate(difficulty: nextDifficulty)
        selectedPosition = firstEditablePosition(in: puzzle)
        undoStack.removeAll()
        redoStack.removeAll()
        isComplete = false
        isReviewingCompletedGame = false
        hintStage = .idle
        screen = .game
        savedGameStore.save(puzzle)
    }

    func showHome() {
        screen = .home
        if isReviewingCompletedGame {
            restoreActiveGameForHome()
        }
        persistPuzzle()
    }

    func continueGame() {
        isReviewingCompletedGame = false
        screen = .game
    }

    func openCompletedGame(_ game: CompletedGame) {
        puzzle = game.puzzle
        selectedPosition = firstEditablePosition(in: puzzle)
        undoStack.removeAll()
        redoStack.removeAll()
        isComplete = true
        isReviewingCompletedGame = true
        hintStage = .idle
        screen = .game
    }

    func select(_ position: SudokuPosition) {
        guard (0..<9).contains(position.row), (0..<9).contains(position.column) else { return }
        if selectedPosition != position {
            hintStage = .idle
        }
        selectedPosition = position
    }

    func moveSelection(rowDelta: Int, columnDelta: Int) {
        let row = min(8, max(0, selectedPosition.row + rowDelta))
        let column = min(8, max(0, selectedPosition.column + columnDelta))
        selectedPosition = SudokuPosition(row: row, column: column)
    }

    func enter(_ value: Int) {
        guard screen == .game, !isReviewingCompletedGame, (1...9).contains(value), !puzzle.isPaused else { return }
        guard canUseNumber(value) else { return }
        if settings.notesMode {
            toggleNote(value)
        } else {
            setValue(value)
        }
    }

    func clearSelectedCell() {
        guard screen == .game, !isReviewingCompletedGame, !puzzle.isGiven(selectedPosition), !puzzle.isPaused else { return }
        applyMove(to: selectedPosition, value: 0, notes: [])
    }

    func toggleNotesMode() {
        settings.notesMode.toggle()
    }

    func togglePause() {
        guard screen == .game, !isReviewingCompletedGame else { return }
        puzzle.isPaused.toggle()
        persistPuzzle()
    }

    func undo() {
        guard screen == .game, !isReviewingCompletedGame else { return }
        guard let move = undoStack.popLast() else { return }
        applyStoredMove(move, reversing: true)
        redoStack.append(move)
    }

    func redo() {
        guard screen == .game, !isReviewingCompletedGame else { return }
        guard let move = redoStack.popLast() else { return }
        applyStoredMove(move, reversing: false)
        undoStack.append(move)
    }

    func hint() {
        guard screen == .game, !isReviewingCompletedGame, !puzzle.isPaused else { return }

        switch hintStage {
        case .idle:
            let position = selectedHintPosition()
            selectedPosition = position
            puzzle.hintCount += 1
            hintStage = .candidates(position, candidates(for: position))
            persistPuzzle()
        case .candidates(let position, _):
            selectedPosition = position
            puzzle.revealCount += 1
            setValue(puzzle.solution[position.row][position.column], resetsHint: false)
            hintStage = .idle
        }
    }

    func handleKey(_ characters: String, keyCode: UInt16, modifiers: NSEvent.ModifierFlags) {
        if modifiers.contains(.command) {
            handleCommandKey(characters.lowercased(), modifiers: modifiers)
            return
        }

        guard screen == .game else {
            if keyCode == 36 {
                newGame(difficulty: settings.selectedDifficulty)
            }
            return
        }

        if let number = Int(characters), (1...9).contains(number) {
            enter(number)
            return
        }

        switch keyCode {
        case 51, 117:
            clearSelectedCell()
        case 123:
            moveSelection(rowDelta: 0, columnDelta: -1)
        case 124:
            moveSelection(rowDelta: 0, columnDelta: 1)
        case 125:
            moveSelection(rowDelta: 1, columnDelta: 0)
        case 126:
            moveSelection(rowDelta: -1, columnDelta: 0)
        default:
            if characters.lowercased() == "n" {
                toggleNotesMode()
            }
        }
    }

    private func handleCommandKey(_ character: String, modifiers: NSEvent.ModifierFlags) {
        switch character {
        case "n":
            screen == .home ? newGame(difficulty: settings.selectedDifficulty) : showHome()
        case "z":
            modifiers.contains(.shift) ? redo() : undo()
        case "p":
            if screen == .game {
                togglePause()
            }
        case "h":
            if screen == .game {
                hint()
            }
        default:
            break
        }
    }

    private func setValue(_ value: Int, resetsHint: Bool = true) {
        guard !puzzle.isGiven(selectedPosition), !puzzle.isPaused else { return }
        let notes = value == 0 ? puzzle.notes[selectedPosition.row][selectedPosition.column] : []
        applyMove(to: selectedPosition, value: value, notes: notes, resetsHint: resetsHint)
    }

    private func toggleNote(_ value: Int) {
        guard !puzzle.isGiven(selectedPosition), puzzle.current[selectedPosition.row][selectedPosition.column] == 0 else {
            return
        }

        var notes = Set(puzzle.notes[selectedPosition.row][selectedPosition.column])
        if notes.contains(value) {
            notes.remove(value)
        } else {
            notes.insert(value)
        }
        applyMove(to: selectedPosition, value: 0, notes: notes.sorted())
    }

    private func applyMove(to position: SudokuPosition, value: Int, notes: [Int], resetsHint: Bool = true) {
        let previousValue = puzzle.current[position.row][position.column]
        let previousNotes = puzzle.notes[position.row][position.column]
        guard previousValue != value || previousNotes != notes else { return }

        let previousMistakes = puzzle.mistakeCount
        puzzle.current[position.row][position.column] = value
        puzzle.notes[position.row][position.column] = notes

        if settings.liveChecking, value != 0, value != puzzle.solution[position.row][position.column] {
            puzzle.mistakeCount += 1
        }

        let move = SudokuMove(
            position: position,
            beforeValue: previousValue,
            afterValue: value,
            beforeNotes: previousNotes,
            afterNotes: notes,
            previousMistakeCount: previousMistakes
        )
        undoStack.append(move)
        redoStack.removeAll()
        if resetsHint {
            hintStage = .idle
        }
        finishMutation()
    }

    private func applyStoredMove(_ move: SudokuMove, reversing: Bool) {
        let value = reversing ? move.beforeValue : move.afterValue
        let notes = reversing ? move.beforeNotes : move.afterNotes
        puzzle.current[move.position.row][move.position.column] = value
        puzzle.notes[move.position.row][move.position.column] = notes
        hintStage = .idle
        finishMutation()
    }

    private func candidates(for position: SudokuPosition) -> [Int] {
        guard !puzzle.isGiven(position), puzzle.current[position.row][position.column] == 0 else {
            return []
        }

        return (1...9).filter { value in
            var grid = puzzle.current
            grid[position.row][position.column] = value
            return !SudokuValidator.hasConflict(at: position, in: grid)
        }
    }

    private func finishMutation() {
        let wasComplete = isComplete
        isComplete = SudokuValidator.isComplete(current: puzzle.current, solution: puzzle.solution)
        if isComplete {
            puzzle.isPaused = true
            if !wasComplete && !isReviewingCompletedGame {
                completedGames = completedGameStore.saveCompleted(puzzle)
            }
        }
        persistPuzzle()
    }

    private func selectedHintPosition() -> SudokuPosition {
        if !puzzle.isGiven(selectedPosition),
           puzzle.current[selectedPosition.row][selectedPosition.column] != puzzle.solution[selectedPosition.row][selectedPosition.column] {
            return selectedPosition
        }

        for row in 0..<9 {
            for column in 0..<9 {
                let position = SudokuPosition(row: row, column: column)
                if !puzzle.isGiven(position), puzzle.current[row][column] != puzzle.solution[row][column] {
                    return position
                }
            }
        }

        return selectedPosition
    }

    private func firstEditablePosition(in puzzle: SudokuPuzzle) -> SudokuPosition {
        for row in 0..<9 {
            for column in 0..<9 {
                let position = SudokuPosition(row: row, column: column)
                if !puzzle.isGiven(position) {
                    return position
                }
            }
        }
        return SudokuPosition(row: 0, column: 0)
    }

    private func restoreActiveGameForHome() {
        if let savedPuzzle = savedGameStore.load(),
           !SudokuValidator.isComplete(current: savedPuzzle.current, solution: savedPuzzle.solution) {
            puzzle = savedPuzzle
            selectedPosition = firstEditablePosition(in: savedPuzzle)
            isComplete = false
        } else {
            savedGameStore.clear()
            puzzle = SudokuGenerator.generate(difficulty: settings.selectedDifficulty)
            selectedPosition = firstEditablePosition(in: puzzle)
            isComplete = false
        }
        undoStack.removeAll()
        redoStack.removeAll()
        hintStage = .idle
        isReviewingCompletedGame = false
    }

    private func startTimer() {
        timerCancellable = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self, self.screen == .game, !self.puzzle.isPaused, !self.isComplete else { return }
                self.puzzle.elapsedSeconds += 1
                self.persistPuzzle()
            }
    }

    private func persistPuzzle() {
        guard !isReviewingCompletedGame else { return }
        savedGameStore.save(puzzle)
    }
}

extension GameViewModel {
    static func formattedTime(_ seconds: Int) -> String {
        let minutes = seconds / 60
        let seconds = seconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
