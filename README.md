# Podvidious

An audio-only, podcast-style client for [Invidious](https://invidious.io/), for Android. It downloads the audio first and then plays it: there is no streaming and no video.

Version 1.0.0.

## You need your own Invidious instance

Podvidious browses content through the Invidious API. **Almost no public instance leaves that API open**, so in practice you need to run your own, or use one that allows API access. The app checks this on first start and will not accept an instance whose search is closed.

- Plain HTTP works on a local network. Use HTTPS if the instance is reachable from the internet.
- Away from home you need a way to reach it, such as a VPN.
- Audio is downloaded **directly from YouTube** by [yt-dlp](https://github.com/yt-dlp/yt-dlp) running on the phone, not through your instance. YouTube sees your IP address, and may refuse some VPN addresses.

## Features

**Without an account**
- Popular videos and search.
- Visit any channel.
- A play queue.

**With an account on your instance**
- New videos from your subscriptions, instead of the popular list.
- Your channels and playlists. Subscribe and unsubscribe.
- Save the queue as a private playlist, play or queue a whole playlist, and delete playlists.

**Listening**
- The queue can be reordered, moves on by itself, and downloads the current and the next item in the background.
- Background playback with notification and headset controls.
- Audio quality (high, medium, low) and original or levelled volume.
- Audio is kept only for what is in the queue.

**Also**
- Live streams, premieres and members-only videos are detected and explained instead of failing.
- yt-dlp can be updated from the app, without rebuilding it.
- English and Spanish.

Signing in happens on your instance's own page in the browser. The app never sees your password: it receives a token limited to reading your feed and managing subscriptions and playlists, and stores it encrypted.

## Building

### Requirements

- Flutter 3.38.5. Newer releases require newer Android build tools than this project uses yet.
- Android SDK with NDK 28.2.13676358 and CMake 3.22.1.
- Java 21.
- Python 3.13 on the `PATH` (Chaquopy uses it at build time).
- A 64-bit (arm64) device with Android 7.0 or later.

### After cloning

The QuickJS binary and the generated code are not stored in git:

```bash
tool/build_qjs.sh          # downloads and compiles QuickJS-NG (Linux)
flutter pub get
dart run slang
dart run build_runner build --force-jit
```

`--force-jit` is required: without it `build_runner` fails on the build hooks of Dart 3.10.

Run the last two again after changing translations (`*.i18n.json`) or `freezed` and `drift` classes.

### Run

```bash
flutter run
```

Release builds are currently signed with the debug key: set up your own signing before distributing one.

### Tests

```bash
flutter test
python3 -B -m unittest discover -s test/python
```

## Third-party software

| Component | Used for | License |
|---|---|---|
| [yt-dlp](https://github.com/yt-dlp/yt-dlp) | Downloading the audio | Unlicense |
| [yt-dlp-ejs](https://github.com/yt-dlp/ejs) | Solving YouTube's JavaScript challenges (includes meriyah and astring) | Unlicense, ISC, MIT |
| [QuickJS-NG](https://github.com/quickjs-ng/quickjs) | Running that JavaScript | MIT |
| [Chaquopy](https://chaquo.com/chaquopy/) and [Python](https://www.python.org/) | Running yt-dlp on Android | MIT, PSF |
| [Flutter](https://flutter.dev/) | The app | BSD-3-Clause |
| [just_audio](https://pub.dev/packages/just_audio), [audio_service](https://pub.dev/packages/audio_service), [audio_session](https://pub.dev/packages/audio_session) | Playback | Apache-2.0, MIT |
| [Riverpod](https://riverpod.dev/), [drift](https://drift.simonbinder.eu/), [dio](https://pub.dev/packages/dio), [go_router](https://pub.dev/packages/go_router), [slang](https://pub.dev/packages/slang) | State, storage, networking, routing, translations | MIT, BSD-3-Clause |

The full list, with every license text, is in the app under **Settings → Licenses**.

## Disclaimer

Podvidious is not affiliated with YouTube, Google or the Invidious project. Downloading from YouTube may be against its terms of service; you are responsible for how you use it.

## License

Copyright (C) 2026 the Podvidious authors.

Podvidious is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License, either version 3 of the License or (at your option) any later version. It comes with no warranty. See [LICENSE](LICENSE).
