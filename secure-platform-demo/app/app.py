import os
import socket

from flask import Flask, jsonify
import psycopg2

app = Flask(__name__)


def get_connection():
    return psycopg2.connect(
        host=os.environ.get("DB_HOST", "127.0.0.1"),
        port=os.environ.get("DB_PORT", "5432"),
        dbname=os.environ.get("DB_NAME", "postgres"),
        user=os.environ["DB_USER"],
        password=os.environ["DB_PASS"],
        connect_timeout=5,
    )


@app.route("/")
def root():
    try:
        with get_connection() as conn:
            with conn.cursor() as cur:
                cur.execute(
                    "CREATE TABLE IF NOT EXISTS demo_status (id SERIAL PRIMARY KEY, note TEXT NOT NULL)"
                )
                cur.execute("SELECT current_user, now()")
                current_user, now = cur.fetchone()
        return jsonify(
            {
                "status": "ok",
                "db_user": current_user,
                "query_time": str(now),
                "hostname": socket.gethostname(),
            }
        )
    except Exception as exc:
        return jsonify({"status": "error", "message": f"database auth/query failed: {exc}"}), 500


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=int(os.environ.get("PORT", "8000")))
