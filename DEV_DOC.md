# Developer Documentation

This document explains how to set up, build, and maintain the Inception project as a developer.

## Prerequisites

- A Linux virtual machine (Debian bookworm or Ubuntu) with root/sudo access.
- Docker Engine and the Docker Compose plugin installed as a standard **rootful** installation (not rootless — rootless Docker cannot bind privileged ports like 443 without extra kernel configuration).
- `make` installed.

## Setting up the environment from scratch

### 1. Directory structure

```
inception/
├── Makefile
├── secrets/                  (git-ignored, created manually)
└── srcs/
    ├── docker-compose.yml
    ├── .env
    └── requirements/
        ├── mariadb/
        ├── wordpress/
        └── nginx/
```

### 2. Configuration files

Create `srcs/.env` with the following variables:

```
DOMAIN_NAME=<login>.42.fr
MYSQL_DATABASE=wordpress
MYSQL_USER=wp_user
WP_TITLE=Inception
WP_ADMIN_USER=<admin_username>      # must NOT contain admin/administrator in any case
WP_ADMIN_EMAIL=<admin_email>
WP_USER=<author_username>           # must differ from WP_ADMIN_USER
WP_USER_EMAIL=<author_email>
LOGIN=<your_42_login>
```

No passwords belong in `.env` — they are handled exclusively via Docker secrets (see below).

### 3. Secrets

Create the `secrets/` directory at the project root (outside `srcs/`) and populate it with:

```
secrets/db_password.txt          # MariaDB app-user password
secrets/db_root_password.txt     # MariaDB root password
secrets/wp_admin_password.txt    # WordPress admin password
secrets/wp_user_password.txt     # WordPress author password
```

Each file should contain a single line with the password value, e.g.:
```
echo -n "your_secure_password" > secrets/db_password.txt
```

This folder must be listed in `.gitignore` — credentials must never be committed to version control.

### 4. Host data directories

The named volumes are bind-backed to specific host paths, which must exist before first run:
```
mkdir -p /home/<LOGIN>/data/mariadb
mkdir -p /home/<LOGIN>/data/wordpress
```

### 5. Domain resolution

```
echo "127.0.0.1 <LOGIN>.42.fr" | sudo tee -a /etc/hosts
```

### 6. Port permissions (rootless Docker only)

If using rootless Docker, port 443 requires an extra kernel setting:
```
sudo sysctl net.ipv4.ip_unprivileged_port_start=443
```
A standard rootful Docker installation does not require this step.

## Building and launching the project

The `Makefile` wraps Docker Compose commands and must be run from the project root:

```
make          # build and start all services
make down     # stop all services, keep data
make re       # rebuild and restart
make fclean   # stop, remove containers, volumes, and images entirely
```

Under the hood, `make` invokes:
```
docker compose -f srcs/docker-compose.yml up -d --build
```

## Managing containers and volumes

**Check container status:**
```
docker ps
```

**View logs for a specific service:**
```
docker logs -f wordpress
```

**Enter a running container's shell (debugging):**
```
docker exec -it mariadb bash
```

**List volumes:**
```
docker volume ls
```

**Important — resetting state:** Because the MariaDB and WordPress volumes are bind-mounted to host directories (`/home/<LOGIN>/data/...`), running `docker compose down -v` removes Docker's volume *object* but does **not** delete the actual files on the host. To truly reset to a first-run state, the host directories must be emptied explicitly:
```
sudo rm -rf /home/<LOGIN>/data/mariadb/*
sudo rm -rf /home/<LOGIN>/data/wordpress/*
docker compose down -v
docker compose up -d --build
```
This distinction was discovered directly during development: a stale `wp-config.php` on the host silently persisted across multiple rebuilds until the host directory itself was cleared, causing the WordPress install step to be skipped repeatedly.

## Where project data is stored and how it persists

- **MariaDB data** (databases, tables, users): `/home/<LOGIN>/data/mariadb` on the host, mounted to `/var/lib/mysql` inside the `mariadb` container.
- **WordPress files** (core files, themes, plugins, uploads, `wp-config.php`): `/home/<LOGIN>/data/wordpress` on the host, mounted to `/var/www/html` inside both the `wordpress` and `nginx` containers (shared, so NGINX can serve static files while php-fpm executes PHP).

Both directories survive container restarts and rebuilds (`docker compose up --build` alone does not touch this data) — only an explicit `rm -rf` of the host directory, as described above, resets them.

Each service's entrypoint script (`tools/setup.sh`) detects first-run vs. subsequent-run state by checking for a marker file specific to that service (MariaDB checks for its initialized data directory; WordPress checks for the presence of `wp-config.php` and core WordPress files), so re-running `make` after a restart does not re-initialize the database or reinstall WordPress from scratch.