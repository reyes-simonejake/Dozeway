import CoreLocation
import SwiftUI

/// The chosen stop, how early to ring, and Start.
struct TripPanel: View {
    let stop: Stop
    let isSaved: Bool
    let controller: TripController
    @Binding var wakeDistance: CLLocationDistance
    let save: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            DestinationBoard(name: stop.name, detail: stop.detail)
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Wake me before my stop").font(.headline)
                    Spacer()
                    Button(isSaved ? "Saved" : "Save", systemImage: isSaved ? "bookmark.fill" : "bookmark", action: save)
                        .foregroundStyle(.primary)
                        .frame(minHeight: 44)
                        .disabled(isSaved)
                }
                Picker("Wake me before my stop", selection: $wakeDistance) {
                    Text("500 m").tag(500.0)
                    Text("1 km").tag(1_000.0)
                    Text("2 km").tag(2_000.0)
                    Text("5 km").tag(5_000.0)
                }
                .pickerStyle(.segmented)
                Text("Rings when you enter the circle. On a fast bus or train, choose 2 km or more.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            if let problem = controller.problem { ProblemText(problem: problem) }
            if let battery = lowBattery {
                Text("Battery is at \(battery)%. Dozeway cannot wake you if your iPhone switches off.")
                    .font(.footnote.bold())
            }
            Button(controller.isStarting ? "Finding you…" : "Start trip") {
                Task { await controller.start(stop.trip(wakeDistance: wakeDistance)) }
            }
            .buttonStyle(.main)
            .disabled(controller.isStarting)
        }
    }

    private var lowBattery: Int? {
        UIDevice.current.isBatteryMonitoringEnabled = true
        let level = UIDevice.current.batteryLevel
        guard level >= 0, level < 0.2, UIDevice.current.batteryState == .unplugged else { return nil }
        return Int((level * 100).rounded())
    }
}
