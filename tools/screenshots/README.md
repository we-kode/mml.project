# Screenshots

Creates the screenshots of this documentation and the images for the app stores. The real screens of `mml.app` and `mml.administration-app` are rendered in a widget test with invented data, so no server, no device and no real records are needed.

All titles, names, texts and covers are invented. Never use real records or covers, they are usually protected by copyright.

## Requirements

Windows with Git Bash, Flutter, ffmpeg and Microsoft Edge. The repositories `mml.app` and `mml.administration-app` are expected next to `mml.project`.

## Usage

```bash
./create.sh setup           # once, and again after changes of the apps, the data or the images in art
./create.sh docs            # replaces the images in static/img
./create.sh store <folder>  # creates <folder>/<language>/<device>/*.png
```

`setup` copies `origin/develop` of both apps to `.work` and applies the patches there. The repositories themselves are not changed. The first run of the admin app compiles native code and takes a few minutes.

| Variable | Default | Meaning |
| --- | --- | --- |
| `REPOS` | Folder next to `mml.project` | Folder of the repositories of the apps |
| `REF` | `origin/develop` | Version of the apps |
| `LANGUAGES` | `de en ru uk` | Languages of the store images |
| `DEVICES` | `android-phone android-tablet iphone ipad` | Devices of the store images |
| `JOBS` | `4` | Images created at the same time |
| `EDGE`, `SYMBOL_FONT` | Paths of Windows | Microsoft Edge and the font of the live symbol |

## Files

| File | Content |
| --- | --- |
| `art/data.json` | Titles, artists, albums, playlists and texts for each language |
| `art/covers.html`, `art/stage.html` | Drawn covers and the picture of the livestream |
| `art/store.html` | Layout and headlines of the store images |
| `art/hero.html` | Image of the start page |
| `app`, `admin` | Test which renders the screens, and the patch for the copy of the app |

If a patch no longer applies, the app has changed at this place. The patches answer requests with the invented data, load the covers from files and fix the loudness of livestreams.

## Rules of the stores

- Apple: the images must show the app in use and nothing of other platforms, e.g. no Android status bar. Text and graphics around it are allowed. The folders `iphone-plain` and `ipad-plain` contain the screens without frame and text.
- Google: no words about prices, rankings or awards, and headlines take up at most 20 % of the image.
- The images must match the released version of the app.
