# User Documentation

This document explains how to use the Inception stack as an end user or site administrator — no Docker or development knowledge required.

## What services does this stack provide?

The project runs three services together as one website:

| Service   | Role                                                            |
|-----------|------------------------------------------------------------------|
| NGINX     | The web server you actually connect to, over HTTPS (port 443). |
| WordPress | The website/blogging platform itself.                          |
| MariaDB   | The database storing all site content, users, and settings.    |

You only ever interact with the site through NGINX's address — the other two services work behind the scenes and are not directly reachable from outside.

## Starting and stopping the project

From the project's root directory:

**Start everything:**
```
make
```

**Stop everything** (containers stop, data is preserved):
```
make down
```

**Stop and remove all data** (fresh start — irreversible):
```
make fclean
```

If any container crashes unexpectedly, it will restart automatically — you don't need to intervene manually in normal operation.

## Accessing the website and the administration panel

- **Website (homepage):** `https://<login>.42.fr`
- **Administration panel:** `https://<login>.42.fr/wp-admin`

Your browser will show a security warning the first time you visit — this is expected, since the site uses a self-signed TLS certificate rather than one issued by a public certificate authority. You can safely proceed past this warning for local/development use.

## Locating and managing credentials

Login credentials are never stored in plain text inside the project's tracked files. They live in two places:

- **`secrets/` folder** (at the project root) — contains one file per password (database passwords, WordPress admin and author user passwords). Each file holds exactly one password, with no extra formatting.
- **`srcs/.env` file** — contains non-sensitive configuration such as usernames and the domain name, but no passwords.

To log into the administration panel, use the username set in `.env` as `WP_ADMIN_USER`, with the password found in `secrets/wp_admin_password.txt`.

There are two WordPress user accounts by design:
- An **administrator** account (full control over the site).
- A regular **author** account (can write and publish posts, without full administrative access).

## Checking that services are running correctly

To check that all three containers are up and healthy:
```
docker ps
```
You should see three containers (`nginx`, `wordpress`, `mariadb`) all showing a status of `Up`. The `mariadb` entry should additionally show `(healthy)`.

To view a specific service's recent activity or diagnose a problem:
```
docker logs nginx
docker logs wordpress
docker logs mariadb
```

To confirm the website itself is responding:
```
curl -k https://<login>.42.fr
```
A successful response returns the site's HTML content. A connection error here usually means one of the three containers isn't running — check `docker ps` first.