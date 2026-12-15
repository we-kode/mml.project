---
sidebar_position: 5
title: IP camera with RTSP
---

# IP camera with RTSP

MML pulls the picture and sound of a network camera with RTSP and passes them on unchanged. The delay until the media server is up to 1 second. The camera only has to be reachable from the server, e.g. in the local network; it is never reachable for listeners.

## You need

- The RTSP address of the camera, e.g. `rtsp://<camera-address>:554/<path>`. The path depends on the maker, see the manual of the camera, e.g. `stream1` or `h264Preview_01_main`.
- User and password of the camera.
- In the settings of the camera:
  - **Video H.264.** H.265 is not played by all apps.
  - **Audio:** Opus, if the camera offers it. G.711 plays only in real time, listeners over HLS get the picture without sound. AAC plays only over HLS, not in real time. If the camera offers neither, switch audio off or send it through an encoder instead, see [Encoder with RTMP or SRT](./encoder-rtmp-srt.md), whose audio MML transcodes.
  - A keyframe interval of 1 to 2 seconds and a moderate bitrate, e.g. 2 Mbps for 720p. The main stream of many cameras is too large for phones, a sub stream often fits better.

:::tip Try the address first
Open the address in VLC (**Media → Open Network Stream**) or with `ffprobe rtsp://<user>:<password>@<camera-address>:554/<path>`. If it plays there, it works in MML.
:::

## In the admin app

1. Open **Livestreams** and add a livestream with **Title** and **Groups**.
2. **Where does the sound come from?** → **Pull camera / encoder (RTSP, SRT)**.
3. **Address of the source:** the RTSP address without user and password.
4. **User** and **Password** of the camera. They are stored encrypted. Use `rtsps://`, if the camera supports it, otherwise the credentials travel unencrypted in the local network.
5. **Kind:** **Video with audio**.
6. **Connect only on demand:** switch it on, if the camera shall only send while somebody watches.
7. **Test connection**, then **Apply** and start the livestream, if it is stopped.

SRT cameras and encoders are set up the same way with an `srt://` address; the password field takes the SRT passphrase.

## Test

- The admin app shows **Live**. **Watch** in the dialog shows the picture.
- If the picture plays, but the sound is missing: the camera sends AAC and the app plays in real time, or G.711 and the app plays over HLS, see above.
- If the connection fails: the dialog names the cause. Check, that the server reaches the camera, e.g. with `ping` on the server.
