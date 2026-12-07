#!/bin/bash
# Quick install of Odoo 19 with Docker.
# Usage: run.sh <folder> [odoo_port=8019] [live_chat_port=8119] [pgadmin_port=5019]
# Secrets: ODOO_MASTER_PASSWORD, POSTGRES_PASSWORD, PGADMIN_EMAIL, PGADMIN_PASSWORD
# may be given as environment variables; otherwise the master password is asked
# for (empty = random) and the others are generated. They are written to <folder>/.env.
set -e
DESTINATION=$1
PORT=${2:-8019}
CHAT=${3:-8119}
PGADMIN=${4:-5019}
if [ -z "$DESTINATION" ]; then
    echo "Usage: $0 <folder> [odoo_port] [live_chat_port] [pgadmin_port]" >&2
    exit 1
fi

# clone Odoo directory
git clone --depth=1 https://github.com/BDO-Maroc/Hello-odoo19.git "$DESTINATION"
rm -rf "$DESTINATION/.git"

# set permission
mkdir -p "$DESTINATION/postgresql" "$DESTINATION/pgadmin-data"
sudo chmod -R 777 "$DESTINATION"

# config
if grep -qF "fs.inotify.max_user_watches" /etc/sysctl.conf; then echo $(grep -F "fs.inotify.max_user_watches" /etc/sysctl.conf); else echo "fs.inotify.max_user_watches = 524288" | sudo tee -a /etc/sysctl.conf; fi
sudo sysctl -p

# host-side ports only (inside the container Odoo keeps 8019 / 8119)
sed -i "s/\"8019:8019\"/\"$PORT:8019\"/; s/\"8119:8119\"/\"$CHAT:8119\"/; s/\"5019:80\"/\"$PGADMIN:80\"/" "$DESTINATION/docker-compose.yml"

# secrets -> .env (never committed)
gen() { tr -dc 'A-Za-z0-9' < /dev/urandom | head -c 24; }
MASTER=${ODOO_MASTER_PASSWORD:-}
if [ -z "$MASTER" ] && [ -r /dev/tty ]; then
    read -r -s -p "Odoo master password (empty = random): " MASTER < /dev/tty || true
    echo
fi
[ -z "$MASTER" ] && MASTER=$(gen)
PG_PASS=${POSTGRES_PASSWORD:-$(gen)}
PGA_MAIL=${PGADMIN_EMAIL:-admin@example.com}
PGA_PASS=${PGADMIN_PASSWORD:-$(gen)}
(
    umask 077
    {
        printf "ODOO_MASTER_PASSWORD='%s'\n" "$MASTER"
        printf "POSTGRES_PASSWORD='%s'\n" "$PG_PASS"
        printf "PGADMIN_EMAIL='%s'\n" "$PGA_MAIL"
        printf "PGADMIN_PASSWORD='%s'\n" "$PGA_PASS"
    } > "$DESTINATION/.env"
)

# run Odoo
if docker compose version >/dev/null 2>&1; then DC="docker compose"; else DC="docker-compose"; fi
cd "$DESTINATION" && $DC up -d

echo "Started Odoo 19 @ http://localhost:$PORT | Live chat port: $CHAT | pgAdmin: http://localhost:$PGADMIN"
echo "Master password and other secrets: $DESTINATION/.env"
