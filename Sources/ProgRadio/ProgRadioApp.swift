import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        // SPM executables launch as background processes; make it a real app.
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        true
    }
}

@main
struct ProgRadioApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        // Single-window player: Window (not WindowGroup) so Cmd+N can't spawn
        // a second store/player/media-key registration.
        Window("Prog Radio", id: "main") {
            ContentView()
        }
        .windowResizability(.contentSize)
    }
}
