import SwiftUI

struct HeaderView: View {
    let isPlaying: Bool

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            (Text("prog").foregroundStyle(Color(hex: 0xF5F3EF))
                + Text("player").foregroundStyle(Theme.red))
                .font(Theme.display(21))
            Text("COMMERCIAL-FREE PROGRESSIVE ROCK · 24/7")
                .font(Theme.ui(9))
                .kerning(1.1)
                .foregroundStyle(Color(hex: 0x9B968D))
            Spacer()
            HStack(spacing: 7) {
                EqualizerView(isAnimating: isPlaying)
                Text("ON AIR")
                    .font(Theme.ui(9, weight: .bold))
                    .kerning(1.6)
                    .foregroundStyle(isPlaying ? Color(hex: 0xFF6157) : Color(hex: 0x6F6A63))
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 13)
        .background(
            LinearGradient(
                colors: [Color(hex: 0x3A3A3A), Theme.charcoal, Color(hex: 0x232323)],
                startPoint: .top, endPoint: .bottom)
        )
    }
}

struct EqualizerView: View {
    let isAnimating: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let heights: [CGFloat] = [0.6, 1.0, 0.45, 0.8]

    var body: some View {
        TimelineView(.animation(minimumInterval: 0.12, paused: !isAnimating || reduceMotion)) { context in
            let t = context.date.timeIntervalSinceReferenceDate
            HStack(alignment: .bottom, spacing: 2) {
                ForEach(0..<4, id: \.self) { i in
                    let animating: Bool = isAnimating && !reduceMotion
                    let wave: Double = sin(t * 6.0 + Double(i) * 1.7)
                    let phase: Double = animating ? (wave + 1.0) / 2.0 : 0.2
                    let scale: Double = 0.35 + 0.65 * phase
                    let barHeight: CGFloat = max(2, 12 * heights[i] * CGFloat(scale))
                    RoundedRectangle(cornerRadius: 1)
                        .fill(Theme.red)
                        .frame(width: 3, height: barHeight)
                }
            }
            .frame(height: 12, alignment: .bottom)
        }
        .accessibilityHidden(true)
    }
}
