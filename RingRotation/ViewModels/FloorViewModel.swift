import Foundation
import Observation

/// The editable copy of a seller shown in the edit sheet.
struct SellerDraft: Identifiable, Equatable {
    let id: Seller.ID
    var name: String
    var employeeNumber: String
    var sales: Int

    init(_ seller: Seller) {
        id = seller.id
        name = seller.name
        employeeNumber = seller.employeeNumber
        sales = seller.sales
    }

    var isValid: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}

/// Drives the Floor screen: adding, editing, reordering and removing sellers,
/// the ring log and starting a new shift.
@Observable
final class FloorViewModel {
    @ObservationIgnored
    private let store: RotationStore

    // Add form
    var newName = ""
    var newEmployeeNumber = ""

    // Sheets and confirmations
    var editing: SellerDraft?
    var pendingRemoval: Seller?
    var isConfirmingNewShift = false
    var isConfirmingClearAll = false

    init(store: RotationStore) {
        self.store = store
    }

    // MARK: - State for the view

    var sellers: [Seller] { store.rotation.sellers }
    var recentLog: [RingLogEntry] { Array(store.rotation.log.prefix(30)) }
    var canUndo: Bool { store.canUndo }

    var canAdd: Bool {
        !newName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    func position(of seller: Seller) -> Int {
        (store.rotation.index(of: seller.id) ?? 0) + 1
    }

    // MARK: - Actions

    func addSeller() {
        guard store.perform({ $0.addSeller(name: newName, employeeNumber: newEmployeeNumber) }) != nil
        else { return }
        newName = ""
        newEmployeeNumber = ""
    }

    func beginEditing(_ seller: Seller) {
        editing = SellerDraft(seller)
    }

    func save(_ draft: SellerDraft) {
        guard draft.isValid else { return }
        store.perform {
            $0.updateSeller(draft.id, name: draft.name, employeeNumber: draft.employeeNumber, sales: draft.sales)
        }
        editing = nil
    }

    func move(fromOffsets source: IndexSet, toOffset destination: Int) {
        store.perform { $0.moveSellers(fromOffsets: source, toOffset: destination) }
    }

    func requestRemoval(of seller: Seller) {
        pendingRemoval = seller
    }

    func confirmRemoval() {
        guard let seller = pendingRemoval else { return }
        store.perform { $0.removeSeller(seller.id) }
        pendingRemoval = nil
    }

    func toggleBreak(_ seller: Seller) {
        store.perform { $0.toggleBreak(seller.id) }
    }

    func startNewShift() {
        store.perform { $0.startNewShift() }
    }

    func clearAll() {
        store.perform { $0.clearAll() }
    }

    func undo() {
        store.undo()
    }
}
