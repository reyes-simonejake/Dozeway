import SwiftUI

/// The stop's name, lettered like the destination board on a bus.
struct DestinationBoard: View {
    let name: String
    var detail: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(name)
                .font(.largeTitle.width(.condensed))
                .fontWeight(.heavy)
                .foregroundStyle(Color.accentColor)
                .lineLimit(2)
                .minimumScaleFactor(0.6)
            if let detail {
                Text(detail)
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.75))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(.black, in: .rect(cornerRadius: 12))
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}
