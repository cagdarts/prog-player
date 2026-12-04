# Prog Player Privacy Policy

*Last updated: 4 December 2026*

Prog Player is a free, open-source macOS app for listening to Prog Radio.
In short, **the app doesn't collect, track, or share any personal or
listening data.** The developer never receives information about you or
what you listen to.

## What the app doesn't do

- No accounts, sign-ups, or logins.
- No analytics, telemetry, crash reporting, advertising, or tracking of any kind.
- No listening history is sent anywhere, and nothing is sent to the developer.
- No third-party SDKs. You can check the [source code](https://github.com/cagdarts/prog-player) yourself.

## What stays on your Mac

When you ♥ a track, Prog Player saves it locally so it appears in the
♥ Loved tab next time you open the app. Each entry holds the artist and
title, the channel, the artwork link, and the time you loved it. It's stored in
the app's preferences on your Mac (`com.cagdas.progradio`) and never leaves
your device. Un-loving a track removes it, and deleting the app's preferences
removes all of them.

macOS also shows the current track in Control Center and on media keys
(Now Playing). That information is handled locally by macOS.

## Network connections

To play radio, the app connects directly to the station's broadcast
provider, [Radio.co](https://radio.co):

- **Audio streams** from `s4.radio.co` and `streamer.radio.co`.
- **Now-playing info** (current track and recently played list) from
  `public.radio.co`, checked about every 20 seconds while the app is open.
- **Album artwork** from the image links in that now-playing info.

As with any internet radio player, those servers receive standard
connection information such as your IP address and the request itself.
Prog Player adds no identifiers, cookies, or personal data to these
requests. How Radio.co handles that information is covered by
[Radio.co's privacy policy](https://www.radio.co/legal/privacy).

Prog Player is unofficial and isn't affiliated with Prog Radio or Radio.co.

## Children

The app collects no personal data from anyone, including children.

## Changes

If this policy changes, the updated version will be published in this file,
and its history is in the repository's commit log.

## Contact

Questions? Please [open an issue](https://github.com/cagdarts/prog-player/issues).
