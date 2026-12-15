---
sidebar_position: 1
title: Internet radio
---

# Internet radio, Icecast or HLS

A web radio or another stream, which already runs on the internet, is passed on to the apps. MML pulls the stream and transcodes its audio for real time. The delay is the delay of the source, mostly 2 to 10 seconds, plus the way to the listener.

## You need

- The address of the stream itself, e.g. `https://<radio-server>/<stream>` or an HLS playlist `https://<radio-server>/<path>/index.m3u8`. Not the address of the web page with the player.
- Credentials, if the stream needs them.

:::tip Find the stream address
Open the web page of the radio, start the player and look in the developer tools of the browser (F12, tab Network) for the request with the audio, e.g. ending with `.mp3`, `.aac`, `/stream` or `.m3u8`. Many radios also offer a `.m3u` or `.pls` file: open it with a text editor, the address is inside.
:::

## In the admin app

1. Open **Livestreams** and add a livestream.
2. Enter a **Title** and choose the **Groups**, whose apps may listen.
3. **Where does the sound come from?** → **Internet radio / Icecast / HLS**.
4. **Address of the source:** the stream address. User name, password and tokens in the address are moved into the encrypted credentials automatically.
5. If the stream needs credentials, enter **User** and **Password**, or the **Token**. A token is sent as bearer token, unless **Header of the token** or **Query parameter of the token** names where it belongs.
6. **Kind:** **Audio only**. Choose **Video with audio** only for HLS streams with a picture.
7. **Connect only on demand:** switch it on, if the stream shall only be pulled while somebody listens, e.g. to save traffic of a paid stream. The first listener then waits 1 to 3 seconds.
8. **Test connection.** On an error the dialog names the cause, e.g. a web page instead of the stream.
9. **Apply**, then start the livestream in the list, if it is stopped.

## Test

- The list shows **Live**, or **Ready** with connecting on demand, and the level moves while it sends.
- **Listen** in the dialog plays the livestream.
- In the app the livestream has a green icon and plays.
