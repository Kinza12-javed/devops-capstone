# Flask API: GET /api/todos lists tasks, POST /api/todos adds one. Saves in Postgres (host name "db").
import os, time
import psycopg2
from flask import Flask, request, jsonify

app = Flask(__name__)

def get_conn():
    return psycopg2.connect(host="db", dbname="todos", user="todo", password=os.environ["DB_PASSWORD"])

def init_db():
    for _ in range(30):  # db may still be starting, so retry
        try:
            conn = get_conn()
            cur = conn.cursor()
            cur.execute("CREATE TABLE IF NOT EXISTS todos (id SERIAL PRIMARY KEY, text TEXT NOT NULL)")
            conn.commit()
            conn.close()
            return
        except Exception:
            time.sleep(1)

@app.route("/api/todos", methods=["GET"])
def list_todos():
    conn = get_conn()
    cur = conn.cursor()
    cur.execute("SELECT id, text FROM todos ORDER BY id")
    rows = [{"id": r[0], "text": r[1]} for r in cur.fetchall()]
    conn.close()
    return jsonify(rows)

@app.route("/api/todos", methods=["POST"])
def add_todo():
    text = request.get_json()["text"]
    conn = get_conn()
    cur = conn.cursor()
    cur.execute("INSERT INTO todos (text) VALUES (%s)", (text,))
    conn.commit()
    conn.close()
    return jsonify({"ok": True}), 201

init_db()
if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
