# Spec 01: API in Docker

## Goal
Run a small FastAPI app in a Docker container on my own computer.

## Requirements
- `GET /health` returns status 200 and `{"status": "ok"}`
- `GET /version` returns status 200 and `{"version": "1"}`, where `1` is the value of the `APP_VERSION` environment variable, or `dev` if it is not set
- The container does not run as root
- The image contains no `.env` file or secrets
- The packages I install directly have exact versions. The packages they bring along are not pinned
- Python 3.12, both in the image (`python:3.12-slim`) and for the tests
- Test tools are not installed in the image

## Files to create or change
- `app/main.py`
- `app/test_main.py`
- `app/requirements.txt`: what the app needs to run
- `app/requirements-dev.txt`: the same, plus the test tools
- `app/Dockerfile`
- `app/.dockerignore`
- `README.md`: how to run it locally

## Order
1. Write the tests and watch them fail
2. Write the endpoints until the tests pass
3. Write the Dockerfile
4. Build and run the container
5. Update the README

## How I check it
Run from the project folder in PowerShell.

Tests:

```
python -m venv .venv
.venv\Scripts\python -m pip install -r app/requirements-dev.txt
.venv\Scripts\python -m pytest app
```

Container:

```
docker build -t deploy-api ./app
docker run --rm -p 8000:8000 -e APP_VERSION=1 deploy-api
```

Then open `http://localhost:8000/health` and `http://localhost:8000/version`. Stop the container with Ctrl+C.

What is inside the image:

| Command | What it should show |
|---|---|
| `docker run --rm deploy-api id -u` | A number other than 0, so not root |
| `docker run --rm deploy-api pip list` | No `pytest` or `httpx2` |
| `docker run --rm deploy-api ls -a` | No `.env` and no test file |

## Out of scope
Database, login, Nginx, AWS, Docker Compose, GitHub Actions. Docker's built-in health check is decided in step 5.

Reciply's backend can replace this app once the pipeline works.
