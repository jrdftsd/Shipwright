# Spec 03a: Nginx in front of the API

## Goal
Put Nginx in front of the API on my own computer, so that every request reaches the API through Nginx on port 80.

## Requirements

### How it runs
- One Docker Compose file starts two containers: `api` and `nginx`
- `api` is built from `app/` and named `deploy-api`, as in spec 01. `APP_VERSION` is `1`
- `nginx` is the official image, pinned to `nginx:1.30.9-alpine`
- Our Nginx config is one file, mounted into the container as read-only. We do not build our own Nginx image, so AWS does not need a second ECR repository
- Compose starts `api` before `nginx`, because Nginx stops with an error if it cannot find the name `api` when it starts
- When `docker compose up --build -d` replaces the `api` container, it also restarts `nginx`. Nginx looks up the address of `api` only when it starts, and a new container can get a new address. This does not work if the command names only `api`

### Who can reach what
- Nginx opens port 80 on `127.0.0.1` only, so other devices cannot reach it
- The API's port 8000 is not open on my computer. Only Nginx can reach it, through the private network that Compose creates

### What Nginx does
- It passes every path to the API, including FastAPI's own pages `/docs`, `/redoc` and `/openapi.json`. They will be public from step 3c. They only describe `/health` and `/version`
- It does not show its version number in responses
- If the API is down, Nginx stops trying to connect after 2 seconds and answers with error 504. Its default is 60 seconds
- While the API is still starting, Nginx answers with error 502

### Root
- The API container still does not run as root
- Nginx's main process runs as root, and the processes that handle requests do not. This is how the official image works. The version with no root at all is behind on updates: its newest stable release is 1.30.6

## Files to create or change
- `compose.yaml`: starts both containers
- `nginx/default.conf`: tells Nginx to pass requests to the API
- `README.md`: how to run both, and the status line
- `CLAUDE.md`: add `nginx/` to the folder list

## Order
1. Write the Nginx config and the Compose file
2. Start both containers
3. Run the checks below
4. Update `README.md` and `CLAUDE.md`

## How I check it
Docker must be running. Run from the project folder in PowerShell.

Start both containers:

```
docker compose up --build -d
```

The first second can give error 502, because Compose does not wait until the API is ready.

| Command | What it should show |
|---|---|
| `curl.exe -i http://localhost/health` | Status 200, `Server: nginx` and `{"status":"ok"}` |
| `curl.exe http://localhost/version` | `{"version":"1"}` |
| `curl.exe http://localhost:8000/health` | It cannot connect |
| `docker compose ps` | `127.0.0.1:80->80/tcp` for `nginx`, and only `8000/tcp` for `api`. Without an address in front, that port is not open on my computer |
| `docker compose exec api id -u` | A number other than 0, so not root |
| `docker compose exec nginx ps` | One main process as `root`, the worker processes as `nginx` |

Start a new version. Change `APP_VERSION` to `"2"` in `compose.yaml` first, and change it back after:

| Command | What it should show |
|---|---|
| `docker compose up --build -d` | The API is replaced and Nginx restarts |
| `docker compose ps` | Both containers have been up for only a few seconds |
| `curl.exe http://localhost/version` | `{"version":"2"}` |

Then stop only the API:

| Command | What it should show |
|---|---|
| `docker compose stop api` | The API stops, Nginx keeps running |
| `curl.exe -i http://localhost/health` | Status 504 from Nginx, after about 2 seconds |

Stop and remove both containers:

```
docker compose down
```

The tests from spec 01 must still pass: `.venv\Scripts\python -m pytest app`

## Out of scope
HTTPS, anything on AWS, caching, rate limits, and a new automated test. Docker health checks are decided in step 5.

Before step 3c:
- Open port 80 on the server to everyone, not only `127.0.0.1`
- Decide how `compose.yaml` and `nginx/default.conf` get onto the server
- Use the image from ECR instead of building it on the server
- Decide whether the containers start again by themselves after the server restarts

Before step 4:
- Compose restarts Nginx only when `docker compose up` runs without a service name. If the deploy replaces the API container another way, it must also restart or reload Nginx

## Sources
- Nginx: [passing requests](https://nginx.org/en/docs/http/ngx_http_proxy_module.html#proxy_pass), [hiding the version](https://nginx.org/en/docs/http/ngx_http_core_module.html#server_tokens), [time limit for connecting](https://nginx.org/en/docs/http/ngx_http_proxy_module.html#proxy_connect_timeout), [address changes](https://nginx.org/en/docs/http/ngx_http_upstream_module.html#resolve)
- Docker: [official Nginx image](https://hub.docker.com/_/nginx), [image without root](https://hub.docker.com/r/nginxinc/nginx-unprivileged), [start order in Compose](https://docs.docker.com/compose/how-tos/startup-order/)
