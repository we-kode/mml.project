---
sidebar_position: 6
title: Mixing desk at a sound card
---

# Mixing desk at a sound card of the server

The mixing desk is connected by cable to a sound card or audio interface of the server. This is the way with the lowest delay, below 0.2 seconds until the media server. Docker Desktop can not pass sound cards, see [Docker Desktop](../network.mdx#docker-desktop).

## You need

- A Linux server with the sound card or USB audio interface connected.
- A cable from an output of the mixing desk (e.g. aux, matrix or a recording output) to the input of the sound card. Line level, not the microphone input with phantom power.
- The sound card passed into the Media container with a `docker-compose.override.yml`, see [Sound cards and virtual sound cards](../../../setup/backend/07-media.md#sound-cards-and-virtual-sound-cards):

  ```yaml
  services:
    wekode.mml.media:
      devices:
        - /dev/snd:/dev/snd
      group_add:
        - audio
  ```

  Start Media again: `sudo docker compose up -d wekode.mml.media`.

Check on the server, that the sound card is found: `arecord -l` lists it, e.g. as `card 1: USB [USB Audio]`.

## In the admin app

1. Open **Livestreams** and add a livestream with **Title** and **Groups**.
2. **Where does the sound come from?** → **Sound card / mixing desk at the server**. The kind is always audio.
3. **Sound card:** choose the sound card. If the list is empty, the sound card is not passed into the container.
4. **Inputs:**
   - **Mono:** one input, e.g. **Input 1 (mono)**, for a single channel like the voice of a translator.
   - **Stereo:** two inputs, e.g. **Inputs 1+2 (stereo)**, for music with left and right.
   - One interface with several inputs can feed several livestreams, e.g. input 1 for one language and input 2 for another.
5. **Test connection**, then **Apply** and start the livestream, if it is stopped.

## Test

- Speak into the microphone at the mixing desk: the level in the list of livestreams moves.
- **Listen** in the dialog, or the app in the WLAN of the server, plays the sound. With the [clap test](../network.mdx#test-in-the-local-network) the delay is below about 150 ms.
- No level: check the cable, the output of the mixing desk and the input level of the sound card, e.g. with `alsamixer` on the server.

## Virtual sound card

Programs on the server, e.g. a media player or a translation software, play into a virtual sound card of PulseAudio or PipeWire, and MML takes its sound from the monitor of this sound card.

1. Create a virtual sound card on the server as the user, who runs PulseAudio or PipeWire, e.g. `pactl load-module module-null-sink sink_name=mml`. To keep it after a restart, add `load-module module-null-sink sink_name=mml` to `~/.config/pulse/default.pa`, or the corresponding setting of PipeWire.
2. Pass the socket of the sound server into the Media container and, with PulseAudio, its cookie, see [Sound cards and virtual sound cards](../../../setup/backend/07-media.md#sound-cards-and-virtual-sound-cards). Start Media again.
3. Let the program play into the virtual sound card, it is shown as an output like **Null Output**.
4. In the admin app choose **Virtual sound card at the server**, the source `mml.monitor` (**Monitor of Null Output**) and the inputs, e.g. **Inputs 1+2 (stereo)**.
5. **Test connection**, then **Apply** and start the livestream, if it is stopped.

If the admin app says, that no sound server is reachable: check the path of the socket, e.g. `ls /run/user/1000/pulse/native`, and with PulseAudio the cookie.

### Without a sound server

On servers without PulseAudio or PipeWire, the ALSA loopback module creates a virtual sound card: what a program plays into its device 0 can be recorded from its device 1.

1. Load the module and load it again after every start:

   ```bash
   sudo modprobe snd-aloop
   echo snd-aloop | sudo tee /etc/modules-load.d/snd-aloop.conf
   ```

2. Pass the sound cards into the Media container as described above and start Media again.
3. Let the program play into the loopback sound card, device 0, e.g. `hw:Loopback,0`.
4. In the admin app choose **Sound card / mixing desk at the server**, the sound card **Loopback** with device 1 (e.g. `hw:2,1`) and the inputs.
