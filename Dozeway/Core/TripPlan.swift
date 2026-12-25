import CoreLocation

/// The rules for when to ring. Pure functions, so every case can be tested.
enum TripPlan {
    /// Used to guess the arrival. Faster than most commutes, so a guess rings early rather than late.
    static let assumedSpeed: CLLocationSpeed = 15
    /// The backup alarm is never set closer than this, so it can be moved before it rings.
    static let minimumLead: TimeInterval = 90
    /// Smaller changes than this are not worth replacing the backup alarm for.
    static let smallestChange: TimeInterval = 60
    /// Pause before ringing again when the user has not confirmed being awake.
    static let ringAgainAfter: TimeInterval = 30
    /// AlarmKit needs a date in the future, even to ring right away.
    static let ringNowDelay: TimeInterval = 2

    struct NewAlarm: Equatable {
        let phase: ActiveTrip.Phase
        let date: Date
    }

    static func isUsable(_ location: CLLocation, now: Date) -> Bool {
        (0...500).contains(location.horizontalAccuracy) && abs(now.timeIntervalSince(location.timestamp)) <= 30
    }

    /// When to ring if no further location arrives.
    static func backupDate(for trip: Trip, at location: CLLocation, now: Date) -> Date {
        let remaining = max(0, trip.distance(from: location) - trip.wakeDistance)
        let seconds = remaining / max(assumedSpeed, location.speed)
        return now.addingTimeInterval(max(minimumLead, seconds))
    }

    /// The alarm that should replace the waiting one, or nil to leave it alone.
    static func newAlarm(for active: ActiveTrip, at location: CLLocation?, now: Date) -> NewAlarm? {
        if now >= active.nextAlarm.date {
            return NewAlarm(phase: .ringing, date: now.addingTimeInterval(ringAgainAfter))
        }
        guard active.phase == .riding, let location, isUsable(location, now: now) else { return nil }
        if active.trip.shouldWake(at: location) {
            return NewAlarm(phase: .ringing, date: now.addingTimeInterval(ringNowDelay))
        }
        let backup = backupDate(for: active.trip, at: location, now: now)
        guard abs(backup.timeIntervalSince(active.nextAlarm.date)) >= smallestChange else { return nil }
        return NewAlarm(phase: .riding, date: backup)
    }
}
