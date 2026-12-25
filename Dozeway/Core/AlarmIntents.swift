import AppIntents

/// Stop on the alarm only silences it for a moment. It rings again until the user confirms in the app.
struct StopAlarmIntent: LiveActivityIntent {
    static let title: LocalizedStringResource = "Stop the alarm"
    static let isDiscoverable = false

    func perform() async throws -> some IntentResult {
        await TripController.shared.alarmWasSilenced()
        return .result()
    }
}

/// Opens the app, where the user confirms being awake.
struct OpenTripIntent: LiveActivityIntent {
    static let title: LocalizedStringResource = "I'm awake"
    static let supportedModes: IntentModes = .foreground
    static let isDiscoverable = false

    func perform() async throws -> some IntentResult {
        await TripController.shared.alarmWasSilenced()
        return .result()
    }
}
