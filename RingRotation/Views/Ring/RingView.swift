import SwiftUI

/// The Ring tab: the screen used at the register all shift.
struct RingView: View {
    let viewModel: RingViewModel

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    NowRingingCard(viewModel: viewModel)
                    SalesBoardView(viewModel: viewModel)
                        .padding(.horizontal)
                        .padding(.bottom, 80)
                }
            }
            .navigationTitle("Ring")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Theme.hero, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .background(alignment: .top) {
                // Keeps the blue behind the card when pulling down past the top.
                Theme.hero.frame(height: 400).ignoresSafeArea()
            }
            .background(Color(.systemBackground))
        }
        .banner(viewModel.banner, onUndo: viewModel.undo, onDismiss: viewModel.dismiss)
        .sensoryFeedback(.success, trigger: viewModel.ringCount)
    }
}

#Preview {
    RingView(viewModel: RingViewModel(store: .preview()))
}
