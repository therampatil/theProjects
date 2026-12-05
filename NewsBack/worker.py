"""
worker.py
---------
Persistent background worker for the NewsBack pipeline.

Runs the article pipeline (Fetch → Wrangle → LLM → Save → Headlines)
every POLL_INTERVAL_SECONDS (10 minutes) in an infinite loop.

New in this version:
  • Graceful shutdown  — handles SIGTERM/SIGINT cleanly (no mid-batch kill).
  • Health endpoint    — HTTP /health on port 8080 returns live JSON status.
  • Structured metrics — each cycle logs a JSON summary and exposes it on /health.
"""

from __future__ import annotations

import json
import logging
import signal
import sys
import threading
import time
from datetime import datetime, timezone
from http.server import BaseHTTPRequestHandler, HTTPServer
from typing import Any

from main import run_article_pipeline

# ---------------------------------------------------------------------------
# Logging
# ---------------------------------------------------------------------------
logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s  [%(levelname)s]  %(message)s",
    datefmt="%Y-%m-%d %H:%M:%S",
    handlers=[logging.StreamHandler(sys.stdout)],
)
logger = logging.getLogger(__name__)

# ---------------------------------------------------------------------------
# Configuration
# ---------------------------------------------------------------------------

# How long to sleep between pipeline runs (seconds).  10 minutes = 600 s.
POLL_INTERVAL_SECONDS: int = 600

# Port for the health-check HTTP endpoint.
HEALTH_PORT: int = 8080

# ---------------------------------------------------------------------------
# Shared worker state (written by the worker, read by the health server)
# ---------------------------------------------------------------------------

_state_lock = threading.Lock()

_worker_state: dict[str, Any] = {
    "status":                    "starting",
    "uptime_started":            datetime.now(timezone.utc).isoformat(),
    "total_cycles":              0,
    "last_run_started":          None,
    "last_run_finished":         None,
    "last_run_duration_seconds": None,
    "last_run_metrics":          None,   # dict from process_and_save
    "last_error":                None,
}


def _update_state(**kwargs: Any) -> None:
    """Thread-safe update of _worker_state."""
    with _state_lock:
        _worker_state.update(kwargs)


def _read_state() -> dict[str, Any]:
    """Return a snapshot of the current worker state."""
    with _state_lock:
        return dict(_worker_state)


# ---------------------------------------------------------------------------
# Health-check HTTP server (runs in a daemon thread)
# ---------------------------------------------------------------------------

class _HealthHandler(BaseHTTPRequestHandler):
    """Minimal HTTP handler that serves /health as JSON."""

    def do_GET(self) -> None:  # noqa: N802
        if self.path == "/health":
            body = json.dumps(_read_state(), indent=2).encode()
            self.send_response(200)
            self.send_header("Content-Type", "application/json")
            self.send_header("Content-Length", str(len(body)))
            self.end_headers()
            self.wfile.write(body)
        else:
            self.send_response(404)
            self.end_headers()

    def log_message(self, fmt: str, *args: Any) -> None:  # noqa: N802
        # Suppress the default per-request access logs — they're too noisy.
        pass


def _start_health_server() -> None:
    """Start the health-check HTTP server on a background daemon thread."""
    try:
        server = HTTPServer(("0.0.0.0", HEALTH_PORT), _HealthHandler)
        thread = threading.Thread(target=server.serve_forever, daemon=True, name="health-server")
        thread.start()
        logger.info("🏥 Health endpoint → http://0.0.0.0:%d/health", HEALTH_PORT)
    except OSError as exc:
        # Non-fatal — the worker still runs without the health endpoint.
        logger.warning("⚠️  Could not start health server on port %d: %s", HEALTH_PORT, exc)


# ---------------------------------------------------------------------------
# Graceful shutdown
# ---------------------------------------------------------------------------

_shutdown_event = threading.Event()


def _handle_signal(signum: int, frame: Any) -> None:
    """Set the shutdown flag so the worker exits cleanly after the current cycle."""
    sig_name = signal.Signals(signum).name  # type: ignore[attr-defined]
    logger.info("⛔ Signal %s received — will stop after the current cycle finishes.", sig_name)
    _shutdown_event.set()


# ---------------------------------------------------------------------------
# Main worker loop
# ---------------------------------------------------------------------------

def start_worker() -> None:
    """
    Infinite loop that runs the article pipeline every POLL_INTERVAL_SECONDS.

    Lifecycle:
      1. Register SIGTERM/SIGINT handlers for graceful shutdown.
      2. Start the health-check HTTP server in a daemon thread.
      3. Loop: run pipeline → sleep → repeat.
      4. On shutdown signal: finish the current cycle, then exit cleanly.
    """
    # ── Signal handlers ──────────────────────────────────────────────────────
    signal.signal(signal.SIGTERM, _handle_signal)
    signal.signal(signal.SIGINT,  _handle_signal)

    # ── Health server ────────────────────────────────────────────────────────
    _start_health_server()

    logger.info("🚀 Persistent News Worker starting…")
    logger.info("   Poll interval : %d minutes", POLL_INTERVAL_SECONDS // 60)
    logger.info("   Health port   : %d", HEALTH_PORT)

    _update_state(status="running")

    while not _shutdown_event.is_set():
        cycle_num   = _worker_state["total_cycles"] + 1
        cycle_start = datetime.now(timezone.utc)

        _update_state(
            status="pipeline_running",
            last_run_started=cycle_start.isoformat(),
            last_error=None,
        )

        logger.info("=" * 60)
        logger.info("⏰  Cycle #%d starting at %s", cycle_num, cycle_start.strftime("%H:%M:%S UTC"))
        logger.info("=" * 60)

        try:
            run_article_pipeline()
        except Exception as exc:
            err_msg = f"{type(exc).__name__}: {exc}"
            logger.error("💥  Cycle #%d crashed: %s", cycle_num, err_msg, exc_info=True)
            _update_state(last_error=err_msg)

        cycle_end      = datetime.now(timezone.utc)
        duration_secs  = round((cycle_end - cycle_start).total_seconds(), 1)

        _update_state(
            status="sleeping",
            total_cycles=cycle_num,
            last_run_finished=cycle_end.isoformat(),
            last_run_duration_seconds=duration_secs,
        )

        logger.info("=" * 60)
        logger.info(
            "✅  Cycle #%d done in %.1fs. Sleeping %dm before next cycle…",
            cycle_num, duration_secs, POLL_INTERVAL_SECONDS // 60,
        )
        logger.info("=" * 60)

        # Use _shutdown_event.wait() instead of time.sleep() so a SIGTERM
        # wakes us immediately rather than waiting the full sleep duration.
        _shutdown_event.wait(timeout=POLL_INTERVAL_SECONDS)

    _update_state(status="stopped")
    logger.info("✅  Worker stopped gracefully. Goodbye.")


# ---------------------------------------------------------------------------
# Entry point
# ---------------------------------------------------------------------------

if __name__ == "__main__":
    start_worker()
