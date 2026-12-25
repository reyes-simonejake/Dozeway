import AlarmKit
import SwiftUI

@MainActor
protocol AlarmScheduling {
    func requestPermission() async -> Bool
    func schedule(id: UUID, at date: Date) async throws
    func cancel(id: UUID)
    func cancelAll()
}

struct TripAlarmMetadata: AlarmMetadata {}

/// Sets alarms with the system, so they ring on silent and while the app is closed.
struct AlarmScheduler: AlarmScheduling {
    func requestPermission() async -> Bool {
        (try? await AlarmManager.shared.requestAuthorization()) == .authorized
    }

    func schedule(id: UUID, at date: Date) async throws {
        let title: LocalizedStringResource = "Your stop is near"
        let awake = AlarmButton(text: "I'm awake", textColor: .black, systemImageName: "eye")
        let alert: AlarmPresentation.Alert
        if #available(iOS 26.1, *) {
            alert = .init(title: title, secondaryButton: awake, secondaryButtonBehavior: .custom)
        } else {
            let stop = AlarmButton(text: "Stop", textColor: .white, systemImageName: "stop.fill")
            alert = .init(title: title, stopButton: stop, secondaryButton: awake, secondaryButtonBehavior: .custom)
        }
        let attributes = AlarmAttributes<TripAlarmMetadata>(
            presentation: AlarmPresentation(alert: alert),
            tintColor: Color("AccentColor")
        )
        _ = try await AlarmManager.shared.schedule(
            id: id,
            configuration: .alarm(
                schedule: .fixed(date),
                attributes: attributes,
                stopIntent: StopAlarmIntent(),
                secondaryIntent: OpenTripIntent()
            )
        )
    }

    func cancel(id: UUID) {
        try? AlarmManager.shared.cancel(id: id)
    }

    func cancelAll() {
        for alarm in (try? AlarmManager.shared.alarms) ?? [] {
            if alarm.state == .alerting { try? AlarmManager.shared.stop(id: alarm.id) }
            try? AlarmManager.shared.cancel(id: alarm.id)
        }
    }
}
