---
sidebar_position: 7
title: WebRTC source (WHEP)
---

# WebRTC source with WHEP

Another server, which offers a stream with WHEP, is passed on in real time, e.g. a second MediaMTX, a media server of a partner or a browser based studio software. MML connects to it like a listener and passes audio and video on unchanged. The delay until the media server is below 0.2 seconds.

For servers, which also list their channels, e.g. [ECG-Stream](./ecg-stream.md), choose the source type **Channel of a channel server** instead: the dialog then lists the channels.

## You need

- The WHEP address of the stream, e.g. `https://<source-server>/<path>/whep`.
- The token of the source, if it needs one.
- The source sends Opus audio and, for video, H.264.
- The media port of the source, which it announces in its answer, is reachable from the server. Mostly this is a UDP port, which has to be open in the firewall of the source.

## In the admin app

1. Open **Livestreams** and add a livestream with **Title** and **Groups**.
2. **Where does the sound come from?** → **WebRTC source (WHEP)**.
3. **Address of the source:** the WHEP address.
4. **Token:** the token of the source, sent as bearer token. It is stored encrypted.
5. **Kind:** **Audio only** or **Video with audio**.
6. **Connect only on demand:** switch it on, if the source shall only send while somebody listens.
7. **Test connection**, then **Apply** and start the livestream, if it is stopped.

## Test

- The admin app shows **Live** and the level moves.
- **Listen** or **Watch** in the dialog plays the livestream.
- If the test is fine, but the livestream stays **Connecting**: the WHEP request works, but the media port of the source is not reachable from the server.

## Browser as sender

A browser sends to MML with WHIP, if the web page supports WHIP, e.g. a browser based streaming tool. Choose **OBS / browser / encoder (WHIP)** and set it up like [OBS with WHIP](./obs-whip.md): the address for sending and the password as bearer token. Browsers send the microphone or camera only on pages with HTTPS.
