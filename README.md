# Dozeway

Sleep on your commute. Dozeway wakes you before your stop.

## Status

Project setup only. The app opens to a map; it cannot track a trip or ring an alarm yet.

## Setup

Needs Xcode 26 or later and XcodeGen (`brew install xcodegen`). The app runs on iOS 26 or later.

- `make open`: generate the project and open it in Xcode
- `make lint`: check code style (`brew install swiftlint`)
- `make test`: build and run the tests (`SIMULATOR="iPhone Air"` picks another simulator)

To run on a real iPhone, set `DEVELOPMENT_TEAM` in `project.yml`.

## Test version

- [ ] Pick a destination on the map
- [ ] Track the trip with the phone locked
- [ ] Ring with AlarmKit inside the wake distance, even on silent
- [ ] Backup alarm at the estimated arrival, adjusted during the trip
- [ ] Low battery warning before starting
- [ ] Five real commutes without a missed alarm

After that: wake-up challenge, saved places, final design.
