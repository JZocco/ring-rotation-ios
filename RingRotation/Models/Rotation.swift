import Foundation

/// The rotation of sellers for one shift, and every rule for moving through it.
///
/// The order of `sellers` is the rotation order: the first seller who is not on
/// break is the one being rung now. Ringing for a seller credits them and moves
/// them to the back. Sellers on break keep their place but are skipped.
///
/// This is a plain value type with no UI or storage concerns, so every rule can
/// be unit tested on its own.
struct Rotation: Codable, Equatable {
    var sellers: [Seller] = []
    var log: [RingLogEntry] = []

    static let logLimit = 200

    // MARK: - Reading the rotation

    /// Index of the seller being rung now: the first one not on break.
    var currentIndex: Int? {
        sellers.firstIndex { !$0.isOnBreak }
    }

    /// The seller being rung now.
    var current: Seller? {
        currentIndex.map { sellers[$0] }
    }

    /// The available sellers after the current one, in order.
    func upNext(limit: Int = 3) -> [Seller] {
        guard let index = currentIndex else { return [] }
        return Array(sellers[(index + 1)...].filter { !$0.isOnBreak }.prefix(limit))
    }

    var totalSales: Int { sellers.reduce(0) { $0 + $1.sales } }
    var onFloorCount: Int { sellers.filter { !$0.isOnBreak }.count }
    var onBreakCount: Int { sellers.count - onFloorCount }
    var lastRing: RingLogEntry? { log.first { $0.kind == .ring } }

    func index(of id: Seller.ID) -> Int? {
        sellers.firstIndex { $0.id == id }
    }

    // MARK: - Ringing

    /// Credits a seller with a sale and moves them to the back of the rotation.
    @discardableResult
    mutating func ring(_ id: Seller.ID, at date: Date = .now) -> Seller? {
        guard let index = index(of: id) else { return nil }
        var seller = sellers.remove(at: index)
        seller.sales += 1
        sellers.append(seller)
        record(.ring, for: seller, at: date)
        return seller
    }

    /// Lets the current seller sit out one ring: they swap places with the next
    /// available seller, so they are first again after this ring.
    /// Returns the skipped seller, or nil when no one else is available.
    @discardableResult
    mutating func skipCurrent(at date: Date = .now) -> Seller? {
        guard let current = currentIndex,
              let next = (current + 1 ..< sellers.count).first(where: { !sellers[$0].isOnBreak })
        else { return nil }
        let skipped = sellers[current]
        let moving = sellers.remove(at: next)
        sellers.insert(moving, at: current)
        record(.skip, for: skipped, at: date)
        return skipped
    }

    /// Puts a seller on break, or brings them back. They keep their place.
    @discardableResult
    mutating func toggleBreak(_ id: Seller.ID) -> Seller? {
        guard let index = index(of: id) else { return nil }
        sellers[index].isOnBreak.toggle()
        return sellers[index]
    }

    // MARK: - Managing the floor

    /// Adds a seller to the back of the rotation.
    @discardableResult
    mutating func addSeller(name: String, employeeNumber: String) -> Seller? {
        let name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return nil }
        let seller = Seller(
            name: name,
            employeeNumber: employeeNumber.trimmingCharacters(in: .whitespacesAndNewlines)
        )
        sellers.append(seller)
        return seller
    }

    mutating func updateSeller(_ id: Seller.ID, name: String, employeeNumber: String, sales: Int) {
        guard let index = index(of: id) else { return }
        let name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return }
        sellers[index].name = name
        sellers[index].employeeNumber = employeeNumber.trimmingCharacters(in: .whitespacesAndNewlines)
        sellers[index].sales = max(0, sales)
    }

    @discardableResult
    mutating func removeSeller(_ id: Seller.ID) -> Seller? {
        guard let index = index(of: id) else { return nil }
        return sellers.remove(at: index)
    }

    /// Reorders sellers, with the same meaning as SwiftUI's `onMove`.
    mutating func moveSellers(fromOffsets source: IndexSet, toOffset destination: Int) {
        let moving = source.sorted().map { sellers[$0] }
        var remaining = sellers.enumerated()
            .filter { !source.contains($0.offset) }
            .map(\.element)
        let insertAt = destination - source.filter { $0 < destination }.count
        remaining.insert(contentsOf: moving, at: min(max(insertAt, 0), remaining.count))
        sellers = remaining
    }

    // MARK: - Shift

    /// Keeps the sellers and their order, zeroes sales, ends breaks, clears the log.
    mutating func startNewShift() {
        for index in sellers.indices {
            sellers[index].sales = 0
            sellers[index].isOnBreak = false
        }
        log.removeAll()
    }

    mutating func clearAll() {
        sellers.removeAll()
        log.removeAll()
    }

    // MARK: - Private

    private mutating func record(_ kind: RingLogEntry.Kind, for seller: Seller, at date: Date) {
        log.insert(RingLogEntry(date: date, kind: kind, seller: seller), at: 0)
        if log.count > Self.logLimit {
            log.removeLast(log.count - Self.logLimit)
        }
    }
}
