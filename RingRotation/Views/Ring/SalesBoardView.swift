import SwiftUI

/// The "Sales by seller" section: stats, every seller in rotation order with a
/// sales bar and a break button, and the last ring with Undo.
struct SalesBoardView: View {
    let viewModel: RingViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Sales by seller")
                    .font(Theme.display(24))
                Text("In rotation order. Sellers on break keep their place and get skipped.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            HStack(spacing: 8) {
                ForEach(viewModel.stats) { StatTile(stat: $0) }
            }

            VStack(spacing: 0) {
                ForEach(Array(viewModel.sellers.enumerated()), id: \.element.id) { offset, seller in
                    SalesRow(
                        position: offset + 1,
                        seller: seller,
                        isCurrent: viewModel.isCurrent(seller),
                        fraction: viewModel.salesFraction(for: seller),
                        onToggleBreak: { viewModel.toggleBreak(seller.id) }
                    )
                    Divider()
                }
            }

            if let last = viewModel.lastRing {
                HStack {
                    Text("Last ring: **\(last.sellerName)** at \(last.date.formatted(date: .omitted, time: .shortened))")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Spacer()
                    if viewModel.canUndo {
                        Button("Undo", action: viewModel.undo)
                            .buttonStyle(.bordered)
                    }
                }
            }
        }
    }
}

private struct SalesRow: View {
    let position: Int
    let seller: Seller
    let isCurrent: Bool
    let fraction: Double
    let onToggleBreak: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Text("\(position)")
                .font(.headline)
                .foregroundStyle(.secondary)
                .frame(width: 24)

            VStack(alignment: .leading, spacing: 6) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(seller.name)
                        .font(.headline)
                        .strikethrough(seller.isOnBreak)
                        .foregroundStyle(seller.isOnBreak ? Color.secondary : Color.primary)
                    Text("#\(seller.displayNumber)")
                        .font(.subheadline)
                        .monospacedDigit()
                        .foregroundStyle(.secondary)
                    if isCurrent { Tag(text: "Now", color: Theme.hero, filled: true) }
                    if seller.isOnBreak { Tag(text: "On break", color: Theme.alert, filled: false) }
                }
                HStack(spacing: 10) {
                    ProgressView(value: fraction)
                        .tint(Theme.hero)
                    Text("\(seller.sales)")
                        .font(.headline)
                        .monospacedDigit()
                        .frame(minWidth: 22, alignment: .trailing)
                        .accessibilityLabel("\(seller.sales) sales")
                }
            }

            Button(seller.isOnBreak ? "Back" : "Break", action: onToggleBreak)
                .buttonStyle(.bordered)
                .tint(seller.isOnBreak ? Theme.alert : Color.secondary)
                .frame(minWidth: 80)
        }
        .padding(.vertical, 12)
        .padding(.horizontal, isCurrent ? 10 : 0)
        .background(isCurrent ? Theme.hero.opacity(0.08) : .clear, in: RoundedRectangle(cornerRadius: 12))
    }
}

private struct Tag: View {
    let text: String
    let color: Color
    let filled: Bool

    var body: some View {
        Text(text)
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 8)
            .padding(.vertical, 2)
            .foregroundStyle(filled ? .white : color)
            .background(filled ? color : color.opacity(0.12), in: Capsule())
    }
}
