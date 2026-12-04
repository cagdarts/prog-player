# Prog Player

> *Remember when the music player was a little red-and-charcoal box in the
> corner of your screen? Scrobbles ticking over, a ♥ button for the songs
> that got you, and a list of everything you'd just heard. This is that
> box, rebuilt for three stations that only play prog.*

**Prog Player** is a small, native macOS player for
[Prog Radio](https://progradio.com):
three commercial-free progressive rock channels, with live now-playing
metadata. It's dressed in the glossy look of the mid-2000s scrobbler-era
desktop radio.

![Prog Player — now playing on The Crimson Hall](docs/images/screenshot.png)

Plug in your headphones, pick a hall, and let the 23-minute suites play.

## The dial

| Channel | Mood | Radio.co station |
|---|---|---|
| **The Crimson Hall** | Mellotrons, odd meters, the classics | `s1e0b382a0` |
| **The Wizard's Forest** | Folk-prog, flutes, pastoral reveries | `s95a101d27` |
| **The Dragon's Tower** | Heavier, darker, longer | `s141f9a810` |

AAC 320 kbps streams. Now-playing info and the history list come from the
public Radio.co status API, polled every 20 seconds.

## What's on the deck

- **Play / Pause.** Resuming always rejoins the live broadcast, so you
  never hear stale buffer from twenty minutes ago.
- **♥ Love.** Tag the track playing now, or any row in *Recently played*.
  Loved tracks go in the **♥ Loved** tab with the channel they came from,
  and they're kept between launches.
- **Volume**, the **ON AIR** equalizer, a **LIVE** badge, and media-key /
  Now Playing support from the menu bar.

There's no skip, ban, or seek. It's radio: the DJ picks the next song,
same as it always was. Your loved list is a record of what caught your
ear, not a jukebox.

## Download

**[Download Prog Player for Mac](https://github.com/cagdarts/prog-player/releases/latest/download/ProgPlayer.zip)**
(requires **macOS 14+**).
It's universal (Apple silicon and Intel), signed with a Developer ID, and
notarized by Apple. Unzip it, drag **ProgPlayer.app** into Applications,
and double-click to open. All versions are on the
[Releases](https://github.com/cagdarts/prog-player/releases) page.

## Build from source

Requires **macOS 14+** and Swift 6 (Xcode Command Line Tools are enough;
you don't need Xcode).

```bash
git clone https://github.com/cagdarts/prog-player.git
cd prog-player
./scripts/make-app.sh              # builds build/ProgPlayer.app (universal)
cp -R build/ProgPlayer.app /Applications/
```

A local build is ad-hoc signed, so the first time you open it, right-click
the app and choose **Open**. To make a notarizable build, set
`SIGN_IDENTITY="Developer ID Application: …"` before running the script.

## Hack on it

```bash
swift run ProgPlayer  # run from source
swift test            # unit tests (swift-testing)
```

- `State/RadioStore.swift` is the single source of truth.
- `Services/` holds the Radio.co client, the AVPlayer wrapper, Now Playing,
  and loved-track persistence.
- `Views/` is the UI from top to bottom. All colors live in
  `Theme/Theme.swift`.

Pull requests are welcome. Some ideas: a menu-bar mini player, scrobbling
loved tracks to your Last.fm account, an "open in your streaming app"
link for loved tracks, or a fourth channel if the station ever adds one.

## Privacy

Prog Player collects nothing: there are no accounts, analytics, or tracking.
Loved tracks are stored only on your Mac. The app connects only to the
station's Radio.co servers to stream audio and fetch now-playing info. See
the [privacy policy](PRIVACY.md).

## Disclaimer

Prog Player is an **unofficial**, fan-made client. It is not affiliated with,
endorsed by, or sponsored by Prog Radio / progradio.com, Radio.co, or
Last.fm. "Prog Radio" and "Last.fm" are the property of their respective
owners. The visual style is an homage to the old Last.fm player and uses
none of its logos or assets.

The app only plays the public stream URLs and status API that the
station publishes for external players. It does not re-host, record, or
redistribute any audio. All music, artwork, and metadata belong to their
rights holders. If you run the station and want something changed,
please open an issue.

## License

[MIT](LICENSE)
