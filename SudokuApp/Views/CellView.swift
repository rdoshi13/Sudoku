import SwiftUI

struct CellView: View {
    @EnvironmentObject private var viewModel: GameViewModel
    var position: SudokuPosition
    var gridInset: EdgeInsets

    private var value: Int {
        viewModel.puzzle.current[position.row][position.column]
    }

    private var notes: [Int] {
        viewModel.puzzle.notes[position.row][position.column]
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                if let highlightColor {
                    Rectangle()
                        .fill(highlightColor)
                        .padding(gridInset)
                }

                if isSameNumber {
                    Rectangle()
                        .stroke(viewModel.settings.theme.sameNumberBorder, lineWidth: 2)
                        .padding(gridInset)
                        .padding(2)
                }

                if value == 0 {
                    NotesView(notes: displayNotes, isHint: viewModel.hintedPosition == position && !viewModel.hintedCandidates.isEmpty)
                        .padding(geometry.size.width * 0.12)
                } else {
                    Text("\(value)")
                        .font(.system(size: geometry.size.width * 0.48, weight: viewModel.puzzle.isGiven(position) ? .semibold : .medium, design: .rounded))
                        .foregroundStyle(textColor)
                        .frame(width: geometry.size.width, height: geometry.size.height)
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
            .contentShape(Rectangle())
            .onTapGesture {
                viewModel.select(position)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(accessibilityLabel)
            .accessibilityValue(accessibilityValue)
            .accessibilityHint(accessibilityHint)
            .accessibilityAddTraits(viewModel.selectedPosition == position ? .isSelected : [])
        }
    }

    private var highlightColor: Color? {
        if viewModel.selectedPosition == position {
            return viewModel.settings.theme.selected
        } else if viewModel.hintedPosition == position {
            return Color.green.opacity(0.22)
        } else if viewModel.conflictPositions.contains(position) {
            return viewModel.settings.theme.conflict
        } else if isSameNumber {
            return viewModel.settings.theme.sameNumber
        } else if isRelated {
            return viewModel.settings.theme.related
        }

        return nil
    }

    private var textColor: Color {
        if viewModel.conflictPositions.contains(position) {
            return .red
        }
        return viewModel.puzzle.isGiven(position) ? viewModel.settings.theme.givenText : viewModel.settings.theme.userText
    }

    private var isRelated: Bool {
        position.row == viewModel.selectedPosition.row ||
            position.column == viewModel.selectedPosition.column ||
            (position.row / 3 == viewModel.selectedPosition.row / 3 && position.column / 3 == viewModel.selectedPosition.column / 3)
    }

    private var isSameNumber: Bool {
        value != 0 && value == viewModel.selectedValue
    }

    private var displayNotes: [Int] {
        viewModel.hintedPosition == position && !viewModel.hintedCandidates.isEmpty ? viewModel.hintedCandidates : notes
    }

    private var accessibilityLabel: String {
        "Row \(position.row + 1), column \(position.column + 1)"
    }

    private var accessibilityValue: String {
        if value != 0 {
            let source = viewModel.puzzle.isGiven(position) ? "given" : "entered"
            let conflict = viewModel.conflictPositions.contains(position) ? ", conflict" : ""
            return "\(source) \(value)\(conflict)"
        }

        if !displayNotes.isEmpty {
            return "empty, notes \(displayNotes.map(String.init).joined(separator: ", "))"
        }

        return "empty"
    }

    private var accessibilityHint: String {
        if viewModel.puzzle.isGiven(position) {
            return "Given cells cannot be edited."
        }
        if viewModel.selectedPosition == position {
            return "Type a number, use delete to clear, or toggle notes mode."
        }
        return "Selects this cell."
    }
}

private struct NotesView: View {
    @EnvironmentObject private var viewModel: GameViewModel
    var notes: [Int]
    var isHint: Bool = false

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 0), count: 3)

    var body: some View {
        LazyVGrid(columns: columns, spacing: 0) {
            ForEach(1...9, id: \.self) { number in
                Text(notes.contains(number) ? "\(number)" : "")
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundStyle(isHint ? .green : viewModel.settings.theme.noteText)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
    }
}
