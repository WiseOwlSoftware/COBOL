#!/usr/bin/env bash
# build-local.sh - the whole test population, locally, to reproduce a red merge group; not a step of landing (the bash twin of build-local.ps1): build the solution, run the Unit and
# Conformance tests, and the two checks CI's merge queue does not run (the document audits and the work register).
#
# Usage:  bash scripts/build-local.sh [--no-conformance]
set -u
cd "$(dirname "$0")/.."
. scripts/python-resolve.sh
conformance=1
[ "${1:-}" = "--no-conformance" ] && conformance=0
red=()
step() { local name="$1"; shift; echo "--- $name"; if "$@"; then return 0; fi; red+=("$name"); return 1; }
if step build dotnet build WiseOwl.Cobol.sln --nologo -v quiet; then
    step "unit tests" "$PY" scripts/test_population.py scrubbed dotnet test tests/WiseOwl.Cobol.Tests.Unit --no-build --nologo
    [ "$conformance" = 1 ] && step "conformance tests" "$PY" scripts/test_population.py scrubbed dotnet test tests/WiseOwl.Cobol.Tests.Conformance --no-build --nologo
fi
step "doc audits" "$PY" scripts/doc_audits.py --check
step "work register" "$PY" scripts/spec/work.py check
if [ ${#red[@]} -eq 0 ]; then echo "=== BUILD-LOCAL: GREEN ==="; exit 0; fi
echo "=== BUILD-LOCAL: RED — ${red[*]} ==="
exit 1
