import Foundation

enum SudokuValidator {
    static func isValidGrid(_ grid: [[Int]]) -> Bool {
        guard grid.count == 9, grid.allSatisfy({ $0.count == 9 }) else { return false }

        for row in 0..<9 {
            for column in 0..<9 {
                let value = grid[row][column]
                guard (0...9).contains(value) else { return false }
                if value != 0 && hasConflict(at: SudokuPosition(row: row, column: column), in: grid) {
                    return false
                }
            }
        }

        return true
    }

    static func hasConflict(at position: SudokuPosition, in grid: [[Int]]) -> Bool {
        let value = grid[position.row][position.column]
        guard value != 0 else { return false }

        for index in 0..<9 {
            if index != position.column && grid[position.row][index] == value {
                return true
            }
            if index != position.row && grid[index][position.column] == value {
                return true
            }
        }

        let boxRow = position.row / 3 * 3
        let boxColumn = position.column / 3 * 3
        for row in boxRow..<(boxRow + 3) {
            for column in boxColumn..<(boxColumn + 3) {
                if row == position.row && column == position.column {
                    continue
                }
                if grid[row][column] == value {
                    return true
                }
            }
        }

        return false
    }

    static func conflictPositions(in grid: [[Int]]) -> Set<SudokuPosition> {
        var positions = Set<SudokuPosition>()
        for row in 0..<9 {
            for column in 0..<9 {
                let position = SudokuPosition(row: row, column: column)
                if hasConflict(at: position, in: grid) {
                    positions.insert(position)
                }
            }
        }
        return positions
    }

    static func wrongPositions(current: [[Int]], solution: [[Int]]) -> Set<SudokuPosition> {
        var positions = Set<SudokuPosition>()
        for row in 0..<9 {
            for column in 0..<9 {
                let value = current[row][column]
                if value != 0 && value != solution[row][column] {
                    positions.insert(SudokuPosition(row: row, column: column))
                }
            }
        }
        return positions
    }

    static func isComplete(current: [[Int]], solution: [[Int]]) -> Bool {
        current == solution
    }
}
