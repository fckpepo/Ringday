import RingdayKit
import WatchConnectivity
import WidgetKit

@MainActor
final class WatchSync: NSObject, WCSessionDelegate {
    static let shared = WatchSync()

    private var library: CountdownLibrary?
    private var entitlements: EntitlementStore?
    private var isApplying = false

    private override init() {
        super.init()
    }

    func attach(_ library: CountdownLibrary, entitlements: EntitlementStore) {
        self.library = library
        self.entitlements = entitlements
        library.onChange = { _ in
            WidgetCenter.shared.reloadAllTimelines()
        }
        guard WCSession.isSupported() else { return }
        let session = WCSession.default
        session.delegate = self
        session.activate()
    }

    private func receive(_ data: Data) {
        guard let library, let envelope = SyncCoding.decode(data) else { return }
        guard envelope.origin == .iphone else { return }
        isApplying = true
        library.apply(envelope: envelope, keepUnlock: entitlements?.hasAccess == true)
        isApplying = false
        WidgetCenter.shared.reloadAllTimelines()
    }

    nonisolated func session(
        _ session: WCSession,
        activationDidCompleteWith activationState: WCSessionActivationState,
        error: Error?
    ) {}

    nonisolated func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String: Any]) {
        guard let data = SyncCoding.data(from: applicationContext) else { return }
        Task { @MainActor in
            self.receive(data)
        }
    }

    nonisolated func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
        guard let data = SyncCoding.data(from: message) else { return }
        Task { @MainActor in
            self.receive(data)
        }
    }

    nonisolated func session(_ session: WCSession, didReceiveUserInfo userInfo: [String: Any] = [:]) {
        guard let data = SyncCoding.data(from: userInfo) else { return }
        Task { @MainActor in
            self.receive(data)
        }
    }
}
