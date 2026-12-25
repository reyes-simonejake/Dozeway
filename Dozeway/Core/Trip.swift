import CoreLocation

/// One commute: where the user gets off, and how far before it to wake them.
struct Trip {
    let destination: CLLocation
    let wakeDistance: CLLocationDistance

    func shouldWake(at location: CLLocation) -> Bool {
        location.distance(from: destination) <= wakeDistance
    }
}
