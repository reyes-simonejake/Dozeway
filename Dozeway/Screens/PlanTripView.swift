import MapKit
import SwiftUI

/// Choose a stop and how early to wake up, then start.
struct PlanTripView: View {
    let controller: TripController

    @State private var stop = Stop.preset
    @State private var wakeDistance: CLLocationDistance = 1_000
    @State private var camera: MapCameraPosition = .userLocation(fallback: .automatic)
    @State private var region: MKCoordinateRegion?
    @State private var query = ""
    @State private var results: [Stop] = []
    @State private var searchMessage: String?

    var body: some View {
        NavigationStack {
            map
                .safeAreaInset(edge: .bottom) { panel }
                .navigationTitle("Dozeway")
                .navigationBarTitleDisplayMode(.inline)
                .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: "Where do you get off?")
                .searchSuggestions { suggestions }
                .onSubmit(of: .search) { Task { await search() } }
                .onChange(of: query) {
                    results = []
                    searchMessage = nil
                }
        }
    }

    private var map: some View {
        MapReader { proxy in
            Map(position: $camera) {
                UserAnnotation()
                if let stop {
                    Marker(stop.name, coordinate: stop.coordinate).tint(Color.accentColor)
                    MapCircle(center: stop.coordinate, radius: wakeDistance)
                        .foregroundStyle(Color.accentColor.opacity(0.2))
                        .stroke(Color.accentColor, lineWidth: 2)
                }
            }
            .onMapCameraChange { region = $0.region }
            .onTapGesture { point in
                guard let coordinate = proxy.convert(point, from: .local) else { return }
                stop = Stop(name: "Chosen spot", detail: nil, coordinate: coordinate)
            }
        }
    }

    @ViewBuilder private var suggestions: some View {
        if let searchMessage { Text(searchMessage) }
        ForEach(results) { result in
            Button {
                choose(result)
            } label: {
                VStack(alignment: .leading) {
                    Text(result.name)
                    if let detail = result.detail {
                        Text(detail).font(.footnote).foregroundStyle(.secondary)
                    }
                }
            }
            .foregroundStyle(.primary)
        }
    }

    private var panel: some View {
        VStack(alignment: .leading, spacing: 16) {
            if let stop {
                VStack(alignment: .leading, spacing: 4) {
                    Text(stop.name).font(.title2.bold())
                    Text("Rings when you enter the circle, even on silent. If the location is lost, a backup alarm rings, probably early.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                Picker("Wake me before my stop", selection: $wakeDistance) {
                    Text("500 m").tag(500.0)
                    Text("1 km").tag(1_000.0)
                    Text("2 km").tag(2_000.0)
                    Text("5 km").tag(5_000.0)
                }
                .pickerStyle(.segmented)
                if let problem = controller.problem { ProblemText(problem: problem) }
                if let battery = lowBattery {
                    Text("Battery is at \(battery)%. Dozeway cannot wake you if your iPhone switches off.")
                        .font(.footnote.bold())
                }
                Button {
                    Task { await controller.start(stop.trip(wakeDistance: wakeDistance)) }
                } label: {
                    Text(controller.isStarting ? "Finding you…" : "Start trip")
                        .font(.title3.bold())
                        .foregroundStyle(.black)
                        .frame(maxWidth: .infinity, minHeight: 44)
                }
                .buttonStyle(.borderedProminent)
                .disabled(controller.isStarting)
            } else {
                Text("Sleep on your commute.").font(.title2.bold())
                Text("Search for your stop or tap it on the map. Dozeway rings before you get there.")
                    .foregroundStyle(.secondary)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(.background)
    }

    private var lowBattery: Int? {
        UIDevice.current.isBatteryMonitoringEnabled = true
        let level = UIDevice.current.batteryLevel
        guard level >= 0, level < 0.2, UIDevice.current.batteryState == .unplugged else { return nil }
        return Int((level * 100).rounded())
    }

    private func choose(_ result: Stop) {
        stop = result
        query = ""
        camera = .region(MKCoordinateRegion(
            center: result.coordinate, latitudinalMeters: 12_000, longitudinalMeters: 12_000
        ))
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }

    private func search() async {
        let text = query
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = text
        if let region { request.region = region }
        do {
            let found = try await MKLocalSearch(request: request).start().mapItems.map {
                Stop(name: $0.name ?? text, detail: $0.address?.shortAddress, coordinate: $0.location.coordinate)
            }
            guard text == query else { return }
            results = found
            searchMessage = found.isEmpty ? "No places found." : nil
        } catch {
            guard text == query else { return }
            searchMessage = "Search did not work. Check your connection, or tap your stop on the map."
        }
    }
}
