import Core
import Foundation
import Observation

/// Owns Settings screen state. Version and environment are injected by the app shell.
@MainActor
@Observable
public final class SettingsViewModel {
    public private(set) var state: ViewState<SettingsInfo> = .idle

    private let appVersion: String
    private let environmentName: String

    public init(appVersion: String, environmentName: String) {
        self.appVersion = appVersion
        self.environmentName = environmentName
    }

    /// Loads the static settings values.
    public func load() async {
        state = .loading
        state = .loaded(
            SettingsInfo(appVersion: appVersion, environmentName: environmentName)
        )
    }
}
