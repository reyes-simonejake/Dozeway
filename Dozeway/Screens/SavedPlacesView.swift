import SwiftUI

/// All saved places: tap to use one, swipe to delete.
struct SavedPlacesView: View {
    let store: PlaceStore
    let choose: (Stop) -> Void

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                ForEach(store.places) { place in
                    Button(place.name) {
                        choose(Stop(place: place))
                        dismiss()
                    }
                    .foregroundStyle(.primary)
                }
                .onDelete { offsets in store.delete(Set(offsets.map { store.places[$0].id })) }
            }
            .overlay {
                if store.places.isEmpty {
                    ContentUnavailableView(
                        "No saved places", systemImage: "bookmark",
                        description: Text("Choose a stop, then tap Save to keep it here.")
                    )
                }
            }
            .navigationTitle("Saved places")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { EditButton().disabled(store.places.isEmpty) }
                ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
            }
        }
    }
}
