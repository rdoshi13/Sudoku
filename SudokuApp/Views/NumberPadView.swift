import SwiftUI

struct NumberPadView: View {
    @EnvironmentObject private var viewModel: GameViewModel

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 3)

    var body: some View {
        LazyVGrid(columns: columns, spacing: 8) {
            ForEach(1...9, id: \.self) { number in
                Button {
                    viewModel.enter(number)
                } label: {
                    Text("\(number)")
                        .font(.title3.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .frame(height: 42)
                }
                .buttonStyle(.bordered)
                .accessibilityLabel("Enter \(number)")
            }

            Button {
                viewModel.clearSelectedCell()
            } label: {
                Image(systemName: "delete.left")
                    .frame(maxWidth: .infinity)
                    .frame(height: 38)
            }
            .buttonStyle(.bordered)
            .accessibilityLabel("Clear selected cell")
            .gridCellColumns(3)
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Number pad")
    }
}
