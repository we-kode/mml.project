---
sidebar_position: 3
title: OBS with WHIP
---

# OBS with WHIP (audio and video)

[OBS Studio](https://obsproject.com/) sends picture and sound with WHIP to MML. WHIP connects over the domain of MML, also behind an external proxy, which terminates TLS. Picture and sound travel directly to the media server: in the local network no port has to be forwarded, from outside set up [variant C](../network.mdx#variant-c-forward-the-udp-port), because OBS sends over UDP. The delay until the media server is below 0.2 seconds.

## You need

- OBS Studio 30 or later on a computer, which reaches MML over its domain.
- A scene with the camera and the audio input.

## In the admin app

1. Open **Livestreams** and add a livestream with **Title** and **Groups**.
2. **Where does the sound come from?** → **OBS / browser / encoder (WHIP)**.
3. **Kind:** **Video with audio**, or **Audio only** for sound without picture.
4. **Save**, then **Create credentials** under **Sending to MML**. Copy the password, it is shown only now. **OBS (WHIP)** shows the address, e.g. `https://<your-domain>/livestream/webrtc/live/<livestream-id>/whip`.
5. Start the livestream. Its state is **Waiting for sender**, until OBS sends.

## In OBS

1. **Settings → Stream:**

   | Field | Value |
   | --- | --- |
   | Service | WHIP |
   | Server | the address from the admin app |
   | Bearer Token | the password from the admin app |

2. **Settings → Output**, output mode **Advanced**, tab **Streaming**:
   - Video encoder: x264 or a hardware encoder with H.264.
   - Rate control CBR, bitrate e.g. 2500 kbps for 720p.
   - Keyframe interval 1 s, profile **baseline**, tune **zerolatency**, if offered.
3. **Settings → Video:** e.g. output resolution 1280×720 with 30 frames per second.
4. If the audio encoder offers **DTX**, switch it off. Otherwise the delay grows after silence.
5. **Start Streaming.**

## Test

- The admin app shows **Live**. **Watch** in the dialog shows the picture and plays the sound.
- In the app the livestream shows the picture in the player, in the background only the sound continues.
- After a stop of the livestream OBS reconnects only after a growing pause of up to a minute. Stop and start the stream in OBS, then the livestream is live at once.
