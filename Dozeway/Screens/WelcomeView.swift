import SwiftUI

/// Explains what Dozeway does and why it needs its two permissions. Also opened later as "How it works".
struct WelcomeView: View {
    let isFirstTime: Bool
    let finish: () async -> Void

    @State private var isWorking = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                DestinationBoard(name: "Sleep on your commute", detail: "Dozeway rings before your stop.")
                VStack(alignment: .leading, spacing: 20) {
                    WelcomeStep(
                        symbol: "mappin.and.ellipse", title: "Choose where you get off",
                        text: "Search for your stop or tap it on the map, and pick how early to wake up."
                    )
                    WelcomeStep(
                        symbol: "lock.iphone", title: "Lock your iPhone and sleep",
                        text: "Dozeway follows the trip. If your location is lost, a backup alarm rings, probably early."
                    )
                    WelcomeStep(
                        symbol: "alarm", title: "Prove you are awake",
                        text: "The alarm keeps coming back until you put four numbers in order."
                    )
                }
                VStack(alignment: .leading, spacing: 8) {
                    Text("What Dozeway asks for").font(.headline)
                    Text("Your location, to show you on the map and follow your trip. Alarms, so it can ring on silent.")
                    Text("Your trips and saved places stay on this iPhone. Searches and map taps are looked up by Apple Maps.")
                    Text("It cannot wake you if your iPhone is off or out of battery.").bold()
                }
            }
            .padding()
        }
        .safeAreaInset(edge: .bottom) {
            Button(isFirstTime ? "Allow and continue" : "Done") {
                isWorking = true
                Task {
                    await finish()
                    isWorking = false
                }
            }
            .buttonStyle(.main)
            .disabled(isWorking)
            .padding()
            .background(.background)
        }
    }
}

private struct WelcomeStep: View {
    let symbol: String
    let title: LocalizedStringKey
    let text: LocalizedStringKey

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 16) {
            Image(systemName: symbol)
                .font(.title2)
                .frame(minWidth: 36)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.headline)
                Text(text).foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .combine)
    }
}
