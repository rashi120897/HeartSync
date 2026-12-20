import os

extension Logger {
    /// Bundle ID used as the `os.Logger` subsystem.
    public static let subsystem = "com.company.sampleappios"

    /// Creates a logger for a module category, using the app bundle ID as the subsystem.
    public static func make(category: String) -> Logger {
        Logger(subsystem: subsystem, category: category)
    }
}
