import Foundation
import Testing
@testable import Dozeway

@MainActor
struct PlaceStoreTests {
    private let defaults: UserDefaults

    init() throws {
        defaults = try #require(UserDefaults(suiteName: UUID().uuidString))
    }

    @Test func placesAreKept() {
        PlaceStore(store: defaults).save(name: " Home ", latitude: 14.5, longitude: 121)
        #expect(PlaceStore(store: defaults).places.map(\.name) == ["Home"])
    }

    @Test func theSameNameReplacesThePlace() {
        let store = PlaceStore(store: defaults)
        store.save(name: "Work", latitude: 14.5, longitude: 121)
        store.save(name: "work", latitude: 14.6, longitude: 121)
        #expect(store.places.map(\.latitude) == [14.6])
    }

    @Test func emptyNamesAreIgnoredAndPlacesCanBeDeleted() {
        let store = PlaceStore(store: defaults)
        store.save(name: "  ", latitude: 14.5, longitude: 121)
        #expect(store.places.isEmpty)
        store.save(name: "Gym", latitude: 14.5, longitude: 121)
        store.delete(Set(store.places.map(\.id)))
        #expect(PlaceStore(store: defaults).places.isEmpty)
    }
}
