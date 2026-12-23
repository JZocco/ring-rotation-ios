import Foundation
import Observation

/// Drives the Ring screen: who is being rung now, who is up next, the
/// confirm / skip / break actions and the sales stats.
@Observable
final class RingViewModel {
    @ObservationIgnored
    private let store: RotationStore

    /// The confirmation currently shown, if any.
    var banner: Banner?

    /// Goes up by one on every confirmed ring, so the view can play a haptic.
    private(set) var ringCount = 0

    init(store: RotationStore) {
        self.store = store
    }

    // MARK: - State for the view

    private var rotation: Rotation { store.rotation }

    var current: Seller? { rotation.current }
    var upNext: [Seller] { rotation.upNext(limit: 3) }
    var sellers: [Seller] { rotation.sellers }

    var hasSellers: Bool { !rotation.sellers.isEmpty }
    var everyoneOnBreak: Bool { hasSellers && current == nil }

    var stats: [Stat] {
        [
            Stat(label: "Sales this shift", value: rotation.totalSales),
            Stat(label: "On the floor", value: rotation.onFloorCount),
            Stat(label: "On break", value: rotation.onBreakCount),
        ]
    }

    /// The highest sales count, at least 1, for scaling the sales bars.
    var maxSales: Int { max(1, rotation.sellers.map(\.sales).max() ?? 0) }

    var lastRing: RingLogEntry? { rotation.lastRing }
    var canUndo: Bool { store.canUndo }

    func isCurrent(_ seller: Seller) -> Bool { seller.id == current?.id }

    func salesFraction(for seller: Seller) -> Double {
        Double(seller.sales) / Double(maxSales)
    }

    // MARK: - Actions

    /// Credits the current seller with the ring and moves to the next one.
    func confirmRing() {
        guard let current else { return }
        ring(current.id)
    }

    func ring(_ id: Seller.ID) {
        guard let seller = store.perform({ $0.ring(id) }) else { return }
        ringCount += 1
        let number = seller.employeeNumber.isEmpty ? "" : " #\(seller.employeeNumber)"
        show(Banner("Credited \(seller.name)\(number)"))
    }

    func skip() {
        if let skipped = store.perform({ $0.skipCurrent() }) {
            show(Banner("Skipped \(skipped.name) for now. They're next after this one."))
        } else {
            show(Banner("No one else is available to swap with", offersUndo: false))
        }
    }

    func toggleBreak(_ id: Seller.ID) {
        guard let seller = store.perform({ $0.toggleBreak(id) }) else { return }
        show(Banner(seller.isOnBreak
            ? "\(seller.name) is on break and will be skipped"
            : "\(seller.name) is back on the floor"))
    }

    func undo() {
        store.undo()
        banner = nil
    }

    func dismiss(_ banner: Banner) {
        if self.banner == banner { self.banner = nil }
    }

    private func show(_ banner: Banner) {
        self.banner = banner
    }
}
