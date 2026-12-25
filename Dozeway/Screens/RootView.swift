import SwiftUI

/// Shows the one screen that matters now.
struct RootView: View {
    let controller: TripController

    @AppStorage("hasSeenWelcome") private var hasSeenWelcome = false
    @State private var store = PlaceStore()
    @State private var alarmIsOff = false

    var body: some View {
        if let active = controller.active {
            if active.phase == .ringing {
                WakeView(active: active, controller: controller) {
                    alarmIsOff = true
                    controller.finish()
                }
            } else {
                SleepingView(active: active, controller: controller)
                    .onAppear { alarmIsOff = false }
            }
        } else if hasSeenWelcome {
            PlanTripView(controller: controller, store: store, alarmIsOff: alarmIsOff)
        } else {
            WelcomeView(isFirstTime: true) {
                await controller.requestPermissions()
                hasSeenWelcome = true
            }
        }
    }
}
