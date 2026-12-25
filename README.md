# Dozeway

Sleep on your commute. Dozeway wakes you before your stop.

## Status

Test version. You can choose a stop, start a trip and have an alarm set for it. The alarm has not been tested on a real iPhone yet, so do not rely on it.

## Setup

Needs Xcode 26 or later and XcodeGen (`brew install xcodegen`). The app runs on iOS 26 or later.

- `make open`: generate the project and open it in Xcode
- `make trip`: drive whole simulated trips, search and saved places in the simulator (needs a network connection)
- `make lint`: check code style (`brew install swiftlint`)
- `make test`: build and run the tests (`SIMULATOR="iPhone Air"` picks another simulator)

To run on a real iPhone, set `DEVELOPMENT_TEAM` in `project.yml`.

## Test version

- [x] Pick a destination by search or on the map
- [ ] Track the trip with the phone locked
- [ ] Ring with AlarmKit inside the wake distance, even on silent
- [x] Backup alarm at the estimated arrival, adjusted during the trip
- [x] Low battery warning before starting
- [ ] Five real commutes without a missed alarm

Also built: wake-up challenge (four numbers in order), saved places, a welcome screen that explains the app, and the app icon.
