import Foundation

/// Loads and saves the rotation. Swappable so tests and previews never touch disk.
protocol RotationPersisting {
    func load() -> Rotation?
    func save(_ rotation: Rotation)
}

/// Saves the rotation as JSON in the app's Application Support folder.
struct FileRotationPersistence: RotationPersisting {
    let fileURL: URL

    init(fileName: String = "rotation.json") {
        let folder = FileManager.default
            .urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        fileURL = folder.appendingPathComponent(fileName)
    }

    func load() -> Rotation? {
        guard let data = try? Data(contentsOf: fileURL) else { return nil }
        return try? JSONDecoder().decode(Rotation.self, from: data)
    }

    func save(_ rotation: Rotation) {
        guard let data = try? JSONEncoder().encode(rotation) else { return }
        try? data.write(to: fileURL, options: .atomic)
    }
}

/// Keeps the rotation in memory only. Used by tests and SwiftUI previews.
final class InMemoryRotationPersistence: RotationPersisting {
    private(set) var stored: Rotation?
    private(set) var saveCount = 0

    init(_ rotation: Rotation? = nil) {
        stored = rotation
    }

    func load() -> Rotation? { stored }

    func save(_ rotation: Rotation) {
        stored = rotation
        saveCount += 1
    }
}
