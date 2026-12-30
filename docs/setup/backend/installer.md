---
sidebar_position: 1.5
title: Installer
---

# Installer

The installer guides you through the setup of the backend and later through updates, settings and backups. It runs in the browser or in the terminal. You do not have to edit any files.

:::note You need
- A server with Ubuntu or Debian (amd64) and a user with `sudo` rights. On other Linux systems, install [Docker](https://docs.docker.com/engine/install/) with the Compose plugin first.
- A domain, which points to your server or your external proxy.
- The certificate of the domain as `.crt` and `.key` file, or an [external proxy](./operations.md#ssl-termination-at-an-external-proxy), which has the certificate.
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

:::caution Security
The installer controls Docker and thereby the whole server. The page is only reachable from the local network, only with the code and only while the command runs. It ends after 30 minutes without activity.

The connection is encrypted. Only the fingerprint shows, that you are really connected to your server, so compare it in networks you do not trust. Alternatively start the installer with `sh mml.sh ui --local` and open `http://127.0.0.1:8080` through an SSH tunnel: `ssh -L 8080:127.0.0.1:8080 <user>@<server>`.

This certificate is only used by the page of the installer. The apps still need a [valid certificate](./02-certificates-and-keys.md#ssltls) of your domain.
:::

If a firewall runs on the server, open port `8080` for the local network, or choose another one with `--port`.

## New installation

1. If MML uses the certificate, copy the `.crt` and the `.key` file with the same name into the folder `certs`, e.g. `~/medialib/certs`.
2. Follow the guide. It asks for the instance name, the address, the folder of the records and the first admin. Passwords and keys are created automatically. You can also enter your own [passwords of the services](#passwords).
3. At the end, note the client id and the app keys. You need them for the [administration app](../administration-app.mdx).

The [instance name](./01-prepare-server.md#instance-name) can not be changed later.

## Update

The installer shows, when a new version is available. Each version of the installer knows the newest version of the backend and all steps to it, from 4.0.0 on. For 3.x follow the [upgrade guide to 4.0.0](../../changelogs/release-4.0.0.md#upgrade-from-3x) first.

- Before every change it creates a backup and shows all steps.
- You can update single services. Services, which only work together, are updated together.
- If you changed a deployment file yourself, it shows the difference and asks, which file to use. Put own changes into a `docker-compose.override.yml`, so they never conflict.
- Afterwards it lists what you still have to do yourself, with links to this documentation.

If a step fails, solve the problem and continue, or roll back to the state before. This is also possible after the connection was interrupted: start the installer again.

A new major version of PostgreSQL is offered separately. The old data is kept in a folder next to the new one, until you remove it.

## Passwords

The database, the cache and the message bus have passwords, which only the services use. The installer creates random ones for a new installation. **Renew passwords** replaces them later, e.g. if your backend was set up by hand and still uses the example values of this documentation.

- By default all passwords are created automatically. This is the safest choice, because nobody has to know them.
- Choose **Enter my own** to set them yourself. A field you leave empty gets a random password. Allowed are 12 to 128 letters, digits, `.`, `_`, `+` and `-`, starting with a letter or digit.
- You can choose, whether the passwords of the database, the cache or the message bus are renewed.
- The installer changes the passwords in the services and in all configuration files. The backend is not reachable for about a minute.
- The password of the root user of the database is stored in `db/secrets/password`, if you need it for an own tool.
- If you restore an older backup, its passwords are used again.

Passwords of admins are changed in the [administration app](../administration-app.mdx).

## Backup

A backup contains the databases, the configuration, the certificates and all keys. It is stored in the folder `backups` of the installation.

- **Records are not included.** Back up the folder of the records yourself or use the [backup of records](../../concepts/backup.mdx).
- Old backups are not removed automatically.
- Store a copy on another device. It contains passwords and keys, so protect it.
- Keep the folder `livestream-key` separated from the rest, see [Livestreams](./07-media.md#livestreams).

A backup can only be restored to the same folder and the same major version of PostgreSQL.

## Export

- The [list of the records](./operations.md#export-records-to-csv) as CSV file.
- The logs of all services as ZIP file. Known passwords and keys are removed. Check the file before you pass it on.

The files are also stored in the folder `exports` of the installation.

## Commands

All functions run without questions as well, e.g. in scripts:

| Command | Function |
| --- | --- |
| `ui [--local] [--port 8080]` | Guide in the browser |
| `status` | State of the services and available updates |
| `install --answers answers.json --yes` | New installation |
| `update [--service media,identity] --yes` | Update of all or single services |
| `settings --set FILE_UPLOAD_LIMIT=3g --yes` | Change settings |
| `guide move-domain` | [Move to another domain](./operations.md#move-to-another-domain) |
| `passwords --yes` | Renew all passwords of the services automatically |
| `postgres --yes` | Update PostgreSQL to the next major version |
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
