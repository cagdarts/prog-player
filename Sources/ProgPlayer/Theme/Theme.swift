import SwiftUI

extension Color {
    init(hex: UInt32) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}

enum Theme {
    static let red = Color(hex: 0xD51007)
    static let redDark = Color(hex: 0xA80C05)
    static let charcoal = Color(hex: 0x2B2B2B)
    static let charcoalDeep = Color(hex: 0x1C1C1C)
    static let paper = Color(hex: 0xF2F0ED)
    static let stripe = Color(hex: 0xF7F6F4)
    static let line = Color(hex: 0xDCD9D4)
    static let ink = Color(hex: 0x333330)
    static let muted = Color(hex: 0x8A867F)

    static func display(_ size: CGFloat) -> Font {
        .custom("Georgia", size: size).weight(.bold).italic()
    }

    static func ui(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight)
    }
}

extension Channel {
    var accent: Color { Color(hex: accentHex) }
}

struct GlossyButtonStyle: ButtonStyle {
    var prominent = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Theme.ui(11, weight: .bold))
            .foregroundStyle(prominent ? .white : Theme.ink)
            .padding(.horizontal, 13)
            .padding(.vertical, 5)
            .background(
                Capsule().fill(
                    LinearGradient(
                        colors: prominent
                            ? [Color(hex: 0xFF6B5F), Theme.red, Theme.redDark]
                            : [Color(hex: 0xFDFDFC), Color(hex: 0xDEDBD5), Color(hex: 0xBAB6AE)],
                        startPoint: .top, endPoint: .bottom
                    )
                )
            )
            .overlay(
                Capsule().strokeBorder(
                    prominent ? Color(hex: 0x7D0A04) : Color(hex: 0x55524D),
                    lineWidth: 1)
            )
            .opacity(configuration.isPressed ? 0.75 : 1)
            .shadow(color: .black.opacity(0.35), radius: 1, y: 1)
    }
}
