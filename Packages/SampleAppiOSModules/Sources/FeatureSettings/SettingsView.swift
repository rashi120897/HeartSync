import Core
import DesignSystem
import SwiftUI

/// Minimal settings screen showing app version and environment name.
public struct SettingsView: View {
    @State private var viewModel: SettingsViewModel

    public init(appVersion: String, environmentName: String) {
        _viewModel = State(
            initialValue: SettingsViewModel(
                appVersion: appVersion,
                environmentName: environmentName
            )
        )
    }

    public var body: some View {
        NavigationStack {
            Group {
                switch viewModel.state {
                case .idle, .loading:
                    LoadingView()
                case .loaded(let info):
                    List {
                        settingsRow(title: "Version", value: info.appVersion)
                        settingsRow(title: "Environment", value: info.environmentName)
                    }
                    .scrollContentBackground(.hidden)
                case .failed(let message):
                    ErrorView(message: message) {
                        Task {
                            await viewModel.load()
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(DSColor.background)
            .navigationTitle("Settings App")
            .task {
                await viewModel.load()
            }
        }
    }

    private func settingsRow(title: LocalizedStringKey, value: String) -> some View {
        HStack {
            Text(title)
                .font(DSTypography.body)
                .foregroundStyle(DSColor.textPrimary)
            Spacer()
            Text(value)
                .font(DSTypography.body)
                .foregroundStyle(DSColor.textSecondary)
        }
        .frame(minHeight: DSSpacing.minHitTarget)
        .listRowBackground(DSColor.surface)
        .accessibilityElement(children: .combine)
    }
}

#Preview("Settings Loaded") {
    SettingsView(appVersion: "1.0", environmentName: "Debug")
}
