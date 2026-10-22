import Foundation
import SwiftData

@MainActor
public final class SharedDatabase {
    public static let shared = SharedDatabase()

    public let container: ModelContainer
    public let library: CountdownLibrary
    public let usingMemoryStore: Bool

    private init() {
        do {
            let container = try Self.makeContainer(inMemory: false)
            self.container = container
            usingMemoryStore = false
            library = CountdownLibrary(container: container, usingMemoryStore: false)
        } catch {
            let container = (try? Self.makeContainer(inMemory: true)) ?? Self.fallbackContainer()
            self.container = container
            usingMemoryStore = true
            library = CountdownLibrary(container: container, usingMemoryStore: true)
        }
    }

    public static func makeContainer(inMemory: Bool) throws -> ModelContainer {
        let schema = Schema([CountdownEvent.self, ChecklistItem.self, AppSettings.self])
        let configuration: ModelConfiguration
        if inMemory {
            configuration = ModelConfiguration(
                "RingdayMemory",
                schema: schema,
                isStoredInMemoryOnly: true,
                cloudKitDatabase: .none
            )
        } else {
            let url = AppGroup.storeURL()
            try FileManager.default.createDirectory(
                at: url.deletingLastPathComponent(),
                withIntermediateDirectories: true
            )
            configuration = ModelConfiguration(
                "Ringday",
                schema: schema,
                url: url,
                cloudKitDatabase: .none
            )
        }
        return try ModelContainer(for: schema, configurations: configuration)
    }

    /// File-backed store for tests. The name is tied to the path so it does not attach to the app-group store.
    public static func makeContainer(at url: URL) throws -> ModelContainer {
        let schema = Schema([CountdownEvent.self, ChecklistItem.self, AppSettings.self])
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        let configuration = ModelConfiguration(
            "RingdayFile\(url.path.hashValue)",
            schema: schema,
            url: url,
            cloudKitDatabase: .none
        )
        return try ModelContainer(for: schema, configurations: configuration)
    }

    private static func fallbackContainer() -> ModelContainer {
        let schema = Schema([CountdownEvent.self, ChecklistItem.self, AppSettings.self])
        let configuration = ModelConfiguration(
            "RingdayFallback",
            schema: schema,
            isStoredInMemoryOnly: true,
            cloudKitDatabase: .none
        )
        guard let container = try? ModelContainer(for: schema, configurations: configuration) else {
            fatalError("SwiftData não abriu nem em memória.")
        }
        return container
    }
}
