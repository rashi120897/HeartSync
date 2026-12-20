import Core
import os
import SwiftUI

@main
struct SampleAppiOSApp: App {
    private let logger = Logger.make(category: "App")
    private let container: AppContainer

    init() {
        let container = AppContainer.make()
        self.container = container
        #if DEBUG
            logger.info("Environment: \(container.environment.environmentName, privacy: .public)")
        #endif
    }

    var body: some Scene {
        WindowGroup {
            RootView(container: container)
        }
    }
}
