import Combine
import Foundation
import ServiceManagement

@MainActor
final class LaunchAtLoginManager: ObservableObject {
    @Published private(set) var isEnabled: Bool = false
    @Published private(set) var statusMessage: String?

    init() {
        refresh()
    }

    var isSupported: Bool {
        Bundle.main.bundleURL.pathExtension == "app"
    }

    func refresh() {
        guard isSupported else {
            isEnabled = false
            return
        }
        isEnabled = SMAppService.mainApp.status == .enabled
    }

    func setEnabled(_ enabled: Bool) {
        guard isSupported else {
            statusMessage = "Move FocusLoop.app to Applications to enable Launch at Login."
            isEnabled = false
            return
        }

        do {
            if enabled {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
            statusMessage = nil
        } catch {
            statusMessage = "Could not update Login Items."
        }
        refresh()
    }
}

