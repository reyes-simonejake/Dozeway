import CoreLocation
import Testing
@testable import Dozeway

/// Invented coordinates. One degree of latitude is about 111 km.
let testTrip = Trip(name: "Test stop", latitude: 14.5, longitude: 121, wakeDistance: 1_000)
let testStart = Date(timeIntervalSince1970: 1_000_000)

func reading(kilometers: Double, accuracy: Double = 20, speed: Double = 0, at date: Date = testStart) -> CLLocation {
    CLLocation(
        coordinate: .init(latitude: 14.5 + kilometers / 110.6, longitude: 121),
        altitude: 0, horizontalAccuracy: accuracy, verticalAccuracy: -1, course: -1, speed: speed, timestamp: date
    )
}

struct TripPlanTests {
    private func active(_ phase: ActiveTrip.Phase = .riding, alarmIn seconds: Double) -> ActiveTrip {
        ActiveTrip(trip: testTrip, phase: phase, nextAlarm: .init(id: UUID(), date: testStart + seconds))
    }

    @Test func ringsRightAwayInsideTheCircle() {
        let new = TripPlan.newAlarm(for: active(alarmIn: 600), at: reading(kilometers: 0.5), now: testStart)
        #expect(new == .init(phase: .ringing, date: testStart + TripPlan.ringNowDelay))
    }

    @Test func trafficMovesTheBackupLater() {
        let new = TripPlan.newAlarm(for: active(alarmIn: 100), at: reading(kilometers: 10), now: testStart)
        #expect(new?.phase == .riding)
        #expect((new?.date ?? testStart) > testStart + 500)
    }

    @Test func aFasterTripMovesTheBackupEarlier() {
        let new = TripPlan.newAlarm(for: active(alarmIn: 2_000), at: reading(kilometers: 10, speed: 30), now: testStart)
        #expect(new?.phase == .riding)
        #expect((new?.date ?? .distantFuture) < testStart + 320)
    }

    @Test func lostLocationNeverMovesTheBackup() {
        #expect(TripPlan.newAlarm(for: active(alarmIn: 100), at: nil, now: testStart) == nil)
    }

    @Test(arguments: [
        reading(kilometers: 10, accuracy: -1),
        reading(kilometers: 10, accuracy: 3_000),
        reading(kilometers: 10, at: testStart - 120)
    ])
    func badReadingsAreIgnored(location: CLLocation) {
        #expect(TripPlan.newAlarm(for: active(alarmIn: 100), at: location, now: testStart) == nil)
    }

    @Test func aBackupThatRangKeepsComingBack() {
        let new = TripPlan.newAlarm(for: active(alarmIn: 0), at: reading(kilometers: 10), now: testStart)
        #expect(new == .init(phase: .ringing, date: testStart + TripPlan.ringAgainAfter))
    }

    @Test func ringingDoesNotGoBackToRiding() {
        #expect(TripPlan.newAlarm(for: active(.ringing, alarmIn: 20), at: reading(kilometers: 10), now: testStart) == nil)
    }

    @Test func aWaitingBackupCanAlwaysBeMovedBeforeItRings() {
        #expect(TripPlan.minimumLead > TripPlan.smallestChange)
    }
}
