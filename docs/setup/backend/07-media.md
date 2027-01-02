---
sidebar_position: 8
title: "Step 7: Media"
---

# Step 7: Media

:::note You need
The app keys of [step 2](./02-certificates-and-keys.md), the database of [step 3](./03-database.md), RabbitMQ of [step 4](./04-cache-and-message-bus.md) and the api client of [step 6](./06-identity.md#create-api-client-for-media-service).
:::

The [media service](https://github.com/we-kode/mml.media) is used for managing the uploaded [records](../../concepts/records.mdx) of [My Media Lib](/).

## Create folder

Create the folder where the configuration and uploaded [records](../../concepts/records.mdx) will be.

```bash
mkdir media media/records
```

## Configuration

Copy the [`default.appsettings.json`](https://github.com/we-kode/mml.media/blob/master/Media.API/default.appsettings.json) to `~/medialib/media/appsettings.json` on server. Remove the `default.` part of the filename.

### Replace the [app keys](./02-certificates-and-keys.md#app-keys).

```bash
cat ~/medialib/identity/appsettings.json

...
```
```json
  "ADMIN_APP_KEY": "<admin_app_key>", 
  "APP_KEY": "<app_key>",
```
```bash
...
```

### Replace the name of the pfx certificate and set your pfx password.

```json
"TLS": {
    "Cert": "/etc/ssl/certs/<name of cert>.pfx",
    "Password": "<password>"
  },
```

Remove the `TLS` section or leave `Cert` empty to run the service on http, if TLS is terminated by the [reverse proxy or an external proxy](./02-certificates-and-keys.md#ssltls). The service trusts the forwarded headers of the reverse proxy from private networks. To restrict them, set the networks of the reverse proxy in `ForwardedHeaders:KnownNetworks`, e.g. the subnet of the docker network `wekode.mml`.

```json
"ForwardedHeaders": {
    "KnownNetworks": [ "172.18.0.0/16" ]
  },
```

### Replace the connection string with values you [defined](./03-database.md#media-database-configuration) when creating the database for the service.

```json
"ConnectionStrings": {
    "MediaConnection": "Server=wekode.mml.db;Port=5432;Database=media;User Id=media;Password=media;"
  },
```

### Set issuer url to your domain and port you are using as ssl port.

```json {2}
"OpenId": {
    "Issuer": "https://<url>:<port>/"
  },
```

### Set the api client id and secret you [defined](./06-identity.md#create-api-client-for-media-service) when setting up the identity service.

```json {2,3}
 "ApiClient": {
    "ClientId": "<ClientId>",
    "ClientSecret": "<ClientSecret>"
  },
```

### Replace the rabbitmq user and password with the values you [defined](./04-cache-and-message-bus.md#message-bus) when setting up the message bus service.

```json {3,4}
"MessageBus": {
    "Host": "wekode.mml.mbus",
    "User": "guest",
    "Password": "guest",
    "VirtualHost": "/",
    "WaitUntilStarted": true,
    "StartTimeoutSeconds": 10,
    "StopTimeoutSeconds": 30,
    "ConcurrentMessageLimit":  10
  }
```

### Records

```json
"Records": {
    "MaxCoverSizeMb": 8
  },
```

| Setting | Description |
| --- | --- |
| `MaxCoverSizeMb` | Largest cover an admin can set in the record details, 8 MB by default. Larger images are rejected. Covers from the id3 tags of uploaded records and from partners are not limited. The cover is sent base64 encoded, so the request is about a third larger than the image and must stay below the `FILE_UPLOAD_LIMIT` of the reverse proxy. |

### Storage

```json
"Storage": {
    "Paths": {
      "Records": "/records",
      "Data": "/"
    }
  },
```

| Setting | Description |
| --- | --- |
| `Paths` | Paths inside the Media container whose filesystem usage the admin app shows in the settings, by name. `Records` is the volume `VOL_RECORDS`, `Data` is the filesystem Docker stores the containers on, which usually also holds the database. These two are used if the section is missing. Paths that do not exist are left out. See [Storage usage](./operations.md#storage-usage). |

### Share

```json
"Share": {
    "MaxRecordsPerLink": 200,
    "StylingPath": "/configs/styling.json"
  },
```

| Setting | Description |
| --- | --- |
| `MaxRecordsPerLink` | Largest number of records in one [download link](../../concepts/sharing.mdx), 200 by default, at most 10000. The apps show the limit when a selection is too large. |
| `StylingPath` | Path of the [styling of the share pages](#style-the-share-pages) inside the container. Keep the default and mount another file with `MEDIA_STYLING` instead. |

### Federation

[Federation](../../concepts/federation.mdx) synchronizes records with other My Media Lib instances. It is always enabled. Partners reach this instance at the issuer address configured in `OpenId:Issuer`. Set `PublicUrl` only if partners use another public HTTPS address, with the [ssl port](./05-reverse-proxy.md) if it is not 443.

```json
"Federation": {
    "PublicUrl": "",
    "AllowPrivateNetworks": false,
    "KeysPath": "/secrets/federation",
    "KeyRotationDays": 90,
    "KeyPublishLeadDays": 7,
    "KeyRetireDays": 14,
    "ChunkSizeMb": 32,
    "MaxRecordSizeMb": 2048,
    "UploadPath": "/tmp/records/federation",
    "UploadRetentionDays": 7,
    "MaxOpenTransfers": 10
  },
```

| Setting | Description |
| --- | --- |
| `PublicUrl` | Public HTTPS address partners reach this instance at. Empty uses `OpenId:Issuer`. When the address changes, linked partners are informed after the next start, see [address changes](../../concepts/federation.mdx#address-changes). |
| `AllowPrivateNetworks` | Allows partners with addresses in private networks, e.g. in a local network. Disabled by default. |
| `KeysPath` | Folder of the signing keys. Must be inside the secrets volume `MEDIA_SECRETS_PATH` configured below. |
| `KeyRotationDays`, `KeyPublishLeadDays`, `KeyRetireDays` | Rotation of the signing keys: a new key every 90 days, published 7 days before use, the old key is removed 14 days later. |
| `ChunkSizeMb` | Size of the parts records are sent in. Must be smaller than the `FILE_UPLOAD_LIMIT` of every partner. |
| `MaxRecordSizeMb` | Largest record accepted from partners. |
| `UploadPath`, `UploadRetentionDays` | Folder of unfinished transfers from partners and the days they are kept without progress. |
| `MaxOpenTransfers` | Unfinished transfers one partner may have at the same time. Further transfers are rejected until one is finished or removed. |

:::caution Instance name
Partners are identified by the `INSTANCE` name in the `.env` file. Every instance needs a unique name consisting of letters, digits, `.`, `_` or `-` with up to 64 characters. Do not change the name after the first start, the Media service refuses to start with another name, see [Instance name](./01-prepare-server.md#instance-name).
:::

### Livestreams

Credentials of livestream sources, e.g. the password of an Icecast server or the api key of a channel server, are stored encrypted in the database. User name, password and query parameters like `token`, `key`, `sig`, `jwt` or `X-Amz-*` are taken out of the urls automatically. Enter tokens, which are part of the path of an url, in the token field instead of the url. The keys for the encryption are stored in `KeysPath` and are themselves encrypted with a secret, which the service creates on the first start in `LIVESTREAM_KEY_PATH` or which you set in `LIVESTREAM_KEY_SECRET_FILE`, see [below](#update-env-file-and-start-service). Sources may not point to the server itself or to the other services of the deployment. Redirects of sources are followed up to 5 times, only to `http` and `https` and only to hosts, which sources may use. Credentials are only sent to the scheme, host and port of the source, never to the target of a redirect on another server.

```json
"Livestreams": {
    "KeysPath": "/secrets/livestreams",
    "DeniedHosts": [ "localhost", "*.localhost", "wekode.mml.*" ],
    "AllowedHosts": [],
    "DenyOwnNetworks": true
  },
```

| Setting | Description |
| --- | --- |
| `KeysPath` | Folder of the keys, which encrypt the credentials of livestream sources. Must be inside the secrets volume `MEDIA_SECRETS_PATH` configured below. |
| `DeniedHosts` | Host names sources may not use. `*` matches any part of a name. The default denies the server itself and the services of the deployment. |
| `AllowedHosts` | Host names sources may only use. Empty allows every host, which is not denied. |
| `DenyOwnNetworks` | Denies addresses in the networks the Media service is connected to, e.g. the internal Docker network. Addresses in your local network stay allowed. |

Sources may never use loopback, link-local or multicast addresses, whatever is configured.

### Media server of the livestreams

The media server MediaMTX (service `wekode.mml.mediamtx`) delivers the livestreams. It is only started, if livestreams are offered: set `COMPOSE_PROFILES=livestreams` in the `.env` file. Without it nothing of the livestreams runs and Media does not query the media server, as long as no livestream is started. Media creates its paths, queries their state every second and authenticates every request: listeners need a valid token of their app and must be in a group of the livestream, encoders need the credentials for sending of the livestream. MediaMTX asks Media on the internal port `HookPort`, which the reverse proxy never forwards to. The defaults fit the `docker-compose.yml` of the deployment.

```json
"MediaMtx": {
    "ApiUrl": "http://wekode.mml.mediamtx:9997",
    "Host": "wekode.mml.mediamtx",
    "HookPort": 5053,
    "StatusIntervalSeconds": 1,
    "ReconcileIntervalSeconds": 30,
    "MaxSessionHours": 24,
    "MaxSessionsPerClient": 2
  },
```

| Setting | Description |
| --- | --- |
| `ApiUrl` | Internal address of the control api of MediaMTX. |
| `Host` | Host name of MediaMTX. Only requests from its addresses are authenticated on `HookPort`. |
| `HookPort` | Internal port of the authentication requests of MediaMTX. |
| `StatusIntervalSeconds` | Seconds between two queries of the state of the livestreams. |
| `ReconcileIntervalSeconds` | Seconds between two comparisons of the livestreams with the paths of MediaMTX. Changes in the admin app are applied at once. |
| `MaxSessionHours` | Hours after which a listening session ends at the latest. The apps connect again without a gap. |
| `MaxSessionsPerClient` | Livestreams an app may play at the same time. Further sessions are rejected. Admins have no limit. |

Apps and the admin app receive the state of the livestreams over the hub `/hub/livestream` (SignalR, through the reverse proxy like `/hub/federation`). Admins also receive the number of listeners and the restarts and errors of sources connected by Media, everybody, who may listen to a livestream, can subscribe its loudness. A listening session lasts only while its app holds a connection to this hub: two minutes without a connection, the removal of the livestream from the groups of the app, a deleted app or a stopped livestream end the session within seconds. If the groups of an app change or a livestream, whose loudness it shows, is removed from its groups, its hub connection is closed and connected again by the app, so it receives only what it may still see. Listeners, which the media server knows but Media does not, e.g. after a restart of Media, are ended after 30 seconds and the apps connect again.

Media itself connects sound cards, internet radio, Icecast and HLS sources and transcodes the audio of encoders sending with RTMP or SRT to Opus. These connections are started again automatically after an error. Sources connected on demand are connected as soon as a listener starts and disconnected 30 seconds after the last listener.

#### Sound cards and virtual sound cards

Sound cards of the server are passed into the Media container with a `docker-compose.override.yml` next to the `docker-compose.yml`. Docker Desktop on Windows and macOS can not pass sound cards, use a broadcast software with Icecast or OBS with WHIP there.

```yaml
services:
  wekode.mml.media:
    devices:
      - /dev/snd:/dev/snd
    group_add:
      - audio
```

For a virtual sound card of PulseAudio or PipeWire, pass its socket instead and set its address, e.g. for the user with the id 1000:

```yaml
services:
  wekode.mml.media:
    environment:
      PULSE_SERVER: unix:/run/pulse/native
    volumes:
      - /run/user/1000/pulse/native:/run/pulse/native
```

PipeWire accepts Media without further settings. PulseAudio also asks for the cookie of the user. Copy it to a file, which the [docker user](./01-prepare-server.md#create-mml-user) may read, and pass it:

```bash
sudo install -o 1001 -g 1001 -m 600 /home/<user>/.config/pulse/cookie media/pulse-cookie
```

```yaml
services:
  wekode.mml.media:
    environment:
      PULSE_SERVER: unix:/run/pulse/native
      PULSE_COOKIE: /run/pulse/cookie
    volumes:
      - /run/user/1000/pulse/native:/run/pulse/native
      - ./media/pulse-cookie:/run/pulse/cookie:ro
```

The admin app lists the sources of the sound server for virtual sound cards, e.g. the monitor of a virtual sound card. If it lists none, Media does not reach the sound server or is refused.

#### Encoders sending with RTMP or SRT

OBS and other encoders connect with WHIP over the reverse proxy. The media travel directly to the media server like for listeners, so sending from outside needs the [forwarded UDP port](../../concepts/livestreams/network.mdx#variant-c-forward-the-udp-port). To receive RTMP or SRT, switch them on in the `.env` file. Encoders send to the path `ingest/{id}` of the livestream with the credentials for sending of the admin app, e.g. `rtmp://mml.example.com:1935/ingest/{id}?user=source&pass={password}`.

```bash
## Optional. Lets encoders send with RTMP (TCP) or SRT (UDP).
# LIVESTREAM_RTMP=yes
# LIVESTREAM_RTMP_PORT=1935
# LIVESTREAM_SRT=yes
# LIVESTREAM_SRT_PORT=8890
```

Broadcast software like BUTT or Mixxx sends like to an Icecast server over the reverse proxy with `PUT https://mml.example.com/livestream/ingest/{id}`, user `source` and the password for sending. The old Icecast method `SOURCE` is not supported.

:::caution Back up the keys
Back up the folder `KeysPath` together with `MEDIA_SECRETS_PATH`, and the folder `LIVESTREAM_KEY_PATH` or the file `LIVESTREAM_KEY_SECRET_FILE` separated from both and from the database backup. Without the keys or with another secret the stored credentials can not be decrypted: the affected livestreams have to be edited and their credentials entered again.
:::

## Style the share pages

The public pages of [share links](../../concepts/sharing.mdx) show the title of your mobile app and use the default colors of the app, so they look like the app. The texts of the pages are shown in English, German, Russian or Ukrainian depending on the language of the browser. Title and colors are configured in the file `styling.json`, which is filled with the title of the unchanged app and its default colors. You only need it, if you [customized the title of the app](../../customize/fork-and-release.md#customize) or want other colors.

Copy [`styling.json`](https://github.com/we-kode/mml.deployment/blob/develop/media/styling.json) to `~/medialib/media/styling.json` on the server and adjust the values. The file is read when the service starts.

```json
{
  "title": {
    "default": "Meine Mediathek",
    "de": "Meine Mediathek",
    "en": "My Media Lib",
    "ru": "Моя Медиятека",
    "uk": "Моя медіатека"
  },
  "colors": {
    "light": {
      "surface": "#F8F9FC",
      "onSurface": "#191C20",
      "surfaceContainer": "#ECEEF4",
      "surfaceContainerHigh": "#E6E8EE",
      "onSurfaceVariant": "#43474E",
      "primary": "#0E42A0",
      "secondaryContainer": "#D7E3F7",
      "onSecondaryContainer": "#101C2B"
    },
    "dark": {
      "surface": "#111318",
      "onSurface": "#E1E2E8",
      "surfaceContainer": "#1D2024",
      "surfaceContainerHigh": "#282A2F",
      "onSurfaceVariant": "#C3C6CF",
      "primary": "#B3C6E8",
      "secondaryContainer": "#3B4858",
      "onSecondaryContainer": "#D7E3F7"
    }
  }
}
```

| Setting | Description |
| --- | --- |
| `title` | Title of the app per language, as set in the `app.cfg` of your app. `default` is used for all languages which are not listed. |
| `colors` | Colors of the light and dark theme as hex values like `#0E42A0`. The names are the names of the color roles of the Material color scheme. Invalid or missing values use the default colors. The card uses `surfaceContainerHigh`, the list of the player `surfaceContainer`, the buttons, the record count and the playing record `secondaryContainer` and `onSecondaryContainer`. `outline`, `surfaceContainerHighest`, `onPrimary`, `primaryContainer` and `onPrimaryContainer` are no longer used by the pages and can be left out. |

Set `MEDIA_STYLING` in the `.env` file to the path of the file and restart the service, see below. Without the setting or with a missing or invalid file the defaults are used.

## Update .env file and start service
Update the required values in the `~/medialib/.env` file.

:::info Actual Version
Actual docker image can be found on [docker-hub](https://hub.docker.com/r/w3kod3/wekode.mml.media/tags).
:::

```bash {5,8,10}
cat .env

## media configuration section
## The docker tag to be used.
MEDIA_VERSION=1.2.1
## Path and name on host machine where the appsettings is stored.
## for example /app/config/appsettings.json
MEDIA_APPSETTINGS=/home/mml/medialib/media/appsettings.json
## Path to the folder on host where to backup the uploaded and indexed records.
VOL_RECORDS=/home/mml/medialib/media/records
## Optional. Path to a folder on host, to which the records are backed up as MP3 with their tags, e.g. a mounted share of a NAS.
# BACKUP_PATH=/mnt/mml-backup
## The path where the federation keys and the keys of the livestream credentials of the media service are stored.
MEDIA_SECRETS_PATH=/home/mml/medialib/media/secrets
## Optional. Path and name on host machine where the styling of the share pages is stored.
#MEDIA_STYLING=/home/mml/medialib/media/styling.json
## Optional. Path to the file on host with the secret to encrypt the federation keys stored in MEDIA_SECRETS_PATH.
#FEDERATION_KEY_SECRET_FILE=/home/mml/medialib/media/federation.secret
## Optional. Folder on host, where the service creates the secret of the livestream credentials. Default ./media/livestream-key.
# LIVESTREAM_KEY_PATH=/home/mml/medialib/media/livestream-key
## Optional. Path to the file on host with an own secret of the livestream credentials instead of the created one.
# LIVESTREAM_KEY_SECRET_FILE=/home/mml/medialib/media/livestream.secret

## livestream configuration section
## Optional. Set to "livestreams" to offer livestreams. All settings below are only used then.
COMPOSE_PROFILES=livestreams
## Required for livestreams. Addresses of this host for listening to livestreams in real time, separated by commas: the LAN address
## of the host and, for listening from outside, the public address or domain.
LIVESTREAM_HOSTS=192.168.1.10,mml.example.com
## Optional. UDP port of the media of livestreams. Default 8189.
# LIVESTREAM_UDP_PORT=8189
## Optional. Shares the TLS port of the reverse proxy with the media of livestreams. Usually 443.
# LIVESTREAM_TCP_PORT=443
## Optional. Memory limit of the media server of livestreams. Default 1g.
# MEDIAMTX_MEMORY=1g
```

The signing keys of the [federation](../../concepts/federation.mdx) are created automatically in `MEDIA_SECRETS_PATH`. Keep this folder when updating the service, otherwise partners have to load new keys. The folder must be writable by the [docker user](./01-prepare-server.md#create-mml-user); the service cannot create keys otherwise and federation requests fail.

The secret in the file `FEDERATION_KEY_SECRET_FILE` encrypts the stored keys. Create it like the [secrets of the identity service](./02-certificates-and-keys.md#encryption-and-signing), e.g. `openssl rand -base64 32 > media/federation.secret`. `FEDERATION_KEY_SECRET` with the secret itself is still supported, if no file is configured. Keys stored without encryption are encrypted automatically when the secret is set later. If the secret is changed or removed, existing encrypted keys cannot be read anymore and the service reports an error. In this case delete the files in `MEDIA_SECRETS_PATH`: new keys are created and partners load them automatically.

The secret of the [livestream credentials](#livestreams) encrypts their keys. On the first start the service creates it in the folder `LIVESTREAM_KEY_PATH`, which is another folder than `MEDIA_SECRETS_PATH`, so a copy of the keys alone does not reveal the credentials. The folder must be writable by the [docker user](./01-prepare-server.md#create-mml-user), otherwise the service does not start and logs the reason. To use an own secret, set `LIVESTREAM_KEY_SECRET_FILE` to a file with at least 16 characters, e.g. created with `openssl rand -base64 32 > media/livestream.secret`. Do not change or lose the secret: the stored credentials can not be decrypted anymore and have to be entered again.

With livestreams `LIVESTREAM_HOSTS` is required, the media server does not start without it. Enter the LAN address of the host, e.g. `192.168.1.10`, and for listening from outside its public address or domain, e.g. `mml.example.com`, separated by commas. Do not enter docker addresses. The apps receive these addresses to connect to the media server directly. In the local network listeners get the livestreams in real time, if the UDP port `LIVESTREAM_UDP_PORT` is open in the firewall of the host, e.g. `sudo ufw allow 8189/udp`. For real time from outside, either forward the UDP port in the router or share the TLS port of the reverse proxy with `LIVESTREAM_TCP_PORT`, see [Reverse proxy](./05-reverse-proxy.md#livestreams). Without both, listeners outside the local network get the livestreams with 1 to 3 seconds delay. The variants with their setup and tests are described in [Livestreams in the network](../../concepts/livestreams/network.mdx).

Set user rights of the folders to the [docker user](./01-prepare-server.md#create-mml-user) and start the service.

```bash
mkdir -p media/secrets media/livestream-key
chmod 700 media/livestream-key
sudo chown -R 1001:1001 media/
sudo chown -R 1001:1001 media/records
sudo chown -R 1001:1001 media/secrets
sudo docker compose up wekode.mml.media -d
```

## Backup folder

This step is optional. Media can [back up the records](../../concepts/backup.mdx) with their tags to a folder of the host. Any folder works, which can be mounted on the host:

| Target | Way |
| --- | --- |
| NAS, e.g. Synology or QNAP | Share mounted with SMB or NFS |
| Second disk | Its folder |
| Nextcloud, OneDrive, S3 and others | Mounted with [rclone](https://rclone.org/commands/rclone_mount/) |

Mount the target on the host, not in the container, so its credentials stay on the host. The [docker user](./01-prepare-server.md#create-mml-user) with the id `1001` must be able to create, rename and delete files in it. Media deletes only its own temporary files.

**SMB:** Install `cifs-utils`, store the credentials in a file only root can read and add the share to `/etc/fstab`:

```bash
sudo apt install cifs-utils
sudo mkdir -p /mnt/mml-backup
sudo nano /root/.smb-mml
```

```ini title="/root/.smb-mml"
username=<user>
password=<password>
```

```bash title="/etc/fstab"
//<nas>/<share> /mnt/mml-backup cifs credentials=/root/.smb-mml,uid=1001,gid=1001,file_mode=0660,dir_mode=0770,iocharset=utf8,soft,_netdev,nofail,x-systemd.mount-timeout=30s 0 0
```

```bash
sudo chmod 600 /root/.smb-mml
sudo systemctl daemon-reload
sudo mount /mnt/mml-backup
```

**NFS:** Install `nfs-common` and give the user `1001` the rights to write on the NAS:

```bash title="/etc/fstab"
<nas>:/<export> /mnt/mml-backup nfs soft,timeo=100,_netdev,nofail,x-systemd.mount-timeout=30s 0 0
```

**Cloud storage:** Configure the remote with `sudo rclone config --config /etc/rclone.conf`, link rclone as mount helper with `sudo ln -s /usr/bin/rclone /sbin/mount.rclone` and create the folder for its cache:

```bash title="/etc/fstab"
<remote>:<folder> /mnt/mml-backup rclone rw,nofail,_netdev,args2env,config=/etc/rclone.conf,cache_dir=/var/cache/rclone,vfs_cache_mode=writes,uid=1001,gid=1001,allow_other 0 0
```

With `vfs_cache_mode=writes` rclone uploads files after Media has written them. Media then shows a record as backed up, before it has arrived in the cloud.

`soft` ends requests with an error, if the NAS does not answer, instead of waiting forever. `nofail` starts the server without the NAS, which is then not mounted again by itself. The [example](../../concepts/backup.mdx#example-mount-a-nas-without-blocking-the-start-of-the-server) explains the options and adds a job, which mounts the share later.

Check, that the docker user can write, set the path in `~/medialib/.env` and recreate the service:

```bash
sudo -u '#1001' sh -c 'touch /mnt/mml-backup/test && mv /mnt/mml-backup/test /mnt/mml-backup/test2 && rm /mnt/mml-backup/test2' && echo ok
```

```bash title=".env"
BACKUP_PATH=/mnt/mml-backup
```

```bash
sudo docker compose up wekode.mml.media -d
```

Then turn the backup on in the admin app with **Settings → Upload → Backup → Use the backup**.

- Mount the share before you turn the backup on. The first time Media cannot know, whether the folder should be a network drive; compare the size shown in the settings with the size of the NAS.
- A share, which is mounted again later, is visible in the container without a restart. Docker Desktop does not support this, restart the container there.
- Do not use automounts, e.g. `x-systemd.automount`, because Media then sees another kind of drive.
- `BACKUP_PATH` may be a subfolder of the share, e.g. one per instance. If the folder does not exist, Docker creates it on the host and it belongs to root.
- For a second local disk set `BACKUP_PATH` to its mount point. Media does not notice, that the disk is missing, if only a subfolder of it is used.
- Links in the backup folder are not followed for security reasons.

If the folder does not answer, Media waits 10 seconds, before the settings show it as not reachable. Change it with `Backup:Timeout` in the `appsettings.json`, e.g. `"Backup": { "Timeout": "00:00:20" }`.

## Check

```bash
sudo docker compose ps wekode.mml.media
sudo docker compose logs wekode.mml.media
```

The container is running and the log shows no errors, e.g. about the `INSTANCE` name, the database or the message bus.

**Next:** [Step 8: Start and first admin](./08-start-and-first-admin.md)
