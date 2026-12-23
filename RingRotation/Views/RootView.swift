import SwiftUI

/// The two tabs. Both view models share one store, so a change on the Floor
/// tab shows up on the Ring tab straight away.
struct RootView: View {
    @State private var ringViewModel: RingViewModel
    @State private var floorViewModel: FloorViewModel

    init(store: RotationStore) {
        _ringViewModel = State(initialValue: RingViewModel(store: store))
        _floorViewModel = State(initialValue: FloorViewModel(store: store))
    }

    var body: some View {
        TabView {
            RingView(viewModel: ringViewModel)
                .tabItem { Label("Ring", systemImage: "checkmark.circle") }
            FloorView(viewModel: floorViewModel)
                .tabItem { Label("Floor", systemImage: "person.3") }
        }
        .tint(Theme.hero)
    }
}

#Preview {
    RootView(store: .preview())
}
