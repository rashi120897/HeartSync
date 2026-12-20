/// Display values for the Settings screen.
public struct SettingsInfo: Sendable, Equatable {
    public let appVersion: String
    public let environmentName: String

    public init(appVersion: String, environmentName: String) {
        self.appVersion = appVersion
        self.environmentName = environmentName
    }
}
