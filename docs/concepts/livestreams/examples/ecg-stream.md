---
sidebar_position: 8
title: Channel of ECG-Stream
---

# Channel of ECG-Stream

[ECG-Stream](https://github.com/ecg-media/stream) sends live translations from a mixing desk to the phones in the hall over the local network. Its channels can be passed on to MML, so listeners hear them in the app as well, also outside the hall. ECG-Stream is a channel server: it lists its channels and sends them with WHEP. MML connects to the chosen channel without transcoding, the delay until the media server is below 0.2 seconds.

## You need

- ECG-Stream with the interface for external consumers, see its README, section *Passing channels on to other servers*.
- The computer with ECG-Stream is reachable from the server of MML: its web port (`PORT`, default 80) and its audio port (`RTC_PORT`, default 10000, UDP, otherwise TCP).
- If both are in the same local network, nothing else is needed. Otherwise `IP` of ECG-Stream must be the address, under which the server of MML reaches it.

## In ECG-Stream

1. Open the administration of ECG-Stream at `http://<ecg-address>/publish.html`.
2. **Gear icon (Settings) → External consumers**, enter a name, e.g. `Media server`, and choose **Create key**.
3. Copy the key, which appears. It is shown only once, ECG-Stream stores only its hash.
4. Set up a channel and start sending, as described in the README of ECG-Stream.

## In the admin app

1. Open **Livestreams** and add a livestream with **Title** and **Groups**.
2. **Where does the sound come from?** → **Channel of a channel server**. The kind is always audio.
3. **Address of the channel server:** `http://<ecg-address>`, with the port, if it is not 80.
4. **Api key:** the key from ECG-Stream. It is stored encrypted and is only sent to this address.
5. **Channel:** open the list. It loads the channels of ECG-Stream and loads more while scrolling. Choose the channel; live channels are marked with **Live**.
6. **Test connection.** It checks the address, the key and that the channel exists. A channel, which does not send right now, is reported, but can be saved: the livestream goes online as soon as the channel sends.
7. **Apply** and start the livestream, if it is stopped.

## Test

- Start sending in ECG-Stream: the admin app shows **Live** and the level moves. ECG-Stream shows the connected session at the key.
- **Listen** in the dialog, or the app, plays the translation.
- Errors:
  - **The source rejects the credentials:** the key is wrong or revoked. Create a new key in ECG-Stream and enter it.
  - **The channel server does not know the chosen channel:** the channel was deleted in ECG-Stream. Choose another one.
  - The test is fine, but the livestream stays **Connecting**: the server of MML does not reach `RTC_PORT` of ECG-Stream, or `IP` of ECG-Stream is an address, which the server can not reach.

**Revoke** of the key in ECG-Stream disconnects MML at once and refuses the key from then on.
