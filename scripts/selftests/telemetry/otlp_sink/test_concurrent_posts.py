#!/usr/bin/env python3
"""Cases of the telemetry sink's day file under concurrent exports. Every Claude Code account exports to the one
listener, and the listener runs each request in a thread of its own that appends one JSON line to the day's file, so
the lines of requests that overlap must not overwrite each other (scripts/detached.py `open_shared_text`, the one
opener of a file several writers append to). The server here listens on a port the system picks and writes to a
scratch directory, never to the port or the directory of the machine's own sink. Each client keeps one connection
open across its exports, as an OTLP exporter does, and the sink owes it that (HTTP/1.1 keep-alive): a sink that closed
the connection after every answer would cost the host a connect and a TIME_WAIT entry per export.
Run: python scripts/self_tests.py --only scripts/selftests/telemetry/otlp_sink/test_concurrent_posts.py"""
from __future__ import annotations

import http.client
import http.server
import json
import sys
import threading

import selftest_cases
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

sink = selftest_cases.subject(__file__)   # scripts/telemetry/otlp_sink.py

CLIENTS = 8
EXPORTS = 150
#: every fifth export is larger than the file object's buffer (8,192 bytes), as a real metrics export is
LARGE = 20_000


def _export(who: int, k: int) -> bytes:
    pad = "x" * (LARGE if k % 5 == 0 else 40)
    return json.dumps({"who": who, "k": k, "pad": pad}, separators=(",", ":")).encode()


def _exports_at_once(port: int) -> list[str]:
    """Post EXPORTS bodies from each of CLIENTS threads that start together; the failures, as text."""
    failures: list[str] = []
    start = threading.Barrier(CLIENTS)

    def client(who: int) -> None:
        start.wait(timeout=60)
        conn = http.client.HTTPConnection("127.0.0.1", port, timeout=60)
        try:
            for k in range(EXPORTS):
                try:
                    conn.request("POST", "/v1/metrics", _export(who, k), {"Content-Type": "application/json"})
                    answer = conn.getresponse()
                    answer.read()
                    if answer.status != 200:
                        failures.append(f"client {who} export {k}: status {answer.status}")
                except OSError as e:
                    failures.append(f"client {who} export {k}: {e!r}")
                    conn.close()
        finally:
            conn.close()

    pool = [threading.Thread(target=client, args=(who,)) for who in range(CLIENTS)]
    for t in pool:
        t.start()
    for t in pool:
        t.join()
    return failures


class _CountingServer(http.server.ThreadingHTTPServer):
    """The sink's server, counting the connections it accepts (its one serving thread accepts them all)."""
    accepted = 0

    def get_request(self):
        request = super().get_request()
        self.accepted += 1
        return request


def case_010_exports_that_overlap_are_recorded_whole(expect):
    out = scratch_dir("otlp-sink-")
    server = _CountingServer(("127.0.0.1", 0), sink.Handler)
    serving = threading.Thread(target=server.serve_forever, daemon=True)
    was, sink.OUT_DIR = sink.OUT_DIR, out
    try:
        serving.start()
        failures = _exports_at_once(server.server_address[1])
    finally:
        server.shutdown()
        server.server_close()
        serving.join(timeout=60)
        sink.OUT_DIR = was
    files = sorted(out.glob("*.jsonl"))
    lines = [line for f in files for line in f.read_text(encoding="utf-8").split("\n") if line]
    bodies, torn = [], 0
    for line in lines:
        try:
            bodies.append(json.loads(line)["body"])
        except (ValueError, KeyError):
            torn += 1
    got = sorted((b["who"], b["k"]) for b in bodies)
    want = [(who, k) for who in range(CLIENTS) for k in range(EXPORTS)]
    expect.equal("every export was answered", failures, [])
    expect.equal(f"the sink kept each client's connection open: {CLIENTS} connections for {CLIENTS * EXPORTS} exports",
                 server.accepted, CLIENTS)
    expect.equal("the day's file holds no line that is not a whole record", torn, 0)
    expect.equal(f"it holds each of the {CLIENTS * EXPORTS} exports of {CLIENTS} clients once", got, want)
    expect("each export's body is whole: the bytes it was sent with",
           all(json.dumps(b, separators=(",", ":")).encode() == _export(b["who"], b["k"]) for b in bodies),
           f"{len(bodies)} bodies read")
    expect("the records went to the scratch directory, which holds day files and nothing else",
           bool(files) and sorted(p.name for p in out.iterdir()) == [f.name for f in files],
           repr(sorted(p.name for p in out.iterdir())))


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
