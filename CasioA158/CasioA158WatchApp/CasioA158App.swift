import SwiftUI
import WatchKit

@main
struct CasioA158App: App {
    init() {
        // Necesario para que el slot de batería pueda leer el nivel real.
        WKInterfaceDevice.current().isBatteryMonitoringEnabled = true
    }

    var body: some Scene {
        WindowGroup {
            FaceView()
        }
    }
}
