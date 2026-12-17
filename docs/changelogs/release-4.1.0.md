---
title: 4.1.0
slug: /changelogs/4.1.0
sidebar_position: 0
---

# Release 4.1.0

:::note
4.1.0 is not released yet. This page collects the changes for the next release.
:::

## Deployment

### New features

- The initial script of the media database enables the extension `vector`, if the image offers it. See [Database](../setup/backend/03-database.md#update-env-file-and-start-service).
- The reverse proxy serves the privacy policy at `/privacy` and the legal information at `/legal` as static pages from `CONF_TEMPLATE/staticfiles`. Before, the proxy forwarded these paths to Media, which answered with `401`, so the mobile app 3.0.9 showed an error instead of the privacy policy. A missing page answers with `404`.
- The database and the message bus have healthchecks. Identity and Media start only when both accept connections. Before, they could start too early and restarted until the database and the message bus were ready.
- The new service `wekode.mml.mediamtx` (MediaMTX 1.22.1, pinned by digest) delivers livestreams with WebRTC in real time and with low latency HLS as fallback. It is only started with `COMPOSE_PROFILES=livestreams`. It runs read only, without capabilities, with a memory limit (`MEDIAMTX_MEMORY`) and in its own network `wekode.mml.livestream`, which it only shares with Media and the reverse proxy, so it can not reach the database, the cache, the message bus or Identity. Only the UDP port `LIVESTREAM_UDP_PORT` (default 8189) is published, its api, RTSP and the other servers stay in the docker network or are switched off. The reverse proxy forwards only WHEP and WHIP of livestreams (`/livestream/webrtc/live/{id}/whep|whip`) and their HLS (`/livestream/hls/live/{id}/`), answers all other paths below `/livestream/` with `404`, sets `Secure`, `HttpOnly` and `SameSite=Strict` on the cookies of HLS, does not log HLS requests and allows `PATCH`. The shared TLS port limits connections to 20 per address. `LIVESTREAM_RTMP` and `LIVESTREAM_SRT` let encoders send with RTMP or SRT, both are off by default. The reverse proxy forwards `PUT /livestream/ingest/{id}` of broadcast software without buffering. `LIVESTREAM_TCP_PORT` shares the TLS port of the proxy with the media of livestreams, so listeners outside get real time without an additional port forwarding. See [Media server of the livestreams](../setup/backend/07-media.md#media-server-of-the-livestreams) and [Reverse proxy](../setup/backend/05-reverse-proxy.md#livestreams).

### Breaking changes

- `docker-compose.yml`, `default.conf.template` and `15-mml-listen.sh` have to be copied, see step 10 of the upgrade. With livestreams `LIVESTREAM_HOSTS` is required, the media server does not start without it.
- The database runs the image `pgvector/pgvector:pg18` by default, PostgreSQL 18 with the extension pgvector for the semantic search. `POSTRES_VERSION` is no longer used, the image is set in the new variable `POSTGRES_IMAGE`. A database with another major version does not start with the new default, set `POSTGRES_IMAGE` to the matching image, see step 12 of the upgrade.

### Bug fixes

- The message bus stores its data in the named volume `wekode.mml.mbus.data`. Before, the data was in an anonymous volume and was lost with `docker compose down` or when the container was removed. Events for groups and clients that Media had not received yet were lost, e.g. a blocked client kept its share links. Existing `.env` files keep working without changes.

## Identity and Media

### New features

- Optional AI processing of records: transcription, preparation with a prompt per genre, one generated title of at most 7 words for records titled by their file name, full-text search in transcripts and, with pgvector, semantic search and similar records. Only OpenAI compatible APIs are used (`/v1/audio/transcriptions`, `/v1/chat/completions`, `/v1/embeddings`). Long recordings are split into segments and prepared in parts with an outline of the whole recording, answers are never limited. New endpoints of admins: `GET`/`POST /api/v2.0/media/ai/settings` (API keys only written and stored encrypted), `POST /api/v2.0/media/ai/test/{transcription|chat|embedding}` (tests the settings in the body before they are saved), `GET`/`POST /api/v2.0/media/ai/templates`, `DELETE /api/v2.0/media/ai/templates/{id}`, `GET`/`POST /api/v2.0/media/ai/genres`, `POST /api/v2.0/media/ai/jobs` (body with `failedOnly`, `filter`, `skip` and `take`), `POST /api/v2.0/media/ai/jobs/{recordId}/retry`, `DELETE /api/v2.0/media/ai/jobs/{recordId}` (cancels a pending or running job), `POST /api/v2.0/media/ai/backfill`, `POST /api/v2.0/media/ai/reprocess` and `PUT /api/v2.0/media/record/{id}/transcript`. New endpoints of clients and admins: `GET /api/v2.0/media/ai/status`, `GET /api/v2.0/media/record/{id}/transcript` and `GET /api/v2.0/media/record/{id}/similar`. Records return `hasTranscript`. The search of `record/list` and `record/listFolder` also finds the words of transcripts and semantic matches. Settings starting with `Ai` are no longer read or written by `/api/v2.0/media/settings/{key}`. Transcripts are not sent to partner instances. The migration adds the tables `record_transcripts`, `ai_jobs`, `ai_prompt_templates`, `ai_genre_settings` and the column `title_from_file_name` of `records` and runs automatically on start; the table `record_embeddings` is created on start, if the database offers pgvector. See [AI processing](../concepts/ai.mdx).
- On start, the log shows `'TLS:Cert' configured. Listening on https.`, if a certificate is configured. Without a certificate it still shows that the service listens on http.

- Share links can allow listening to their records in the browser. The share page then shows a **Listen** button, which opens one player with a list of the records and their titles. The titles are only loaded on **Listen**, the page itself contains none. **Listen** uses up a single-use link; afterwards only the open page can play its records. If clients may not choose the link settings, the new client setting of the admin app applies. It is off after the update and on for new installations. New links of admins and of clients who choose the settings themselves can only be downloaded, if they are created with an older app. The migration adds the columns `allow_listening` and `listen_grant_hash` to `share_links` and runs automatically on start. See [Download links](../concepts/sharing.mdx#download-links).

- Admins see the usage of the storage of the records and of the server in the admin app. See [Storage usage](../setup/backend/operations.md#storage-usage).

- Media stores a copy of the offline playlists of clients. New endpoints of clients: `GET /api/v2.0/media/favorite/state`, `POST /api/v2.0/media/favorite/changes` (at most 500 changes), `GET /api/v2.0/media/favorite`, `GET /api/v2.0/media/favorite/{id}/entries` and `DELETE /api/v2.0/media/favorite`. Admins copy the playlists of one client to another with `POST /api/v2.0/media/favorite/transfer`. The requests of a client are limited to 300 per minute and 10 deletions per hour, above the limit Media answers with `429` and `Retry-After`. A client keeps at most 1000 playlists and 50000 saved records on the server; new playlists and records above the limit are ignored and reported with `limitReached`, deletions are always applied. When a client is deleted, Media deletes its playlists. The migration adds the tables `favorite_lists`, `favorite_entries` and `favorite_states` and runs automatically on start. See [Backup on the server](../concepts/offline_playlists.mdx#backup-on-the-server).

- Media stores a copy of the personal settings of clients. New endpoints of clients: `GET /api/v2.0/media/clientSettings`, `PUT /api/v2.0/media/clientSettings` with `{ "payload": {...}, "transferRevision": n }` and `DELETE /api/v2.0/media/clientSettings`. The payload is a json object with `version`, `categories` and `values` of at most 16 KB; Media does not interpret the values. `PUT` answers `409`, if settings were transferred to the client meanwhile. Admins copy the settings of one client to another with `POST /api/v2.0/media/clientSettings/transfer`. The requests of a client are limited to 30 per minute. When a client is deleted, Media deletes its settings. The migration adds the table `client_settings` and runs automatically on start. See [Settings backup](../concepts/clients.mdx#settings-backup).

- Media counts the plays of streamed records as anonymous statistics, the listeners of livestreams are sampled by Media itself (see below). New endpoints: `POST /api/v2.0/media/statistics/report` for clients (at most 50 plays, 60 requests per minute) and `GET /api/v2.0/media/statistics/status`, `summary`, `top` (ranked by `plays`, `time` or `skipRate`), `trends`, `discovered`, `genres`, `heatmap`, `timeline` and `unplayed` for admins. Only counters per day, hour and year are stored, never a client id. The new settings `StatisticsEnabled`, `StatisticsRetentionDays` and `StatisticsYears` are saved with the existing settings endpoint. The migration adds the tables `stats_record_daily`, `stats_livestream_daily`, `stats_hourly`, `stats_daily`, `stats_record_yearly`, `stats_livestream_yearly`, `stats_heatmap_yearly` and `stats_month_yearly` and runs automatically on start. See [Statistics](../concepts/statistics.mdx).
- Identity knows which clients are online. New endpoints of clients: `POST /api/v2.0/identity/client/heartbeat` with `{ "listening": true|false }` and `DELETE /api/v2.0/identity/client/heartbeat`. The client list returns `isOnline` and `isListening` and filters with `online`. Changes are sent at once to admins connected to the socket `/hub/client/status` (`CLIENT_STATUS_CHANGED`). The status is kept in memory only. See [Online status](../concepts/statistics.mdx#online-status).

- Livestreams have source types: internet radio, Icecast or HLS, sound card or virtual sound card of the server, channel of a channel server (a server, which lists its channels at `GET /api/v1/channels` and sends them with WHEP), WebRTC source (WHEP), OBS, browser or encoder sending with WHIP, camera or encoder pulled with RTSP or SRT, encoder sending with RTMP, SRT or RTSP and broadcast software sending like to Icecast. Credentials of sources are stored encrypted with keys in `Livestreams:KeysPath` and are never returned. The keys are encrypted with a secret, which Media creates on the first start in the new folder `LIVESTREAM_KEY_PATH` (default `./media/livestream-key`), or with an own secret in `LIVESTREAM_KEY_SECRET_FILE`. Admins remove or replace stored credentials with `removeSecret`, or remove them at once with `DELETE /api/v2.0/media/livestream/{id}/secret`, which connects the source without credentials from then on. User name, password and credential query parameters in urls, e.g. `token`, `key`, `sig`, `jwt` or `X-Amz-*`, are moved into the encrypted credentials. Put tokens, which are part of the path of an url, into the token field instead. Credentials for sending to a livestream are random, created once and only their hash is stored. `DELETE /api/v2.0/media/livestream/{id}/pushCredentials` removes them. Sources may not point to the server itself or to the other services of the deployment, see [Livestreams](../setup/backend/07-media.md#livestreams). New endpoints of admins: `POST /api/v2.0/media/livestream/{id}/start` and `/stop`, `POST /api/v2.0/media/livestream/{id}/pushCredentials`, `GET /api/v2.0/media/livestream/devices` (sound cards of the server, with `virtual=true` the sources of its PulseAudio or PipeWire server for virtual sound cards) and `POST /api/v2.0/media/livestream/channels` with `filter`, `skip` and `take`, which loads the channels of a channel server. The livestream list and `GET /api/v2.0/media/livestream/{id}` return `kind` (`0` audio, `1` video). Sound cards, channels of a channel server and broadcast software sending like to Icecast are always saved as audio. The migration adds the columns `source`, `protected_secret`, `push_secret_hash`, `enabled`, `kind` and `migrated` to `livestreams`, renames `provider_type` to `source_type`, removes `url` and runs automatically on start. Existing livestreams become internet radio sources, which connect only while somebody listens. Their url is kept without user name, password, query and fragment, so credentials have to be entered again. Admins see these livestreams as migrated.

- `POST /api/v2.0/media/livestream` returns the id of the created or changed livestream as `recordId`.
- Media sends the state of livestreams over the new SignalR hub `/hub/livestream`: `LIVESTREAM_STATUS` to admins and to apps in the groups of the livestream, `LIVESTREAM_LISTENERS` (listening clients and clients with HLS, a client with several connections counts once, admins are not counted) and `LIVESTREAM_DIAGNOSTICS` (restarts in 24 hours and last error of sources connected by Media) only to admins. `SubscribeLevels(id)` and `UnsubscribeLevels(id)` send the loudness of a livestream (`LIVESTREAM_LEVELS`, 20 times per second, overall level and 8 bands) to admins and to apps, which may listen to it. The livestream list and `GET /api/v2.0/media/livestream/{id}` return `state`, admins also receive `listeners` and `fallbackListeners`, and in the details `restarts` and `lastError`. A listening session is kept only while its app holds a connection to the hub, which closes when the token expires and is connected again by the app: sessions are ended within seconds, when the hub connection is missing for 2 minutes, the livestream is removed from the groups of the app, the app is deleted or the livestream is stopped. Hub connections of apps are closed, when their groups change or a livestream, whose loudness they subscribed, is removed from their groups. An app may play 2 livestreams at the same time (`MediaMtx:MaxSessionsPerClient`), admins have no limit. The anonymous statistics sample the started and online minutes and the listening clients of every livestream once per minute and count the different clients per hour and day with keyed hashes only in memory, without storing client ids. New endpoint of admins: `GET /api/v2.0/media/statistics/livestreams` returns per livestream the peak and average of clients listening at the same time (without admins), the share of HLS, the average of different clients per day, the average listened minutes per client and day and the availability, with values per hour for periods up to 2 days and per day otherwise. The key figure `livestreamSeconds` of `summary` is the sum of these samples. The different clients listening to any livestream are counted per hour and day as well: `heatmap` returns `averageLivestreamListeners` per cell and `timeline` returns `livestreamListeners` per day or year. The migration adds the table `stats_livestream_hourly`, the column `clients` of `stats_livestream_daily`, columns of `stats_livestream_yearly` and the livestream listeners of `stats_hourly`, `stats_daily`, `stats_heatmap_yearly` and `stats_month_yearly`, and runs automatically on start.
- Media configures the paths of the media server of livestreams, compares them with the livestreams every 30 seconds and at once after changes, and creates them again after a restart of the media server. The state of every livestream (stopped, connecting, online, standby, source lost, offline or error) is queried every second. The media server asks Media on the internal port `MediaMtx:HookPort` (5053) to authenticate every request: listeners need a valid token and must be admins or in a group of the livestream, encoders need the credentials for sending of the livestream. Requests are limited to 60 per minute and address (IPv6 per /64 network), a listening session ends after 24 hours at the latest. If the media server rejects the source of one livestream, only this livestream is in error. Hosts of pulled sources are checked again before every connection. New endpoint: `GET /api/v2.0/media/livestream/capabilities` returns the paths for listening with WebRTC (`whep`) and HLS (`hls`). Admins also receive in `ingest` the paths for sending with WHIP (`whip`) and like to Icecast (`icecast`) and the ports of RTMP (`rtmp`) and SRT (`srt`), which Media reads from the media server and which are `null` while switched off. Media connects sound cards (ALSA), virtual sound cards (PulseAudio, PipeWire), internet radio, Icecast and HLS sources itself and sends them as Opus with 10 ms frames, so their delay is as low as their source allows. Credentials of these sources never appear in the arguments of ffmpeg: Media requests the sources itself and reads HLS sources for ffmpeg through an internal proxy, which sends credentials only to the host of the source. Broadcast software sends with `PUT /livestream/ingest/{id}` like to an Icecast server, encoders send with RTMP or SRT to `ingest/{id}` and Media transcodes their audio to Opus. Sources connected on demand start with the first listener and stop 30 seconds after the last one. Failed connections start again after 1 to 30 seconds. New endpoint of admins: `POST /api/v2.0/media/livestream/test` checks within 10 seconds, whether a source can be reached with its credentials and sends a supported format. Besides `code` it returns the cause in `reason` (`HOST_NOT_FOUND`, `CONNECTION_REFUSED`, `HOST_UNREACHABLE`, `TIMEOUT`, `TLS_FAILED`, `HTTP_ERROR` with `status`, `TOO_MANY_REDIRECTS`, `FORBIDDEN_TARGET`, `UNSUPPORTED_FORMAT` and `NOT_A_PLAYLIST` with `contentType`, `EMPTY_RESPONSE`), or `null`, if it is not known. For a channel of a channel server the test searches the chosen channel on all pages of the channel list: `UNKNOWN_CHANNEL`, if the channel server does not list it, and no error but the reason `CHANNEL_NOT_LIVE`, if it does not send at the moment. See [Media server of the livestreams](../setup/backend/07-media.md#media-server-of-the-livestreams).

- Clients request a copy of the data the server stores about them: `GET /api/v2.0/identity/client/data` returns name, device, registration, last activity and groups, `GET /api/v2.0/media/clientData` the backed up playlists with their entries, the backed up settings, the active share links and the announcements addressed to the client. Both are limited to 3 requests per client in 10 minutes, above the limit they answer with `429`. See [Stored data](../concepts/clients.mdx#stored-data).
- Clients hide records and livestreams of their groups: `record/list` and `record/listFolder` accept `excludedGroups` in the body and `livestream/list` in the query. A record stays visible while it is in another group of the client; admins are not filtered. New endpoint of clients: `GET /api/v2.0/media/group/mine` returns the groups of the client. See [Hide groups in the app](../concepts/groups.mdx#hide-groups-in-the-app).
- Selection filters can be inverted: the filter of `record/list`, `record/listFolder` and the player navigation accepts the list `inverted` with the names of the filters, which return the records matching none of their values, records without the tag included: `artists`, `genres`, `albums`, `languages` (each including its names), `groups`, `instances` and `syncStates`. `GET /api/v2.0/media/federation/audit` accepts `inverted` with `status`, `action`, `direction` and `instance`, and `POST /api/v2.0/identity/client/list` with `groups`. Shared searches keep the inverted tags in `exclude`. See [Records](../concepts/records.mdx).
- Identity counts registrations, deletions (by the admin or by the client) and the clients using the app per day without storing the client. Admins load them with `GET /api/v2.0/identity/client/statistics?from=&to=` (at most 3660 days). The migration adds the table `client_activity`, fills it with the registration dates of the existing clients and runs automatically on start. See [Devices](../concepts/statistics.mdx#devices).

### Bug fixes

- When a client is deleted, Media also deletes the share links the client created and removes the client from the recipients of announcements; announcements without recipients left are deleted. Identity ends the online status of a client deleted by the admin at once. Before, both were kept.

- Internet radios, HLS sources and broadcast software are read in real time. Before, their audio was sent in blocks of up to a second, which made the low latency players speed up and distort it. After a restart of Media the paths of the media server are kept, if they did not change, so running livestreams and their listeners are no longer disconnected.
- Identity and Media use `Microsoft.Bcl.Cryptography` 10.0.16. Before, `Microsoft.IdentityModel.Tokens` resolved the version 10.0.2, in which crafted JSON or CBOR input can use excessive CPU (GHSA-jhxf-6qff-p2jg).
- Identity uses ASP.NET Core Identity and Entity Framework Core 10.0.16. Version 10.0.14 had a denial of service through costly Unicode normalization of crafted input (GHSA-fq9x-gv3c-8fxr) and through passkey requests of signed in users (GHSA-47j5-f64q-w7xc).
- Stopping or changing a livestream no longer shows `Broken pipe` or `400 Bad Request` as last error. Media stops the publisher of the source before it removes the path from the media server and starts it only after the path is configured. The last error of a source disappears, once the source runs again for a minute.
- `https` sources of livestreams need root certificates in the certs folder. The folder mounted to `/etc/ssl/certs` replaces the root certificates of the images, without them every public `https` source failed with **Source not reachable**. Copy the trust store of the server, e.g. `/etc/ssl/certs/ca-certificates.crt`, into the certs folder, see [Trusted root certificates](../setup/backend/02-certificates-and-keys.md#trusted-root-certificates).
- Internet radios, which redirect to their stream, are reachable. Media follows up to 5 redirects of sources, only to `http` and `https` and to allowed hosts, and sends credentials only to the source itself.
- Filters by the names of artists, genres or albums, e.g. of the voice search of Android Auto and of shared searches, no longer fail with `500`. The database could not run them, since the search patterns were built inside the query.
- **Next** and **Previous** of admins keep the search text and the filters. Before, the filters were added to the join of the languages and had no effect.
- **Next** and **Previous** in the player follow the order of the list. Before, records with the same date, e.g. from a date tag without time, were ordered differently in the list and in the player, so the player could skip records or jump to another day. The list also keeps this order across its pages.

- A restart or short outage of PostgreSQL or RabbitMQ no longer crashes the services. Database requests are retried up to 3 times; changes made in one transaction, such as saving an uploaded record, are not retried and fail as a whole. If the outage lasts longer, the request answers with `503 Service Unavailable` and `Retry-After: 5` instead of `500`. See [Outages of the database or the message bus](../setup/backend/operations.md#outages-of-the-database-or-the-message-bus).
- On start, both services wait up to 60 seconds for the database. Media also waits for the message bus to subscribe to the events.
- Media no longer stops, if the migration of the bitrates or covers fails. The migration runs again on the next start.
- Identity stores the events for groups and clients together with the change in the database and sends them afterwards. Events created while RabbitMQ is not available are sent, when it is available again. The migration adds the table `outbox_message` and runs automatically on start.
- The Identity CLI no longer connects to RabbitMQ. Changes made with the CLI are sent by the identity service.
- Streaming a livestream, which is deleted at the same time, answers with 403 instead of an internal server error.
- `GET /api/v2.0/media/livestream/{id}` returns only `recordId` and `title` to clients and answers with `403`, if the livestream is not in one of the groups of the client. Before, every client received the internal address of the livestream source, which can contain credentials. Admins still receive all settings.
- Media no longer returns the names of groups to clients. `groups` is empty for clients in the livestream list and in `list`, `{id}` and `check` of `/api/v2.0/media/record`. Admins still receive the groups. The apps do not use the groups of records and livestreams, so older apps keep working.

### Changes

- Identity creates one session per admin login and stores the description of the device sent with the login (`device_info`, operating system and app version). The logout ends only the session of the current device. Before, it logged the admin out on all devices. A token without a session still ends all sessions on logout. New endpoints of the logged in admin: `GET /api/v1.0/identity/user/sessions`, `DELETE /api/v1.0/identity/user/sessions/{id}` and `POST /api/v1.0/identity/user/sessions/revokeAll`. See [Sessions](../concepts/admins.mdx#sessions).
- The [share pages](../setup/backend/07-media.md#style-the-share-pages) use the colors of the WeKoDe design system by default and show their texts in Ukrainian, if the browser uses Ukrainian. The default `styling.json` contains the new colors and the Ukrainian title `uk`. An own `styling.json` keeps working unchanged.

### Breaking changes

- `GET /api/v2.0/media/livestream/stream/{id}` is removed. Apps before 4.1.0 show that the livestream is not reachable, when it is played. The list and the details of livestreams keep working.
- Media needs the folder `LIVESTREAM_KEY_PATH` writable by the docker user or an own secret in `LIVESTREAM_KEY_SECRET_FILE` and does not start without one of them, see step 9 of the upgrade.
- `GET /api/v2.0/media/livestream/{id}` no longer returns `url` and `providerType` to admins. Admin apps before 4.1.0 show an empty url. Saving with an empty url keeps the source, a new url replaces it with an internet radio source.

## Admin app

### New features

- **Settings → AI processing** enables the AI processing and title generation and sets the transcription, chat and embedding APIs with a connection test of the entered values, whose result is shown in the dialog, the context window and the reasoning (model default, effort level or thinking on/off). The page **AI**, shown only while the AI processing is enabled, has the lists **Genres**, **Jobs** (updated live with step and progress of running jobs, cancel and retry) and **Templates** with filter field and filter tags like the other lists: it sets per genre whether it is transcribed and with which prompt, manages prompt templates and shows the jobs. The record dialog shows and edits the transcript and exports it as formatted PDF. The record list transcribes selected records with **Transcribe**, the record dialog shows similar records. Needs Media 4.1.0. See [AI processing](../concepts/ai.mdx).
- **Livestreams** show their state, listeners and level live and are started and stopped in the list. The dialog sets the source type with help and expected delay, credentials only written, a connection test, which names the cause and a hint, if it fails, the channel of a channel server from a list, which loads while scrolling, credentials for sending with the addresses for OBS, BUTT, RTMP and SRT, the state of the source and listening in real time. The statistics show the usage of the livestreams. Long times and large numbers in the statistics are shortened, the exact value is in the tooltip and the export. Needs Media 4.1.0, older servers show a hint. See [Livestreams](../setup/administration-app.mdx#livestreams).
- **Settings → Appearance** sets the mode (System, Light, Dark), the colors (Default, system colors or one of twelve palettes) and the language (system, German, English, Russian or Ukrainian with flags). The app uses the colors of the WeKoDe design system by default. See [Appearance and language](../concepts/appearance.mdx).
- The app is available in Ukrainian.
- Animations and QR codes use the colors of the chosen palette. QR codes stay dark on light in the dark mode, so they can be scanned.
- The navigation marks the selected page with a filled icon. Chips, text fields (now outlined) and dialogs use the color roles of the design system.
- **Settings → Storage** shows the usage of the storage of the records and of the server and database as bars. If a storage reaches the threshold set in **Warn from** (90 % by default), every list shows a notice to extend it. Needs Media 4.1.0, older servers show no storage section. See [Storage usage](../setup/backend/operations.md#storage-usage).
- On Windows, the update installs the new version and starts it again, see [Install](../customize/administration-app.md#3-install). Before, the installer was downloaded to a folder only the app could see, so Explorer opened another folder.
- **Allow listening in the browser** for share links and in the link settings for clients, on by default. Defaults saved with **Use as default and do not ask again** in an older version keep listening off. See [Download links](../concepts/sharing.mdx#download-links).
- **Settings → Signed-in devices** lists the sessions of the admin, ends single sessions and signs out on all devices. **Logout** ends only the session of this device. See [Sessions](../concepts/admins.mdx#sessions).
- **Assume groups and favorites and delete** is renamed to **Assume data and delete** and also transfers the backed up offline playlists and personal settings of the similar client. If a transfer fails, the similar client is kept. Servers without the settings backup transfer the playlists only. See [Move playlists to a new device](../concepts/offline_playlists.mdx#move-playlists-to-a-new-device) and [Settings backup](../concepts/clients.mdx#settings-backup).
- **Statistics** shows anonymous listening statistics of a period with key figures, course, top 10 lists, similar titles, skip rates, rising and falling entries, newly discovered records, the genre course, heatmaps of the listening times, the live listeners of livestreams per weekday and hour in course and heatmap and the records never played, and exports them as PDF or CSV. **Settings → Statistics** turns the statistics on or off and sets their retention. If the statistics are turned off, the navigation item is shown but cannot be selected. Needs Media 4.1.0, older servers show no statistics. See [Statistics](../concepts/statistics.mdx).
- The filter icon inside the search field of every selection dialog of a filter inverts the selection: the list shows the entries matching none of the selected values. It works for artists, genres, albums, languages, groups, instances and synchronization states of the records, the groups of the clients and the columns result, direction, action and instance of the audit log. Inverted tags show **Not** before their name, inverted columns a crossed out filter icon. Needs Identity and Media 4.1.0. See [Records](../concepts/records.mdx).
- The client list shows live whether a client is online and listening, and filters the online clients with **Online**. Needs Identity 4.1.0. See [Online status](../concepts/statistics.mdx#online-status).
- Builds started with `--dart-define=MML_STORAGE_NAMESPACE=<name>` keep their settings and logins apart from other builds on the same computer. Without it nothing changes. See [Run several builds on one computer](../customize/administration-app.md#run-several-builds-on-one-computer).

- **Assume data** in the check of similar clients during the registration copies the groups, the backed up playlists and settings of the similar client to the new device and keeps the similar client. Both devices are independent afterwards. See [Clients](../concepts/clients.mdx).
- **Statistics** shows the section **Devices** with the registered and active devices, the newly registered and the deleted devices (by the admin or by the user) and their course. Needs Identity 4.1.0. See [Devices](../concepts/statistics.mdx#devices).
- Listening clients show an animated waveform instead of the bars, which looked like the statistics icon.

### Bug fixes

- The animation while uploading no longer fails with `Null check operator used on a null value`, its shapes have names now.
- The level of a livestream, whose source is connected on demand, is shown only while the source sends. Before, the last level stayed visible after the last listener left.
- The livestream dialog no longer offers listening and starting, while the changed source is not saved. Both use the saved source; **Test connection** checks the entered data.
- The livestream dialog has **Save**, which saves without closing the dialog and loads the livestream again. A new livestream then shows its state and credentials for sending at once. With Media before 4.1.0 the dialog closes as before.
- The online status of clients and the events of the synchronization connect again at once after the access token expired. Before, they connected with the expired token, were rejected and waited 30 seconds. The app renews an expired token before it connects.
- Logging in again no longer shows the error `setState() or markNeedsBuild() called during build` for the storage usage.
- The texts **Bitrate** and **Bitrates** are shown in Russian. Before, they were shown in German.
- The dialogs to choose folders, files and covers no longer freeze the app on Windows and stay in front of the app. The app uses `file_selector` instead of `file_picker`. The dialogs show the title of the operating system.
- Records are uploaded, even if another page of the app was opened while the folder or file dialog was open.
- Lists and selection dialogs show a scrollbar again. Dragging it loads the items at the target instead of freezing the app. Rows have a fixed height, so the list no longer jumps while items are loaded, and every album or day header is shown once above its first record.
- A second click on the tag **Inactive** of the client list turns it off. Before, the click set it to the opposite of **New**, so it could only be removed with its delete icon.
- Moving the mouse across the icons of a row in **Sync → Audit** no longer breaks the accessibility tree on Windows. Before, the log showed `Failed to update ui::AXTree` on every following navigation and screen readers stopped receiving updates.

### Breaking changes

- The `customize` script no longer replaces the colors. `lib_color_schemes.g.dart` in `config` is ignored, users choose the colors in the app. See [Fork and release](../customize/fork-and-release.md#customize).

## Mobile app

### New features

- The player shows **Show text** for records with a transcript and **Similar records**, e.g. other performances of the same song. Both are also shown in the app bar for a single selected record, without playing it. The text can only be shared and copied, if the device may share the record. The search also finds records by the words of their text. Needs Media 4.1.0. See [AI processing](../concepts/ai.mdx#search-and-similar-records).
- **Settings → Appearance** sets the mode (System, Light, Dark), the colors (Default, system colors or one of twelve palettes) and the language (system, German, English, Russian or Ukrainian with flags). The app uses the colors of the WeKoDe design system by default. See [Appearance and language](../concepts/appearance.mdx).
- The app is available in Ukrainian.
- Animations use the colors of the chosen palette.
- The navigation bar shows icons only and marks the selected page with an indicator and a filled icon, so it is visible with black and white system colors too. The playing record is marked in the colors of the share pages. The player, the filter chips and the text fields (now outlined) use the color roles of the design system.
- **Allow listening in the browser** for share links, on by default, if users choose the link settings themselves. See [Download links](../concepts/sharing.mdx#download-links).
- The app reports finished plays of streamed records to the anonymous statistics of the server. Records of offline playlists and livestreams are not reported, the server counts the listeners of livestreams itself. See [Statistics](../concepts/statistics.mdx).
- The app tells the server, whether it is online and playing something, but not what. **Settings → Privacy & data protection → Share online status** hides the status. See [Online status](../concepts/statistics.mdx#online-status).
- Lists and selection dialogs have a scrollbar, that can be dragged to jump through long lists. The items at the target are loaded, while the list shows placeholders.
- **Back up favorites on server** stores the offline playlists on the server, on by default. Changes made offline are sent later, an interrupted upload continues with the last confirmed block. Turning it off deletes the copy on the server. Playlists transferred by the admin are downloaded on request. Needs Media 4.1.0, with older servers the playlists stay on the device only. See [Backup on the server](../concepts/offline_playlists.mdx#backup-on-the-server).
- **Back up settings on server** stores the chosen categories of the personal settings on the server, on by default with all categories: display, list view, playback & filters, online status & announcements and download links. Settings transferred by the admin are applied on the next start or resume. Turning it off deletes the copy on the server. Needs Media 4.1.0, with older servers the settings stay on the device only. See [Settings backup](../concepts/clients.mdx#settings-backup).
- Livestreams play in real time with WebRTC and fall back to HLS by themselves, if WebRTC does not reach the server. The list shows, whether a livestream is live or offline, and updates it live. A livestream, which stops sending, keeps the player open with **Waiting for livestream** and plays again by itself. Android keeps the WLAN in its low latency mode while a livestream plays. Android Auto shows offline livestreams as not playable. The player shows the loudness of the livestream as rings around play, which follow its frequency bands. The server sends the loudness over the livestream hub while the player is visible and the app is in the foreground; with HLS the rings follow the delayed playback. The rings replace the former wave animation. Livestreams with video show their picture in 16:9 with title, close, play or pause and full screen as overlay, which hides after 3 seconds while the picture plays and shows again on a touch, also in full screen in landscape. The screen stays on while a picture is shown. In the background and on a locked screen the app plays the livestream with audio only and without receiving the video; back in the foreground the picture returns after a key frame. With HLS the video plays with `video_player`. iPhones before iOS 17 can not play the Opus of HLS and use WebRTC only; if a network blocks it, the player shows **Not receivable in this network** with an explanation instead of waiting without a reason. Needs Media 4.1.0, with older servers livestreams play over http as before. See [Livestreams](../setup/app.md#livestreams).
- The new settings section **Privacy & data protection** contains **Share online status**, **Back up favorites on server**, **Back up settings on server** and the privacy policy.

- **Settings → Info → My stored data** shows the data the server stores about the device, including its groups, and exports a complete copy as JSON file. Needs Identity and Media 4.1.0. See [Stored data](../concepts/clients.mdx#stored-data).
- **Settings → Records → Groups** hides records and livestreams of chosen groups in the lists, if the device is in two or more groups; favorites stay visible. Needs Media 4.1.0. See [Hide groups in the app](../concepts/groups.mdx#hide-groups-in-the-app).
- The filter icon inside the search field of the selection dialog of artists, genres, albums and languages inverts the selection: the list shows the records matching none of the selected values. Needs Media 4.1.0, older servers ignore it. See [Records](../concepts/records.mdx).
- **Remove registration** explains that the data on the server is deleted as well and, without connection, only the data on the device; the admin deletes the client later.

### Bug fixes

- Opening a share link no longer shows **File could not be read. Format invalid.** on Android and iOS. The app treated the link as a file to import.
- The navigation shows the livestreams as soon as the server can be reached again. Before, a start without connection hid them until the app was restarted. The app remembers whether the server offers livestreams and checks again when it comes to the foreground and every 30 seconds while the server cannot be reached.
- A registered app shows the navigation at once on start instead of waiting for the server. The registration and the livestreams are checked in the background, the lists show their own loading state and errors. The settings no longer wait up to 3 seconds for the server.

- The animations of the introduction, the registration and the livestream player no longer fail with `Null check operator used on a null value` on every frame. Closing a livestream with the cross no longer shows an error screen.
- Livestreams in real time play over the media volume on Android and iOS instead of as a call. The cross in the notification is shown right of play, like for records.
- A livestream no longer ends the player or skips to another record, when its source sends nothing for a while. The app connects again instead.
- Album and day headers are no longer shown twice or in the middle of an album, while more records are loaded.
- The first start no longer shows the loading screen several times and no longer seems to hang. If the system switched to the dark mode during the start, the app ran its start up to twelve times and loaded the registration and the livestreams each time.
- A change of the system language is shown at once on the open screen, in the notification and in Android Auto.
- The app no longer crashes, if the player is closed while a record is still loading. Before, the loading continued after closing and failed with `Null check operator used on a null value`.
- Records can be played again, if the audio service could not be started. Before, playback failed until the app was restarted.
- The list marks the playing record again after returning from another list, e.g. from the favorites. Before, the old record stayed marked.
- Saving a record in a playlist now works, if the record is already saved in another playlist. Before, the record was not added to the chosen playlist.
- If the server refuses a record while several records are downloaded, e.g. because it was deleted, the other records are still downloaded. Afterwards the app shows how many records could not be downloaded; an import lists them by title. If the server cannot be reached anymore, the download stops. **Cancel** stops the download after the current record. Before, an error or **Cancel** closed the dialog while the download went on and closed it a second time, which could close the page behind it.

### Changes

- Playlists are shared with the share icon of the platform instead of the download icon. A single shared playlist is saved as `<name>.mml`. The file format is unchanged. See [Share playlists](../concepts/offline_playlists.mdx#share-playlists).
- [Announcements](../concepts/announcements.mdx#announcements-in-the-app) are shown in a banner below the filter of the lists instead of a dialog on start. The app reloads them whenever it comes to the foreground, so new announcements appear without a restart. Users swipe between several announcements, tap one to read the full text and hide it with the close button, which can be undone. **Show announcements on start** is renamed to **Show announcement banner** and keeps its value. Needs no server update.
- The iOS app is built with the Swift Package Manager only. The CocoaPods integration (`Podfile`, Pods references in the Xcode project) is removed, which shortens the build.
- The [iOS workflow](../customize/ios.md#workflow) builds on the `xcode-27` runner with the iOS 27 SDK. From April 2027 App Store Connect accepts only apps built with this SDK or later (`ITMS-90725`).

### Breaking changes

- The `customize` script no longer replaces the colors. `lib_color_schemes.g.dart` in `config` is ignored, users choose the colors in the app. See [Fork and release](../customize/fork-and-release.md#customize).

## Demo

### New features

- Two records have texts, the search finds the words of their texts and the player shows similar records. The demo has no share rules, so the texts cannot be shared.
- The record filters can be inverted per tag. The demo device is in one group, so the app offers no groups to hide.
- The demo backend serves four livestreams: one online with sound, one online with silence, one offline and one with video. The app plays them over HLS and shows their loudness, real time with WebRTC is not part of the demo. See the README of [mml.demo](https://github.com/we-kode/mml.demo).

## Documentation

- The new page [AI processing](../concepts/ai.mdx) describes the transcription, the preparation of long recordings, genres and prompts, the search and the privacy of the AI processing.
- The new section [Livestreams](../concepts/livestreams/index.mdx) describes the source types, their delays, the states and the security of livestreams, how listeners in the local network and outside receive them in real time, with variants with and without port forwarding and their tests, see [Livestreams in the network](../concepts/livestreams/network.mdx), and complete examples for internet radio, BUTT, OBS, encoders with RTMP or SRT, IP cameras, sound cards, WebRTC sources and channels of ECG-Stream.

## Upgrade from 4.0.2

1. If you serve a privacy policy or legal information, copy the new [`default.conf.template`](https://github.com/we-kode/mml.deployment/blob/develop/reverse-proxy/default.conf.template) and `docker-compose.yml`. Remove own `location` blocks for these paths from the old template.
2. Store the pages as `privacy.html` and `legal.html` in `CONF_TEMPLATE/staticfiles`. See [Reverse proxy](../setup/backend/05-reverse-proxy.md#privacy-policy-and-legal-information).
3. Recreate the proxy.

```bash
sudo docker compose up -d wekode.mml.reverseproxy
```

4. If you build a customized iOS app, change `runs-on: macos-15` of the `build-ios` job to `runs-on: xcode-27` and add the step that shows the Xcode and iOS SDK version. See [iOS workflow](../customize/ios.md#workflow). Remove an own `ios/Podfile`, if your fork still has one.
5. If you build customized apps, delete `lib_color_schemes.g.dart` from `config` and add `appTitle_uk` to `app.cfg`, see [Fork and release](../customize/fork-and-release.md#customize). Your apps use the WeKoDe colors afterwards.
6. If you use an own `styling.json` for the share pages, you can take over the new WeKoDe colors and the title `uk` from the [default file](https://github.com/we-kode/mml.deployment/blob/develop/media/styling.json).
7. If you publish a privacy policy, add the listening statistics, the online status and the backup of favorites and settings, see [Privacy policy](../concepts/statistics.mdx#privacy-policy). To not record statistics, turn them off in the admin app with **Settings → Statistics**.
8. Recommended: copy the new `docker-compose.yml` to use the healthchecks of the database and the message bus and to keep the data of the message bus. Without them the services still recover, but restart until the database and the message bus are ready. The data of the old anonymous volume is not moved to the new volume. The user from `rabbitmq.conf` is created again on start, users added by hand must be added again. Before you recreate the services, make sure that the queue `mml.media.queue` is empty.

```bash
sudo docker compose exec wekode.mml.mbus rabbitmqctl list_queues name messages
```

9. Required: copy the new `docker-compose.yml` and create the folder of the secret of the livestream credentials, otherwise Media does not start, see [Update .env file](../setup/backend/07-media.md#update-env-file-and-start-service):

```bash
mkdir -p media/livestream-key
chmod 700 media/livestream-key
sudo chown 1001:1001 media/livestream-key
```

   Back up this folder separated from the new folder `livestreams` in `MEDIA_SECRETS_PATH` and from the database backup. Livestreams with credentials in their url have to be edited and their credentials entered again. After the update, run `VACUUM FULL livestreams;` in the media database, so the old urls are removed from its files, too. See [Livestreams](../setup/backend/07-media.md#livestreams).

10. Copy the new `docker-compose.yml`, the folder `mediamtx` and the new `default.conf.template` and `15-mml-listen.sh` of the reverse proxy. To offer livestreams, set `COMPOSE_PROFILES=livestreams` and `LIVESTREAM_HOSTS` in `.env` to the LAN address of the host and, for listening from outside, its public address or domain. Open the UDP port `LIVESTREAM_UDP_PORT` (default 8189) in the firewall of the host. For real time from outside, forward it in the router or set `LIVESTREAM_TCP_PORT`. See [Media server of the livestreams](../setup/backend/07-media.md#media-server-of-the-livestreams) and [Livestreams in the network](../concepts/livestreams/network.mdx).
11. For livestreams from `https` sources, copy the root certificates of the server into the certs folder, e.g. `cp /etc/ssl/certs/ca-certificates.crt ~/medialib/certs/`, and restart Media. See [Trusted root certificates](../setup/backend/02-certificates-and-keys.md#trusted-root-certificates).

12. Required: the database image changes to `pgvector/pgvector:pg18`. Check the major version of your data and remove `POSTRES_VERSION` from `.env`:

```bash
cat db/data/PG_VERSION
```

   If it shows `18`, nothing else is needed. Otherwise set `POSTGRES_IMAGE=pgvector/pgvector:pg<version>`, e.g. `pgvector/pgvector:pg17`, or keep a plain image without semantic search, e.g. `POSTGRES_IMAGE=postgres:17.6`. After the update, enable the extension once as root database user, because the media user may not create it:

```bash
sudo docker compose up -d wekode.mml.db
sudo docker exec -it wekode.mml.db psql -U <root db user> -d media -c "CREATE EXTENSION IF NOT EXISTS vector;"
```

13. To use the AI processing, configure it in the admin app, see [AI processing](../concepts/ai.mdx). Describe it in your privacy policy, if audio or texts are sent to a cloud provider.

Pull and recreate the services to update Identity and Media.

```bash
sudo docker compose pull
sudo docker compose up -d
```
