import SwiftUI

@main
struct DozewayApp: App {
    @State private var controller = TripController.shared

    var body: some Scene {
        WindowGroup {
            Group {
                if let active = controller.active {
                    ActiveTripView(active: active, controller: controller)
                } else {
                    PlanTripView(controller: controller)
                }
            }
            .tint(.accentColor)
        }
    }
}
