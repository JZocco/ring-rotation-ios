import SwiftUI

/// One figure in the stats row on the Ring screen.
struct StatTile: View {
    let stat: Stat

    var body: some View {
        VStack(spacing: 2) {
            Text("\(stat.value)")
                .font(Theme.display(28))
                .monospacedDigit()
                .contentTransition(.numericText())
            Text(stat.label)
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12))
        .accessibilityElement(children: .combine)
    }
}
