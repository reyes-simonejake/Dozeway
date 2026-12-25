import SwiftUI

/// Full amber, so it cannot be mistaken for anything else. Only solving the numbers ends the alarm.
struct WakeView: View {
    let active: ActiveTrip
    let controller: TripController
    let solved: () -> Void

    @State private var challenge = WakeChallenge()
    @State private var mistakes = 0
    @ScaledMetric(relativeTo: .largeTitle) private var titleSize = 80

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Wake up")
                        .font(.system(size: titleSize, weight: .heavy).width(.condensed))
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                    Text(place).font(.title2.bold())
                }
                Text("To turn off the alarm, tap the numbers from smallest to largest.").font(.title3)
                if mistakes > 0 {
                    Text("Not in order. Here are new numbers.").font(.headline)
                }
                Grid(horizontalSpacing: 12, verticalSpacing: 12) {
                    ForEach([0, 2], id: \.self) { row in
                        GridRow {
                            NumberKey(number: challenge.numbers[row], isDone: isDone(row)) { tap(row) }
                            NumberKey(number: challenge.numbers[row + 1], isDone: isDone(row + 1)) { tap(row + 1) }
                        }
                    }
                }
                if let problem = controller.problem { ProblemText(problem: problem) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            // Keeps clear of the system's own alarm banner.
            .padding(.top, 72)
        }
        // Keeps the keys within reach of a thumb.
        .defaultScrollAnchor(.bottom)
        .foregroundStyle(.black)
        .background(Color.accentColor)
        .preferredColorScheme(.light)
        .sensoryFeedback(.error, trigger: mistakes)
        .sensoryFeedback(.selection, trigger: challenge.tapped.count)
    }

    private var place: String {
        guard let left = controller.distanceLeft else { return "\(active.trip.name) may be near." }
        return "\(active.trip.name) is \(left.roadDistance) away."
    }

    private func isDone(_ index: Int) -> Bool {
        challenge.tapped.contains(challenge.numbers[index])
    }

    private func tap(_ index: Int) {
        switch challenge.tap(challenge.numbers[index]) {
        case .correct: break
        case .wrong:
            mistakes += 1
            AccessibilityNotification.Announcement("Not in order. Here are new numbers.").post()
        case .solved: solved()
        }
    }
}

private struct NumberKey: View {
    let number: Int
    let isDone: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(number, format: .number)
                .font(.largeTitle.width(.condensed))
                .fontWeight(.heavy)
                .foregroundStyle(isDone ? .black : Color.accentColor)
                .frame(maxWidth: .infinity, minHeight: 104)
                .background(isDone ? .clear : .black, in: .rect(cornerRadius: 12))
                .overlay { RoundedRectangle(cornerRadius: 12).stroke(.black, lineWidth: 2) }
        }
        .buttonStyle(.plain)
        .disabled(isDone)
        .accessibilityValue(isDone ? "Done" : "")
    }
}
