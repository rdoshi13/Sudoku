import Foundation

enum DifficultyRater {
    static func difficulty(forClueCount clueCount: Int) -> SudokuDifficulty {
        switch clueCount {
        case 40...81: .easy
        case 34...39: .medium
        case 30...33: .hard
        default: .expert
        }
    }
}
