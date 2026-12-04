import SwiftUI

struct HistoryListView: View {
    let store: RadioStore

    /// History minus the current track (API repeats it at index 0).
    private var rows: [(index: Int, parsed: ParsedTrack, raw: String)] {
        guard let status = store.status else { return [] }
        return status.history
            .filter { $0.title != status.currentTrack.title }
            .prefix(8)
            .enumerated()
            .map { ($0.offset, ParsedTrack(radioCoTitle: $0.element.title), $0.element.title) }
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("RECENTLY PLAYED")
                    .font(Theme.ui(11, weight: .bold))
                    .kerning(1.4)
                    .foregroundStyle(Theme.muted)
                Spacer()
                Text("public.radio.co/stations/\(store.channel.stationID)/status")
                    .font(Theme.ui(10))
                    .foregroundStyle(Color(hex: 0xB0ABA2))
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 10)
            Divider().overlay(Theme.line)

            ForEach(rows, id: \.index) { row in
                HStack(spacing: 11) {
                    Button {
                        store.toggleLove(title: row.raw)
                    } label: {
                        Image(systemName: store.isLoved(row.raw) ? "heart.fill" : "heart")
                            .font(.system(size: 11))
                            .foregroundStyle(
                                store.isLoved(row.raw) ? Theme.red : Color(hex: 0xCFCBC4))
                    }
                    .buttonStyle(.plain)

                    Text(String(row.parsed.artist?.prefix(1) ?? "♪"))
                        .font(Theme.display(13))
                        .foregroundStyle(.white.opacity(0.92))
                        .frame(width: 30, height: 30)
                        .background(store.channel.accent)
                        .clipShape(RoundedRectangle(cornerRadius: 2))

                    (Text(row.parsed.artist ?? "").fontWeight(.bold)
                        + Text(row.parsed.artist == nil ? "" : " — ")
                        + Text(row.parsed.title).foregroundStyle(Color(hex: 0x55524C)))
                        .font(Theme.ui(12))
                        .foregroundStyle(Theme.ink)
                        .lineLimit(1)

                    Spacer()
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 7)
                .background(row.index.isMultiple(of: 2) ? Theme.stripe : .white)
            }

            if rows.isEmpty {
                Text(store.lastError ?? "Fetching recent tracks…")
                    .font(Theme.ui(12))
                    .foregroundStyle(Theme.muted)
                    .padding(.vertical, 24)
            }
        }
        .background(Theme.paper)
    }
}
