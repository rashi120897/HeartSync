import Core
import Testing

@testable import FeatureSettings

@MainActor
struct SettingsViewModelTests {
    @Test func initialStateIsIdle() {
        let viewModel = SettingsViewModel(appVersion: "1.0", environmentName: "Debug")
        #expect(viewModel.state == .idle)
    }

    @Test func loadMovesToLoadedWithVersionAndEnvironment() async {
        let viewModel = SettingsViewModel(appVersion: "1.0", environmentName: "Debug")

        await viewModel.load()

        #expect(
            viewModel.state
                == .loaded(SettingsInfo(appVersion: "1.0", environmentName: "Debug"))
        )
    }
}
