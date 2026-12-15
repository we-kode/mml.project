---
sidebar_position: 2
title: BUTT (Icecast)
---

# Broadcast software like BUTT (Icecast)

Broadcast software sends audio to MML, as it would send to an Icecast server. This example uses [BUTT](https://danielnoethen.de/butt/), Mixxx and other software work the same way. The sound card is on the computer with BUTT, e.g. a laptop at the mixing desk, not on the server. The delay is about 1 second plus the way to the listener.

## You need

- BUTT on a computer, which reaches MML over its domain.
- The audio input of this computer connected to the mixing desk.

## In the admin app

1. Open **Livestreams** and add a livestream with **Title** and **Groups**.
2. **Where does the sound come from?** → **Broadcast software sends to MML (Icecast, e.g. BUTT)**. The kind is always audio.
3. **Save**. The section **Sending to MML** appears.
4. **Create credentials.** The password is shown only now: copy it. Below, **BUTT / Icecast** shows the address for sending, e.g. `https://<your-domain>/livestream/ingest/<livestream-id>`.
5. Start the livestream in the dialog or in the list. Its state is **Waiting for sender**, until BUTT sends.

## In BUTT

1. **Settings → Main → Server → Add**:

   | Field | Value |
   | --- | --- |
   | Type | Icecast |
   | Address | `<your-domain>`, without `https://` |
   | Port | the TLS port of MML, usually 443 |
   | Password | the password from the admin app |
   | Icecast mountpoint | `ingest/<livestream-id>` from the shown address |
   | Icecast user | `source` |
   | TLS | on |

2. **Settings → Audio:** choose the input with the mixing desk. Codec MP3 or AAC with 128 kbps is enough, MML transcodes the audio anyway. Choose mono, if only one channel is connected.
3. Press **Play** (Start streaming) in BUTT.

## Test

- BUTT shows **connected**, the admin app shows **Live** and the level of the mixing desk.
- **Listen** in the dialog, or the app, plays the sound.
- If BUTT does not connect: check address, port, TLS and mountpoint. The old Icecast method `SOURCE` is not supported, current versions of BUTT use `PUT`.
