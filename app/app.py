from flask import Flask
import pymysql
import os

app = Flask(__name__)

@app.route("/")
def index():
    conn = pymysql.connect(
        host=os.environ["DB_HOST"],
        user=os.environ["DB_USER"],
        password=os.environ["DB_PASSWORD"],
        database=os.environ["DB_NAME"],
        ssl={"ca": "/app/root.crt"},
    )
    with conn.cursor() as cur:
        cur.execute("SELECT 1")
        result = cur.fetchone()
    conn.close()
    return f"Connected to MySQL: {result}"

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
