---
sidebar_position: 4
title: Encoder with RTMP or SRT
---

# Encoder sending with RTMP or SRT

Hardware encoders, streaming apps on phones and software like ffmpeg often send only RTMP or SRT. MML receives the stream and transcodes its audio for real time, the video is passed on unchanged. The delay until the media server is below 1 second.

## You need

- RTMP or SRT switched on in the deployment, see [Encoders sending with RTMP or SRT](../../../setup/backend/07-media.md#encoders-sending-with-rtmp-or-srt):

  ```bash
  LIVESTREAM_RTMP=yes
  # LIVESTREAM_SRT=yes
  ```

  Start the deployment again. The port (default TCP 1935 for RTMP, UDP 8890 for SRT) must be reachable from the encoder: open it in the firewall of the host and, for encoders outside the local network, forward it in the router.
- An encoder sending H.264 video, if video is wanted.

## In the admin app

1. Open **Livestreams** and add a livestream with **Title** and **Groups**.
2. **Where does the sound come from?** → **Encoder sends to MML (RTMP, SRT)**.
3. **Kind:** **Video with audio** or **Audio only**.
4. **Save**, then **Create credentials** under **Sending to MML** and copy the password. **RTMP** and **SRT** show the addresses for sending. If they say, that nothing is switched on, RTMP or SRT is off in the deployment.
5. Start the livestream. Its state is **Waiting for sender**, until the encoder sends.

## In the encoder

Enter the address of the admin app with the password, e.g. for RTMP `rtmp://<your-domain>:1935/ingest/<livestream-id>?user=source&pass=<password>`. Encoders with separate fields take the part up to `ingest/<livestream-id>` as server and the rest as stream key, or user and password as shown. For SRT use the shown SRT address as a whole.

Settings for low delay: H.264, keyframe interval 1 second, constant bitrate, no B-frames (profile baseline), audio AAC or Opus.

To try it without an encoder, ffmpeg sends a test picture with a tone:

```bash
ffmpeg -re -f lavfi -i testsrc2=size=1280x720:rate=30 -f lavfi -i sine=frequency=440 \
  -c:v libx264 -profile:v baseline -tune zerolatency -g 30 -b:v 2500k -c:a aac -b:a 128k \
  -f flv "rtmp://<your-domain>:1935/ingest/<livestream-id>?user=source&pass=<password>"
```

## Test

- The admin app shows **Live**, **Watch** or **Listen** in the dialog plays the livestream.
- If the encoder can not connect: check the port in the firewall and router and that RTMP or SRT is switched on. Credentials of another livestream are refused.
