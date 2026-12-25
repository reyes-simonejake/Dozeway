import SwiftUI

@main
struct DozewayApp: App {
    var body: some Scene {
        WindowGroup {
            RootView(controller: .shared).tint(.accentColor)
        }
    }
}
