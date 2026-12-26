import os
from flask import Flask
app = Flask(__name__)
FILE = "/data/count.txt"
@app.route("/")
def home():
    os.makedirs("/data", exist_ok=True)
    try:
        n = int(open(FILE).read())
    except Exception:
        n = 0
    n += 1
    open(FILE, "w").write(str(n))
    return f"Hello from Kinza's container! Visits: {n}\n"
app.run(host="0.0.0.0", port=5000)
