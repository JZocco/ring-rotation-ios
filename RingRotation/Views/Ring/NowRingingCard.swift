import SwiftUI

/// The blue card at the top of the Ring screen: who is being rung now, the
/// confirm, skip and break buttons, and who is up next in order.
struct NowRingingCard: View {
    let viewModel: RingViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            if let current = viewModel.current {
                nowRinging(current)
                actions(for: current)
                upNext
            } else if viewModel.everyoneOnBreak {
                emptyState(
                    title: "Everyone is on break",
                    message: "Tap Back next to a seller below to continue the rotation."
                )
            } else {
                emptyState(
                    title: "No one on the floor yet",
                    message: "Add the sellers working right now on the Floor tab, in the order the rotation should start."
                )
            }
        }
        .foregroundStyle(.white)
        .padding(20)
        .padding(.bottom, 4)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.hero)
    }

    private func nowRinging(_ seller: Seller) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Ringing now")
                .font(.subheadline)
                .opacity(0.8)
            Text(seller.name)
                .font(Theme.display(44))
                .lineLimit(2)
                .minimumScaleFactor(0.6)
            Text(seller.displayNumber)
                .font(Theme.display(38))
                .monospacedDigit()
                .tracking(1.5)
                .padding(.horizontal, 14)
                .padding(.vertical, 2)
                .background(Color.white.opacity(0.14), in: RoundedRectangle(cornerRadius: 10))
                .accessibilityLabel("Employee number \(seller.displayNumber)")
        }
        .accessibilityElement(children: .combine)
    }

    private func actions(for seller: Seller) -> some View {
        VStack(spacing: 10) {
            Button {
                viewModel.confirmRing()
            } label: {
                Label("Rang for \(seller.name)", systemImage: "checkmark")
                    .labelStyle(TrailingIconLabelStyle())
                    .font(.title3.weight(.semibold))
                    .frame(maxWidth: .infinity, minHeight: 64)
            }
            .buttonStyle(.borderedProminent)
            .tint(Color.white)
            .foregroundStyle(Theme.hero)
            .clipShape(RoundedRectangle(cornerRadius: 14))

            HStack(spacing: 10) {
                Button {
                    viewModel.skip()
                } label: {
                    Text("Skip for now").frame(maxWidth: .infinity, minHeight: 44)
                }
                Button {
                    viewModel.toggleBreak(seller.id)
                } label: {
                    Text("On break").frame(maxWidth: .infinity, minHeight: 44)
                }
            }
            .buttonStyle(.bordered)
            .tint(Color.white)
            .font(.body.weight(.semibold))
        }
    }

    @ViewBuilder
    private var upNext: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Up next")
                .font(.subheadline)
                .opacity(0.8)
            if viewModel.upNext.isEmpty {
                Text("No one else available")
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.white.opacity(0.1), in: RoundedRectangle(cornerRadius: 10))
                    .opacity(0.8)
            } else {
                ForEach(Array(viewModel.upNext.enumerated()), id: \.element.id) { offset, seller in
                    HStack(alignment: .firstTextBaseline, spacing: 12) {
                        Text("\(offset + 1)")
                            .fontWeight(.bold)
                            .opacity(0.7)
                            .frame(width: 18)
                        Text(seller.name)
                            .font(.title3.weight(.semibold))
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Text("#\(seller.displayNumber)")
                            .monospacedDigit()
                            .opacity(0.85)
                    }
                    .padding(.vertical, 10)
                    .padding(.horizontal, 14)
                    .background(Color.white.opacity(offset == 0 ? 0.2 : 0.1), in: RoundedRectangle(cornerRadius: 10))
                }
            }
        }
    }

    private func emptyState(title: String, message: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(Theme.display(28))
            Text(message).opacity(0.9)
        }
        .padding(.vertical, 12)
    }
}

/// Puts a label's icon after its title, as in "Rang for Ana ✓".
private struct TrailingIconLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 8) {
            configuration.title
            configuration.icon
        }
    }
}
