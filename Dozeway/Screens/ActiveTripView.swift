import SwiftUI

/// Shown during a trip, and to confirm being awake.
struct ActiveTripView: View {
    let active: ActiveTrip
    let controller: TripController

    @State private var isConfirmingEnd = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if active.phase == .ringing { ringing } else { riding }
                if let problem = controller.problem { ProblemText(problem: problem) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
        }
        .safeAreaInset(edge: .bottom) { action.padding() }
    }

    @ViewBuilder private var ringing: some View {
        Text("Wake up.").font(.largeTitle.bold())
        Text("\(active.trip.name) is near. The alarm keeps coming back until you tap the button below.")
            .font(.title3)
    }

    @ViewBuilder private var riding: some View {
        Text("You can sleep now.").font(.largeTitle.bold())
        Text("Lock your iPhone, but do not close Dozeway from the app switcher.")
            .font(.title3)
        Divider()
        LabeledContent("Your stop", value: active.trip.name)
        LabeledContent("Rings before it", value: distance(active.trip.wakeDistance))
        if let left = controller.distanceLeft {
            LabeledContent("Distance to your stop", value: distance(left))
        }
        LabeledContent("Backup alarm") { Text(active.nextAlarm.date, style: .time) }
        if let date = controller.lastLocationDate {
            LabeledContent("Location updated") { Text(date, style: .time) }
        }
        Text("The backup alarm rings if your location is lost. It moves as you travel.")
            .font(.footnote)
            .foregroundStyle(.secondary)
    }

    @ViewBuilder private var action: some View {
        if active.phase == .ringing {
            Button {
                controller.finish()
            } label: {
                Text("I'm awake")
                    .font(.title.bold())
                    .foregroundStyle(.black)
                    .frame(maxWidth: .infinity, minHeight: 96)
            }
            .buttonStyle(.borderedProminent)
        } else {
            Button("End trip") { isConfirmingEnd = true }
                .font(.title3.bold())
                .foregroundStyle(.primary)
                .frame(minHeight: 44)
                .confirmationDialog("End this trip?", isPresented: $isConfirmingEnd, titleVisibility: .visible) {
                    Button("End trip and cancel the alarm", role: .destructive) { controller.finish() }
                    Button("Keep going", role: .cancel) {}
                }
        }
    }

    private func distance(_ meters: Double) -> String {
        Measurement(value: meters, unit: UnitLength.meters).formatted(.measurement(width: .abbreviated, usage: .road))
    }
}
