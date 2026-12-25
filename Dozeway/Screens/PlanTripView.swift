import MapKit
import SwiftUI

/// Choose a stop and how early to wake up, then start.
struct PlanTripView: View {
    let controller: TripController
    let store: PlaceStore
    let alarmIsOff: Bool

    @State private var stop = Stop.preset
    @State private var wakeDistance: CLLocationDistance = 1_000
    @State private var camera: MapCameraPosition = .userLocation(fallback: .automatic)
    @State private var region: MKCoordinateRegion?
    @State private var query = ""
    @State private var results: [Stop] = []
    @State private var searchMessage: String?
    @State private var isShowingHelp = false
    @State private var isShowingPlaces = false
    @State private var isNaming = false
    @State private var newName = ""

    var body: some View {
        NavigationStack {
            map
                .safeAreaInset(edge: .bottom) { panel }
                .navigationTitle("Dozeway")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("How it works", systemImage: "questionmark") { isShowingHelp = true }
                            .tint(.primary)
                    }
                }
                .sheet(isPresented: $isShowingHelp) {
                    WelcomeView(isFirstTime: false) { isShowingHelp = false }
                }
                .sheet(isPresented: $isShowingPlaces) { SavedPlacesView(store: store, choose: choose) }
                .alert("Save this stop", isPresented: $isNaming) {
                    TextField("Name", text: $newName)
                    Button("Save", action: save)
                    Button("Cancel", role: .cancel) {}
                } message: {
                    Text("Give it a short name, such as Home or Work. It stays on this iPhone.")
                }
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
            .tint(.black) // The user's own dot, unlike the amber stop.
            .mapStyle(.standard(emphasis: .muted))
            .onMapCameraChange { region = $0.region }
            .onTapGesture { point in
                guard let coordinate = proxy.convert(point, from: .local) else { return }
                Task { await chooseSpot(coordinate) }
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

    /// Scrolls only when very large text does not fit.
    private var panel: some View {
        ViewThatFits(in: .vertical) {
            panelContent
            ScrollView { panelContent }
        }
        .background(Color(.secondarySystemGroupedBackground))
    }

    private var panelContent: some View {
        Group {
            if let stop {
                TripPanel(
                    stop: stop, isSaved: isSaved(stop), controller: controller, wakeDistance: $wakeDistance
                ) {
                    newName = stop.name
                    isNaming = true
                }
            } else {
                ChooseStopPanel(places: store.places, alarmIsOff: alarmIsOff, choose: choose) { isShowingPlaces = true }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
    }

    private func isSaved(_ stop: Stop) -> Bool {
        store.places.contains { $0.latitude == stop.coordinate.latitude && $0.longitude == stop.coordinate.longitude }
    }

    private func save() {
        guard let stop else { return }
        store.save(name: newName, latitude: stop.coordinate.latitude, longitude: stop.coordinate.longitude)
        if let place = store.places.first(where: { $0.latitude == stop.coordinate.latitude }) {
            self.stop = Stop(name: place.name, detail: stop.detail, coordinate: stop.coordinate)
        }
    }

    /// Shows the spot at once, then its street or station when that is found.
    private func chooseSpot(_ coordinate: CLLocationCoordinate2D) async {
        let spot = Stop(name: "Chosen spot", detail: nil, coordinate: coordinate)
        stop = spot
        let location = CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude)
        guard let item = try? await MKReverseGeocodingRequest(location: location)?.mapItems.first,
              let name = item.name, stop?.id == spot.id else { return }
        stop = Stop(name: name, detail: item.address?.shortAddress, coordinate: coordinate)
    }

    private func choose(_ result: Stop) {
        stop = result
        query = ""
        camera = .region(MKCoordinateRegion(
            center: result.coordinate, latitudinalMeters: 6_000, longitudinalMeters: 6_000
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
