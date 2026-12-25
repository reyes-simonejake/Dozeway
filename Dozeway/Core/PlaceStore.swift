import CoreLocation
import Observation

/// A stop the user keeps for next time, such as Home or Work.
struct SavedPlace: Codable, Equatable, Identifiable {
    let id: UUID
    let name: String
    let latitude: Double
    let longitude: Double
}

/// Saved places. They stay on this iPhone.
@MainActor
@Observable
final class PlaceStore {
    private(set) var places: [SavedPlace]
    @ObservationIgnored private let store: UserDefaults
    private static let storeKey = "savedPlaces"

    init(store: UserDefaults = .standard) {
        self.store = store
        places = store.data(forKey: Self.storeKey)
            .flatMap { try? JSONDecoder().decode([SavedPlace].self, from: $0) } ?? []
    }

    /// Saving a name again replaces the old place, so there is only ever one Home.
    func save(name: String, latitude: Double, longitude: Double) {
        let name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return }
        let place = SavedPlace(id: UUID(), name: name, latitude: latitude, longitude: longitude)
        if let index = places.firstIndex(where: { $0.name.localizedCaseInsensitiveCompare(name) == .orderedSame }) {
            places[index] = place
        } else {
            places.append(place)
        }
        write()
    }

    func delete(_ ids: Set<UUID>) {
        places.removeAll { ids.contains($0.id) }
        write()
    }

    private func write() {
        store.set(try? JSONEncoder().encode(places), forKey: Self.storeKey)
    }
}
