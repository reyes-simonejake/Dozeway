import CoreLocation

/// One commute: where the user gets off, and how far before it to wake them.
struct Trip: Codable, Equatable {
    let name: String
    let latitude: Double
    let longitude: Double
    let wakeDistance: CLLocationDistance

    func distance(from location: CLLocation) -> CLLocationDistance {
        location.distance(from: CLLocation(latitude: latitude, longitude: longitude))
    }

    func shouldWake(at location: CLLocation) -> Bool {
        distance(from: location) <= wakeDistance
    }
}

/// A started trip. There is always one alarm waiting in the system for it: `nextAlarm`.
struct ActiveTrip: Codable, Equatable {
    enum Phase: String, Codable {
        case riding, ringing
    }

    struct ScheduledAlarm: Codable, Equatable {
        let id: UUID
        let date: Date
    }

    let trip: Trip
    var phase: Phase
    var nextAlarm: ScheduledAlarm
    /// How far away the stop was at the start, to show progress.
    var startDistance: CLLocationDistance?
}
