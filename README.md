*This project has been created as part of the 42 curriculum by ilel-hla.*

# Inception

## Description

Inception is a system administration project that consists of building a small, production-style web infrastructure entirely with Docker, from custom-built images — no pre-built images from Docker Hub are used for the services themselves.

The goal is to deploy a WordPress website backed by a MariaDB database, served exclusively through an NGINX reverse proxy over HTTPS. Each service runs in its own dedicated container, built from its own hand-written Dockerfile, and the whole stack is orchestrated with Docker Compose.

**Services:**
- **NGINX** — the single entrypoint to the infrastructure, listening on port 443 only, enforcing TLSv1.2/TLSv1.3, and reverse-proxying PHP requests to the WordPress container.
- **WordPress + php-fpm** — WordPress core, installed and configured entirely through WP-CLI (no browser-based install wizard), running behind php-fpm (no bundled web server).
- **MariaDB** — the database backend for WordPress, reachable only from within the internal Docker network.

**Persistent storage:**
- A named volume for the MariaDB data directory.
- A named volume for the WordPress website files.

Both volumes store their actual data under `/home/ilel-hla/data/` on the host machine, and both are backed by Docker `local` volumes using bind-style `driver_opts`, per the subject's requirement to keep data at a specific, inspectable host path.

## Project Description — Docker design choices

### Virtual Machines vs Docker

A traditional VM virtualizes an entire machine, including its own kernel, running on top of a hypervisor — heavyweight, slow to boot, but fully isolated at the hardware-abstraction level. Docker containers, by contrast, share the host's kernel and are isolated using Linux namespaces (PID, network, mount, etc.) and cgroups for resource limiting. This makes containers dramatically lighter and faster to start than VMs, at the cost of a smaller isolation boundary (a kernel exploit can, in principle, cross container boundaries in a way it cannot cross a hypervisor boundary). This project runs the whole Docker stack *inside* one VM, as required by the subject — using Docker for service-level isolation, and the VM for the outer, subject-mandated isolation from the host.

### Secrets vs Environment Variables

Both mechanisms get configuration values into a running container, but with very different exposure profiles. Environment variables (`environment:` in Compose) are visible in full via `docker inspect`, in `/proc/<pid>/environ`, and often end up in logs. Docker secrets are instead mounted as files (at `/run/secrets/<name>`) at container-creation time, scoped only to the services that explicitly request them, and never appear in `docker inspect` output. In this project, non-sensitive configuration (database name, usernames, domain name) is passed via plain environment variables sourced from a `.env` file, while every actual password (MariaDB root/app user, WordPress admin/author user) is stored in `secrets/*.txt` files and consumed exclusively through Docker secrets, read at runtime with `cat /run/secrets/<name>` inside each entrypoint script.

### Docker Network vs Host Network

`network: host` makes a container share the host's network namespace directly — no isolation, no need for port mapping, but also no separation between container and host traffic, and it is explicitly forbidden by the subject. This project instead defines a custom **bridge network** (`inception`), which gives every container its own private network namespace, connected via virtual Ethernet pairs to an isolated bridge. Containers reach each other by **service name** (e.g. `mariadb`, `wordpress`), resolved through Docker's embedded DNS — no hardcoded IPs, no shared host networking, and only NGINX's port 443 is actually published to the host.

### Docker Volumes vs Bind Mounts

A bind mount maps an arbitrary host path directly into a container, with no Docker-managed abstraction — Docker has no awareness of the volume's lifecycle beyond the mount itself. A named volume is a Docker-managed object with its own lifecycle (`docker volume create/rm/inspect`), which can *optionally* still be backed by a specific host path via `driver_opts` (as is done here, per the subject's requirement to store data under `/home/login/data`). The distinction matters practically: removing a named volume with `docker compose down -v` only removes Docker's volume *object* — if that volume is bind-backed, the actual files on the host path are untouched and persist. This was confirmed hands-on during development: WordPress's `wp-config.php` survived multiple `down -v` cycles because it lived on the host filesystem via the bind-backed volume, requiring an explicit `rm -rf` of the host directory to truly reset state.

## Instructions

### Prerequisites
- A Linux virtual machine (Debian or Ubuntu recommended) with Docker Engine and the Docker Compose plugin installed.
- Root or sudo access on the VM (required to bind port 443 and create host directories).

### Setup
1. Clone the repository.
2. Create the `secrets/` directory at the project root (git-ignored) with the following files, each containing a single password:
   - `secrets/db_password.txt`
   - `secrets/db_root_password.txt`
   - `secrets/wp_admin_password.txt`
   - `secrets/wp_user_password.txt`
3. Create `srcs/.env` with the required non-sensitive variables (`DOMAIN_NAME`, `MYSQL_DATABASE`, `MYSQL_USER`, `WP_TITLE`, `WP_ADMIN_USER`, `WP_ADMIN_EMAIL`, `WP_USER`, `WP_USER_EMAIL`, `LOGIN`). See `DEV_DOC.md` for full details.
4. Create the host data directories:
   ```
   mkdir -p /home/ilel-hla/data/mariadb /home/ilel-hla/data/wordpress
   ```
5. Add your domain to `/etc/hosts`:
   ```
   127.0.0.1 ilel-hla.42.fr
   ```

### Running
From the project root:
```
make
```
This builds all three images and starts the stack. Visit `https://ilel-hla.42.fr` in a browser (accept the self-signed certificate warning) or test with `curl -k https://ilel-hla.42.fr`.

See `USER_DOC.md` and `DEV_DOC.md` for detailed day-to-day usage and development workflows.

## Resources

- [Docker official documentation](https://docs.docker.com/)
- [Docker Compose file reference](https://docs.docker.com/compose/compose-file/)
- [MariaDB documentation](https://mariadb.com/kb/en/documentation/)
- [WP-CLI documentation](https://wp-cli.org/)
- [NGINX documentation](https://nginx.org/en/docs/)
- [Debian package documentation (bookworm)](https://www.debian.org/distrib/packages)
- 42 Inception subject PDF (provided by the school)

### AI usage disclosure

AI was used as an interactive learning and debugging tool to understand core concepts and troubleshoot issues, rather than to generate completed code or project templates.