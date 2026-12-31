---
sidebar_position: 1.5
title: Installer
---

# Installer

The installer guides you through the setup of the backend and later through updates, settings and backups. It runs in the browser or in the terminal. You do not have to edit any files.

:::note You need
- A server with Ubuntu or Debian (amd64) and a user with `sudo` rights. On other Linux systems, install [Docker](https://docs.docker.com/engine/install/) with the Compose plugin first.
- A domain, which points to your server or your external proxy.
- One of these for the [certificate](#certificate) of the domain: port 80 forwarded to the server, an own certificate, or an external proxy.
:::

## Start

Download the script on the server and start the guide:

```bash
curl -fsSLO https://raw.githubusercontent.com/we-kode/mml.deployment/master/installer/mml.sh
sh mml.sh ui
```

If Docker is missing, the script offers to install it. Then the terminal shows an address and a one-time code. Open the address in a browser of a device in the same network.

The browser warns, that the connection is not private. This is expected: the installer creates its own certificate for the address of the server on every start, because no certificate exists yet. Compare the SHA-256 fingerprint of the certificate in the browser with the one in the terminal, continue and enter the code.

Without `ui` the same functions run as a menu in the terminal: `sh mml.sh`.

New installations are stored in `~/medialib`. Choose another folder with `sh mml.sh --dir /srv/medialib ui`. Existing installations are found automatically, also if they were [set up by hand](./index.md#steps).

:::caution Removed containers
The installer finds an existing installation by its containers, also if they are stopped. If they were removed, e.g. with `docker compose down`, it only looks in `~/medialib`. Enter the folder of your installation with `--dir` in this case. Otherwise the installer offers a new installation.
:::

:::caution Security
The installer controls Docker and thereby the whole server. The page is only reachable from the local network, only with the code and only while the command runs. It ends after 30 minutes without activity.

The connection is encrypted. Only the fingerprint shows, that you are really connected to your server, so compare it in networks you do not trust. Alternatively start the installer with `sh mml.sh ui --local` and open `http://127.0.0.1:8080` through an SSH tunnel: `ssh -L 8080:127.0.0.1:8080 <user>@<server>`.

This certificate is only used by the page of the installer. The apps still need a [valid certificate](./02-certificates-and-keys.md#ssltls) of your domain.
:::

If a firewall runs on the server, open port `8080` for the local network, or choose another one with `--port`.

## New installation

1. Follow the guide. It asks for the instance name, the address, the [certificate](#certificate), the folder of the records and the first admin. You can open every completed step again with a click on its name.
2. Check your entries in the overview and start.
3. At the end, note the client id and the app keys. You need them for the [administration app](../administration-app.mdx).

The [instance name](./01-prepare-server.md#instance-name) can not be changed later.

Everything else, which the services need, is created automatically. Choose **Enter my own** to set it yourself:

| Step | Own values |
| --- | --- |
| Access of the services | Names of the databases, names and [passwords](#passwords) of the users of the database, the cache and the message bus |
| Keys | [Secrets](./02-certificates-and-keys.md#encryption-and-signing) of the signing and encryption certificate, secrets of the federation and livestream keys, [app keys](./02-certificates-and-keys.md#app-keys), client id and client secret of Media |

An empty password or key gets a random value. The names of the databases can not be changed by the installer later. Keep existing app keys, if you already built your own apps with them.

### Certificate

| Choice | When | What you do |
| --- | --- | --- |
| Set up automatically with Let's Encrypt | You have no certificate yet | Point the domain to your connection and forward port 80. MML requests the certificate and [renews it](./02-certificates-and-keys.md#automatic-certificate) |
| Use an existing certificate | You bought one, or certbot runs on this server | Upload the certificate with its chain and the private key, or select it. Certificates of certbot in `/etc/letsencrypt` are found and copied again after every renewal |
| An external proxy has the certificate | E.g. Nginx Proxy Manager | Set up the certificate and the forwarding [in the proxy](./operations.md#ssl-termination-at-an-external-proxy) yourself. The overview shows the address to forward to |

If Let's Encrypt can not reach the server, the installer shows the reason. Correct the domain or the forwarding and continue.

An existing installation changes to Let's Encrypt with the guided change **Set up an automatic certificate**.

### Information pages

You can enter the [privacy policy and the legal information](./05-reverse-proxy.md#privacy-policy-and-legal-information) as text or HTML, or load them from a file. **Change information pages** does it later.

## Update

The installer shows, when a new version is available. Each version of the installer knows the newest version of the backend and all steps to it, from 4.0.0 on. For 3.x follow the [upgrade guide to 4.0.0](../../changelogs/release-4.0.0.md#upgrade-from-3x) first.

- Before every change it creates a backup and shows all steps.
- You can update single services. Services, which only work together, are updated together.
- If you changed a deployment file yourself, it shows the differences. Use the new file, keep yours or combine both: choose for every difference, whose lines are used, and edit the result. Put own changes into a `docker-compose.override.yml`, so they never conflict.
- Afterwards it lists what you still have to do yourself, with links to this documentation.

If a step fails, solve the problem and continue, or roll back to the state before. This is also possible after the connection was interrupted: start the installer again.

### Database, cache, message bus and reverse proxy

The overview shows the installed version of every service and offers newer ones. The installer looks for them at Docker Hub, so it needs no update itself. Without internet it offers the versions MML was tested with.

- Versions tested with MML are marked and selected by default. Newer ones usually work, but were not tested with MML.
- A new major version is only installed, if you select it.
- **PostgreSQL:** a new image of the same major version is installed directly. For a new major version, e.g. from 18 to 19, all data is exported and imported like in [Update database](./operations.md#update-database). The old data is kept in a folder next to the new one, until you [remove](#files) it.

## Passwords

The database, the cache and the message bus have users and passwords, which only the services use. The installer creates random passwords for a new installation. **Renew access of the services** replaces them later, e.g. if your backend was set up by hand and still uses the example values of this documentation.

- By default all passwords are created automatically. This is the safest choice, because nobody has to know them.
- Choose **Enter my own** to set them yourself and to rename the users. A field you leave empty gets a random password. Allowed are 12 to 128 letters, digits, `.`, `_`, `+` and `-`, starting with a letter or digit.
- You can choose, whether the passwords of the database, the cache or the message bus are renewed.
- The installer changes the passwords in the services and in all configuration files. The backend is not reachable for about a minute.
- The password of the root user of the database is stored in `db/secrets/password`, if you need it for an own tool.
- If you restore an older backup, its names and passwords are used again.

Passwords of admins are changed in the [administration app](../administration-app.mdx).

## Settings

The settings are divided into areas: general, reverse proxy, database, cache, message bus, Identity, Media, partners, livestreams and logs. Changes of all areas are saved together, then the affected services restart. Before that a backup of the configuration is created.

- **For experts:** rarely needed values and the configuration files are in a closed section of each area. The files `appsettings.json` of Identity and Media, `mml-postgres.conf`, `redis.conf`, `rabbitmq.conf`, `mediamtx.yml`, the template of nginx and your own `docker-compose.override.yml` are edited directly. Passwords and keys in them are shown as `********` and stay unchanged, until you replace them.
- **Folder of the records:** Media is stopped and the installer copies all records to the new folder, or you copied them before. It is only used, if no file is missing. The old folder is never changed, remove it yourself.
- **Livestreams:** all settings appear, when livestreams are turned on.
- **Folders** and versions are only shown. Versions are changed by an [update](#update).
- App keys are never shown. An empty field keeps the current one.

## Backup

A backup contains the databases, the configuration, the certificates and all keys. It is stored in the folder `backups` of the installation.

- **Records are not included.** Back up the folder of the records yourself or use the [backup of records](../../concepts/backup.mdx).
- Old backups are not removed automatically. Remove them under [Files](#files).
- Download it as ZIP file and store the copy on another device. It contains passwords and keys, so protect it. A ZIP file does not contain the owners of the files, so it is a copy for emergencies and can not be restored by the installer directly.
- Keep the folder `livestream-key` separated from the rest, see [Livestreams](./07-media.md#livestreams).

A backup can only be restored to the same folder and the same major version of PostgreSQL.

## Files

Under **Files** you export:

- The [list of the records](./operations.md#export-records-to-csv) as CSV file.
- The logs of all services as ZIP file. Known passwords and keys are removed. Check the file before you pass it on.

The files are also stored in the folder `exports` of the installation.

There you also remove what the backend does not need anymore: backups, exported files, old data after an update of PostgreSQL, unfinished backups, logs of the reverse proxy and unused images of MML. Removed files can not be restored. While an operation is unfinished, its backup is kept.

## Commands

All functions run without questions as well, e.g. in scripts:

| Command | Function |
| --- | --- |
| `ui [--local] [--port 8080]` | Guide in the browser |
| `status` | State of the services and available updates |
| `install --answers answers.json --yes` | New installation |
| `update [--service media,identity] --yes` | Update of all or single services |
| `update --service cache --set version:cache=8.12.2 --yes` | Update a service to a certain version |
| `settings --set FILE_UPLOAD_LIMIT=3g --yes` | Change settings |
| `guide move-domain` | [Move to another domain](./operations.md#move-to-another-domain) |
| `pages` | Change the information pages |
| `cleanup` | Remove backups, exports and old data |
| `passwords --yes` | Renew all passwords of the services automatically |
| `postgres [--set version=19] --yes` | Update PostgreSQL to a new major version |
| `backup --yes`, `backups`, `restore <name> --yes` | Create, list and restore backups |
| `export --yes`, `logs --set days=7 --yes` | Export records and logs |
| `resume`, `rollback`, `discard` | Continue, undo or forget an interrupted operation |

- `--dry-run` shows the steps and missing answers without changing anything.
- `--answers -` reads the answers from the input, so passwords are not part of the command. Files have to be inside the folder of the installation.
- `--lang de` selects the language.
- The exit code is `0` for success, `1` for a failure and `2` for missing or invalid answers.

```json title="answers.json"
{
  "instance": "my-media-lib",
  "tls": "true",
  "certificate": "domain.name",
  "address": "mml.example.com:5050",
  "port": "5050",
  "adminUser": "admin",
  "adminPassword": "<at least 12 characters>"
}
```

## Limits

- Backends, whose services belong to several compose files, can only be backed up and exported.
- Comments in the `appsettings.json` files are removed, when the installer changes them. Comments in `.env` are kept.
