---
title: 4.1.0
slug: /changelogs/4.1.0
sidebar_position: 1
---

# Release 4.1.0

Existing installations follow the [upgrade guide](#upgrade-from-402) at the end of this page.

## Deployment

### New features

- [Installer](../setup/backend/installer.md) for new installations, updates, settings and backups, in the browser or the terminal.
- Media server for [livestreams](../concepts/livestreams/index.mdx) in real time. It is optional and off by default.
- Optional folder for the [backup of records](../concepts/backup.mdx), e.g. on a NAS.
- The reverse proxy requests and renews its [certificate automatically](../setup/backend/02-certificates-and-keys.md#automatic-certificate), if you want.
- The reverse proxy serves the [privacy policy and legal information](../setup/backend/05-reverse-proxy.md#privacy-policy-and-legal-information).
- Uploads up to 2 GB are allowed by default.

### Bug fixes

- Identity and Media wait on start until the database and the message bus are ready.
- Messages of the message bus are kept when its container is removed.
- The databases are created on a new installation.

### Breaking changes

- The deployment files have to be replaced and a new folder is required, see [step 3](#3-replace-the-deployment-files) and [step 4](#4-create-the-new-folders) of the upgrade.
- The database uses another image, which is set in `POSTGRES_IMAGE`. `POSTRES_VERSION` is no longer used, see [step 5](#5-update-the-env-file) of the upgrade.

## Identity and Media

### New features

- New devices receive data only after an admin [approved](../concepts/clients.mdx#approval) them, optionally with a [confirmation code](../concepts/clients.mdx#confirmation-code). Registered devices stay approved.
- [Roles and permissions](../concepts/admins.mdx#roles-and-permissions) for admins.
- Admins can [reset the password](../concepts/admins.mdx#reset-a-password) of other admins and manage their [sessions](../concepts/admins.mdx#sessions).
- [Livestreams](../concepts/livestreams/index.mdx) in real time from many sources, e.g. internet radio, sound cards, OBS, BUTT and cameras, also with video.
- [AI processing](../concepts/ai.mdx): transcripts, suggestions for titles and languages, search in spoken words and similar records. It is optional and off by default.
- [Catalog](../concepts/records.mdx#catalog) for genres, artists and albums and a [cover library](../concepts/records.mdx#cover-library).
- [Backup of records](../concepts/backup.mdx) to a NAS or another folder.
- More [formats](../concepts/records.mdx#formats) for uploads, e.g. M4A, FLAC, Ogg and WAV. They are converted to MP3.
- Records can have several [languages](../concepts/records.mdx#languages), 150 languages are supported.
- Anonymous [listening statistics](../concepts/statistics.mdx) and the [online status](../concepts/statistics.mdx#online-status) of devices.
- Backup of the [offline playlists](../concepts/offline_playlists.mdx#backup-on-the-server) and [settings](../concepts/clients.mdx#settings-backup) of devices, which can be moved to a new device.
- [Privacy consent](../concepts/clients.mdx#privacy-consent) of users and a copy of their [stored data](../concepts/clients.mdx#stored-data).
- Share links can allow listening in the browser, see [Download links](../concepts/sharing.mdx#download-links). Downloaded files contain the current tags and the cover.
- [Share rules](../concepts/sharing.mdx#who-may-share) can have a name.
- Users can [hide groups](../concepts/groups.mdx#hide-groups-in-the-app), and filters can be inverted.
- [Waveform](../concepts/records.mdx#waveform) of records for the players.
- [Storage usage](../setup/backend/operations.md#storage-usage) of the server.

### Bug fixes

- **Security:** the login of admins and devices is better protected against guessed passwords and reused requests.
- **Security:** changed groups, withdrawn permissions and ended sessions take effect at once.
- **Security:** registration codes expire reliably and can be used only once.
- **Security:** the address of livestream sources and the names of groups are no longer visible to devices.
- **Security:** known vulnerabilities in used packages are fixed.
- Short outages of the database or the message bus no longer crash the services, see [Operations](../setup/backend/operations.md#outages-of-the-database-or-the-message-bus).
- **Next** and **Previous** follow the order of the list and keep the search and the filters.
- Random playback reaches every record.
- Filters by the names of artists, genres or albums no longer fail.
- Saving a device, record or livestream no longer changes its groups.
- Files with the same name can be uploaded at the same time.
- Records with a high track number no longer get a wrong date.
- Choosing another genre for a bitrate removes it from the old genre.
- When a device or an admin is deleted, the share links are deleted as well.

### Changes

- New records are always compressed, with 192 kbit/s by default.
- Unused genres, artists, albums and covers are no longer deleted automatically.
- Upper and lower case no longer creates duplicate genres, artists and albums.
- **Logout** of an admin ends only the session of the current device.
- The [share pages](../setup/backend/07-media.md#style-the-share-pages) have a new design and are available in Ukrainian.
- The login of mobile apps before 4.1.0 is deprecated. The next major release will no longer accept it, so update the mobile app before.

### Breaking changes

- Apps before 4.1.0 can not play livestreams anymore.
- Existing livestreams lose the credentials in their address, they have to be entered again.
- Records with invalid tags can no longer be saved, see [Validation of tags](../concepts/records.mdx#validation-of-tags). Admin apps before 4.1.0 show no message for them.

## Admin app

### New features

- New look: entries open next to the list, and the app can be used with the keyboard.
- [Appearance and language](../concepts/appearance.mdx) can be chosen, including dark mode, color palettes and Ukrainian. They are [stored for each admin](../concepts/admins.mdx#personal-settings) on the server.
- Approval of new devices with an optional confirmation code.
- Management of [roles](../concepts/admins.mdx#roles-and-permissions), signed-in devices and passwords of other admins.
- [Tag and upload raw files](../concepts/records.mdx#tagging-raw-files) without an external tag editor.
- **Library** with the [catalog](../concepts/records.mdx#catalog) and the [cover library](../concepts/records.mdx#cover-library).
- Known values are suggested while typing artists, albums and genres.
- [Backup of records](../concepts/backup.mdx) and [AI processing](../concepts/ai.mdx) can be set up and monitored.
- [Livestreams](../setup/administration-app.mdx#livestreams) show their state and listeners live, can be tested, started, stopped and listened to.
- [Statistics](../concepts/statistics.mdx) with export as PDF or CSV.
- The list of devices shows who is online and listening.
- The data of an old device, including playlists and settings, can be copied to a new one.
- Selection filters can be inverted.
- Notice when the storage of the server is nearly full.
- Updates on Windows are installed automatically.
- New app icon.

### Bug fixes

- Unsaved changes are no longer lost without a question.
- The dialogs to choose files and folders no longer freeze the app on Windows.
- Lists show a scrollbar again and no longer jump while loading.
- Text can be selected with the mouse.
- Uploads start, even if another page is opened meanwhile.
- The app stays connected and repeats requests after the login was renewed.
- Removing all accepted genres or albums of the tag validation accepts every value again.
- The tag **Inactive** in the list of devices can be turned off with a click.
- Changing only the period of an announcement can be saved.
- Screen readers keep working on Windows.
- Missing Russian texts are added.

### Breaking changes

- Customized apps can no longer replace the colors, see [Fork and release](../customize/fork-and-release.md#customize).

## Mobile app

### New features

- New [player](../setup/app.md#player) with waveform, mini player, next records, text and similar records.
- [Livestreams](../setup/app.md#livestreams) in real time, also with video. The list shows which ones are live.
- [Appearance and language](../concepts/appearance.mdx) can be chosen, including dark mode, color palettes and Ukrainian.
- Waiting screen until an admin approves a new device.
- The search finds records by their spoken words, see [AI processing](../concepts/ai.mdx#search-and-similar-records).
- Offline playlists and settings can be backed up on the server.
- **Privacy & backup** in the settings: users decide what they share, see [Privacy consent](../concepts/clients.mdx#privacy-consent).
- **My stored data** shows and exports the data of the device.
- Groups can be hidden and filters inverted.
- Share links can allow listening in the browser.
- Lists have a scrollbar to jump through long lists.
- Better support of large fonts and screen readers.
- New app icon.

### Bug fixes

- **Security:** the app asks before it connects to another server and warns of foreign QR codes.
- The app starts faster and no longer waits for the server.
- The registration is kept if the secure storage of Android fails temporarily.
- Lists load reliably over mobile data.
- Offline playlists with more than 100 records are shown completely.
- Interrupted downloads are no longer treated as complete, and a failed record no longer stops the others.
- A record can be saved in several playlists.
- Playlists can be played, edited and deleted in the grid.
- Playback starts without delay after a longer break.
- The app no longer crashes if the player is closed while a record is loading.
- Playback works again without a restart after an error of the audio service.
- The playing record stays marked in the list.
- Album and day headers are no longer shown twice.
- Random playback of a playlist reaches every record.
- Android Auto no longer repeats records in long lists.
- Livestreams are shown again as soon as the server can be reached.
- Share links no longer show an error when they are opened.
- Some languages show the correct flag.
- A change of the system language is shown at once.

### Changes

- [Announcements](../concepts/announcements.mdx#announcements-in-the-app) are shown in a banner above the list instead of a dialog.
- **Share link to the search** is now called **Share filter link**, see [Sharing](../concepts/sharing.mdx#links-to-searches-and-playbacks).
- Android devices with a version before 3.0.0 have to open a version between 3.0.0 and 4.0.2 once before the update, otherwise they must be registered again.
- Customized iOS apps are built with Xcode 27 and without CocoaPods, see [iOS workflow](../customize/ios.md#workflow).

### Breaking changes

- Customized apps can no longer replace the colors, see [Fork and release](../customize/fork-and-release.md#customize).

## Demo

- The demo contains livestreams, texts of records, similar records and inverted filters.
- Security updates are installed.

## Documentation

- New start page.
- New pages for the [installer](../setup/backend/installer.md), [livestreams](../concepts/livestreams/index.mdx), [AI processing](../concepts/ai.mdx) and the [backup of records](../concepts/backup.mdx).

## Upgrade from 4.0.2

:::tip Installer
The [installer](../setup/backend/installer.md#update) does steps 1 to 7 for you and shows what is left to do. The following steps describe the manual upgrade.
:::

This guide assumes the [folder layout](../setup/backend/index.md#folder-layout) of the setup: all files are in `~/medialib`, the reverse proxy in `proxy`. If your `.env` file uses other paths, adjust the commands. Coming from 4.0.0 or 4.0.1, also read the upgrade notes of [4.0.1](./release-4.0.1.md#upgrade-from-400) and [4.0.2](./release-4.0.2.md#upgrade-from-401).

| Step | What you do | Required |
| --- | --- | --- |
| [1](#1-check-the-version-of-the-database) | Check the version of the database | yes |
| [2](#2-stop-the-access-and-create-a-backup) | Stop the access and create a backup | yes |
| [3](#3-replace-the-deployment-files) | Replace the deployment files | yes |
| [4](#4-create-the-new-folders) | Create the new folders | yes |
| [5](#5-update-the-env-file) | Update the `.env` file | yes |
| [6](#6-start-the-database-and-enable-the-semantic-search) | Start the database and enable the semantic search | yes |
| [7](#7-start-all-services-and-check-them) | Start all services and check them | yes |
| [8](#8-update-the-apps) | Update the apps | yes |
| [9](#9-check-your-settings) | Check your settings and the privacy policy | yes |
| [10](#10-use-new-functions) | Livestreams, backup of records, AI | optional |
| [11](#11-update-customized-apps) | Update customized apps | only with own apps |

The backend is not reachable from step 2 to step 7. `identity/appsettings.json` and `media/appsettings.json` need no changes, all new settings have defaults. Registered devices stay registered and approved.

### 1. Check the version of the database

```bash
cd ~/medialib
sudo cat db/data/PG_VERSION
```

Note the number, e.g. `18`. You need it in step 5.

### 2. Stop the access and create a backup

Stop the reverse proxy and Identity, so nothing changes anymore. Media keeps running and processes the remaining messages.

```bash
sudo docker compose stop wekode.mml.reverseproxy wekode.mml.identity
sudo docker compose exec wekode.mml.mbus rabbitmqctl list_queues name messages
```

Continue, when `mml.media.queue` shows `0`. Otherwise wait and repeat the second command. The message bus moves to a new volume, messages left in the queue would be lost.

Stop all services and back up the whole folder without the records:

```bash
sudo docker compose down
sudo tar --numeric-owner --exclude=./media/records -czpf ../medialib-4.0.2.tar.gz .
sudo chmod 600 ../medialib-4.0.2.tar.gz
ls -lh ../medialib-4.0.2.tar.gz
```

The backup contains the databases, the configuration, the certificates and all keys, so store it safely. If `PGDATA_VOL` or other paths in `.env` are outside of `~/medialib`, back them up as well. Back up the records as usual.

:::caution Do not skip the backup
The databases are changed on the first start of 4.1.0, e.g. the languages of all records are converted and the urls of livestreams are moved. The only way back to 4.0.2 is this backup, see [Go back to 4.0.2](#go-back-to-402).
:::

### 3. Replace the deployment files

Download the files of 4.1.0 into a new folder:

```bash
for file in docker-compose.yml reverse-proxy/default.conf.template reverse-proxy/15-mml-listen.sh mediamtx/mediamtx.yml media/styling.json; do
  curl -fsSL --create-dirs -o "upgrade-4.1.0/$file" "https://raw.githubusercontent.com/we-kode/mml.deployment/4.1.0/$file" || echo "FAILED: $file"
done
```

If no line starts with `FAILED`, replace the old files:

```bash
sudo mkdir -p mediamtx
sudo cp upgrade-4.1.0/docker-compose.yml docker-compose.yml
sudo cp upgrade-4.1.0/mediamtx/mediamtx.yml mediamtx/mediamtx.yml
sudo cp upgrade-4.1.0/reverse-proxy/default.conf.template proxy/default.conf.template
sudo cp upgrade-4.1.0/reverse-proxy/15-mml-listen.sh proxy/15-mml-listen.sh
sudo chmod +x proxy/15-mml-listen.sh
```

- **Own changes in `docker-compose.yml`:** move them to a `docker-compose.override.yml`, so the next update does not overwrite them. The old file is in the backup.
- **Own changes in `default.conf.template`:** add them again, but leave out own `location` blocks for `/privacy` and `/legal`. The new template serves these pages itself.
- **`styling.json` of the share pages:** if you never changed it, replace it with the first command below. If you changed it, keep it and take over the title `uk` and the color roles `surfaceContainer`, `surfaceContainerHigh`, `secondaryContainer` and `onSecondaryContainer` from the new file. The roles `surfaceContainerHighest` and `primaryContainer` are no longer used, set your colors in `surfaceContainerHigh` and `secondaryContainer` instead.

```bash
sudo cp upgrade-4.1.0/media/styling.json media/styling.json
```

### 4. Create the new folders

```bash
sudo mkdir -p proxy/staticfiles media/livestream-key
sudo chown -R 1001:1001 proxy media/livestream-key
sudo chmod 700 media/livestream-key
sudo cp -n /etc/ssl/certs/ca-certificates.crt certs/
```

- `media/livestream-key` is required, also if you do not use livestreams: Media stores the secret of the livestream credentials there and does not start, if the folder is not writable.
- `proxy/staticfiles` contains the optional pages `privacy.html` and `legal.html`, see [Privacy policy and legal information](../setup/backend/05-reverse-proxy.md#privacy-policy-and-legal-information).
- `certs/ca-certificates.crt` lets Media connect to `https` sources of livestreams, see [Trusted root certificates](../setup/backend/02-certificates-and-keys.md#trusted-root-certificates). An existing file is kept.

### 5. Update the .env file

Open the file with `sudo nano .env` and change these variables:

| Variable | Change |
| --- | --- |
| `IDENTITY_VERSION` | Set to `4.1.0`. |
| `MEDIA_VERSION` | Set to `4.1.0`. |
| `POSTGRES_IMAGE` | Add it with the number of step 1, e.g. `pgvector/pgvector:pg18` for `18` or `pgvector/pgvector:pg17` for `17`. |
| `POSTRES_VERSION` | Remove it, it is no longer used. |
| `FILE_UPLOAD_LIMIT` | Remove it to use the new default `2g`, or keep your own value. Smaller values prevent the upload of large raw files. |

With version `18` the lines look like this:

```bash title=".env"
IDENTITY_VERSION=4.1.0
MEDIA_VERSION=4.1.0
POSTGRES_IMAGE=pgvector/pgvector:pg18
```

:::caution Keep the major version of the database
A database does not start with the image of another major version. Do not combine this upgrade with an [update of PostgreSQL](../setup/backend/operations.md#update-database). If you used an own image before, e.g. `18-alpine`, keep it with `POSTGRES_IMAGE=postgres:18-alpine`. Then the semantic search is not available and you skip the second command of step 6.
:::

All other new variables are optional, see step 10. Check the file, the command prints nothing if everything is correct:

```bash
sudo docker compose config -q
```

### 6. Start the database and enable the semantic search

```bash
sudo docker compose up -d --wait wekode.mml.db
sudo docker exec wekode.mml.db sh -c 'PGPASSWORD="$(cat "$POSTGRES_PASSWORD_FILE")" psql -U "$(cat "$POSTGRES_USER_FILE")" -d media -c "CREATE EXTENSION IF NOT EXISTS vector;"'
```

The second command answers with `CREATE EXTENSION`. It runs as root database user, because the user of Media may not enable extensions. If your media database has another name in `db/config/media.conf`, replace `-d media`.

### 7. Start all services and check them

```bash
sudo docker compose pull
sudo docker compose up -d
sudo docker compose ps
```

The databases are migrated automatically on the first start. All services are `Up`, `wekode.mml.db` and `wekode.mml.mbus` are `healthy`. Check the logs for errors:

```bash
sudo docker compose logs wekode.mml.identity wekode.mml.media
```

Then check that Identity can be reached. Use the `APP_KEY` of `identity/appsettings.json`. The answer is a JSON document, without the key it is `401`.

```bash
curl https://<your-domain>:<SSL_PORT>/.well-known/openid-configuration -H "App-Key: <app_key>"
```

| Problem | Solution |
| --- | --- |
| The database restarts, its log contains `database files are incompatible with server` | `POSTGRES_IMAGE` has the wrong major version, see steps 1 and 5. |
| Media restarts, its log contains `the secret can not be created` | The folder `media/livestream-key` is missing or not writable, see step 4. |
| The reverse proxy restarts, its log contains `15-mml-listen.sh is missing or not executable` | Repeat the copy and `chmod +x` of step 3. |
| Media logs `The extension 'vector' (pgvector) could not be enabled` | Repeat the second command of step 6 and restart Media with `sudo docker compose restart wekode.mml.media`. |

If everything works, remove the old urls of livestreams, which can contain credentials, from the files of the database:

```bash
sudo docker exec wekode.mml.db sh -c 'PGPASSWORD="$(cat "$POSTGRES_PASSWORD_FILE")" psql -U "$(cat "$POSTGRES_USER_FILE")" -d media -c "VACUUM FULL livestreams;"'
```

Users added to RabbitMQ by hand have to be added again. The user of `rabbitmq.conf` is created automatically.

### 8. Update the apps

1. Install the admin app 4.1.0 on all computers and log in again, if it asks for it. Older versions show no message for records with invalid tags and functions, which the server rejects for restricted admins. On Linux the `.deb` package needs `libmpv2` or `libmpv1`, `apt` installs it automatically.
2. Update the registration app, if you use it.
3. Release the mobile app 4.1.0. Older versions keep working, but can not play livestreams anymore and show an empty list instead of the waiting screen after a new registration. Android devices with a version before 3.0.0 have to open a version between 3.0.0 and 4.0.2 once before, otherwise they must be registered again.

### 9. Check your settings

- **Bitrate:** new records are compressed with 192 kbit/s, if no bitrate is set. If you uploaded without compression before, set another one in **Settings → Upload**.
- **Livestreams:** livestreams with user name, password or token in their url have lost them. Open each of them and enter the credentials again. Livestreams need the media server of step 10.
- **Admins:** all existing admins are superadmins, so nothing changes for them. To restrict admins, create [roles](../concepts/admins.mdx#roles-and-permissions) and assign them.
- **Languages:** different spellings of a language, e.g. `German` and `Deutsch`, are merged. Create saved filters and shared searches with a merged spelling again.
- **External proxy:** raise its upload limit to `FILE_UPLOAD_LIMIT`, e.g. `client_max_body_size 2g;`, see [SSL termination at an external proxy](../setup/backend/operations.md#ssl-termination-at-an-external-proxy). For uploads the server needs free temporary space of twice the size of the largest file.
- **Statistics:** the anonymous listening statistics are on. Turn them off in **Settings → Statistics**, if you do not want them.
- **Privacy policy:** add the consent, the listening statistics, the online status and the backup of favorites and settings, see the [example](../concepts/statistics.mdx#privacy-policy).
- **Backup:** include the new folder `media/livestream-key` in your backups, but store it separated from `MEDIA_SECRETS_PATH` and the database, see [Livestreams](../setup/backend/07-media.md#livestreams).

### 10. Use new functions

All functions are optional and can be set up at any time later.

**Livestreams:** They need the new media server. Without it, existing livestreams can not be played anymore. Add to `.env` the address of the server in the local network and, for listening from outside, its public domain:

```bash title=".env"
COMPOSE_PROFILES=livestreams
LIVESTREAM_HOSTS=192.168.1.10,mml.example.com
```

Open the UDP port in the firewall of the server and start the media server:

```bash
sudo ufw allow 8189/udp
sudo docker compose up -d
```

Listeners outside get the livestreams with 1 to 3 seconds delay. For real time, forward the UDP port in the router or share the TLS port with `LIVESTREAM_TCP_PORT`, see [Livestreams in the network](../concepts/livestreams/network.mdx).

**Backup of records:** Mount the share of the NAS on the server and set `BACKUP_PATH`, see [Backup folder](../setup/backend/07-media.md#backup-folder). Existing records are not backed up automatically: select them in the admin app and choose **Back up**, or link their existing files. Mention the backup in your privacy policy, because its files are kept, when a record is deleted.

**AI processing:** Configure it in the admin app, see [AI processing](../concepts/ai.mdx). Describe it in your privacy policy, if audio or texts are sent to a cloud provider.

### 11. Update customized apps

Only if you build own apps from a [fork](../customize/fork-and-release.md):

1. Update the backend first.
2. Add `appTitle_uk` to `app.cfg` and delete `lib_color_schemes.g.dart` from `config`. Your apps use the new default colors afterwards, see [Customize](../customize/fork-and-release.md#customize).
3. iOS: change `runs-on` of the job `build-ios` to `xcode-27`, add the step that shows the Xcode and iOS SDK version and remove an own `ios/Podfile`, see [iOS workflow](../customize/ios.md#workflow).

### Go back to 4.0.2

If the upgrade fails and you can not solve the problem, restore the backup of step 2. Everything changed since then is lost, e.g. new records and registrations.

```bash
cd ~/medialib
sudo docker compose down
sudo mv db/data db/data-4.1.0
sudo tar --numeric-owner -xzpf ../medialib-4.0.2.tar.gz
sudo docker compose up -d
```

Remove `db/data-4.1.0`, when 4.0.2 works again. After a successful upgrade, remove the folder `upgrade-4.1.0` and, after some days, the backup `medialib-4.0.2.tar.gz`.
