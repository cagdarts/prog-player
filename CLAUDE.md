# Prog Player (macOS)

**Prog Player** — unofficial native macOS player for progradio.com (Prog Radio — three progressive-rock channels), with live now-playing metadata, styled after the classic mid-2000s Last.fm player. Design mockup approved 2026-07-07; implementation plans: `docs/superpowers/plans/2026-07-07-progradio-macos-app.md` (original app) and `docs/superpowers/plans/2026-07-07-loved-tracks-tab.md` (♥ Loved tab + persistence).

## Build: Swift Package Manager only

Everything is Swift Package Manager:

```bash
swift build                # compile
swift test                 # unit tests (swift-testing, not XCTest)
swift run ProgPlayer       # run the app from source
./scripts/make-app.sh      # bundle universal build/ProgPlayer.app (ad-hoc; SIGN_IDENTITY=… for Developer ID + hardened runtime)
```

Never call `xcodebuild`, never create an `.xcodeproj` — the README promises the app builds with Command Line Tools alone, so the build must not depend on Xcode.

CLT toolchains do NOT bundle the `Testing` module (verified 2026-07-07: clean build fails with "no such module 'Testing'"). The external `swift-testing` package dependency in Package.swift (pinned `exact: "0.99.0"`, Package.resolved tracked) is therefore **required** for CLT-only builds — do not remove it as "redundant", even if it builds fine with Xcode installed. XCTest is equally unavailable on CLT.

## Architecture

- SPM executable target `ProgPlayer` (SwiftUI, `@main` in `Sources/ProgPlayer/ProgPlayerApp.swift`), platform floor macOS 14 (needed by `@Observable`).
- `State/RadioStore.swift` — single `@MainActor @Observable` source of truth: selected channel, fetched status, play state, loved tracks, volume. Polls metadata every 20s via an injected `StatusFetching` client.
- `Services/RadioCoClient.swift` — fetches Radio.co status JSON. `Services/AudioPlayer.swift` — `AVPlayer` wrapper behind `AudioPlaying` (resume rejoins the live edge by replacing the player item). `Services/NowPlayingCenter.swift` — `MPNowPlayingInfoCenter` + media keys.
- `Services/LovedTracksStore.swift` — `LovedTracksPersisting` + `UserDefaultsLovedTracksStore`, backing `RadioStore.lovedTracks` (JSON blob under `com.cagdas.progradio.lovedTracks`; the bundle ID stays `com.cagdas.progradio` after the rename to Prog Player so existing loved tracks survive — do not change either), loaded at init and saved on every toggle. `Views/LovedView.swift` renders the 4th tab; `ContentView`'s `showingLoved` flag swaps it in for the deck/history pair without touching playback or polling.
- Views (`Views/`) reproduce the approved mockup top-to-bottom: HeaderView (wordmark + ON AIR equalizer), ChannelTabsView, DeckView (artwork/progress/controls), HistoryListView, StatusBarView.
- App icon: `Resources/AppIcon-1024.png` (source master) + `Resources/AppIcon.icns` (compiled), built by `scripts/generate-icon.swift` (CoreGraphics/AppKit — a red Georgia-italic "P" on the same charcoal gradient as `HeaderView`, same monogram-tile visual language as the channel tiles). `make-app.sh` copies the `.icns` into `Contents/Resources` and sets `CFBundleIconFile`. Regenerate with `swift scripts/generate-icon.swift Resources/AppIcon-1024.png && ./scripts/build-icns.sh` — do not hand-edit the PNG/icns.
- Tests inject fakes (`FakeClient`, `FakePlayer`); network is stubbed with `URLProtocol`. UI is verified by running the app, not unit-tested.

## Data sources (verified live 2026-07-07, no auth)

| Channel | Stream (AAC 320) | Station ID |
|---|---|---|
| The Crimson Hall | https://s4.radio.co/s1e0b382a0/listen | s1e0b382a0 |
| The Wizard's Forest | https://streamer.radio.co/s95a101d27/listen | s95a101d27 |
| The Dragon's Tower | https://s4.radio.co/s141f9a810/listen | s141f9a810 |

- Metadata: `GET https://public.radio.co/stations/{stationID}/status` → `current_track` (`title` as `"Artist - Title"`, `start_time` ISO8601, `artwork_url_large`) + `history[]` (titles only; entry 0 repeats the current track — filter it out of the history list).
- Split artist/title on the **first** `" - "` only (`ParsedTrack`); titles legitimately contain further dashes.
- These are third-party URLs the station publishes for external players; if a fetch 404s, re-check `progradio.com/listen` for updated links rather than guessing.

## Design rules (from approved mockup)

- Old-school Last.fm look: charcoal `#2B2B2B`/`#1C1C1C` deck, signature red `#D51007`, paper `#F2F0ED` history with `#F7F6F4` stripes. Channel accents: crimson `#C8102E`, forest `#3F7A35`, tower `#6A4FA3`. All tokens live in `Theme/Theme.swift` — never hardcode new colors in views.
- Naming: the app is **Prog Player** (renamed from "Prog Radio" to avoid implying it is the station's official app). "Prog Radio" appears only when referring to the station itself; keep the README's unofficial/not-affiliated disclaimer.
- Type: Georgia bold-italic for display (wordmark, track title, monograms), small system UI text (9–13pt). Glossy capsule buttons via `GlossyButtonStyle`.
- **Native window chrome only** — user decision: no custom titlebar or traffic lights. The scene is a single `Window` (NOT `WindowGroup`) on purpose: Cmd+N must never spawn a second store/player/media-key registration — do not "fix" it back.
- Live radio reality: no skip/ban/seek, and no on-demand replay of a loved track. Controls are Play/Pause, Love (persisted across launches via `LovedTracksStore`, browsable in the ♥ Loved tab), Volume. Progress bar is decorative (fake 8-min denominator) with a LIVE badge.

## Gotchas

- SPM executables launch as background processes: `AppDelegate` must call `NSApp.setActivationPolicy(.regular)` or no window appears.
- Media-key / Now Playing routing is unreliable for bare `swift run` binaries — verify those features from the bundled `build/ProgPlayer.app`.
- After a long pause, `AVPlayer.play()` resumes a stale buffer; always rejoin the live edge (see `AudioPlayer.resume()`).
