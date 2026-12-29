import SwiftUI
import UIKit

/// Thema-voorkeur van de gebruiker (Gids Papier vs. Teletekst Nacht).
enum VPROAppearanceMode: String, CaseIterable, Identifiable {
    case paper = "Gids Papier"
    case teletekst = "Teletekst Nacht"
    case system = "Volg iPhone"

    var id: String { rawValue }

    var colorScheme: ColorScheme? {
        switch self {
        case .paper: return .light
        case .teletekst: return .dark
        case .system: return nil
        }
    }
}

/// Het authentieke VPRO 80s/90s-zeefdrukkleurenpalet, gekoppeld aan Assets.xcassets.
enum VPROColor {
    static let paper = Color("VPROPaper")
    static let card = Color("VPROCard")
    static let ink = Color("VPROInk")
    static let red = Color("VPRORed")
    static let blue = Color("VPROBlue")
    static let yellow = Color("VPROYellow")
    static let teal = Color("VPROTeal")
    static let magenta = Color("VPROMagenta")
    static let orange = Color("VPROOrange")

    /// Vaste Teletekst-zwart voor de retro CRT-balk bovenin.
    static let teletekstBlack = Color(hex: "#141418")
    static let teletekstYellow = Color(hex: "#FFE135")
    static let teletekstCyan = Color(hex: "#32E6D2")
    static let creamInk = Color(hex: "#FCF9F0")
    static let darkInk = Color(hex: "#141414")

    /// Testbeeld-kleurenreeks (klassieke Nederlandse omroepbalk).
    static let testCardStrip: [Color] = [
        red, blue, yellow, teal, magenta, orange
    ]

    /// Bepaalt of donkere of lichte inkt het best leesbaar is op een gegeven hex-achtergrond.
    static func contrastingInk(forHex hex: String) -> Color {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        guard cleaned.count == 6, let value = UInt64(cleaned, radix: 16) else {
            return darkInk
        }
        let r = Double((value >> 16) & 0xFF) / 255.0
        let g = Double((value >> 8) & 0xFF) / 255.0
        let b = Double(value & 0xFF) / 255.0
        let luminance = 0.299 * r + 0.587 * g + 0.114 * b
        return luminance > 0.58 ? darkInk : creamInk
    }
}

extension Color {
    /// Maakt een SwiftUI `Color` van een hex-string zoals "#E52D27".
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&int)
        let r, g, b: Double
        if cleaned.count == 6 {
            r = Double((int >> 16) & 0xFF) / 255.0
            g = Double((int >> 8) & 0xFF) / 255.0
            b = Double(int & 0xFF) / 255.0
        } else {
            r = 0.90; g = 0.18; b = 0.15
        }
        self.init(.sRGB, red: r, green: g, blue: b, opacity: 1.0)
    }
}

/// VPRO Gids-typografie: krachtige condensed headlines + Teletekst-monospace voor tijden & codes.
enum VPROFont {
    static func masthead(_ size: CGFloat = 28) -> Font {
        .system(size: size, weight: .black, design: .default).width(.condensed)
    }

    static func headline(_ size: CGFloat = 18) -> Font {
        .system(size: size, weight: .heavy, design: .default).width(.condensed)
    }

    static func mono(_ size: CGFloat = 12, weight: Font.Weight = .bold) -> Font {
        .system(size: size, weight: weight, design: .monospaced)
    }

    static func body(_ size: CGFloat = 15, weight: Font.Weight = .medium) -> Font {
        .system(size: size, weight: weight, design: .default)
    }
}

/// Harde VPRO-zeefdrukkaart: dikke zwarte inktlijn + harde offset-schaduw (geen wazige blur).
struct VPROCardModifier: ViewModifier {
    var fill: Color = VPROColor.card
    var borderWidth: CGFloat = 2.2
    var shadowOffset: CGFloat = 4
    var cornerRadius: CGFloat = 4

    func body(content: Content) -> some View {
        content
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(VPROColor.ink)
                        .offset(x: shadowOffset, y: shadowOffset)
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(fill)
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .strokeBorder(VPROColor.ink, lineWidth: borderWidth)
                }
            )
    }
}

extension View {
    func vproCard(
        fill: Color = VPROColor.card,
        borderWidth: CGFloat = 2.2,
        shadowOffset: CGFloat = 4,
        cornerRadius: CGFloat = 4
    ) -> some View {
        modifier(
            VPROCardModifier(
                fill: fill,
                borderWidth: borderWidth,
                shadowOffset: shadowOffset,
                cornerRadius: cornerRadius
            )
        )
    }
}

/// Tastbare iPhone-haptics bij tikken op stempels, afvinken en filterkanalen.
enum VPROHaptics {
    static func tap() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    static func stamp() {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }

    static func success() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }
}
