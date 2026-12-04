import SwiftUI

struct ChannelTabsView: View {
    let store: RadioStore
    @Binding var showingLoved: Bool

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                ForEach(Channel.all) { channel in
                    let selected = !showingLoved && channel == store.channel
                    Button {
                        showingLoved = false
                        store.select(channel)
                    } label: {
                        HStack(spacing: 7) {
                            Circle()
                                .fill(channel.accent)
                                .frame(width: 8, height: 8)
                                .shadow(color: channel.accent, radius: selected ? 2 : 0)
                            Text(channel.name)
                                .font(Theme.ui(11, weight: .bold))
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 9)
                        .foregroundStyle(selected ? .white : Color(hex: 0xB3AEA6))
                        .background(selected ? Theme.red : .clear)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    Divider().frame(height: 30).overlay(Color(hex: 0x191919))
                }
                Spacer()
                Divider().frame(height: 30).overlay(Color(hex: 0x191919))
                Button {
                    showingLoved = true
                } label: {
                    HStack(spacing: 7) {
                        Text("♥")
                            .font(.system(size: 12))
                            .foregroundStyle(showingLoved ? .white : Color(hex: 0xFF6157))
                        Text("Loved")
                            .font(Theme.ui(11, weight: .bold))
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 9)
                    .foregroundStyle(showingLoved ? .white : Color(hex: 0xB3AEA6))
                    .background(showingLoved ? Theme.red : .clear)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .background(Color(hex: 0x232323))
            Rectangle().fill(Theme.red).frame(height: 3)
        }
    }
}
