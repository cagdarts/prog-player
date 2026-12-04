import SwiftUI

struct LovedView: View {
    let store: RadioStore

    var body: some View {
        VStack(spacing: 0) {
            header
            list
        }
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 18) {
            ZStack {
                LinearGradient(
                    colors: [Color(hex: 0x4A4A4A), Theme.charcoalDeep],
                    startPoint: .topLeading, endPoint: .bottomTrailing)
                Text("♥")
                    .font(Theme.display(44))
                    .foregroundStyle(Color(hex: 0xFF6157))
                LinearGradient(
                    colors: [.white.opacity(0.30), .white.opacity(0.04), .clear],
                    startPoint: .top, endPoint: .center)
            }
            .frame(width: 134, height: 134)
            .clipShape(RoundedRectangle(cornerRadius: 3))
            .overlay(RoundedRectangle(cornerRadius: 3).strokeBorder(.black.opacity(0.6)))
            .shadow(color: .black.opacity(0.55), radius: 5, y: 3)

            VStack(alignment: .leading, spacing: 0) {
                Text("YOUR COLLECTION")
                    .font(Theme.ui(9, weight: .bold))
                    .kerning(1.4)
                    .foregroundStyle(Color(hex: 0x8D8880))

                Text("Loved Tracks")
                    .font(Theme.display(23))
                    .foregroundStyle(Color(hex: 0xFDFCF9))
                    .padding(.top, 5)

                Text(subtitle)
                    .font(Theme.ui(13, weight: .bold))
                    .foregroundStyle(Color(hex: 0xD8D3CA))
                    .padding(.top, 2)

                Text("Radio plays live, so there's no replay button here — this is just what "
                    + "you tagged with ♥ while it was on, kept together across all three channels.")
                    .font(Theme.ui(11))
                    .foregroundStyle(Color(hex: 0x8D8880))
                    .padding(.top, 8)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(18)
        .background(
            LinearGradient(
                colors: [Color(hex: 0x323232), Theme.charcoalDeep],
                startPoint: .top, endPoint: .bottom)
        )
    }

    private var subtitle: String {
        switch store.lovedTracks.count {
        case 0: return "Nothing saved yet."
        case 1: return "1 song saved so far."
        default: return "\(store.lovedTracks.count) songs saved so far."
        }
    }

    private var list: some View {
        VStack(spacing: 0) {
            HStack {
                Text("SAVED FROM ALL CHANNELS")
                    .font(Theme.ui(11, weight: .bold))
                    .kerning(1.4)
                    .foregroundStyle(Theme.muted)
                Spacer()
                Text("tap ♥ to remove")
                    .font(Theme.ui(10))
                    .foregroundStyle(Color(hex: 0xB0ABA2))
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 10)
            Divider().overlay(Theme.line)

            ForEach(Array(store.lovedTracks.enumerated()), id: \.element.id) { index, track in
                row(for: track, striped: index.isMultiple(of: 2))
            }

            if store.lovedTracks.isEmpty {
                Text("No loved tracks yet — tap ♥ Love while a song is playing to save it here.")
                    .font(Theme.ui(12))
                    .foregroundStyle(Theme.muted)
                    .padding(.vertical, 24)
            }
        }
        .background(Theme.paper)
    }

    private func row(for track: LovedTrack, striped: Bool) -> some View {
        let originChannel = Channel.all.first { $0.id == track.channelID }
        let accent = originChannel?.accent ?? Theme.muted
        let channelName = originChannel?.name.replacingOccurrences(of: "The ", with: "") ?? "Unknown"

        return HStack(spacing: 11) {
            Button {
                store.toggleLove(title: track.id)
            } label: {
                Image(systemName: "heart.fill")
                    .font(.system(size: 11))
                    .foregroundStyle(Theme.red)
            }
            .buttonStyle(.plain)

            Text(String(track.artist?.prefix(1) ?? "♪"))
                .font(Theme.display(13))
                .foregroundStyle(.white.opacity(0.92))
                .frame(width: 30, height: 30)
                .background(accent)
                .clipShape(RoundedRectangle(cornerRadius: 2))

            (Text(track.artist ?? "").fontWeight(.bold)
                + Text(track.artist == nil ? "" : " — ")
                + Text(track.title).foregroundStyle(Color(hex: 0x55524C)))
                .font(Theme.ui(12))
                .foregroundStyle(Theme.ink)
                .lineLimit(1)

            Spacer()

            HStack(spacing: 5) {
                Circle().fill(accent).frame(width: 6, height: 6)
                Text(channelName)
            }
            .font(Theme.ui(9, weight: .bold))
            .kerning(0.5)
            .textCase(.uppercase)
            .foregroundStyle(accent)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .overlay(Capsule().strokeBorder(accent, lineWidth: 1))
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 7)
        .background(striped ? Theme.stripe : .white)
    }
}
