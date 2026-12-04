import SwiftUI

struct StatusBarView: View {
    let store: RadioStore

    var body: some View {
        HStack(spacing: 14) {
            HStack(spacing: 5) {
                Circle()
                    .fill(store.lastError == nil ? Color(hex: 0x4CBF39) : Color(hex: 0xD9A023))
                    .frame(width: 7, height: 7)
                Text(store.lastError == nil ? "Connected" : "Reconnecting…")
            }
            Text("\(store.channel.name) · station \(store.channel.stationID)")
            Spacer()
            Text("AAC · 320 kbps · via radio.co")
                .monospacedDigit()
        }
        .font(Theme.ui(10))
        .foregroundStyle(Color(hex: 0x6B675F))
        .padding(.horizontal, 18)
        .padding(.vertical, 6)
        .background(
            LinearGradient(
                colors: [Color(hex: 0xE8E6E2), Color(hex: 0xD3D0CA)],
                startPoint: .top, endPoint: .bottom)
        )
    }
}
