---
sidebar_position: 3
---

# App

The mobile app can be used on android and ios devices. We do not provide binary releases.You have to build the app by your own.
Before you build your app you can [customize](/category/customization) it by adding a custom icon, title or color scheme.
We will create release tags when new features or improvemnets are available. So you can automate your build by listening on them.

## Build from source

Please check the official flutter homepage to learn on how to build the app for [android](https://docs.flutter.dev/deployment/android) and [ios](https://docs.flutter.dev/deployment/ios) from source.

The app needs Flutter 3.47 or later. The Android build uses Gradle 9.3.1, the Android Gradle plugin 9.1.0 and Java 17; the app runs on Android 7 (API 24) and iOS 15 or later.

## First start

On first start a private/public key will be generated to sign your requests to the backed server.

Enter Your name and register your device by scanning the qr code in the admin app. The app then waits until an admin [approves](../concepts/clients.mdx#approval) the device.

You are ready to go.

## Server address

The app stores the domain of the server, at which it was registered. If the server [moves to another domain](./backend/operations#move-to-another-domain), the app learns the new domain on its next start, checks in the background that it is registered there and then uses the new domain. If the check fails, the app keeps the old domain and tries again on the next start. The device never has to be registered again because of a move.

If the old domain is already switched off, scan the connection settings QR code of the admin app in the settings of the app under **Update connection settings**.

## Announcements

The app shows the active [announcements](../concepts/announcements) of the admins in a banner below the filter of the lists and reloads them whenever it comes to the foreground. The banner can be turned off in the settings section **Announcements** with **Show announcement banner**; the announcements can still be read there with **Show current announcements**.

## Player

A tap on a record opens the player. With **Settings → Playback → Start in the mini player** it starts in the mini player instead.

- **Full player:** the cover with a background in its colors, the title with sharing and saving as favorite, the speed (1x to 2x in steps of 0.25) and the controls with shuffle left and repeat right. The tabs above the cover show the next records, the text and similar records, if there are any. The cross top right ends the playback.
- **Waveform:** the played position stays in the middle and the waveform moves to the left while playing. Drag the waveform to seek, or tap a place to jump there. With Media before 4.1.0 or if the loudness could not be measured, a plain seek bar is shown. **Settings → Playback → Plain seek bar** always shows the plain seek bar. Records saved in offline playlists keep their waveform on the device.
- **Mini player:** swipe the full player down or tap the arrow to make it small. The mini player stays above the lists; drag its progress line to seek. While paused, its cross ends the playback and it can be swiped away.
- **Continue playback:** with **Settings → Playback → Continue playback** the last record is ready at the same position, when the app starts again. It does not start playing by itself. Off by default.
- **Accessibility:** screen readers announce the waveform and the seek bar as slider and move it in steps. The player and the mini player grow with the font size of the system up to twice the size.

## Livestreams

With Media 4.1.0 or later the app plays livestreams in real time with WebRTC. If WebRTC does not reach the server, e.g. in a network blocking UDP, the app plays the livestream with HLS and a delay of 1 to 3 seconds, without asking the listener. After WebRTC failed, the app tries HLS first for 10 minutes in the same type of network and then WebRTC again. While a livestream plays on Android, the WLAN stays in its low latency mode. The player shows the loudness of the livestream as rings around play, which follow its frequency bands. The app receives it only while the player is visible and the app is in the foreground.

Livestreams with video show only their picture in 16:9 in the player, with the title top left, close top right, play or pause at the bottom in the middle and full screen bottom right on top of it. While the picture plays, these hide after 3 seconds; a touch shows them again. Until the first picture arrives or while the source sends none, the rings are shown with the reason, e.g. **Waiting for livestream**, and the controls stay. **Full screen** shows the same player in landscape without system bars and gives the orientation back when it is left. The screen stays on, while a picture is shown. In the background and on a locked screen the app goes on with audio only and does not receive the video, so it costs no data volume; back in the foreground the picture returns with the next key frame of the source.

iOS plays the Opus audio of HLS only from iOS 17 on, so iPhones with iOS 15 or 16 use WebRTC only. If WebRTC does not get through a network, e.g. because of a firewall blocking UDP, the player shows **Not receivable in this network**. **Why?** explains, that the network and the iOS version and not the app keep the livestream away, and the FAQ of the app has the same answer. The app tries again by itself and plays, as soon as the device is in a network which lets WebRTC through, e.g. the mobile network.

The list shows with a green or red signal icon next to the title, whether a livestream is live or offline, and updates it while the list is open. A long press on the icon shows the state as text. An offline livestream shows a hint instead of the player. If a livestream stops sending or the connection breaks, the player stays open and shows **Waiting for livestream**; it plays again by itself as soon as the livestream sends. **Pause** closes the connection, **Play** starts again at the live edge.

While the list is open or a livestream plays, the app keeps a connection to the server, which renews itself with a new token before the old one expires. Without this connection the server ends the playback after 2 minutes. With servers before 4.1.0 the app plays livestreams over http as before and connects again, when the stream ends.

On iOS the real time player is built, but only Android is tested on devices for this release.

## Android Auto

The Android app supports Android Auto. Records, favorites, livestreams and the discover categories can be browsed and played on the car display. If the device is not registered, the server cannot be reached or an error occurs, Android Auto shows the error message instead of the list. Offline livestreams are shown as **Offline** and can not be started; a livestream, which waits until it sends again, shows **Waiting for livestream**.

Android Auto is declared in `android/app/src/main/AndroidManifest.xml` with the meta-data `com.google.android.gms.car.application`, which references `res/xml/automotive_app_desc.xml`. To publish the app in Google Play, enable the form factor **Android Auto** in the Play Console under *Test and release > Advanced settings > Form factors* and accept its terms. The app does not support **Android Automotive OS**, which requires a separate build and track.

To test without a car, use the [Desktop Head Unit](https://developer.android.com/training/cars/testing/dhu).

## Licenses

The licenses of all packages and libraries bundled with the app are listed in the settings under **Licenses**. Flutter collects them during the build, so the list does not have to be generated after dependencies changed.