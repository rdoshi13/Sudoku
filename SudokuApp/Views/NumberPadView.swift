import SwiftUI

struct NumberPadView: View {
    enum Layout {
        case grid
        case strip
    }

    @EnvironmentObject private var viewModel: GameViewModel

    var layout: Layout = .grid

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 3)
    private let stripColumns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 10)

    var body: some View {
        LazyVGrid(columns: layout == .grid ? columns : stripColumns, spacing: 8) {
            ForEach(1...9, id: \.self) { number in
                Button {
                    viewModel.enter(number)
                } label: {
                    NumberPadTile(
                        title: "\(number)",
                        count: viewModel.count(of: number),
                        systemImage: nil,
                        isComplete: !viewModel.canUseNumber(number),
                        isHighlighted: viewModel.selectedValue == number,
                        height: tileHeight
                    )
                }
                .buttonStyle(.plain)
                .disabled(!viewModel.canUseNumber(number))
                .accessibilityLabel("Enter \(number)")
            }

            Button {
                viewModel.clearSelectedCell()
            } label: {
                    NumberPadTile(
                        title: nil,
                        count: nil,
                        systemImage: "delete.left",
                        isComplete: false,
                        isHighlighted: false,
                        height: tileHeight
                    )
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Clear selected cell")
            .gridCellColumns(layout == .grid ? 3 : 1)
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(viewModel.settings.theme.boardBackground.opacity(0.24))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(viewModel.settings.theme.gridThick.opacity(0.82), lineWidth: 2)
        )
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Number pad")
    }

    private var tileHeight: CGFloat {
        layout == .grid ? 50 : 58
    }
}

private struct NumberPadTile: View {
    @EnvironmentObject private var viewModel: GameViewModel

    let title: String?
    let count: Int?
    let systemImage: String?
    let isComplete: Bool
    let isHighlighted: Bool
    let height: CGFloat

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8)
                .fill(background)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(borderColor, lineWidth: isHighlighted ? 2 : 1)
                )

            if let title {
                Text(title)
                    .font(.system(size: height > 50 ? 30 : 26, weight: .semibold, design: .rounded))
                if let count {
                    Text("\(count)")
                        .font(.system(size: height > 50 ? 13 : 11, weight: .semibold, design: .rounded))
                        .foregroundStyle(isComplete ? viewModel.settings.theme.secondaryText.opacity(0.55) : countColor)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                        .padding(.top, height > 50 ? 7 : 6)
                        .padding(.leading, height > 50 ? 9 : 7)
                }
            } else if let systemImage {
                Image(systemName: systemImage)
                    .font(.system(size: height > 50 ? 24 : 22, weight: .semibold))
            }
        }
        .foregroundStyle(isHighlighted ? viewModel.settings.theme.userText : viewModel.settings.theme.primaryText)
        .opacity(isComplete ? 0.48 : 1)
        .frame(maxWidth: .infinity)
        .frame(height: height)
        .contentShape(RoundedRectangle(cornerRadius: 8))
    }

    private var background: Color {
        if isHighlighted {
            return viewModel.settings.theme.sameNumber
        }
        return viewModel.settings.theme.boardBackground.opacity(0.72)
    }

    private var borderColor: Color {
        if isHighlighted {
            return viewModel.settings.theme.userText.opacity(0.78)
        }
        return viewModel.settings.theme.gridThin.opacity(0.85)
    }

    private var countColor: Color {
        isHighlighted ? viewModel.settings.theme.userText.opacity(0.9) : viewModel.settings.theme.secondaryText
    }
}
