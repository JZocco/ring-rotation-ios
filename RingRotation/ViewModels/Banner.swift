import Foundation

/// A short confirmation shown after an action, optionally with Undo.
struct Banner: Identifiable, Equatable {
    let id = UUID()
    let message: String
    let offersUndo: Bool

    init(_ message: String, offersUndo: Bool = true) {
        self.message = message
        self.offersUndo = offersUndo
    }
}

/// One figure in the stats row.
struct Stat: Identifiable, Equatable {
    let label: String
    let value: Int
    var id: String { label }
}
