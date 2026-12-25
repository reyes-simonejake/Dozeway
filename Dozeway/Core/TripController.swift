import CoreLocation
import Observation

/// Runs one trip: follows the location and keeps an alarm waiting in the system until the user is awake.
@MainActor
@Observable
final class TripController {
    static let shared = TripController(tracker: LocationTracker(), alarms: AlarmScheduler(), store: .standard)

    enum Problem: Equatable {
        case locationDenied, alarmDenied, noLocation, alreadyClose, alarmFailed
    }

    private(set) var active: ActiveTrip?
    private(set) var isStarting = false
    private(set) var distanceLeft: CLLocationDistance?
    private(set) var lastLocationDate: Date?
    var problem: Problem?

    @ObservationIgnored private let tracker: any LocationTracking
    @ObservationIgnored private let alarms: any AlarmScheduling
    @ObservationIgnored private let store: UserDefaults
    @ObservationIgnored private let now: () -> Date
    @ObservationIgnored private var latest: CLLocation?
    @ObservationIgnored private var isUpdating = false
    @ObservationIgnored private var heartbeat: Task<Void, Never>?
    private static let storeKey = "activeTrip"

    init(
        tracker: any LocationTracking,
        alarms: any AlarmScheduling,
        store: UserDefaults,
        now: @escaping () -> Date = { .now }
    ) {
        self.tracker = tracker
        self.alarms = alarms
        self.store = store
        self.now = now
        active = store.data(forKey: Self.storeKey).flatMap { try? JSONDecoder().decode(ActiveTrip.self, from: $0) }
        tracker.onLocation = { [weak self] in self?.received($0) }
        if active == nil {
            alarms.cancelAll()
        } else {
            follow()
        }
    }

    // MARK: - Actions

    /// Asks for location, then alarms. Returns what is missing.
    @discardableResult
    func requestPermissions() async -> Problem? {
        guard await tracker.requestPermission() else { return .locationDenied }
        guard await alarms.requestPermission() else { return .alarmDenied }
        return nil
    }

    func start(_ trip: Trip) async {
        guard active == nil, !isStarting else { return }
        isStarting = true
        problem = nil
        latest = nil
        defer { isStarting = false }

        problem = await requestPermissions()
        guard problem == nil else { return }

        tracker.start()
        problem = await begin(trip)
        if problem != nil { tracker.stop() }
    }

    /// The user confirmed being awake, or ended the trip.
    func finish() {
        active = nil
        save()
        heartbeat?.cancel()
        tracker.stop()
        alarms.cancelAll()
        distanceLeft = nil
        lastLocationDate = nil
        problem = nil
    }

    func alarmWasSilenced() async {
        while isUpdating { try? await Task.sleep(for: .milliseconds(50)) }
        await update()
    }

    /// Makes sure the right alarm is waiting.
    func update(at location: CLLocation? = nil) async {
        guard !isUpdating, let current = active,
              let new = TripPlan.newAlarm(for: current, at: location, now: now()) else { return }
        isUpdating = true
        defer { isUpdating = false }

        let id = UUID()
        do {
            try await alarms.schedule(id: id, at: new.date)
        } catch {
            // The old alarm is still waiting, and the next update tries again.
            problem = .alarmFailed
            return
        }
        guard active == current else {
            alarms.cancel(id: id) // The trip ended while the alarm was being set.
            return
        }
        active = ActiveTrip(
            trip: current.trip,
            phase: new.phase,
            nextAlarm: .init(id: id, date: new.date),
            startDistance: current.startDistance
        )
        save()
        problem = nil
        // Only now is it safe to drop the old alarm. One that is already ringing stays.
        if current.nextAlarm.date > now() { alarms.cancel(id: current.nextAlarm.id) }
    }

    // MARK: - Private

    private func begin(_ trip: Trip) async -> Problem? {
        for _ in 0..<150 where latest == nil {
            try? await Task.sleep(for: .milliseconds(100))
        }
        guard let location = latest else { return .noLocation }
        guard !trip.shouldWake(at: location) else { return .alreadyClose }

        let first = ActiveTrip.ScheduledAlarm(id: UUID(), date: TripPlan.backupDate(for: trip, at: location, now: now()))
        do {
            try await alarms.schedule(id: first.id, at: first.date)
        } catch {
            return .alarmFailed
        }
        let distance = trip.distance(from: location)
        active = ActiveTrip(trip: trip, phase: .riding, nextAlarm: first, startDistance: distance)
        distanceLeft = distance
        save()
        follow()
        return nil
    }

    private func follow() {
        tracker.start()
        heartbeat?.cancel()
        // Covers the times when no location arrives, such as in a tunnel.
        heartbeat = Task { [weak self] in
            while !Task.isCancelled {
                await self?.update()
                try? await Task.sleep(for: .seconds(5))
            }
        }
    }

    private func received(_ location: CLLocation) {
        guard TripPlan.isUsable(location, now: now()) else { return }
        latest = location
        guard let active else { return }
        distanceLeft = active.trip.distance(from: location)
        lastLocationDate = location.timestamp
        Task { await update(at: location) }
    }

    private func save() {
        store.set(active.flatMap { try? JSONEncoder().encode($0) }, forKey: Self.storeKey)
    }
}
