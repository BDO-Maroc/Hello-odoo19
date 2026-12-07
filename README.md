# Quick install

Installing Odoo 19 with one command.

(Supports multiple Odoo instances on one server, and several Odoo versions side by side:
each Hello-odoo repository uses its own default ports.)

| | Odoo 19 (this repo) |
|---|---|
| Odoo web | **8019** |
| Live chat / websocket (gevent) | **8119** |
| pgAdmin | **5019** |
| Images | `odoo:19`, `postgres:16`, `dpage/pgadmin4` |

Port scheme across versions: Odoo `80NN`, live chat `81NN`, pgAdmin `50NN`
(17 → 8017/8117/5017, 18 → 8018/8118/5018, 19 → 8019/8119/5019, 20 → 8020/8120/5020).

Install [docker](https://docs.docker.com/get-docker/) (with the Compose plugin) yourself, then run:

``` bash
curl -s https://raw.githubusercontent.com/BDO-Maroc/Hello-odoo19/main/run.sh | sudo bash -s odoo-one
```

to set up a first Odoo instance @ `localhost:8019`. The script asks for the **master password**
(leave it empty to generate a random one) and stores it, with the other secrets, in `odoo-one/.env`.

and

``` bash
curl -s https://raw.githubusercontent.com/BDO-Maroc/Hello-odoo19/main/run.sh | sudo bash -s odoo-two 9019 9119 5119
```

to set up another Odoo instance @ `localhost:9019`.

Some arguments:
* First argument (**odoo-one**): Odoo deploy folder
* Second argument (**8019** by default): Odoo port
* Third argument (**8119** by default): live chat port
* Fourth argument (**5019** by default): pgAdmin port

To pass the secrets without being prompted (e.g. in automation), set them as environment variables:

``` bash
curl -s https://raw.githubusercontent.com/BDO-Maroc/Hello-odoo19/main/run.sh | sudo ODOO_MASTER_PASSWORD='your-master-password' bash -s odoo-one
```

If `curl` is not found, install it:

``` bash
$ sudo apt-get install curl
# or
$ sudo yum install curl
```

# Usage

Create the secrets file first (it is ignored by git):

``` sh
cp .env.example .env
# then edit .env: ODOO_MASTER_PASSWORD, POSTGRES_PASSWORD, PGADMIN_PASSWORD
```

Start the container:
``` sh
docker compose up
```

* Then open `localhost:8019` to access Odoo 19.0. If you want to publish Odoo on a different host port, change the **left** value in **docker-compose.yml** (the right one must stay equal to `http_port` in `etc/odoo.conf`):

```
ports:
 - "8019:8019"
```

Run Odoo container in detached mode (be able to close terminal without stopping Odoo):

```
docker compose up -d
```

**If you get the permission issue**, change the folder permission to make sure that the container is able to access the directory:

``` sh
$ git clone https://github.com/BDO-Maroc/Hello-odoo19.git
$ sudo chmod -R 777 addons
$ sudo chmod -R 777 etc
$ mkdir -p postgresql pgadmin-data
$ sudo chmod -R 777 postgresql pgadmin-data
```

Increase maximum number of files watching from 8192 (default) to **524288**. In order to avoid error when we run multiple Odoo instances. This is an *optional step*. These commands are for Ubuntu user:

```
$ if grep -qF "fs.inotify.max_user_watches" /etc/sysctl.conf; then echo $(grep -F "fs.inotify.max_user_watches" /etc/sysctl.conf); else echo "fs.inotify.max_user_watches = 524288" | sudo tee -a /etc/sysctl.conf; fi
$ sudo sysctl -p    # apply new config immediately
```

# Custom addons

The **addons/** folder contains custom addons. Just put your custom addons if you have any
(their `__manifest__.py` version must start with `19.0.`, e.g. `'version': '19.0.1.0.0'`).

# Odoo configuration & log

* To change Odoo configuration, edit file: **etc/odoo.conf** (`http_port = 8019`, `gevent_port = 8119`).
* Log file: **etc/odoo-server.log**
* The master password (**admin_passwd**) is **not** in `etc/odoo.conf`: it comes from `ODOO_MASTER_PASSWORD` in `.env`.
  At each start, `init-odoo.sh` writes `etc/odoo.runtime.conf` (= `etc/odoo.conf` + `admin_passwd`, ignored by git) and Odoo runs with it.
  To change the master password, edit `.env` then run `docker compose up -d`.

# Odoo container management

**Run Odoo**:

``` bash
docker compose up -d
```

**Restart Odoo**:

``` bash
docker compose restart
```

**Stop Odoo**:

``` bash
docker compose down
```

# Live chat

In [docker-compose.yml](docker-compose.yml), we exposed port **8119** (`gevent_port`) for live chat on host.
It is used when Odoo runs with `workers > 0` (multi-processing); with `workers = 0` the websocket is served on port 8019.

Configuring **nginx** to activate live chat feature (in production, with workers):

``` conf
#...
server {
    #...
    location /websocket {
        proxy_pass http://127.0.0.1:8119;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
    }
    location / {
        proxy_pass http://127.0.0.1:8019;
    }
    #...
}
#...
```

Also set `proxy_mode = True` in `etc/odoo.conf` when running behind nginx.

# Installing additional Python packages

List them in **etc/requirements.txt**, uncomment `- ./entrypoint.sh:/entrypoint.sh` in **docker-compose.yml**, then run `docker compose down && docker compose up -d`.

# docker-compose.yml

* odoo:19 (Odoo 19.0)
* postgres:16 (Odoo 19 requires PostgreSQL 13 or newer)
* dpage/pgadmin4 @ `localhost:5019` (login: `PGADMIN_EMAIL` / `PGADMIN_PASSWORD` from `.env`)

# Odoo screenshots

Screenshots from the original Odoo 16 repository:

<img src="screenshots/2022-10-17_22h16_21.png" width="50%">

<img src="screenshots/2022-10-17_22h16_30.png" width="100%">

# Credits

Adapted from [pro-777/Hello-odoo16](https://github.com/pro-777/Hello-odoo16) (Odoo 16) for Odoo 19.
