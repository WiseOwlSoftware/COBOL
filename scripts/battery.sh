#!/bin/bash
# THE COMPREHENSIVE BATTERY — run the independent legs CONCURRENTLY, read every verdict from its own file.
#
# ⛔ WHY THIS EXISTS. The comprehensive gate was being run leg-by-leg by hand: Conformance (~14 min), then Unit
# (~2 min), then characterization, then the guard, then the differential — strictly serially, on a 32-core
# machine, because plan §0's caution "run the long legs ONE AT A TIME" was being read as "never overlap
# anything". THE ACTUAL HAZARD IS NARROWER AND IS STATED IN §0: a leg that REBUILDS must not overlap a
# `--no-build` leg, because it swaps assemblies mid-run (that is how a Conformance run once produced no verdict
# at all). Two `--no-build` test assemblies cannot do that to each other.
#
# So the legs are grouped by what they WRITE, not by how long they take:
#   PHASE -½ the external GnuCOBOL corpus     — fetched when absent by the gate driver's own rule
#                                               (scripts/external_corpus.py): phase 1's Unit and
#                                               phase 3 both measure it
#   PHASE 0  build the solution ONCE         — every --no-build leg below depends on it (a stale test-bin
#                                               compiler DLL hides regressions: plan §0 "Mechanics")
#   PHASE 1  Conformance ∥ Unit ∥ Characterization — three independent --no-build assemblies, fully concurrent.
#            Wall-clock becomes the POLE (Conformance), not the SUM. Each is population-checked afterwards:
#            its trx must hold every discovered case exactly once (scripts/test_population.py).
#   PHASE 2  guard-fast                       — REBUILDS the `cobol` CLI, whose closure includes
#                                               WiseOwl.Cobol.Frontend and the whole greenfield compiler. Must not
#                                               overlap phase 1. It first proves its verdicts still MEAN what
#                                               they say (its self-tests, scripts/guard-verify.sh's evidence-rule
#                                               witnesses among them: DESIGN-test-build-ci.md §3.10 corollary 3).
#                                               ⛔ THIS LEG MEASURES WiseOwl COBOL, never a legacy byte engine's
#                                               CLI: `guard NIST: 353 MATCH` is a statement about the compiler
#                                               under test, not about an oracle. The summary line NAMES the
#                                               compiler: read `guard NIST (cobol): …`.
#   PHASE 3  GnuCOBOL differential            — drives cobol.exe; CPU-saturating, so it is not overlapped with
#                                               the guard (both would just split cores, and contention is the
#                                               known enemy of the guard's verdict).
#
# ⛔ EVERY VERDICT IS READ FROM A REDIRECTED FILE, NEVER `| tail -N` INTO A `&&` CHAIN (plan §0): `guard-fast`
# once reported exit 1 on a fully green run because the invoking chain ended in a `grep -c` that matched nothing.
#
# Usage:  bash scripts/battery.sh [outdir]        # everything
#         SKIP_GUARD=1 SKIP_DIFF=1 bash scripts/battery.sh    # the greenfield legs only
#         SKIP_TESTS=1 SKIP_GUARD=1 bash scripts/battery.sh    # the differential alone; on Windows, since PHASE 3
#                                                         # drives the `cobol.exe` apphost and the committed baseline was measured there
set -u
# ⛔ THE BATTERY RUNS COLD (DESIGN-test-build-ci §3.12): the Conformance runner's compiled-program
# cache is for RE-GATES after a test-only fix; the comprehensive gate recompiles every program from scratch, so
# it is never the cache that is being measured. `WISEOWL_COBOL_COMPILE_CACHE=on bash scripts/battery.sh` overrides.
export WISEOWL_COBOL_COMPILE_CACHE="${WISEOWL_COBOL_COMPILE_CACHE:-off}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"; cd "$ROOT"
. scripts/python-resolve.sh   # "$PY": the ONE interpreter every python leg below runs (kb/Work PB1637)
OUT="${1:-${TMPDIR:-/tmp}/battery-$(date +%Y%m%d-%H%M%S)}"
mkdir -p "$OUT"
T0=$(date +%s); el() { echo "[+$(( $(date +%s) - T0 ))s] $*"; }
RC=0; SUMMARY="$OUT/summary.txt"; : > "$SUMMARY"
note() { echo "$1" | tee -a "$SUMMARY"; }

# ⛔ THE EXTERNAL CORPUS, BY THE GATE'S OWN RULE. The GPL GnuCOBOL corpus is git-ignored and per
# worktree, and phase 3 below (the differential) measures it. Battery #89 ran in a fresh worktree with no fetch here,
# so its corpus legs were red for a reason that was not the tree's. scripts/external_corpus.py is THE rule the gate driver applies too: fetch when absent, and a failed fetch is
# the one named red, `EXTERNAL CORPUS FETCH FAILED, POPULATION UNMEASURED`. The battery goes on running every leg, so
# the reds the missing corpus causes are seen and attributed to it.
if [ "${SKIP_TESTS:-0}" != "1" ] || [ "${SKIP_DIFF:-0}" != "1" ]; then
    el "=== PHASE -½: the external GnuCOBOL corpus (fetched when absent) ==="
    "$PY" scripts/external_corpus.py ensure > "$OUT/fetch.log" 2>&1
    CORP=$?
    note "$(printf '%-16s %s' 'corpus:' "$(grep -E '^=== EXTERNAL CORPUS: |^EXTERNAL CORPUS FETCH FAILED' "$OUT/fetch.log" | tail -1)")"
    [ "$CORP" -eq 0 ] || { note "corpus:          ⛔ EXTERNAL CORPUS FETCH FAILED, POPULATION UNMEASURED — see $OUT/fetch.log"; RC=1; }
fi

el "=== PHASE 0: build the solution (once) ==="
if ! dotnet build WiseOwl.Cobol.sln -v quiet > "$OUT/build.log" 2>&1; then
    note "BUILD: FAILED — see $OUT/build.log"; tail -20 "$OUT/build.log"; exit 1
fi
note "BUILD: ok"

if [ "${SKIP_TESTS:-0}" != "1" ]; then
    el "=== PHASE 1: Conformance ∥ Unit ∥ RepoDrift ∥ Characterization (independent --no-build assemblies) ==="
    # ⛔ SCRUBBED (DESIGN-test-build-ci §3.14.3): every run goes through `test_population.py
    # scrubbed`, which drops the gate's leg handshake (WISEOWL_COBOL_GATE_*) and the MSBuild properties that filter a run
    # from the environment (VSTest*, RunSettingsFilePath) — a stray one would make this whole-assembly run a PART.
    # Every leg writes a TRX: at --verbosity quiet the console log carries only the verdict line,
    # so the TRX is the ONLY record of a failing test's message and stack — and the population check below reads it.
    "$PY" scripts/test_population.py scrubbed dotnet test tests/WiseOwl.Cobol.Tests.Conformance --no-build --verbosity quiet \
        --logger "trx;LogFileName=conformance.trx" --results-directory "$OUT" > "$OUT/conformance.log" 2>&1 &
    P_CONF=$!
    "$PY" scripts/test_population.py scrubbed dotnet test tests/WiseOwl.Cobol.Tests.Unit --no-build --verbosity quiet \
        --logger "trx;LogFileName=unit.trx" --results-directory "$OUT" > "$OUT/unit.log" 2>&1 &
    P_UNIT=$!
    "$PY" scripts/test_population.py scrubbed dotnet test tests/WiseOwl.Cobol.Tests.RepoDrift --no-build --verbosity quiet \
        --logger "trx;LogFileName=repo-drift.trx" --results-directory "$OUT" > "$OUT/repo-drift.log" 2>&1 &
    P_DRIFT=$!
    "$PY" scripts/test_population.py scrubbed dotnet test tests/WiseOwl.Cobol.Tests.Characterization --no-build --verbosity quiet \
        --logger "trx;LogFileName=characterization.trx" --results-directory "$OUT" > "$OUT/characterization.log" 2>&1 &
    P_CHAR=$!
    wait $P_CONF; RC_CONF=$?
    wait $P_UNIT; RC_UNIT=$?
    wait $P_DRIFT; RC_DRIFT=$?
    wait $P_CHAR; RC_CHAR=$?
    # ⛔ A `Passed!` LINE IS NOT A POPULATION (DESIGN-test-build-ci §3.14.4). This phase does not accept
    # any verdict line with exit 0, because a run that executed a THIRD of its assembly — a stray filter, a leg handshake
    # left in the environment — would read GREEN. Each assembly is listed (`--list-tests`, scrubbed) and its trx's test
    # definitions must equal that listing as a multiset: every discovered case ran exactly once. It is the ONE tool
    # CI's shard guard uses too (and the gate driver, DESIGN-test-build-ci.md §3.14.4); its `--self-test` fires every arm
    # (scripts/self_test_arms.py holds the arms it must declare).
    for leg in conformance unit repo-drift characterization; do
        case "$leg" in conformance) asm=Conformance ;; unit) asm=Unit ;; repo-drift) asm=RepoDrift ;;
            characterization) asm=Characterization ;; esac
        v=$(grep -E "^(Passed!|Failed!)" "$OUT/$leg.log" | tail -1)
        note "$(printf '%-16s %s' "$leg:" "${v:-NO VERDICT LINE — the leg produced no result, which is a FAILURE}")"
        [ -n "$v" ] || RC=1
        "$PY" scripts/test_population.py check --label "$asm" --project "tests/WiseOwl.Cobol.Tests.$asm" \
            --save-listing "$OUT/$leg.list.txt" --trx "$OUT/$leg.trx" > "$OUT/$leg.population.log" 2>&1
        PRC=$?
        p=$(grep -E '^=== POPULATION ' "$OUT/$leg.population.log" | tail -1)
        note "$(printf '%-16s %s' "  population:" "${p:-NO POPULATION LINE — the check did not run, which is a FAILURE (see $OUT/$leg.population.log)}")"
        [ "$PRC" -eq 0 ] || RC=1
    done
    [ "$RC_CONF" -eq 0 ] && [ "$RC_UNIT" -eq 0 ] && [ "$RC_DRIFT" -eq 0 ] && [ "$RC_CHAR" -eq 0 ] || RC=1
    # The five slowest tests of the four legs (DESIGN-test-build-ci §3.14.5), so the next long
    # pole is seen when it appears. A REPORT, never a wall-clock assertion: it never touches RC.
    note "slowest tests:"
    "$PY" scripts/profile-test-parallelism.py --slowest 5 \
        "$OUT/conformance.trx" "$OUT/unit.trx" "$OUT/repo-drift.trx" "$OUT/characterization.trx" 2>&1 | tee -a "$SUMMARY"
fi

if [ "${SKIP_GUARD:-0}" != "1" ]; then
    # ⛔ THE INSTRUMENT IS PROVED BEFORE IT IS BELIEVED (DESIGN-test-build-ci.md §3.10 corollary 3): guard-fast.sh runs its own self-tests
    # first (scripts/guard-verify.sh's evidence-rule witnesses and the compiler-identity watchdog among them) and is
    # not ALL GREEN unless they are. A `DIFF — REGRESSION!` that
    # meant "the harness could not compare" would cost a whole run and hours of attribution.
    el "=== PHASE 2: guard-fast (rebuilds — never overlapped with phase 1) ==="
    bash scripts/guard-fast.sh > "$OUT/guard.log" 2>&1
    # ⛔ THE COMPILER IS PART OF THE VERDICT: the pattern requires the `(cobol)` tag, so a guard that
    # somehow printed an unlabelled line reports NO VERDICT LINE here rather than a green.
    note "$(printf '%-16s %s' 'guard NIST:' "$(grep -E '^=== NIST \(' "$OUT/guard.log" | tail -1)")"
    grep -qE '^=== NIST \(cobol\): ' "$OUT/guard.log" || { note "guard NIST:      ⛔ the guard did not drive WiseOwl COBOL — see $OUT/guard.log"; RC=1; }
    note "$(printf '%-16s %s' 'guard audit:' "$(grep -E '^=== NIST AUDIT: (CLEAN|[0-9])' "$OUT/guard.log" | tail -1)")"
    note "$(printf '%-16s %s' 'guard verdict:' "$(grep -E '^=== (ALL GREEN|FAILURES)' "$OUT/guard.log" | tail -1)")"
    grep -q '^=== ALL GREEN ===' "$OUT/guard.log" || RC=1
fi

if [ "${SKIP_DIFF:-0}" != "1" ]; then
    el "=== PHASE 3: GnuCOBOL external differential ==="
    "$PY" scripts/gnucobol_differential.py \
        --report "$OUT/gnucobol-report.json" > "$OUT/gnucobol.log" 2>&1
    note "$(printf '%-16s %s' 'gnucobol:' "$(grep -E '^cases run:' "$OUT/gnucobol.log" | tail -1)")"
    grep -E '^  (AGREE|WE_)' "$OUT/gnucobol.log" | sed 's/^/                 /' | tee -a "$SUMMARY"
    if grep -q 'NO COMPILER VERDICT' "$OUT/gnucobol.log"; then
        note "gnucobol:        ⛔ cases with NO COMPILER VERDICT — see $OUT/gnucobol.log"; RC=1
    fi
    # ⛔ THE PER-CASE DIFF IS THE LEG THAT MATTERS, NOT THE FOUR TOTALS ABOVE. Identical totals are consistent
    # with OFFSETTING flips, so this gates on the per-case verdict line (never the exit code — §0's standing
    # rule) and names every flip in the log. An ABSENT baseline is a RED, not a pass: without it the run
    # cannot claim zero flips, which is precisely the hole this closes.
    note "$(printf '%-16s %s' 'gnucobol diff:' "$(grep -E '^=== DIFFERENTIAL: ' "$OUT/gnucobol.log" | tail -1)")"
    grep -E '^(  corpus changed:|    (FLIP|NEW|REMOVED) )' "$OUT/gnucobol.log" \
        | sed 's/^/                 /' | tee -a "$SUMMARY"
    if ! grep -qF '=== DIFFERENTIAL: 0 PER-CASE FLIP(S) ===' "$OUT/gnucobol.log"; then
        note "gnucobol diff:   ⛔ per-case verdict flips (or no baseline) — see $OUT/gnucobol.log"; RC=1
    fi
fi

el "=== BATTERY SUMMARY (artifacts in $OUT) ==="
cat "$SUMMARY"
[ "$RC" -eq 0 ] && echo "=== BATTERY: ALL GREEN ===" || echo "=== BATTERY: NOT GREEN (rc=$RC) ==="
exit $RC
