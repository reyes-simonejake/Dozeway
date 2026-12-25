import MapKit
import SwiftUI

/// The home screen. Choosing a destination and starting a trip will be added here.
struct TripMapView: View {
    @State private var camera: MapCameraPosition = .automatic

    var body: some View {
        Map(position: $camera)
            .safeAreaInset(edge: .bottom) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Sleep on your commute.")
                        .font(.title2.bold())
                    Text("Dozeway will wake you before your stop.")
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(.background)
            }
    }
}

#Preview {
    TripMapView()
}
