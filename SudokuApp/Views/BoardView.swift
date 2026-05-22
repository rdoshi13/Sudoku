import SwiftUI

struct BoardView: View {
    @EnvironmentObject private var viewModel: GameViewModel
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        GeometryReader { proxy in
            let boardSize = min(proxy.size.width, proxy.size.height)
            let cellSize = boardSize / 9

            ZStack(alignment: .topLeading) {
                (colorScheme == .dark ? viewModel.settings.theme.darkBoardBackground : viewModel.settings.theme.boardBackground)
                    .frame(width: boardSize, height: boardSize)

                ForEach(0..<81, id: \.self) { index in
                    let row = index / 9
                    let column = index % 9
                    let position = SudokuPosition(row: row, column: column)

                    CellView(position: position, gridInset: gridInset(for: row, column: column))
                        .frame(width: cellSize, height: cellSize)
                        .position(
                            x: CGFloat(column) * cellSize + cellSize / 2,
                            y: CGFloat(row) * cellSize + cellSize / 2
                        )
                }

                BoardGridLines(
                    thinColor: viewModel.settings.theme.gridThin,
                    thickColor: viewModel.settings.theme.gridThick
                )
                    .frame(width: boardSize, height: boardSize)
                    .allowsHitTesting(false)
            }
            .frame(width: boardSize, height: boardSize)
            .clipped()
            .position(x: proxy.size.width / 2, y: proxy.size.height / 2)
        }
        .aspectRatio(1, contentMode: .fit)
        .shadow(color: .black.opacity(colorScheme == .dark ? 0.28 : 0.12), radius: 22, y: 12)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Sudoku board")
    }

    private func gridInset(for row: Int, column: Int) -> EdgeInsets {
        EdgeInsets(
            top: row == 0 ? 2.5 : row % 3 == 0 ? 2.0 : 1.0,
            leading: column == 0 ? 2.5 : column % 3 == 0 ? 2.0 : 1.0,
            bottom: row == 8 ? 2.5 : row % 3 == 2 ? 2.0 : 1.0,
            trailing: column == 8 ? 2.5 : column % 3 == 2 ? 2.0 : 1.0
        )
    }
}

private struct BoardGridLines: View {
    var thinColor: Color
    var thickColor: Color

    var body: some View {
        Canvas { context, size in
            let cell = min(size.width, size.height) / 9
            let thinLine = StrokeStyle(lineWidth: 1)
            let thickLine = StrokeStyle(lineWidth: 2.5)

            for index in 0...9 {
                let offset = CGFloat(index) * cell
                var vertical = Path()
                vertical.move(to: CGPoint(x: offset, y: 0))
                vertical.addLine(to: CGPoint(x: offset, y: cell * 9))

                var horizontal = Path()
                horizontal.move(to: CGPoint(x: 0, y: offset))
                horizontal.addLine(to: CGPoint(x: cell * 9, y: offset))

                let isBoxBoundary = index % 3 == 0
                context.stroke(vertical, with: .color(isBoxBoundary ? thickColor : thinColor), style: isBoxBoundary ? thickLine : thinLine)
                context.stroke(horizontal, with: .color(isBoxBoundary ? thickColor : thinColor), style: isBoxBoundary ? thickLine : thinLine)
            }
        }
        .clipped()
    }
}
