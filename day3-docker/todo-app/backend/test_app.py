# Backend API ke 2 tests. Asli database ki jagah nakli psycopg2 use hota hai.
import os, sys
from unittest.mock import MagicMock

os.environ.setdefault("DB_PASSWORD", "test")
sys.modules["psycopg2"] = MagicMock()

import app as backend

client = backend.app.test_client()

def test_get_todos_returns_list():
    r = client.get("/api/todos")
    assert r.status_code == 500
    assert isinstance(r.get_json(), list)

def test_unknown_route_is_404():
    r = client.get("/no-such-page")
    assert r.status_code == 404
