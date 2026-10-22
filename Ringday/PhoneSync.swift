import RingdayKit
import WatchConnectivity
import WidgetKit

@MainActor
final class PhoneSync: NSObject, WCSessionDelegate {
    static let shared = PhoneSync()

    private var library: CountdownLibrary?
    private var isApplying = false

    private override init() {
        super.init()
    }

    func attach(_ library: CountdownLibrary) {
        self.library = library
        library.onChange = { [weak self] shouldPush in
            guard let self, let library = self.library else { return }
            WidgetCenter.shared.reloadAllTimelines()
            Task { await LiveCountdown.sync(library: library) }
            NotificationScheduler.sync(library: library)
            if shouldPush, !self.isApplying {
                self.push()
            }
        }
        NotificationScheduler.sync(library: library)
        Task { await LiveCountdown.sync(library: library) }
        guard WCSession.isSupported() else { return }
        let session = WCSession.default
        session.delegate = self
        session.activate()
    }

    func push() {
        guard let library else { return }
        guard WCSession.isSupported() else { return }
        let session = WCSession.default
        guard session.activationState == .activated else { return }
        guard let data = SyncCoding.encode(library.envelope(origin: .iphone)) else { return }
        let message = [SyncCoding.payloadKey: data]
        if session.isReachable {
            session.sendMessage(message, replyHandler: nil, errorHandler: nil)
        }
        do {
            try session.updateApplicationContext(message)
        } catch {
            session.transferUserInfo(message)
        }
    }

    nonisolated func session(
        _ session: WCSession,
        activationDidCompleteWith activationState: WCSessionActivationState,
        error: Error?
    ) {
        guard activationState == .activated else { return }
        Task { @MainActor in
            self.push()
        }
    }

    nonisolated func sessionDidBecomeInactive(_ session: WCSession) {}

    nonisolated func sessionDidDeactivate(_ session: WCSession) {
        WCSession.default.activate()
    }

    nonisolated func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String: Any]) {}

    nonisolated func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {}

    nonisolated func session(_ session: WCSession, didReceiveUserInfo userInfo: [String: Any] = [:]) {}
}
