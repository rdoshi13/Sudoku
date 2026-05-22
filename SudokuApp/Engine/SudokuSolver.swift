import Foundation

enum SudokuSolver {
    static func solve(_ grid: [[Int]]) -> [[Int]]? {
        guard SudokuValidator.isValidGrid(grid) else { return nil }
        var board = grid
        return solveBoard(&board) ? board : nil
    }

    static func countSolutions(_ grid: [[Int]], limit: Int = 2) -> Int {
        guard SudokuValidator.isValidGrid(grid) else { return 0 }
        var board = grid
        var count = 0
        countSolutions(&board, limit: limit, count: &count)
        return count
    }

    private static func solveBoard(_ board: inout [[Int]]) -> Bool {
        guard let empty = nextEmptyCell(in: board) else { return true }

        for value in candidates(for: empty, in: board) {
            board[empty.row][empty.column] = value
            if solveBoard(&board) {
                return true
            }
            board[empty.row][empty.column] = 0
        }

        return false
    }

    private static func countSolutions(_ board: inout [[Int]], limit: Int, count: inout Int) {
        if count >= limit {
            return
        }

        guard let empty = nextEmptyCell(in: board) else {
            count += 1
            return
        }

        for value in candidates(for: empty, in: board) {
            board[empty.row][empty.column] = value
            countSolutions(&board, limit: limit, count: &count)
            board[empty.row][empty.column] = 0
            if count >= limit {
                return
            }
        }
    }

    private static func nextEmptyCell(in board: [[Int]]) -> SudokuPosition? {
        var bestPosition: SudokuPosition?
        var bestCount = 10

        for row in 0..<9 {
            for column in 0..<9 where board[row][column] == 0 {
                let position = SudokuPosition(row: row, column: column)
                let count = candidates(for: position, in: board).count
                if count < bestCount {
                    bestCount = count
                    bestPosition = position
                    if count == 1 {
                        return bestPosition
                    }
                }
            }
        }

        return bestPosition
    }

    private static func candidates(for position: SudokuPosition, in board: [[Int]]) -> [Int] {
        var used = Set<Int>()
        for index in 0..<9 {
            used.insert(board[position.row][index])
            used.insert(board[index][position.column])
        }

        let boxRow = position.row / 3 * 3
        let boxColumn = position.column / 3 * 3
        for row in boxRow..<(boxRow + 3) {
            for column in boxColumn..<(boxColumn + 3) {
                used.insert(board[row][column])
            }
        }

        return Array(1...9).filter { !used.contains($0) }
    }
}
