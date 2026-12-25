import SwiftUI

/// The trip as a line: the ring at the end is the stop, the tick is where the alarm rings.
struct RouteLine: View {
    let progress: Double
    let wakePoint: Double

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let end = size.width - size.height
            ZStack(alignment: .leading) {
                Capsule().fill(.white.opacity(0.3)).frame(width: end, height: 4)
                Capsule().fill(Color.accentColor).frame(width: max(4, end * progress), height: 4)
                Capsule().fill(.white).frame(width: 3, height: size.height).offset(x: end * wakePoint)
                Circle().fill(Color.accentColor).frame(width: 14, height: 14).offset(x: max(0, end * progress - 7))
                Circle().stroke(Color.accentColor, lineWidth: 4).padding(2)
                    .frame(width: size.height, height: size.height).offset(x: end)
            }
            .frame(maxHeight: .infinity)
        }
        .frame(height: 24)
        .accessibilityElement()
        .accessibilityLabel("Trip progress")
        .accessibilityValue(progress.formatted(.percent.precision(.fractionLength(0))))
    }
}
