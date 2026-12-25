import CoreLocation
import Testing
@testable import Dozeway

struct TripTests {
    private let trip = testTrip

    @Test func staysQuietFarFromTheStop() {
        // About 2.2 km north of the stop.
        #expect(!trip.shouldWake(at: CLLocation(latitude: 14.52, longitude: 121)))
    }

    @Test func wakesInsideTheWakeDistance() {
        // About 550 m north of the stop.
        #expect(trip.shouldWake(at: CLLocation(latitude: 14.505, longitude: 121)))
    }
}
