import SwiftUI

/// Dunkles, einheitliches Farbsystem. Hex-basiert, fix — überschreibt das System-Theme bewusst.
enum AppColors {
    // Hintergründe
    static let background = Color(hex: 0x0B0E13)        // App-Hintergrund (fast schwarz, leicht bläulich)
    static let surface = Color(hex: 0x161A22)           // Karten
    static let surfaceElevated = Color(hex: 0x1E232D)   // Hervorgehobene Karten / Sheets
    static let cardBackground = surface                 // Legacy-Alias

    // Akzent
    static let accent = Color(hex: 0xFF5A1F)            // kräftiges Orange — energisch
    static let accentSoft = Color(hex: 0xFF8A4C)        // weicher Akzent
    static let gymboGradientStart = Color(hex: 0xFF5A1F)
    static let gymboGradientEnd = Color(hex: 0xFF2E63)

    // Text
    static let textPrimary = Color(hex: 0xF5F7FA)
    static let textSecondary = Color(hex: 0x9AA3B2)
    static let textTertiary = Color(hex: 0x6B7280)

    // Trennlinien
    static let divider = Color(hex: 0x232A36)

    // Status
    static let success = Color(hex: 0x22C55E)
    static let warning = Color(hex: 0xF59E0B)
    static let danger = Color(hex: 0xEF4444)
    static let info = Color(hex: 0x3B82F6)
}

extension Color {
    init(hex: UInt32, opacity: Double = 1.0) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: opacity)
    }
}
