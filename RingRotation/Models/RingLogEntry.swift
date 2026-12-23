import Foundation

/// One event in the shift's ring log.
struct RingLogEntry: Identifiable, Codable, Equatable {
    enum Kind: String, Codable {
        case ring
        case skip
    }

    let id: UUID
    let date: Date
    let kind: Kind
    let sellerName: String
    let employeeNumber: String

    init(id: UUID = UUID(), date: Date, kind: Kind, seller: Seller) {
        self.id = id
        self.date = date
        self.kind = kind
        self.sellerName = seller.name
        self.employeeNumber = seller.employeeNumber
    }
}
