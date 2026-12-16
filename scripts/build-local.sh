#!/usr/bin/env bash
# build-local.sh - the local gate as one command (the bash twin of build-local.ps1; docs/rearchitecture/
# DESIGN-test-build-ci.md §3.14). It runs scripts/gate.py, which takes this worktree's gate lock, decides the change's
# lane, runs the audits beside the build, takes a gate slot, builds the solution, runs every test target
# (scripts/build_targets.json) not up to date at its key, checks each population by name and prints
# `=== BUILD-LOCAL GATE: ... ===`. The gate runs detached in its run directory (`TestResults/build-local/<run>/`), so it
# reaches its verdict even if this command is killed; `python scripts/gate.py --await <run>` reads it.
# Usage:  bash scripts/build-local.sh   (it takes no arguments)
set -u
if [ "$#" -ne 0 ]; then
    echo "usage: $0 (the gate takes no arguments)" >&2
    exit 2
fi
cd "$(dirname "$0")/.."
# THE ONE INTERPRETER (scripts/python-resolve.sh): a bare `python` died `command not found`
# (exit 127, no verdict line) on a host that has only `python3`. Resolved in a subshell, so a host with no runnable
# Python ends on the gate's own verdict line, NOT RUN [interpreter] (ENVIRONMENT, gate_verdict.NOT_RUN_CAUSES) with
# exit 2 as the driver's NOT RUN does, the reason above it.
if ! PY="$(. scripts/python-resolve.sh && printf '%s' "$PY")"; then
    echo "=== BUILD-LOCAL GATE: NOT RUN [interpreter] — python-resolve.sh found no runnable Python (its reason is printed above) ==="
    exit 2
fi
"$PY" scripts/gate.py
