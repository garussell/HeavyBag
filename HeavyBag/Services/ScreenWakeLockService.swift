import Foundation

#if os(iOS)
import UIKit
#endif

nonisolated final class ScreenWakeLockService {
    static let shared = ScreenWakeLockService()

    func enable() {
        setIdleTimerDisabled(true)
    }

    func disable() {
        setIdleTimerDisabled(false)
    }

    private func setIdleTimerDisabled(_ isDisabled: Bool) {
        #if os(iOS)
        DispatchQueue.main.async {
            UIApplication.shared.isIdleTimerDisabled = isDisabled
        }
        #endif
    }
}
