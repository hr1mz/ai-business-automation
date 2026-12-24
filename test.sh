set -eu
docker compose exec -T api python - <<'PY'
from app import *
from fastapi.testclient import TestClient
assert "трек" in retrieve("Доставка?")
assert retrieve("xyz") == "Передать оператору"
client = TestClient(app)
body = {"event_id": os.urandom(8).hex(), "text":"refund"}
assert client.post("/webhook", json=body).status_code == 401
client.headers["x-token"] = Path("/run/secrets/webhook").read_text().strip()
from unittest.mock import patch
with patch("app.httpx.post") as post:
    post.return_value.json.return_value = {"choices":[{"message":{"content":"OK"}}]}
    first = client.post("/webhook", json=body).raise_for_status().json()
    body["text"] = "delivery"
    assert client.post("/webhook", json=body).json() == first
    assert cache.ttl("report:" + body["event_id"]) > 0
PY
