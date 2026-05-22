import Foundation

struct SavedGameStore {
    private let fileURL: URL

    init(fileURL: URL? = nil) {
        if let fileURL {
            self.fileURL = fileURL
        } else {
            let directory = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
                .appendingPathComponent("Sudoku", isDirectory: true)
            self.fileURL = directory.appendingPathComponent("CurrentGame.json")
        }
    }

    func load() -> SudokuPuzzle? {
        guard let data = try? Data(contentsOf: fileURL) else { return nil }
        do {
            return try JSONDecoder().decode(SudokuPuzzle.self, from: data)
        } catch {
            clear()
            return nil
        }
    }

    func save(_ puzzle: SudokuPuzzle) {
        do {
            try FileManager.default.createDirectory(
                at: fileURL.deletingLastPathComponent(),
                withIntermediateDirectories: true
            )
            let data = try JSONEncoder().encode(puzzle)
            try data.write(to: fileURL, options: [.atomic])
        } catch {
            assertionFailure("Unable to save Sudoku game: \(error)")
        }
    }

    func clear() {
        try? FileManager.default.removeItem(at: fileURL)
    }
}
