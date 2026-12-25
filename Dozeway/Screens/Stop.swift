import CoreLocation
import Foundation

/// A place the user can choose to get off.
struct Stop: Identifiable {
    let id = UUID()
    let name: String
    let detail: String?
    let coordinate: CLLocationCoordinate2D

    init(name: String, detail: String?, coordinate: CLLocationCoordinate2D) {
        self.name = name
        self.detail = detail
        self.coordinate = coordinate
    }

    init(place: SavedPlace) {
        self.init(name: place.name, detail: nil, coordinate: .init(latitude: place.latitude, longitude: place.longitude))
    }

    func trip(wakeDistance: CLLocationDistance) -> Trip {
        Trip(name: name, latitude: coordinate.latitude, longitude: coordinate.longitude, wakeDistance: wakeDistance)
    }

    /// Lets the UI tests start from a known stop without searching.
    static var preset: Stop? {
        #if DEBUG
        let parts = ProcessInfo.processInfo.environment["DOZEWAY_TEST_STOP"]?.split(separator: ",").compactMap { Double($0) }
        guard let parts, parts.count == 2 else { return nil }
        return Stop(name: "Test stop", detail: nil, coordinate: .init(latitude: parts[0], longitude: parts[1]))
        #else
        return nil
        #endif
    }
}
