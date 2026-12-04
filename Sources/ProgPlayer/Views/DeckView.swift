import SwiftUI

struct DeckView: View {
    @Bindable var store: RadioStore

    private var parsed: ParsedTrack? {
        store.status.map { ParsedTrack(radioCoTitle: $0.currentTrack.title) }
    }

    var body: some View {
        HStack(alignment: .top, spacing: 18) {
            artwork
            VStack(alignment: .leading, spacing: 0) {
                (Text("NOW PLAYING ON ")
                    .foregroundStyle(Color(hex: 0x8D8880))
                    + Text(store.channel.name.uppercased())
                    .foregroundStyle(store.channel.accent))
                    .font(Theme.ui(9, weight: .bold))
                    .kerning(1.4)

                Text(parsed?.title ?? (store.lastError ?? "Tuning in…"))
                    .font(Theme.display(23))
                    .foregroundStyle(Color(hex: 0xFDFCF9))
                    .lineLimit(2)
                    .padding(.top, 5)

                Text(parsed?.artist ?? " ")
                    .font(Theme.ui(13, weight: .bold))
                    .foregroundStyle(Color(hex: 0xD8D3CA))
                    .padding(.top, 2)

                Spacer(minLength: 14)
                progress
                controls
            }
        }
        .padding(18)
        .background(
            LinearGradient(
                colors: [Color(hex: 0x323232), Theme.charcoalDeep],
                startPoint: .top, endPoint: .bottom)
        )
    }

    private var artwork: some View {
        ZStack {
            LinearGradient(
                colors: [store.channel.accent.opacity(0.9), Theme.charcoalDeep],
                startPoint: .topLeading, endPoint: .bottomTrailing)
            Text(store.channel.monogram)
                .font(Theme.display(44))
                .foregroundStyle(.white.opacity(0.85))
            if let url = store.status?.currentTrack.artworkURLLarge {
                AsyncImage(url: url) { image in
                    image.resizable().aspectRatio(contentMode: .fill)
                } placeholder: {
                    Color.clear
                }
            }
            // Web-2.0 gloss.
            LinearGradient(
                colors: [.white.opacity(0.30), .white.opacity(0.04), .clear],
                startPoint: .top, endPoint: .center)
        }
        .frame(width: 134, height: 134)
        .clipShape(RoundedRectangle(cornerRadius: 3))
        .overlay(RoundedRectangle(cornerRadius: 3).strokeBorder(.black.opacity(0.6)))
        .shadow(color: .black.opacity(0.55), radius: 5, y: 3)
    }

    private var progress: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            VStack(spacing: 5) {
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(Color(hex: 0x141414))
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [Theme.red, Theme.redDark],
                                    startPoint: .top, endPoint: .bottom)
                            )
                            .frame(width: geo.size.width * fillFraction(at: context.date))
                    }
                }
                .frame(height: 9)
                HStack {
                    Text(elapsedString(at: context.date))
                        .monospacedDigit()
                    Spacer()
                    Text("● LIVE")
                        .foregroundStyle(Color(hex: 0xFF6157))
                        .kerning(1.0)
                        .fontWeight(.bold)
                }
                .font(Theme.ui(10))
                .foregroundStyle(Color(hex: 0x8D8880))
            }
        }
    }

    /// Fake total of 8 minutes: live radio publishes no duration.
    private func fillFraction(at date: Date) -> CGFloat {
        guard let start = store.status?.currentTrack.startTime else { return 0 }
        return min(0.97, max(0, date.timeIntervalSince(start) / 480))
    }

    private func elapsedString(at date: Date) -> String {
        guard let start = store.status?.currentTrack.startTime else { return "0:00" }
        let s = max(0, Int(date.timeIntervalSince(start)))
        return "\(s / 60):" + String(format: "%02d", s % 60)
    }

    private var controls: some View {
        HStack(spacing: 8) {
            Button(store.isPlaying ? "❚❚ Pause" : "▶ Play") {
                store.togglePlay()
            }
            .buttonStyle(GlossyButtonStyle(prominent: true))

            if let title = store.status?.currentTrack.title {
                let loved = store.isLoved(title)
                Button(loved ? "♥ Loved" : "♥ Love") {
                    store.toggleLove(title: title, artworkURL: store.status?.currentTrack.artworkURLLarge)
                }
                .buttonStyle(GlossyButtonStyle())
            }

            Spacer()
            HStack(spacing: 6) {
                Image(systemName: "speaker.wave.2.fill")
                    .font(.system(size: 10))
                    .foregroundStyle(Color(hex: 0x8D8880))
                Slider(value: $store.volume, in: 0...1)
                    .controlSize(.mini)
                    .frame(width: 90)
            }
        }
        .padding(.top, 12)
    }
}
