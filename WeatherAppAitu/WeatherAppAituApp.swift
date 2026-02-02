import SwiftUI
import FirebaseCore

@main
struct WeatherAppAituApp: App {

    init() {
        FirebaseApp.configure()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
