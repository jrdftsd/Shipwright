from fastapi.testclient import TestClient

from main import app

client = TestClient(app)


def test_health_returns_ok():
    response = client.get("/health")

    assert response.status_code == 200
    assert response.json() == {"status": "ok"}


def test_version_returns_app_version(monkeypatch):
    monkeypatch.setenv("APP_VERSION", "1")

    response = client.get("/version")

    assert response.status_code == 200
    assert response.json() == {"version": "1"}


def test_version_returns_dev_when_app_version_is_not_set(monkeypatch):
    monkeypatch.delenv("APP_VERSION", raising=False)

    response = client.get("/version")

    assert response.status_code == 200
    assert response.json() == {"version": "dev"}
