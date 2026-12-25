import CoreLocation

@MainActor
protocol LocationTracking: AnyObject {
    var onLocation: ((CLLocation) -> Void)? { get set }
    func requestPermission() async -> Bool
    func start()
    func stop()
}

/// Follows the phone during a trip, also while it is locked.
///
/// Uses `CLLocationManager` because `CLLocationUpdate` goes quiet when the phone stands still, and
/// a bus stuck in traffic must keep moving the backup alarm.
@MainActor
final class LocationTracker: NSObject, LocationTracking {
    var onLocation: ((CLLocation) -> Void)?
    private let manager = CLLocationManager()
    private var permission: CheckedContinuation<Void, Never>?
    private var backgroundSession: CLBackgroundActivitySession?

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
        manager.pausesLocationUpdatesAutomatically = false
        manager.activityType = .otherNavigation
    }

    func requestPermission() async -> Bool {
        if manager.authorizationStatus == .notDetermined {
            await withCheckedContinuation { continuation in
                permission = continuation
                manager.requestWhenInUseAuthorization()
            }
        }
        return [.authorizedWhenInUse, .authorizedAlways].contains(manager.authorizationStatus)
    }

    func start() {
        backgroundSession = CLBackgroundActivitySession()
        manager.allowsBackgroundLocationUpdates = true
        manager.startUpdatingLocation()
    }

    func stop() {
        manager.stopUpdatingLocation()
        manager.allowsBackgroundLocationUpdates = false
        backgroundSession?.invalidate()
        backgroundSession = nil
    }
}

// The manager is created on the main thread, so it calls its delegate there.
extension LocationTracker: @preconcurrency CLLocationManagerDelegate {
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        if let location = locations.last { onLocation?(location) }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: any Error) {
        // Usually "no position yet". Updates continue by themselves, and the backup alarm stays set.
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        guard manager.authorizationStatus != .notDetermined else { return }
        permission?.resume()
        permission = nil
    }
}
