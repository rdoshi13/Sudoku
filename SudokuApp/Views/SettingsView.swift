import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var viewModel: GameViewModel

    var body: some View {
        Form {
            Picker("Theme", selection: Binding(
                get: { viewModel.settings.theme },
                set: { viewModel.settings.theme = $0 }
            )) {
                ForEach(SudokuTheme.allCases) { theme in
                    Text(theme.title).tag(theme)
                }
            }

            Toggle("Live checking", isOn: Binding(
                get: { viewModel.settings.liveChecking },
                set: { viewModel.settings.liveChecking = $0 }
            ))

            Toggle("Show timer", isOn: Binding(
                get: { viewModel.settings.showTimer },
                set: { viewModel.settings.showTimer = $0 }
            ))
        }
        .padding(24)
        .frame(width: 360)
    }
}
