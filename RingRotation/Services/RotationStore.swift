import Foundation
import Observation

/// The single source of truth for the rotation, shared by every view model.
///
/// All changes go through `perform`, which saves the result and keeps an undo
/// history, so the Ring and Floor screens always see the same data.
@Observable
final class RotationStore {
    private(set) var rotation: Rotation
    private var undoStack: [Rotation] = []

    @ObservationIgnored
    private let persistence: RotationPersisting

    static let undoLimit = 25

    init(persistence: RotationPersisting) {
        self.persistence = persistence
        self.rotation = persistence.load() ?? Rotation()
    }

    var canUndo: Bool { !undoStack.isEmpty }

    /// Applies a change to the rotation. If anything changed, the previous
    /// state goes on the undo stack and the new state is saved.
    @discardableResult
    func perform<Result>(_ change: (inout Rotation) -> Result) -> Result {
        let before = rotation
        let result = change(&rotation)
        if rotation != before {
            undoStack.append(before)
            if undoStack.count > Self.undoLimit {
                undoStack.removeFirst(undoStack.count - Self.undoLimit)
            }
            persistence.save(rotation)
        }
        return result
    }

    /// Restores the state before the last change.
    func undo() {
        guard let previous = undoStack.popLast() else { return }
        rotation = previous
        persistence.save(rotation)
    }
}

extension RotationStore {
    /// A store with sample sellers, for SwiftUI previews.
    static func preview() -> RotationStore {
        var rotation = Rotation()
        for (name, number) in [
            ("Ana Ruiz", "104522"), ("Ben Cole", "118830"),
            ("Cara Diaz", "120017"), ("Dev Patel", "131442"), ("Eli Brooks", "140093"),
        ] {
            rotation.addSeller(name: name, employeeNumber: number)
        }
        rotation.ring(rotation.sellers[0].id)
        rotation.ring(rotation.sellers[0].id)
        rotation.toggleBreak(rotation.sellers[2].id)
        return RotationStore(persistence: InMemoryRotationPersistence(rotation))
    }
}
