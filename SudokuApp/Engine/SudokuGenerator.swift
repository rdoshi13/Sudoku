import Foundation

enum SudokuGenerator {
    static func generate(difficulty: SudokuDifficulty) -> SudokuPuzzle {
        let solution = shuffledSolution()
        var givens = solution
        var positions = (0..<81).map { SudokuPosition(row: $0 / 9, column: $0 % 9) }.shuffled()
        var clueCount = 81

        while clueCount > difficulty.targetClues, let position = positions.popLast() {
            let previous = givens[position.row][position.column]
            givens[position.row][position.column] = 0

            if SudokuSolver.countSolutions(givens, limit: 2) == 1 {
                clueCount -= 1
            } else {
                givens[position.row][position.column] = previous
            }
        }

        let ratedDifficulty = DifficultyRater.difficulty(forClueCount: clueCount)
        return SudokuPuzzle(difficulty: ratedDifficulty, givens: givens, solution: solution)
    }

    private static func shuffledSolution() -> [[Int]] {
        let base = Array(1...9).shuffled()
        let rowGroups = [0, 1, 2].shuffled()
        let columnGroups = [0, 1, 2].shuffled()
        let rows = rowGroups.flatMap { group in [0, 1, 2].shuffled().map { group * 3 + $0 } }
        let columns = columnGroups.flatMap { group in [0, 1, 2].shuffled().map { group * 3 + $0 } }

        return rows.map { row in
            columns.map { column in
                base[(row * 3 + row / 3 + column) % 9]
            }
        }
    }
}
