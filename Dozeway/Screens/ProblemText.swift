import SwiftUI

/// Says what went wrong and what to do about it.
struct ProblemText: View {
    let problem: TripController.Problem

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(message).font(.footnote.bold())
            if problem == .locationDenied || problem == .alarmDenied,
               let settings = URL(string: UIApplication.openSettingsURLString) {
                Link("Open Settings", destination: settings)
                    .font(.footnote.bold())
                    .foregroundStyle(.primary)
                    .underline()
            }
        }
    }

    private var message: LocalizedStringKey {
        switch problem {
        case .locationDenied: "The trip did not start. Dozeway needs your location to know when your stop is near."
        case .alarmDenied: "The trip did not start. Dozeway needs permission to set alarms, or it cannot wake you."
        case .noLocation: "The trip did not start. Your location was not found. Move near a window, and check that Precise Location is on."
        case .alreadyClose: "You are already inside the circle. Choose a shorter distance or another stop."
        case .alarmFailed: "A new alarm could not be set. Dozeway keeps trying during a trip. Stay awake until this message is gone."
        }
    }
}
