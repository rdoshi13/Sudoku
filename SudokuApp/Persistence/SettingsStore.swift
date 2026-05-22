import Foundation

struct SettingsStore {
    private let key = "Sudoku.GameSettings"
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func load() -> GameSettings {
        guard let data = defaults.data(forKey: key) else {
            return GameSettings()
        }

        do {
            return try JSONDecoder().decode(GameSettings.self, from: data)
        } catch {
            defaults.removeObject(forKey: key)
            return GameSettings()
        }
    }

    func save(_ settings: GameSettings) {
        guard let data = try? JSONEncoder().encode(settings) else { return }
        defaults.set(data, forKey: key)
    }
}
