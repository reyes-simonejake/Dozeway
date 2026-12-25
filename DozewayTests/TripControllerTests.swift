import CoreLocation
import Testing
@testable import Dozeway

@MainActor
private final class FakeTracker: LocationTracking {
    var onLocation: ((CLLocation) -> Void)?
    var allowed = true
    var first: CLLocation?
    var isRunning = false

    func requestPermission() async -> Bool { allowed }
    func start() {
        isRunning = true
        if let first { onLocation?(first) }
    }
    func stop() { isRunning = false }
}

@MainActor
private final class FakeAlarms: AlarmScheduling {
    struct Failure: Error {}
    var allowed = true
    var fails = false
    var waiting: [UUID: Date] = [:]
    /// Lowest number of waiting alarms seen while one was being replaced.
    var fewest = Int.max

    func requestPermission() async -> Bool { allowed }
    func schedule(id: UUID, at date: Date) async throws {
        if fails { throw Failure() }
        waiting[id] = date
    }
    func cancel(id: UUID) {
        waiting[id] = nil
        fewest = min(fewest, waiting.count)
    }
    func cancelAll() { waiting = [:] }
}

@MainActor
private final class Clock {
    var now = testStart
}

@MainActor
struct TripControllerTests {
    private let tracker = FakeTracker()
    private let alarms = FakeAlarms()
    private let clock = Clock()
    private let store: UserDefaults

    init() throws {
        store = try #require(UserDefaults(suiteName: UUID().uuidString))
        tracker.first = reading(kilometers: 10)
    }

    private func makeController() -> TripController {
        TripController(tracker: tracker, alarms: alarms, store: store, now: { [clock] in clock.now })
    }

    @Test func startingSetsABackupAlarm() async {
        let controller = makeController()
        await controller.start(testTrip)
        #expect(controller.active?.phase == .riding)
        #expect(alarms.waiting.count == 1)
        #expect(tracker.isRunning)
    }

    @Test func doesNotStartWithoutPermission() async {
        alarms.allowed = false
        let controller = makeController()
        await controller.start(testTrip)
        #expect(controller.active == nil)
        #expect(controller.problem == .alarmDenied)
    }

    @Test func doesNotStartWhenTheAlarmCannotBeSet() async {
        alarms.fails = true
        let controller = makeController()
        await controller.start(testTrip)
        #expect(controller.active == nil)
        #expect(controller.problem == .alarmFailed)
        #expect(!tracker.isRunning)
    }

    @Test func doesNotStartInsideTheCircle() async {
        tracker.first = reading(kilometers: 0.5)
        let controller = makeController()
        await controller.start(testTrip)
        #expect(controller.problem == .alreadyClose)
    }

    @Test func replacingNeverLeavesTheUserWithoutAnAlarm() async {
        let controller = makeController()
        await controller.start(testTrip)
        for kilometers in stride(from: 9.0, to: 1.5, by: -0.5) {
            clock.now += 60
            await controller.update(at: reading(kilometers: kilometers, at: clock.now))
        }
        #expect(alarms.fewest == 1)
        #expect(alarms.waiting.count == 1)
    }

    @Test func aFailedReplacementKeepsTheOldAlarm() async {
        let controller = makeController()
        await controller.start(testTrip)
        let before = alarms.waiting
        alarms.fails = true
        clock.now += 300
        await controller.update(at: reading(kilometers: 10, at: clock.now))
        #expect(alarms.waiting == before)
        #expect(controller.problem == .alarmFailed)
    }

    @Test func stopRingsAgainUntilTheUserIsAwake() async {
        let controller = makeController()
        await controller.start(testTrip)
        await controller.update(at: reading(kilometers: 0.5))
        #expect(controller.active?.phase == .ringing)

        for _ in 1...3 {
            clock.now += 40
            await controller.alarmWasSilenced()
            #expect(alarms.waiting.values.contains { $0 > clock.now })
        }

        controller.finish()
        #expect(alarms.waiting.isEmpty)
        #expect(controller.active == nil)
        #expect(!tracker.isRunning)
    }

    @Test func aTripSurvivesTheAppBeingClosed() async {
        let first = makeController()
        await first.start(testTrip)
        tracker.isRunning = false
        let second = makeController()
        #expect(second.active == first.active)
        #expect(alarms.waiting.count == 1)
        #expect(tracker.isRunning)
    }
}
