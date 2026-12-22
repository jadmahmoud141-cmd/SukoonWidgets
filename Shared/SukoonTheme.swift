import SwiftUI

// MARK: - Shared App Group Constants
enum SukoonConstants {
    /// غيّر المعرّف ده لنفس المعرّف اللي هتفعّله في Apple Developer / Xcode
    static let appGroupID = "group.com.sukoon.widgets"
    static let stateKey = "sukoon_shared_state_v1"
    static let customPhotoFilename = "sukoon_custom_photo.jpg"
}

// MARK: - Accent Palettes
enum SukoonAccent: String, CaseIterable, Codable, Identifiable {
    case silver
    case champagne
    case sage
    case slate
    case amber

    var id: String { rawValue }

    var color: Color {
        switch self {
        case .silver:    return Color(hex: 0xE4E4E7)
        case .champagne: return Color(hex: 0xD6B98C)
        case .sage:      return Color(hex: 0x94B49F)
        case .slate:     return Color(hex: 0x8FB1CC)
        case .amber:     return Color(hex: 0xD99A6C)
        }
    }

    var softBackground: Color {
        color.opacity(0.18)
    }

    func displayName(isArabic: Bool) -> String {
        switch self {
        case .silver:    return isArabic ? "فضي" : "Silver"
        case .champagne: return isArabic ? "ذهبي هادي" : "Champagne"
        case .sage:      return isArabic ? "أخضر مريمي" : "Sage"
        case .slate:     return isArabic ? "أزرق ضبابي" : "Slate"
        case .amber:     return isArabic ? "عنبري" : "Amber"
        }
    }
}

// MARK: - Widget Surface Styles
enum SukoonSurface: String, CaseIterable, Codable, Identifiable {
    case matte
    case glass
    case minimal

    var id: String { rawValue }

    func displayName(isArabic: Bool) -> String {
        switch self {
        case .matte:   return isArabic ? "مطفي" : "Matte"
        case .glass:   return isArabic ? "زجاجي" : "Glass"
        case .minimal: return isArabic ? "شفاف" : "Minimal"
        }
    }

    var cardFill: LinearGradient {
        switch self {
        case .matte:
            return LinearGradient(
                colors: [Color(hex: 0x18181B), Color(hex: 0x101013)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .glass:
            return LinearGradient(
                colors: [Color.white.opacity(0.10), Color.white.opacity(0.035)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .minimal:
            return LinearGradient(
                colors: [Color.black.opacity(0.92), Color.black.opacity(0.96)],
                startPoint: .top,
                endPoint: .bottom
            )
        }
    }

    var borderColor: Color {
        switch self {
        case .matte:   return Color.white.opacity(0.08)
        case .glass:   return Color.white.opacity(0.16)
        case .minimal: return Color.white.opacity(0.05)
        }
    }
}

// MARK: - Clock Style & Language
enum SukoonClockStyle: String, CaseIterable, Codable, Identifiable {
    case digital
    case flip
    case analog

    var id: String { rawValue }

    func displayName(isArabic: Bool) -> String {
        switch self {
        case .digital: return isArabic ? "رقمي" : "Digital"
        case .flip:    return isArabic ? "فليب" : "Flip"
        case .analog:  return isArabic ? "عقارب" : "Analog"
        }
    }
}

enum SukoonLanguage: String, CaseIterable, Codable, Identifiable {
    case ar
    case en

    var id: String { rawValue }
    var isArabic: Bool { self == .ar }
    var locale: Locale { Locale(identifier: isArabic ? "ar_EG" : "en_US") }
    var layoutDirection: LayoutDirection { isArabic ? .rightToLeft : .leftToRight }
    var displayName: String { isArabic ? "العربية" : "English" }
}

// MARK: - Curated Dark Art Backgrounds for Photo/Quote Widget
enum SukoonArtTheme: String, CaseIterable, Codable, Identifiable {
    case dune
    case crescent
    case mist
    case obsidian

    var id: String { rawValue }

    func displayName(isArabic: Bool) -> String {
        switch self {
        case .dune:     return isArabic ? "رمال" : "Dune"
        case .crescent: return isArabic ? "ليل" : "Crescent"
        case .mist:     return isArabic ? "ضباب" : "Mist"
        case .obsidian: return isArabic ? "أوبسيديان" : "Obsidian"
        }
    }

    var gradient: LinearGradient {
        switch self {
        case .dune:
            return LinearGradient(
                colors: [Color(hex: 0x161310), Color(hex: 0x2A221A), Color(hex: 0x0C0B09)],
                startPoint: .topTrailing,
                endPoint: .bottomLeading
            )
        case .crescent:
            return LinearGradient(
                colors: [Color(hex: 0x080C14), Color(hex: 0x162032), Color(hex: 0x06080D)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .mist:
            return LinearGradient(
                colors: [Color(hex: 0x0B100D), Color(hex: 0x1D2822), Color(hex: 0x080B09)],
                startPoint: .top,
                endPoint: .bottom
            )
        case .obsidian:
            return LinearGradient(
                colors: [Color(hex: 0x1C1C20), Color(hex: 0x09090B), Color(hex: 0x121215)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }
}

// MARK: - Color Hex Helper
extension Color {
    init(hex: UInt, alpha: Double = 1.0) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255.0,
            green: Double((hex >> 8) & 0xFF) / 255.0,
            blue: Double(hex & 0xFF) / 255.0,
            opacity: alpha
        )
    }

    static let sukoonBg = Color(hex: 0x070709)
    static let sukoonCard = Color(hex: 0x121215)
    static let sukoonTextPrimary = Color(hex: 0xF4F4F5)
    static let sukoonTextSecondary = Color(hex: 0xA1A1AA)
    static let sukoonTextMuted = Color(hex: 0x71717A)
}
