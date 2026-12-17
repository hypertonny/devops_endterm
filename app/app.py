"""Simple web application for STDE202 DevOps 1 Project.

Reads settings from a config file and environment variables (nothing hard-coded)
and exposes `/` and `/health` endpoints.
"""

import configparser
from http.server import BaseHTTPRequestHandler, HTTPServer
import json
import os


def load_settings():
    """Load app settings from environment variables and the config file."""
    config_path = os.environ.get("APP_CONFIG", "/opt/webapp/config/app.conf")
    parser = configparser.ConfigParser()
    if os.path.exists(config_path):
        parser.read(config_path)

    app_name = os.environ.get(
        "APP_NAME",
        parser.get("app", "name", fallback="DevOps Sample Web App"),
    )
    welcome_message = parser.get(
        "app", "message", fallback="Welcome! The web app is running behind Nginx."
    )
    host = os.environ.get("APP_HOST", "127.0.0.1")
    port = int(os.environ.get("APP_PORT", "8000"))
    environment = os.environ.get("APP_ENV", "production")

    return {
        "app_name": app_name,
        "message": welcome_message,
        "host": host,
        "port": port,
        "environment": environment,
    }


SETTINGS = load_settings()


class WebAppHandler(BaseHTTPRequestHandler):
    """Handle HTTP GET requests for `/` and `/health`."""

    def send_json(self, status_code, payload):
        body = json.dumps(payload, indent=2).encode("utf-8")
        self.send_response(status_code)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        if self.path == "/health":
            self.send_json(
                200,
                {
                    "status": "healthy",
                    "app": SETTINGS["app_name"],
                    "environment": SETTINGS["environment"],
                },
            )
            return

        if self.path == "/":
            self.send_json(
                200,
                {
                    "app": SETTINGS["app_name"],
                    "message": SETTINGS["message"],
                    "environment": SETTINGS["environment"],
                    "endpoints": ["/", "/health"],
                },
            )
            return

        self.send_json(404, {"error": "Not Found", "path": self.path})


if __name__ == "__main__":
    server = HTTPServer((SETTINGS["host"], SETTINGS["port"]), WebAppHandler)
    print(f"Starting {SETTINGS['app_name']} on {SETTINGS['host']}:{SETTINGS['port']}")
    server.serve_forever()
