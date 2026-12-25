import SwiftUI

@main
struct DozewayApp: App {
    init() {
        // Amber text is too faint on the light background of an alert.
        UIView.appearance(whenContainedInInstancesOf: [UIAlertController.self]).tintColor = .label
    }

    var body: some Scene {
        WindowGroup {
            RootView(controller: .shared).tint(.primary)
        }
    }
}
