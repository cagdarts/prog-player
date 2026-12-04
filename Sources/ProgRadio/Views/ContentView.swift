import SwiftUI

struct ContentView: View {
    @State private var store = RadioStore()
    @State private var nowPlaying = NowPlayingCenter()
    @State private var showingLoved = false

    var body: some View {
        VStack(spacing: 0) {
            HeaderView(isPlaying: store.isPlaying)
            ChannelTabsView(store: store, showingLoved: $showingLoved)
            if showingLoved {
                LovedView(store: store)
            } else {
                DeckView(store: store)
                HistoryListView(store: store)
            }
            StatusBarView(store: store)
        }
        .frame(width: 700)
        .fixedSize(horizontal: false, vertical: true)
        .task {
            nowPlaying.attach(to: store)
            store.startPolling()
        }
        .onChange(of: store.status) {
            Task { await nowPlaying.update(from: store) }
        }
        .onChange(of: store.isPlaying) {
            Task { await nowPlaying.update(from: store) }
        }
    }
}
