---
sidebar_position: 3
title: "Step 2: Certificates and keys"
---

# Step 2: Certificates and keys

:::note You need
[Step 1](./01-prepare-server.md) and a domain, which points to your server or your external proxy.
:::

## SSL/TLS

The apps always communicate with the backend over https. Where TLS is terminated depends on your infrastructure:

| Variant | Reverse proxy | Identity and Media | Certificates |
| --- | --- | --- | --- |
| TLS everywhere (default) | `PROXY_TLS=true` | `TLS` with pfx certificate | `.crt`, `.key` and `.pfx` |
| TLS only at the reverse proxy | `PROXY_TLS=true` | no `TLS:Cert`, http in the docker network | `.crt` and `.key` |
| [Automatic certificate](#automatic-certificate) | `PROXY_TLS=true`, `ACME_DOMAIN` | no `TLS:Cert`, http in the docker network | none, the reverse proxy requests it |
| TLS at an [external proxy](./operations.md#ssl-termination-at-an-external-proxy) | `PROXY_TLS=false` | no `TLS:Cert`, http in the docker network | none, the external proxy owns the certificate |
| Both at the same time, e.g. while [moving to another domain](./operations.md#move-to-another-domain) | `PROXY_TLS=both` | like the variants above | `.crt` and `.key` of the old domain |

Identity and Media listen on http, if no `TLS:Cert` is configured in their appsettings. Then set `IDENTITY_API_ADDRESS` and `MEDIA_API_ADDRESS` in the `.env` file to `http://wekode.mml.identity` and `http://wekode.mml.media`. Never publish the ports of the services. PostgreSQL, Redis and RabbitMQ communicate unencrypted inside the docker network in all variants.

For the variants with TLS, generate a ssl/tls certificate based on your needs for your custom domain and copy it to the certs folder. Without certificates `VOL_CERTS` can point to an empty folder.

```bash
mkdir ~/medialib/certs
# copy <CERT_NAME>.crt, <CERT_NAME>.key and the .pfx file into ~/medialib/certs
```

Update the required values in the `~/medialib/.env` file.

```bash {5,7}
cat .env

## ssl certification configuration
## path, where to find the ssl certificate on host
VOL_CERTS=/home/mml/medialib/certs
## the ssl certificate name on host for .crt and .key without extension.
CERT_NAME=domain.name
```

### Automatic certificate

The reverse proxy can request a free certificate at [Let's Encrypt](https://letsencrypt.org) and renew it itself. No other program is needed. Set in the `.env` file:

```bash
PROXY_TLS=true
## The domain without port.
ACME_DOMAIN=mml.example.com
## Optional. The email address of the account at the authority.
ACME_EMAIL=admin@example.com
## The port of the server, to which port 80 is forwarded.
HTTP_PORT=80
```

- By setting `ACME_DOMAIN` you accept the [terms of service](https://letsencrypt.org/repository/) of Let's Encrypt.
- Let's Encrypt checks the domain on port 80 from outside. Forward it to `HTTP_PORT` and keep it open for the renewals. Everything except the check is answered with `404` there.
- `CERT_NAME` is not used. `VOL_CERTS` is still needed for the [trusted root certificates](#trusted-root-certificates).
- Until the certificate is issued, usually some seconds after the start, https connections are refused. The reasons of failures are in `error.log` of `PROXY_LOGS`. The number of attempts is [limited](https://letsencrypt.org/docs/rate-limits/).
- The certificate is stored in the docker volume `wekode.mml.acme` and not part of backups. It is requested again, if it is missing.
- With `PROXY_TLS=both` the certificate is still used, but not renewed, because `HTTP_PORT` belongs to the external proxy.
- Another authority, which supports ACME, is set with `ACME_DIRECTORY`.

### Trusted root certificates

The certs folder is mounted to `/etc/ssl/certs` of Identity, Media and the cache. It replaces the trusted root certificates of these images, so the services trust only what the folder contains. Media connects to `https` sources of livestreams, e.g. internet radios, Icecast servers or channel servers, and to synchronized servers. Without root certificates in the folder every such connection fails with **Source not reachable**.

Put the root certificates, which the services may trust, into the certs folder as one bundle named `ca-certificates.crt` (PEM, one certificate after the other). On a Linux server copy the trust store of the server, which its administrators keep up to date:

```bash
cp /etc/ssl/certs/ca-certificates.crt ~/medialib/certs/
```

Update the copy, when the server updates its root certificates, e.g. after `update-ca-certificates`. Add own root certificates, e.g. of an internal Icecast server, to the bundle or as own `.crt` files to the folder. On a development computer with Windows, export the trusted root certificates of Windows into the bundle:

```powershell
$certs = Get-ChildItem Cert:\LocalMachine\Root | Where-Object { $_.NotAfter -gt (Get-Date) }
$pem = $certs | ForEach-Object { "-----BEGIN CERTIFICATE-----`n" + [Convert]::ToBase64String($_.RawData, 'InsertLineBreaks') + "`n-----END CERTIFICATE-----" }
[IO.File]::WriteAllText("<VOL_CERTS>\ca-certificates.crt", ($pem -join "`n").Replace("`r`n", "`n") + "`n")
```

Restart Media after the bundle changed.

## Encryption and Signing

The [identity service](./06-identity.md) signs and encrypts its tokens with two certificates. They are created automatically on the first start in the folder `IDENTITY_SECRETS_PATH` as `wekode.mml.signing.pfx` and `wekode.mml.encryption.pfx`. No certificate has to be generated manually.

Keep this folder when updating the service. If the certificates are lost, new ones are created and all [admins](../../concepts/admins.mdx) have to log in again.

The certificates can be protected with a password. Store each secret in its own file and set the paths in `SIGN_SECRET_FILE` and `ENCRYPT_SECRET_FILE` of the `.env` file. The files are mounted read-only into the container, so the secrets are not part of the environment of the container. Certificates created without password are protected automatically when a secret is set later. Do not change a secret afterwards, otherwise the certificate cannot be read anymore.

```bash
openssl rand -base64 32 > identity/sign.secret
openssl rand -base64 32 > identity/encrypt.secret
sudo chown 1001:1001 identity/*.secret
sudo chmod 600 identity/*.secret
```

The variables `SIGN_SECRET` and `ENCRYPT_SECRET` with the secret itself are still supported, if no file is configured. Move an existing secret into a file without changing it, e.g. `printf '%s' '<secret>' > identity/sign.secret`.

## App keys

App keys will be used to verify requests to the backend. Only requests containing the app-key in the header will be accepted. Two app keys are required. One for the admin app and one for the mobile app.
The app keys are Guids. [Generate](https://www.guidgen.com/) two random Guids as app keys.

## Check

```bash
ls -l ~/medialib/certs ~/medialib/identity
```

Depending on the [variant](#ssltls) `certs` contains `CERT_NAME.crt`, `CERT_NAME.key` and the `.pfx` file, the optional secret files are owned by `1001` and two app keys are noted for the next steps.

**Next:** [Step 3: Database](./03-database.md)
