import SwiftUI

/// Shown before a stop is chosen: what to do, and saved places one tap away.
struct ChooseStopPanel: View {
    let places: [SavedPlace]
    let alarmIsOff: Bool
    let choose: (Stop) -> Void
    let showAll: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(alarmIsOff ? "The alarm is off." : "Where do you get off?").font(.title2.bold())
            Text(alarmIsOff ? "Check that you have everything before you get off." : "Search for your stop, or tap it on the map.")
                .foregroundStyle(.secondary)
            if !places.isEmpty {
                ScrollView(.horizontal) {
                    HStack {
                        ForEach(places) { place in
                            Button(place.name) { choose(Stop(place: place)) }
                                .buttonStyle(PlaceButtonStyle())
                        }
                        Button("Edit", action: showAll)
                            .foregroundStyle(.primary)
                            .frame(minWidth: 44, minHeight: 44)
                    }
                }
                .scrollIndicators(.hidden)
            }
        }
    }
}

private struct PlaceButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.title3.width(.condensed).bold())
            .foregroundStyle(Color.accentColor)
            .padding(.horizontal)
            .frame(minHeight: 44)
            .background(.black, in: .rect(cornerRadius: 12))
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}
