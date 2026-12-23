import Foundation

/// A floor seller who can be credited with sales during a ringing shift.
struct Seller: Identifiable, Codable, Equatable, Hashable {
    let id: UUID
    var name: String
    var employeeNumber: String
    var sales: Int
    var isOnBreak: Bool

    init(
        id: UUID = UUID(),
        name: String,
        employeeNumber: String,
        sales: Int = 0,
        isOnBreak: Bool = false
    ) {
        self.id = id
        self.name = name
        self.employeeNumber = employeeNumber
        self.sales = sales
        self.isOnBreak = isOnBreak
    }

    /// The employee number for display, or a dash when none was entered.
    var displayNumber: String {
        employeeNumber.isEmpty ? "—" : employeeNumber
    }
}
