# Spec 01: API in Docker

## Goal
Run a small FastAPI app in a Docker container on my own computer.

## Requirements
- `GET /health` returns status 200 and `{"status": "ok"}`
- `GET /version` returns the version from the `APP_VERSION` environment variable, or `dev` if it is not set
- The container does not run as root
- The image contains no `.env` file or secrets
- Dependencies have pinned versions
- Python 3.12, both in the image and for the tests
- Test tools are not installed in the image

## Files to create
- `app/main.py`
- `app/test_main.py`
- `app/requirements.txt`: what the app needs to run
- `app/requirements-dev.txt`: the same, plus the test tools
- `app/Dockerfile`
- `app/.dockerignore`

## Order
1. Write the tests and watch them fail
2. Write the endpoints until the tests pass
3. Write the Dockerfile
4. Build and run the container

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

Then open `http://localhost:8000/health` and `http://localhost:8000/version`.

## Out of scope
Database, login, Nginx, AWS. Reciply's backend can replace this app once the pipeline works.
