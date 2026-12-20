import Foundation
import Testing

@testable import Persistence

struct KeyValueStoreTests {
    @Test func userDefaultsRoundTrip() {
        let suiteName = "com.company.sampleappios.tests.\(UUID().uuidString)"
        guard let defaults = UserDefaults(suiteName: suiteName) else {
            Issue.record("Could not create a UserDefaults suite for testing.")
            return
        }
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let store = UserDefaultsKeyValueStore(defaults: defaults)
        store.set("dark", forKey: "theme")

        #expect(store.string(forKey: "theme") == "dark")

        store.set(nil, forKey: "theme")
        #expect(store.string(forKey: "theme") == nil)
    }
}
