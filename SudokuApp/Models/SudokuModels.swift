import Foundation
import SwiftUI

struct SudokuPosition: Codable, Hashable {
    var row: Int
    var column: Int
}

enum SudokuDifficulty: String, Codable, CaseIterable, Identifiable {
    case easy
    case medium
    case hard
    case expert

    var id: String { rawValue }

    var title: String {
        switch self {
        case .easy: "Easy"
        case .medium: "Medium"
        case .hard: "Hard"
        case .expert: "Expert"
        }
    }

    var targetClues: Int {
        switch self {
        case .easy: 42
        case .medium: 36
        case .hard: 32
        case .expert: 28
        }
    }
}

enum SudokuTheme: String, Codable, CaseIterable, Identifiable {
    case graphite
    case paper
    case midnight
    case sage
    case rosewood

    var id: String { rawValue }

    var title: String {
        switch self {
        case .graphite: "Graphite"
        case .paper: "Paper"
        case .midnight: "Midnight"
        case .sage: "Sage"
        case .rosewood: "Rosewood"
        }
    }

    var windowBackground: Color {
        switch self {
        case .graphite: Color(nsColor: .windowBackgroundColor)
        case .paper: Color(red: 0.96, green: 0.94, blue: 0.88)
        case .midnight: Color(red: 0.07, green: 0.08, blue: 0.11)
        case .sage: Color(red: 0.88, green: 0.92, blue: 0.87)
        case .rosewood: Color(red: 0.94, green: 0.89, blue: 0.88)
        }
    }

    var boardBackground: Color {
        switch self {
        case .graphite: Color(red: 0.96, green: 0.96, blue: 0.94)
        case .paper: Color(red: 0.99, green: 0.97, blue: 0.91)
        case .midnight: Color(red: 0.13, green: 0.15, blue: 0.19)
        case .sage: Color(red: 0.95, green: 0.97, blue: 0.93)
        case .rosewood: Color(red: 0.99, green: 0.95, blue: 0.94)
        }
    }

    var darkBoardBackground: Color {
        switch self {
        case .graphite: Color(red: 0.12, green: 0.13, blue: 0.14)
        case .paper: Color(red: 0.20, green: 0.18, blue: 0.15)
        case .midnight: Color(red: 0.08, green: 0.10, blue: 0.14)
        case .sage: Color(red: 0.12, green: 0.16, blue: 0.13)
        case .rosewood: Color(red: 0.18, green: 0.11, blue: 0.12)
        }
    }

    var selected: Color {
        switch self {
        case .graphite: Color.accentColor.opacity(0.32)
        case .paper: Color(red: 0.86, green: 0.66, blue: 0.28).opacity(0.34)
        case .midnight: Color(red: 0.33, green: 0.64, blue: 1.0).opacity(0.34)
        case .sage: Color(red: 0.33, green: 0.56, blue: 0.42).opacity(0.32)
        case .rosewood: Color(red: 0.73, green: 0.22, blue: 0.33).opacity(0.28)
        }
    }

    var related: Color {
        switch self {
        case .graphite: Color.accentColor.opacity(0.13)
        case .paper: Color(red: 0.82, green: 0.66, blue: 0.32).opacity(0.14)
        case .midnight: Color(red: 0.28, green: 0.50, blue: 0.80).opacity(0.20)
        case .sage: Color(red: 0.42, green: 0.58, blue: 0.45).opacity(0.16)
        case .rosewood: Color(red: 0.70, green: 0.32, blue: 0.38).opacity(0.13)
        }
    }

    var sameNumber: Color {
        switch self {
        case .graphite: Color.accentColor.opacity(0.28)
        case .paper: Color(red: 0.78, green: 0.55, blue: 0.18).opacity(0.34)
        case .midnight: Color(red: 0.44, green: 0.72, blue: 1.0).opacity(0.34)
        case .sage: Color(red: 0.29, green: 0.50, blue: 0.35).opacity(0.32)
        case .rosewood: Color(red: 0.70, green: 0.20, blue: 0.32).opacity(0.30)
        }
    }

    var sameNumberBorder: Color {
        switch self {
        case .graphite: Color.accentColor.opacity(0.46)
        case .paper: Color(red: 0.70, green: 0.42, blue: 0.08).opacity(0.58)
        case .midnight: Color(red: 0.58, green: 0.82, blue: 1.0).opacity(0.62)
        case .sage: Color(red: 0.20, green: 0.42, blue: 0.28).opacity(0.54)
        case .rosewood: Color(red: 0.66, green: 0.14, blue: 0.28).opacity(0.52)
        }
    }

    var conflict: Color { Color(red: 0.86, green: 0.20, blue: 0.18).opacity(0.25) }

    var givenText: Color {
        switch self {
        case .midnight: Color(red: 0.92, green: 0.94, blue: 0.96)
        default: Color.primary
        }
    }

    var userText: Color {
        switch self {
        case .graphite: Color.accentColor
        case .paper: Color(red: 0.58, green: 0.34, blue: 0.07)
        case .midnight: Color(red: 0.47, green: 0.76, blue: 1.0)
        case .sage: Color(red: 0.18, green: 0.43, blue: 0.28)
        case .rosewood: Color(red: 0.62, green: 0.12, blue: 0.24)
        }
    }

    var noteText: Color {
        switch self {
        case .midnight: Color(red: 0.70, green: 0.76, blue: 0.84)
        default: Color.secondary
        }
    }

    var primaryText: Color {
        switch self {
        case .midnight: Color(red: 0.92, green: 0.94, blue: 0.96)
        default: Color.primary
        }
    }

    var secondaryText: Color {
        switch self {
        case .midnight: Color(red: 0.70, green: 0.76, blue: 0.84)
        default: Color.secondary
        }
    }

    var gridThin: Color {
        switch self {
        case .midnight: Color(red: 0.42, green: 0.50, blue: 0.60).opacity(0.42)
        default: Color.primary.opacity(0.34)
        }
    }

    var gridThick: Color {
        switch self {
        case .midnight: Color(red: 0.58, green: 0.65, blue: 0.74).opacity(0.78)
        default: Color.primary.opacity(0.68)
        }
    }
}

struct GameSettings: Codable, Equatable {
    var selectedDifficulty: SudokuDifficulty = .medium
    var theme: SudokuTheme = .graphite
    var liveChecking: Bool = true
    var showTimer: Bool = true
    var notesMode: Bool = false
}

struct SudokuPuzzle: Codable, Equatable, Identifiable {
    var id: UUID
    var difficulty: SudokuDifficulty
    var givens: [[Int]]
    var solution: [[Int]]
    var current: [[Int]]
    var notes: [[[Int]]]
    var createdAt: Date
    var elapsedSeconds: Int
    var mistakeCount: Int
    var hintCount: Int
    var revealCount: Int
    var isPaused: Bool

    init(
        id: UUID = UUID(),
        difficulty: SudokuDifficulty,
        givens: [[Int]],
        solution: [[Int]],
        current: [[Int]]? = nil,
        notes: [[[Int]]]? = nil,
        createdAt: Date = Date(),
        elapsedSeconds: Int = 0,
        mistakeCount: Int = 0,
        hintCount: Int = 0,
        revealCount: Int = 0,
        isPaused: Bool = false
    ) {
        self.id = id
        self.difficulty = difficulty
        self.givens = givens
        self.solution = solution
        self.current = current ?? givens
        self.notes = notes ?? Array(repeating: Array(repeating: [], count: 9), count: 9)
        self.createdAt = createdAt
        self.elapsedSeconds = elapsedSeconds
        self.mistakeCount = mistakeCount
        self.hintCount = hintCount
        self.revealCount = revealCount
        self.isPaused = isPaused
    }

    private enum CodingKeys: String, CodingKey {
        case id
        case difficulty
        case givens
        case solution
        case current
        case notes
        case createdAt
        case elapsedSeconds
        case mistakeCount
        case hintCount
        case revealCount
        case isPaused
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        difficulty = try container.decode(SudokuDifficulty.self, forKey: .difficulty)
        givens = try container.decode([[Int]].self, forKey: .givens)
        solution = try container.decode([[Int]].self, forKey: .solution)
        current = try container.decode([[Int]].self, forKey: .current)
        notes = try container.decode([[[Int]]].self, forKey: .notes)
        createdAt = try container.decode(Date.self, forKey: .createdAt)
        elapsedSeconds = try container.decode(Int.self, forKey: .elapsedSeconds)
        mistakeCount = try container.decode(Int.self, forKey: .mistakeCount)
        hintCount = try container.decodeIfPresent(Int.self, forKey: .hintCount) ?? 0
        revealCount = try container.decodeIfPresent(Int.self, forKey: .revealCount) ?? 0
        isPaused = try container.decode(Bool.self, forKey: .isPaused)
    }

    func isGiven(_ position: SudokuPosition) -> Bool {
        givens[position.row][position.column] != 0
    }
}

struct SudokuMove: Codable, Equatable {
    var position: SudokuPosition
    var beforeValue: Int
    var afterValue: Int
    var beforeNotes: [Int]
    var afterNotes: [Int]
    var previousMistakeCount: Int
}

struct CompletedGame: Codable, Equatable, Identifiable {
    var puzzle: SudokuPuzzle
    var completedAt: Date

    var id: UUID { puzzle.id }
}
