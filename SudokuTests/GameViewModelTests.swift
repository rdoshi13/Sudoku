import Foundation
import XCTest
@testable import Sudoku

@MainActor
final class GameViewModelTests: XCTestCase {
    func testAppStartsOnHomeAndIgnoresGameplayInputThere() {
        let viewModel = makeViewModel()
        let editable = firstEditablePosition(in: viewModel.puzzle)
        viewModel.select(editable)

        XCTAssertEqual(viewModel.screen, .home)

        viewModel.enter(3)
        XCTAssertEqual(viewModel.puzzle.current[editable.row][editable.column], 0)
    }

    func testNotesAndUndoRedoRestoreState() {
        let viewModel = makeViewModel()
        viewModel.continueGame()
        let editable = firstEditablePosition(in: viewModel.puzzle)
        viewModel.select(editable)

        viewModel.settings.notesMode = true
        viewModel.enter(5)
        XCTAssertEqual(viewModel.puzzle.notes[editable.row][editable.column], [5])

        viewModel.undo()
        XCTAssertEqual(viewModel.puzzle.notes[editable.row][editable.column], [])

        viewModel.redo()
        XCTAssertEqual(viewModel.puzzle.notes[editable.row][editable.column], [5])
    }

    func testNonConflictingWrongEntryCountsMistakeAndShowsError() {
        let viewModel = makeViewModel()
        viewModel.continueGame()
        let position = SudokuPosition(row: 0, column: 0)
        viewModel.select(position)

        viewModel.enter(2)

        XCTAssertEqual(viewModel.puzzle.current[position.row][position.column], 2)
        XCTAssertEqual(viewModel.puzzle.mistakeCount, 1)
        XCTAssertTrue(viewModel.conflictPositions.contains(position))
    }

    func testConflictingEntryCountsMistakeAndUndoDoesNotReduceCount() {
        let viewModel = makeViewModel()
        viewModel.continueGame()
        let position = SudokuPosition(row: 0, column: 0)
        viewModel.select(position)

        viewModel.enter(4)
        XCTAssertEqual(viewModel.puzzle.mistakeCount, 1)
        XCTAssertTrue(viewModel.conflictPositions.contains(position))

        viewModel.undo()
        XCTAssertEqual(viewModel.puzzle.mistakeCount, 1)

        viewModel.redo()
        XCTAssertEqual(viewModel.puzzle.mistakeCount, 1)
    }

    func testCannotEnterNumberAlreadyUsedNineTimes() {
        var puzzle = samplePuzzle()
        let editable = SudokuPosition(row: 0, column: 0)
        puzzle.current = puzzle.solution
        puzzle.current[editable.row][editable.column] = 0

        let viewModel = makeViewModel(puzzle: puzzle)
        viewModel.continueGame()
        viewModel.select(editable)

        XCTAssertEqual(viewModel.count(of: 1), 9)
        XCTAssertFalse(viewModel.canUseNumber(1))

        viewModel.enter(1)

        XCTAssertEqual(viewModel.puzzle.current[editable.row][editable.column], 0)
    }

    func testCanEnterNumberUsedFewerThanNineTimes() {
        var puzzle = samplePuzzle()
        let editable = SudokuPosition(row: 0, column: 0)
        puzzle.current = puzzle.solution
        puzzle.current[editable.row][editable.column] = 0

        let viewModel = makeViewModel(puzzle: puzzle)
        viewModel.continueGame()
        viewModel.select(editable)

        XCTAssertEqual(viewModel.count(of: 5), 8)
        XCTAssertTrue(viewModel.canUseNumber(5))

        viewModel.enter(5)

        XCTAssertEqual(viewModel.puzzle.current[editable.row][editable.column], 5)
    }

    func testHintProgressesFromCandidatesToReveal() {
        let viewModel = makeViewModel()
        viewModel.continueGame()
        let position = SudokuPosition(row: 0, column: 0)
        viewModel.select(position)

        viewModel.hint()
        XCTAssertEqual(viewModel.hintedPosition, position)
        XCTAssertEqual(viewModel.hintedCandidates, [2, 5])
        XCTAssertEqual(viewModel.hintButtonTitle, "Reveal")
        XCTAssertEqual(viewModel.puzzle.current[position.row][position.column], 0)
        XCTAssertEqual(viewModel.puzzle.hintCount, 1)
        XCTAssertEqual(viewModel.puzzle.revealCount, 0)

        viewModel.hint()
        XCTAssertEqual(viewModel.puzzle.current[position.row][position.column], 5)
        XCTAssertNil(viewModel.hintedPosition)
        XCTAssertEqual(viewModel.hintButtonTitle, "Hint")
        XCTAssertEqual(viewModel.puzzle.hintCount, 1)
        XCTAssertEqual(viewModel.puzzle.revealCount, 1)
    }

    func testManualEntryResetsHintState() {
        let viewModel = makeViewModel()
        viewModel.continueGame()
        let hinted = SudokuPosition(row: 0, column: 0)
        let other = SudokuPosition(row: 0, column: 2)
        viewModel.select(hinted)
        viewModel.hint()

        viewModel.select(other)
        viewModel.enter(4)

        XCTAssertNil(viewModel.hintedPosition)
    }

    func testSavedGameRoundTrips() throws {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
            .appendingPathComponent("CurrentGame.json")
        let store = SavedGameStore(fileURL: url)
        var puzzle = samplePuzzle()
        puzzle.hintCount = 2
        puzzle.revealCount = 1

        store.save(puzzle)
        XCTAssertEqual(store.load(), puzzle)
    }

    func testCompletedGameStoreKeepsFiveNewestGames() {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
            .appendingPathComponent("CompletedGames.json")
        let store = CompletedGameStore(fileURL: url)

        for offset in 0..<6 {
            var puzzle = samplePuzzle()
            puzzle.id = UUID()
            puzzle.current = puzzle.solution
            _ = store.saveCompleted(puzzle, completedAt: Date(timeIntervalSince1970: TimeInterval(offset)))
        }

        let games = store.load()
        XCTAssertEqual(games.count, 5)
        XCTAssertEqual(games.map(\.completedAt), games.map(\.completedAt).sorted(by: >))
    }

    func testCompletedGameIsRecordedAndCanBeOpenedForReview() {
        let settingsDefaults = UserDefaults(suiteName: UUID().uuidString)!
        let settingsStore = SettingsStore(defaults: settingsDefaults)
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let savedStore = SavedGameStore(fileURL: directory.appendingPathComponent("CurrentGame.json"))
        let completedStore = CompletedGameStore(fileURL: directory.appendingPathComponent("CompletedGames.json"))
        var puzzle = samplePuzzle()
        puzzle.elapsedSeconds = 125
        savedStore.save(puzzle)
        let viewModel = GameViewModel(
            settingsStore: settingsStore,
            savedGameStore: savedStore,
            completedGameStore: completedStore
        )
        viewModel.continueGame()

        fillEditableCells(in: viewModel)

        XCTAssertTrue(viewModel.isComplete)
        XCTAssertEqual(viewModel.completedGames.count, 1)
        XCTAssertEqual(viewModel.completedGames[0].puzzle.current, puzzle.solution)

        viewModel.showHome()
        XCTAssertTrue(viewModel.isComplete)
        XCTAssertFalse(viewModel.canContinueSavedGame)

        viewModel.openCompletedGame(viewModel.completedGames[0])
        XCTAssertTrue(viewModel.isReviewingCompletedGame)
        XCTAssertTrue(viewModel.isComplete)
        XCTAssertEqual(viewModel.puzzle.current, puzzle.solution)
    }

    func testCorruptedSavedGameIsCleared() throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let url = directory.appendingPathComponent("CurrentGame.json")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try Data("not json".utf8).write(to: url)

        let store = SavedGameStore(fileURL: url)

        XCTAssertNil(store.load())
        XCTAssertFalse(FileManager.default.fileExists(atPath: url.path))
    }

    func testCorruptedSettingsFallBackToDefaultsAndClearStoredData() {
        let defaults = UserDefaults(suiteName: UUID().uuidString)!
        defaults.set(Data("not json".utf8), forKey: "Sudoku.GameSettings")

        let store = SettingsStore(defaults: defaults)

        XCTAssertEqual(store.load(), GameSettings())
        XCTAssertNil(defaults.data(forKey: "Sudoku.GameSettings"))
    }

    func testCompletedSavedGameDoesNotReopenOnLaunch() {
        let settingsDefaults = UserDefaults(suiteName: UUID().uuidString)!
        let settingsStore = SettingsStore(defaults: settingsDefaults)
        let savedURL = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
            .appendingPathComponent("CurrentGame.json")
        let savedStore = SavedGameStore(fileURL: savedURL)
        var completePuzzle = samplePuzzle()
        completePuzzle.current = completePuzzle.solution
        savedStore.save(completePuzzle)

        let viewModel = GameViewModel(settingsStore: settingsStore, savedGameStore: savedStore)

        XCTAssertFalse(viewModel.isComplete)
        XCTAssertNotEqual(viewModel.puzzle.id, completePuzzle.id)
    }

    private func makeViewModel(puzzle: SudokuPuzzle? = nil) -> GameViewModel {
        let settingsDefaults = UserDefaults(suiteName: UUID().uuidString)!
        let settingsStore = SettingsStore(defaults: settingsDefaults)
        let savedURL = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
            .appendingPathComponent("CurrentGame.json")
        let savedStore = SavedGameStore(fileURL: savedURL)
        savedStore.save(puzzle ?? samplePuzzle())
        return GameViewModel(settingsStore: settingsStore, savedGameStore: savedStore)
    }

    private func samplePuzzle() -> SudokuPuzzle {
        let solution = [
            [5, 3, 4, 6, 7, 8, 9, 1, 2],
            [6, 7, 2, 1, 9, 5, 3, 4, 8],
            [1, 9, 8, 3, 4, 2, 5, 6, 7],
            [8, 5, 9, 7, 6, 1, 4, 2, 3],
            [4, 2, 6, 8, 5, 3, 7, 9, 1],
            [7, 1, 3, 9, 2, 4, 8, 5, 6],
            [9, 6, 1, 5, 3, 7, 2, 8, 4],
            [2, 8, 7, 4, 1, 9, 6, 3, 5],
            [3, 4, 5, 2, 8, 6, 1, 7, 9]
        ]
        var givens = solution
        givens[0][0] = 0
        givens[0][2] = 0
        givens[0][8] = 0
        givens[1][1] = 0
        givens[1][2] = 0
        givens[7][0] = 0
        return SudokuPuzzle(difficulty: .easy, givens: givens, solution: solution)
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
        XCTFail("Expected editable position")
        return SudokuPosition(row: 0, column: 0)
    }

    private func fillEditableCells(in viewModel: GameViewModel) {
        for row in 0..<9 {
            for column in 0..<9 {
                let position = SudokuPosition(row: row, column: column)
                if !viewModel.puzzle.isGiven(position) {
                    viewModel.select(position)
                    viewModel.enter(viewModel.puzzle.solution[row][column])
                }
            }
        }
    }
}
