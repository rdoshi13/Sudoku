import Foundation

struct CompletedGameStore {
    private let fileURL: URL
    private let limit: Int

    init(fileURL: URL? = nil, limit: Int = 5) {
        self.limit = limit
        if let fileURL {
            self.fileURL = fileURL
        } else {
            let directory = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
                .appendingPathComponent("Sudoku", isDirectory: true)
            self.fileURL = directory.appendingPathComponent("CompletedGames.json")
        }
    }

    func load() -> [CompletedGame] {
        guard let data = try? Data(contentsOf: fileURL) else { return [] }
        do {
            return try JSONDecoder().decode([CompletedGame].self, from: data)
        } catch {
            clear()
            return []
        }
    }

    func saveCompleted(_ puzzle: SudokuPuzzle, completedAt: Date = Date()) -> [CompletedGame] {
        var games = load().filter { $0.id != puzzle.id }
        games.insert(CompletedGame(puzzle: puzzle, completedAt: completedAt), at: 0)
        games = Array(games.sorted { $0.completedAt > $1.completedAt }.prefix(limit))
        save(games)
        return games
    }

    func clear() {
        try? FileManager.default.removeItem(at: fileURL)
    }

    private func save(_ games: [CompletedGame]) {
        do {
            try FileManager.default.createDirectory(
                at: fileURL.deletingLastPathComponent(),
                withIntermediateDirectories: true
            )
            let data = try JSONEncoder().encode(games)
            try data.write(to: fileURL, options: [.atomic])
        } catch {
            assertionFailure("Unable to save completed Sudoku games: \(error)")
        }
    }
}
