import SwiftUI

/// Shown while the user sleeps. Black, so it does not light up a night bus.
struct SleepingView: View {
    let active: ActiveTrip
    let controller: TripController

    @State private var isConfirmingEnd = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 32) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("You can sleep now.").font(.title.bold())
                    Text("Lock your iPhone. Do not close Dozeway from the app switcher.")
                        .foregroundStyle(.secondary)
                }
                VStack(alignment: .leading, spacing: 12) {
                    Text(active.trip.name)
                        .font(.largeTitle.width(.condensed))
                        .fontWeight(.heavy)
                        .foregroundStyle(Color.amber)
                    RouteLine(progress: progress, wakePoint: wakePoint)
                    if let left = controller.distanceLeft {
                        Text("\(left.roadDistance) to go")
                            .font(.title3.bold())
                            .monospacedDigit()
                    } else {
                        Text("Looking for your location").font(.title3.bold())
                    }
                }
                VStack(alignment: .leading, spacing: 8) {
                    Text("Rings \(active.trip.wakeDistance.roadDistance) before your stop.")
                    Text("Backup alarm at \(active.nextAlarm.date, style: .time), if your location is lost. It moves as you travel.")
                    if let date = controller.lastLocationDate {
                        Text("Location updated at \(date, style: .time).")
                    }
                }
                .foregroundStyle(.secondary)
                if let problem = controller.problem { ProblemText(problem: problem) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
        }
        .safeAreaInset(edge: .bottom) {
            Button("End trip") { isConfirmingEnd = true }
                .font(.title3.bold())
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, minHeight: 56)
                .contentShape(.rect)
                .confirmationDialog("End this trip?", isPresented: $isConfirmingEnd, titleVisibility: .visible) {
                    Button("End trip and cancel the alarm", role: .destructive) { controller.finish() }
                    Button("Keep going", role: .cancel) {}
                }
        }
        .background(.black)
        .environment(\.colorScheme, .dark)
        .preferredColorScheme(.dark)
    }

    private var progress: Double {
        guard let start = active.startDistance, start > 0, let left = controller.distanceLeft else { return 0 }
        return min(1, max(0, 1 - left / start))
    }

    private var wakePoint: Double {
        guard let start = active.startDistance, start > 0 else { return 1 }
        return min(1, max(0, 1 - active.trip.wakeDistance / start))
    }
}

extension Double {
    /// Metres, as people read them on the road.
    var roadDistance: String {
        Measurement(value: self, unit: UnitLength.meters).formatted(
            .measurement(width: .abbreviated, usage: .road, numberFormatStyle: .number.precision(.significantDigits(1...3)))
        )
    }
}
