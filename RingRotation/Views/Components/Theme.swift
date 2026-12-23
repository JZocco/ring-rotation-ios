import SwiftUI

/// Colours and fonts shared by every screen.
enum Theme {
    /// Deep blue used for the "Ringing now" card.
    static let hero = Color(red: 11 / 255, green: 79 / 255, blue: 138 / 255)
    /// Red used for breaks and destructive actions.
    static let alert = Color(red: 193 / 255, green: 18 / 255, blue: 31 / 255)

    static func display(_ size: CGFloat) -> Font {
        .system(size: size, weight: .bold, design: .serif)
    }
}
