# MediaNamer

Renames and sorts movies and TV shows, and grabs subtitles. Built for Apple Silicon Macs.

MediaNamer is a personal fork of [OpenFileBot](https://github.com/masterxq/openfilebot), which continues the last open source (GPLv3) release of [FileBot](https://www.filebot.net/). All credit for the core renamer goes to the original FileBot author and the OpenFileBot maintainers. The full upstream history is kept in this repo.

## See it

[![Watch the MediaNamer video](docs/media/medianamer-promo.jpg)](docs/media/medianamer-promo.mp4)

[Watch the video](docs/media/medianamer-promo.mp4) (1:31). Every filename and match in it comes from a real run of MediaNamer 1.0.3 on a GitHub Mac runner. The app footage is the real app, edited for time, with TheTVDB poster art blurred.

Subtitles are still on OpenSubtitles' old API and are being ported to the new one.

## What's different from OpenFileBot

- Builds as a native Apple Silicon Mac app (`MediaNamer.app`) on GitHub Actions
- Uses your own API keys (see below), FileBot's App Store keys removed
- Its own name, icon and settings folder (`~/.medianamer`)
- Auto update checks are off

## Get the app

Every push to `main` runs the **Mac Build** workflow. Open the latest run under Actions and download the `MediaNamer-...-mac-arm64` artifact. It contains a zip and a DMG.

The app isn't signed by Apple, so the first time you open it, right click MediaNamer.app and choose Open. Or run:

```
xattr -dr com.apple.quarantine /Applications/MediaNamer.app
```

For media details in naming formats (resolution, codecs and so on), install MediaInfo with Homebrew:

```
brew install libmediainfo
```

## API keys

MediaNamer ships with the fallback keys from OpenFileBot. To use your own, create `~/.medianamer/apikeys.properties`:

```
apikey.themoviedb: YOUR_TMDB_KEY
apikey.thetvdb: YOUR_TVDB_V4_KEY
apikey.opensubtitles: YOUR_OPENSUBTITLES_KEY
```

You can also set them as environment variables, for example `MEDIANAMER_APIKEY_THEMOVIEDB`, or as Java system properties such as `-Dapikey.themoviedb=...`.

Where to get them:

- TMDb: themoviedb.org, account settings, API
- TheTVDB v4: thetvdb.com, dashboard, API keys
- OpenSubtitles: opensubtitles.com, consumers / API

## Building locally

Needs JDK 21, Apache Ant and Apache Ivy. See [COMPILING.md](COMPILING.md) and `.github/workflows/mac-build.yml`.

## License

GPLv3, same as FileBot's open source releases and OpenFileBot. See [LICENSE](LICENSE). The original OpenFileBot readme is in [docs/README-OpenFileBot.md](docs/README-OpenFileBot.md).
