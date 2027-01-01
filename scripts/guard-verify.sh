#!/bin/bash
# SELF-TEST-TEXT: scripts/guard-fast.sh
# THE NIST GUARD'S SELF-TEST: the compiler-identity watchdog's self-test (scripts/guard-compiler.sh), then THE
# EVIDENCE-RULE WITNESSES — synthetic runs through the REAL scripts/guard-run-group.sh, each built so that exactly one
# evidence rule (or the run-directory isolation) decides its verdict. No corpus, no compiler.
# Last, the PARITY WITNESS: guard_normalize_into against every case of tests/nist/normalization-cases.json, the
# table its C# twin NistRunner.Normalize is held to as well.
#   bash scripts/guard-verify.sh --self-test
# Exit 0 iff every witness holds. scripts/guard-fast.sh runs it before it measures.
#
# ⛔ "TWO GUARDS AGREE" IS NOT EVIDENCE THAT EITHER IS RIGHT: two guards that share a hole in the COMPARE arm agree
# while a lost observation is scored `DIFF — REGRESSION!` on both sides. What a
# verdict MEANS is asserted here, one rule at a time; what each program's verdict must BE is asserted against the
# committed manifest by scripts/guard-nist-audit.sh. Every case below must go RED against a runner without its rule
# (`feedback_green_gates_arent_evidence` — point GUARD_GROUP_RUNNER at such a runner and run
# `bash scripts/guard-verify.sh --self-test`).
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"; cd "$ROOT"
. "$ROOT/scripts/guard-compiler.sh"
guard_select_compiler || exit 1
export GUARD_RUNTIME_DLL   # the runtime the witnesses' group runner copies beside a program (a stub at this path)

case "${1:-}" in
    --self-test) ;;
    *) echo "usage: $0 --self-test" >&2; exit 2 ;;
esac

# The runner under test. Overridable so the witnesses can be pointed at an OLD copy of the group runner and
# shown to fail — a check that has never been shown to fail is not evidence.
GROUP_RUNNER="${GUARD_GROUP_RUNNER:-$ROOT/scripts/guard-run-group.sh}"

# ── THE EVIDENCE-RULE WITNESSES ────────────────────────────────────────────────────────────────────────────
# Each case drives the real group runner over a FAKE repo root, with `dotnet` (and, for one case, `diff`)
# replaced by shims on PATH so the scenario is exact and instant: no compiler, no COBOL, no corpus. What the
# program did — wrote a report or not, exited 0 or 1, said something on stderr or nothing — is the entire input,
# which is precisely the evidence the rules are about.
witnesses() {
    local d rc=0 out
    d="$(mktemp -d -t guardwitness.XXXXXX)"
    trap 'rm -rf "$d"' RETURN

    local FR="$d/root" BIN="$d/bin"
    # The runtime the group runner copies beside a program before running it. The guard's default
    # compiler is Wise Owl COBOL, so the default runtime is WiseOwl.Cobol.Runtime; the witnesses stub that path.
    mkdir -p "$d/compiled" "$FR/tests/nist/valid" "$FR/tests/nist/data" \
             "$FR/$(dirname "$GUARD_RUNTIME_DLL")" "$BIN"
    printf 'stub\n' > "$FR/$GUARD_RUNTIME_DLL"
    local -x GUARD_COMPILED="$d/compiled"
    # The NIST run environment the runner reads: the REAL file, so the witness below holds it.
    cp "$ROOT/tests/nist/run-environment.tsv" "$FR/tests/nist/run-environment.tsv"

    # The golden: a CCVS-shaped report with a clean footer.
    printf 'FEATURE 1                PASS\nFEATURE 2                PASS\n NO TEST(S) FAILED\n' \
        > "$FR/tests/nist/valid/WT001A.txt"

    # The `dotnet` shim. The group runner invokes it as `timeout -k 5 N dotnet WT001A.dll` with cwd = its own
    # scratch dir, so writing ./wt001a.txt here is exactly what a NIST program does.
    cat > "$BIN/dotnet" <<'SHIM'
#!/bin/bash
t="${1%.dll}"; lt="$(echo "$t" | tr '[:upper:]' '[:lower:]')"      # the program being run: WT001A.dll -> wt001a.txt
case "${WITNESS_CASE:-}" in
    absent)    : ;;                                            # produced nothing at all
    empty)     : > "./$lt.txt" ;;                              # produced a 0-byte report
    correct)   cp "$WITNESS_VALID/$t.txt" "./$lt.txt" ;;
    # kb/Work PB2509: a print stream of WHOLE records overprints as `text   \rtext`; the spaces before the CR strike nothing.
    overprint) printf 'FEATURE 1   \r                PASS\nFEATURE 2                PASS\n NO TEST(S) FAILED\n' > "./$lt.txt" ;;
    wrong)    sed 's/PASS/FAIL/' "$WITNESS_VALID/$t.txt" > "./$lt.txt" ;;
    stdout)    cat "$WITNESS_VALID/$t.txt" ;;                  # DISPLAY-only: the report arrives on stdout
    # kb/Work PB3383: a chain over one data file. WT001A produces it; WT003A, which no program declares as a
    # predecessor, writes the same file (as IX114A's writable OPEN fenced tf024.txt); WT002A, which declares WT001A, is
    # correct only over exactly what WT001A wrote.
    chain)     case "$t" in
                   WT001A) printf 'PRODUCED' > ./tf024.txt; cp "$WITNESS_VALID/$t.txt" "./$lt.txt" ;;
                   WT003A) printf 'FENCE' >> ./tf024.txt; cp "$WITNESS_VALID/$t.txt" "./$lt.txt" ;;
                   WT002A) if [ "$(cat ./tf024.txt 2>/dev/null)" = "PRODUCED" ]; then cp "$WITNESS_VALID/$t.txt" "./$lt.txt"
                           else sed 's/PASS/FAIL/' "$WITNESS_VALID/$t.txt" > "./$lt.txt"; fi ;;
               esac ;;
esac
# kb/Work PB804: the OTHER files a program writes (WITNESS_FILES="name=content|name=content" — WT001A only, so a second program
# of the group can be shown NOT to have written them) and a line of console output beside a print file.
if [ "$t" = "WT001A" ] && [ -n "${WITNESS_FILES:-}" ]; then
    IFS="|"; for kv in $WITNESS_FILES; do printf '%b' "${kv#*=}" > "./${kv%%=*}"; done
fi
if [ "$t" = "WT001A" ] && [ -n "${WITNESS_STDOUT:-}" ]; then printf '%s\n' "$WITNESS_STDOUT"; fi
if [ -n "${WITNESS_STDERR:-}" ]; then echo "$WITNESS_STDERR" >&2; fi
# kb/Work PB3199: the environment the program was run in, and its run directory (the first line).
if [ -n "${WITNESS_ENV_OUT:-}" ]; then { pwd; env; } > "$WITNESS_ENV_OUT"; fi
# kb/Work PB3385: ONE program's own exit status and stderr (WITNESS_RC_WT001A, WITNESS_STDERR_WT001A) — a declared
# predecessor that crashes while its consumer runs clean.
rcvar="WITNESS_RC_$t"; errvar="WITNESS_STDERR_$t"
if [ -n "${!errvar:-}" ]; then echo "${!errvar}" >&2; fi
exit "${!rcvar:-${WITNESS_RC:-0}}"
SHIM
    chmod +x "$BIN/dotnet"

    # The `diff` shim — only for the case that forces `diff` to fail. Everything else runs the real diff.
    local REAL_DIFF; REAL_DIFF="$(command -v diff)"
    { echo '#!/bin/bash'
      echo 'if [ -n "${WITNESS_DIFF_RC:-}" ]; then echo "diff: witness-forced trouble" >&2; exit "$WITNESS_DIFF_RC"; fi'
      echo "exec $REAL_DIFF \"\$@\""
    } > "$BIN/diff"
    chmod +x "$BIN/diff"

    # The fake manifest the runner reads its chain predecessors from (guard_chain_preds): WT002A declares WT001A.
    printf 'WT001A\tWT\tgreen\t-\tvalid\t-\nWT002A\tWT\tgreen\tWT001A\tvalid\t-\nWT003A\tWT\tgreen\t-\tvalid\t-\n' \
        > "$FR/tests/nist/corpus.tsv"
    printf 'WT001A\tWT\tgreen\t-\tvalid\t-\nWT002A\tWT\tgreen\t-\tvalid\t-\nWT003A\tWT\tgreen\t-\tvalid\t-\n' \
        > "$FR/tests/nist/corpus-nochain.tsv"

    # run_case CASE RC STDERR DIFF_RC [DLL=yes|no] -> prints the group runner's verdict line for WT001A (or for every
    # program of WITNESS_GROUP); with DLL=yes every witness program is compiled, so a predecessor can run.
    run_case() {
        local case_name="$1" wrc="$2" werr="$3" wdiff="$4" dll="${5:-yes}"
        rm -rf "$d/compiled"; mkdir -p "$d/compiled"
        if [ "$dll" = "yes" ]; then
            local prog; for prog in WT001A WT002A WT003A; do printf 'stub\n' > "$d/compiled/$prog.dll"; done
        fi
        GUARD_FORENSICS="$d/forensics" \
        GUARD_CORPUS_TSV="${WITNESS_CORPUS:-$FR/tests/nist/corpus.tsv}" \
        PATH="$BIN:$PATH" \
        WITNESS_CASE="$case_name" WITNESS_RC="$wrc" WITNESS_STDERR="$werr" WITNESS_DIFF_RC="$wdiff" \
        WITNESS_VALID="$FR/tests/nist/valid" \
            bash "$GROUP_RUNNER" "$FR" gW "${WITNESS_GROUP:-WT001A}" 2>>"$d/stderr.txt"
    }
    # compile_case CRC CLOG_TEXT -> the compile arm, with no .dll at all
    compile_case() {
        rm -rf "$d/compiled"; mkdir -p "$d/compiled"
        if [ -n "$1" ]; then printf '%s\n' "$1" > "$d/compiled/WT001A.compile.rc"; fi
        printf '%s' "$2" > "$d/compiled/WT001A.compile.log"
        GUARD_FORENSICS="$d/forensics" PATH="$BIN:$PATH" \
            bash "$GROUP_RUNNER" "$FR" gW "WT001A" 2>>"$d/stderr.txt"
    }
    # want NAME EXPECTED-SUBSTRING ACTUAL-LINE
    want() {
        if printf '%s' "$3" | grep -qF -- "$2"; then
            echo "  ok: $1"
        else
            echo "  WITNESS FAILED: $1"
            echo "      expected a verdict containing: $2"
            echo "      got:                           $3"
            rc=1
        fi
    }

    echo "=== evidence-rule witnesses (through $GROUP_RUNNER) ==="

    # ── THE CONTROLS. Without these the fix could turn EVERY outcome into a NO-VERDICT and look green. ──
    want "control: a correct report is a MATCH" \
         "WT001A: MATCH" "$(run_case correct 0 '' '')"
    want "control: a correct report on STDOUT is a MATCH" \
         "WT001A: MATCH" "$(run_case stdout 0 '' '')"
    want "an overprint's carriage return takes the spaces before it: a whole record's padding is not listing text" \
         "WT001A: MATCH" "$(run_case overprint 0 '' '')"
    # ⭐ THE DISCRIMINATOR: a genuinely wrong answer must still be a REGRESSION.
    want "discriminator: a genuinely wrong report is a REGRESSION" \
         "WT001A: DIFF — REGRESSION!" "$(run_case wrong 0 '' '')"
    want "discriminator: a wrong report with a REASON is a REGRESSION" \
         "DIFF — REGRESSION! (run exited 1: boom)" "$(run_case wrong 1 boom '')"

    # ── THE COMPARE ARM. A comparison that could not be made is not a difference. ──
    want "a report that never appeared is NOT a regression" \
         "RUN NO-VERDICT (produced no report" "$(run_case absent 0 '' '')"
    want "a 0-byte report is NOT a regression" \
         "RUN NO-VERDICT (produced no report" "$(run_case empty 0 '' '')"
    want "diff itself failing (exit 2) is NOT a regression" \
         "COMPARE NO-VERDICT" "$(run_case correct 0 '' 2)"
    want "diff failing on a WRONG report is also NOT a regression" \
         "COMPARE NO-VERDICT" "$(run_case wrong 0 '' 2)"

    # ── THE RUN ARM's other half: a failure with no reason is a lost result, exactly as on the compile arm. ──
    want "rc!=0 with an EMPTY stderr is NOT a regression" \
         "RUN NO-VERDICT (rc=1 with NO diagnostic" "$(run_case wrong 1 '' '')"
    want "a timeout is NOT a regression" \
         "RUN NO-VERDICT (timeout/kill" "$(run_case wrong 124 '' '')"

    # ── THE EXIT STATUS DECIDES BEFORE THE REPORT DOES (NistRunner fails a non-zero exit before it
    #    compares). A run that did not end normally is never a MATCH, however its report reads: a matching report used
    #    to rescue it here while the C# leg failed it. A row corpus.tsv declares TERMINATES is the other arm. ──
    want "a CORRECT report from a run that exited non-zero with a reason is a REGRESSION, not a MATCH" \
         "WT001A: RUN FAILED — REGRESSION! (exit 1: boom; the report matched its golden)" "$(run_case correct 1 boom '')"
    want "a CORRECT report from a run that exited non-zero with NO reason is a lost result, not a MATCH" \
         "WT001A: RUN NO-VERDICT (rc=1 with NO diagnostic" "$(run_case correct 1 '' '')"
    want "a CORRECT report from a run that timed out is not a MATCH" \
         "WT001A: RUN NO-VERDICT (timeout/kill" "$(run_case correct 124 '' '')"

    # ── THE RUN ENVIRONMENT IS tests/nist/run-environment.tsv: every variable it declares reaches the
    #    program, {run-directory} as the program's own run directory; NistRunEnvironmentTests holds the C# leg to it. ──
    local envdump="$d/env.txt" ename evalue erun emiss=""
    rm -f "$envdump"
    out="$(WITNESS_ENV_OUT="$envdump" run_case correct 0 '' '')"
    erun="$(head -1 "$envdump" 2>/dev/null)"
    while IFS=$'\t' read -r ename evalue; do
        case "$ename" in ''|'#'*) continue ;; esac
        evalue="${evalue//\{run-directory\}/"$erun"}"
        grep -qxF -- "$ename=$evalue" "$envdump" 2>/dev/null || emiss="$emiss $ename=$evalue"
    done < "$ROOT/tests/nist/run-environment.tsv"
    if [ -n "$erun" ] && [ -z "$emiss" ]; then
        echo "  ok: the program runs in every variable of tests/nist/run-environment.tsv, {run-directory} its run directory"
    else
        echo "  WITNESS FAILED: the program did not see (in ${erun:-no run directory}):$emiss"; rc=1
    fi
    printf 'WISEOWL_COBOL_SWITCH_1 ON\n' > "$FR/tests/nist/run-environment.tsv"
    out="$(run_case correct 0 '' '')"
    if [ -z "$out" ] && grep -q "is not NAME<TAB>VALUE" "$d/stderr.txt"; then
        echo "  ok: a malformed run environment stops the runner, saying why, and scores nothing"
    else
        echo "  WITNESS FAILED: a malformed run environment was not refused (verdicts: ${out:-none})"; rc=1
    fi
    cp "$ROOT/tests/nist/run-environment.tsv" "$FR/tests/nist/run-environment.tsv"

    # ── THE FOOTER/FAIL* RULES (the IX108A false green) — they survive the extraction. ──
    printf 'FEATURE 1                PASS\nFEATURE 2                FAIL*\n NO TEST(S) FAILED\n' \
        > "$FR/tests/nist/valid/WT001A.txt"
    want "a matching report with FAIL* lines is a MATCH that SAYS SO, and names what the golden allows" \
         "WT001A: MATCH (1 FAIL*, golden allows 0)" "$(run_case correct 0 '' '')"
    printf 'FEATURE 1                PASS\n 001 TEST(S) FAILED\n' > "$FR/tests/nist/valid/WT001A.txt"
    # ⛔ THE ALLOWANCE COMES FROM THE GOLDEN. This arm is reached only after a candidate
    # matched the golden, so comparing its footer to the CONSTANT 0 was auditing the BASELINE and not the run,
    # and it turned a CONFORMING compiler red on NC201A. What stops a FAILING report from being baselined as
    # the golden — the IX108A false green — is the baseline audit below, which is now the only place that
    # question is asked.
    want "a nonzero footer the GOLDEN itself carries is a MATCH, not a regression" \
         "WT001A: MATCH" "$(run_case correct 0 '' '')"
    printf 'FEATURE 1                PASS\nFEATURE 2                PASS\n NO TEST(S) FAILED\n' \
        > "$FR/tests/nist/valid/WT001A.txt"

    # ── THE WRITTEN-FILES ARM. The report is ONE file of the run; every other file the program
    #    WRITES — created or modified since just before it ran — is compared byte-for-byte with
    #    tests/nist/valid-files/<TEST>/, and the two sets must be equal. Each case below is one way that can be wrong,
    #    and the first is the control that proves the arm does not turn every program red. NistWrittenFilesTests is
    #    the C# arm's twin of these cases (NistOutputs.Grade). ──
    local VF="$FR/tests/nist/valid-files/WT001A"
    gold() { rm -rf "$VF"; if [ "$#" -gt 0 ]; then mkdir -p "$VF"; for kv in "$@"; do printf '%b' "${kv#*=}" > "$VF/${kv%%=*}"; done; fi; }
    gold "xxxxx049.txt=DETAIL LINE  COLUMN 20"
    want "files control: a second file equal to its golden is a MATCH" \
         "WT001A: MATCH" "$(WITNESS_FILES="xxxxx049.txt=DETAIL LINE  COLUMN 20" run_case correct 0 '' '')"
    want "a second file with ONE byte different is a REGRESSION even though the report matches (the PB792 shape)" \
         "WT001A: DIFF — REGRESSION! (the report matched but 1 written file(s) do not match tests/nist/valid-files/WT001A: xxxxx049.txt differs" \
         "$(WITNESS_FILES="xxxxx049.txt=DETAIL LINE  COLUMN 21" run_case correct 0 '' '')"
    want "a second file that is a byte LONGER than its golden is a REGRESSION" \
         "xxxxx049.txt differs" "$(WITNESS_FILES="xxxxx049.txt=DETAIL LINE  COLUMN 20 " run_case correct 0 '' '')"
    want "a second file that is a byte SHORTER than its golden is a REGRESSION" \
         "xxxxx049.txt differs" "$(WITNESS_FILES="xxxxx049.txt=DETAIL LINE  COLUMN 2" run_case correct 0 '' '')"
    # The host newline: a line sequential file ends its records with CR LF on Windows and LF on Linux (DOC-A.1-114), so
    # in a TEXT file CR LF is not a difference (a lone CR is record data); in a BINARY file it is. The contents are
    # printf %b escapes (a CR cannot travel through the environment of this host's bash).
    gold 'xxxxx049.txt=LINE 1\nLINE 2\n'
    want "a TEXT file written with the host newline (CR LF) equals a golden written with LF" \
         "WT001A: MATCH" "$(WITNESS_FILES='xxxxx049.txt=LINE 1\r\nLINE 2\r\n' run_case correct 0 '' '')"
    want "a TEXT file whose lone CR the golden lacks is a REGRESSION (a lone CR is data)" \
         "xxxxx049.txt differs" "$(WITNESS_FILES='xxxxx049.txt=LINE 1\rLINE 2\n' run_case correct 0 '' '')"
    gold 'xxxxx049.txt=AB\002\nC'
    want "a BINARY file with a translated newline (LF written as CR LF) is a REGRESSION" \
         "xxxxx049.txt differs" "$(WITNESS_FILES='xxxxx049.txt=AB\002\r\nC' run_case correct 0 '' '')"
    want "a BINARY file equal to its golden is a MATCH" \
         "WT001A: MATCH" "$(WITNESS_FILES='xxxxx049.txt=AB\002\nC' run_case correct 0 '' '')"
    gold "xxxxx049.txt=DETAIL LINE  COLUMN 20"
    want "a golden the program no longer writes is a REGRESSION" \
         "xxxxx049.txt not written" "$(run_case correct 0 '' '')"
    want "a file written with NO golden is a REGRESSION" \
         "tf021.txt has no golden" "$(WITNESS_FILES="xxxxx049.txt=DETAIL LINE  COLUMN 20|tf021.txt=AB" run_case correct 0 '' '')"
    rm -rf "$d/forensics"
    out="$(WITNESS_FILES="xxxxx049.txt=DETAIL LINE  COLUMN 21" run_case correct 0 '' '')"
    if grep -q "xxxxx049.txt: differs from its golden" "$d/forensics/WT001A/files.problems" 2>/dev/null; then
        echo "  ok: a written-files regression preserves the list of problems as evidence"
    else
        echo "  WITNESS FAILED: a written-files regression kept no files.problems evidence in $d/forensics"
        ls -R "$d/forensics" 2>&1 | sed 's/^/      /'; rc=1
    fi
    gold
    want "files control: no second file and no golden directory is a MATCH" \
         "WT001A: MATCH" "$(run_case correct 0 '' '')"
    want "a program that writes a file when nothing is expected is a REGRESSION (no golden directory at all)" \
         "tf021.txt has no golden" "$(WITNESS_FILES="tf021.txt=AB" run_case correct 0 '' '')"
    # The program's console output beside its print file is a written file too, named (stdout).
    gold "(stdout)=HELLO"
    want "stdout control: console output equal to its golden is a MATCH" \
         "WT001A: MATCH" "$(WITNESS_STDOUT="HELLO" run_case correct 0 '' '')"
    want "stdout is graded on the acceptance basis: trailing spaces are not a difference" \
         "WT001A: MATCH" "$(WITNESS_STDOUT="HELLO   " run_case correct 0 '' '')"
    want "console output of only blanks printed NOTHING: a golden for it is not written" \
         "(stdout) not written" "$(WITNESS_STDOUT="   " run_case correct 0 '' '')"
    want "extra trailing blank lines on the console are not a difference (the acceptance basis, as the C# arm grades it)" \
         "WT001A: MATCH" "$(WITNESS_STDOUT="HELLO

" run_case correct 0 '' '')"
    want "console output that differs from its golden is a REGRESSION" \
         "(stdout) differs" "$(WITNESS_STDOUT="HOLA" run_case correct 0 '' '')"
    want "console output with no golden is a REGRESSION" \
         "(stdout) has no golden" "$(gold; WITNESS_STDOUT="HELLO" run_case correct 0 '' '')"
    gold "(stdout)=HELLO"
    want "a (stdout) golden for a program that printed nothing is a REGRESSION" \
         "(stdout) not written" "$(run_case correct 0 '' '')"
    gold
    # A file the program's declared PREDECESSOR wrote, and this one did not touch, is not this one's output: the
    # predecessor runs first in the consumer's own directory, and the marker is taken just before the consumer runs.
    printf 'FEATURE 1                PASS\nFEATURE 2                PASS\n NO TEST(S) FAILED\n' \
        > "$FR/tests/nist/valid/WT002A.txt"
    printf 'FEATURE 1                PASS\nFEATURE 2                PASS\n NO TEST(S) FAILED\n' \
        > "$FR/tests/nist/valid/WT003A.txt"
    gold "tf021.txt=AB"
    want "a chain member that leaves its predecessor's file alone is graded on its own writes only" \
         "WT002A: MATCH" \
         "$(WITNESS_GROUP="WT001A WT002A" WITNESS_FILES="tf021.txt=AB" run_case correct 0 '' '')"
    gold

    # ── THE RUN DIRECTORY. A program reads exactly what its DECLARED predecessors wrote: never
    #    a file a program it does not declare left behind, and its predecessors' files even when it is run alone. The
    #    serial guard this replaced ran every program in one shared directory, so IX115A read the tf024.txt IX114A had
    #    fenced. The discriminator proves WT002A really depends on the file, so the controls cannot pass vacuously. ──
    want "a consumer is not corrupted by a NON-predecessor that wrote the same file before it" \
         "WT002A: MATCH" "$(WITNESS_GROUP="WT001A WT003A WT002A" run_case chain 0 '' '')"
    want "a consumer run alone still gets its declared predecessor's file" \
         "WT002A: MATCH" "$(WITNESS_GROUP="WT002A" run_case chain 0 '' '')"
    want "discriminator: a consumer with no declared predecessor runs without the file, and is a REGRESSION" \
         "WT002A: DIFF — REGRESSION!" \
         "$(WITNESS_CORPUS="$FR/tests/nist/corpus-nochain.tsv" WITNESS_GROUP="WT002A" run_case chain 0 '' '')"
    rm -f "$FR/tests/nist/valid/WT002A.txt" "$FR/tests/nist/valid/WT003A.txt"

    # ── THE CHAIN PREDECESSOR ARM. NistRunner fails a consumer whose declared predecessor does not
    #    run to a normal end (`[chain p] run exit non-zero`); the group runner must not drop the predecessor's status
    #    and grade the consumer over whatever the predecessor left. The group here is the CONSUMER ALONE — the shape
    #    of a GUARD_TESTS subset naming only it, where the predecessor is not graded as a member and so cannot be
    #    seen to fail anywhere else. The manifest is a one-row stand-in (GUARD_CORPUS_TSV): WT002A <- WT001A. ──
    printf 'FEATURE 1                PASS\nFEATURE 2                PASS\n NO TEST(S) FAILED\n' \
        > "$FR/tests/nist/valid/WT002A.txt"
    printf 'WT002A\tWT\tgreen\tWT001A\tvalid\t-\n' > "$d/chain.tsv"
    # chain_case PRED-DLL(yes|no) PRED-CRC PRED-CLOG -> the consumer's verdict line; WITNESS_RC_WT001A / _STDERR_WT001A
    # steer the predecessor's run, the consumer's own run is clean and its report correct.
    chain_case() {
        local pdll="$1" pcrc="$2" plog="$3"
        rm -rf "$d/compiled"; mkdir -p "$d/compiled"
        printf 'stub\n' > "$d/compiled/WT002A.dll"
        if [ "$pdll" = "yes" ]; then printf 'stub\n' > "$d/compiled/WT001A.dll"; fi
        if [ -n "$pcrc" ]; then printf '%s\n' "$pcrc" > "$d/compiled/WT001A.compile.rc"; fi
        if [ -n "$plog" ]; then printf '%s\n' "$plog" > "$d/compiled/WT001A.compile.log"; fi
        GUARD_CORPUS_TSV="$d/chain.tsv" GUARD_FORENSICS="$d/forensics" PATH="$BIN:$PATH" \
        WITNESS_CASE=correct WITNESS_VALID="$FR/tests/nist/valid" \
            bash "$GROUP_RUNNER" "$FR" gW "WT002A" 2>>"$d/stderr.txt"
    }
    want "control: a predecessor that runs to a normal end leaves the consumer graded (MATCH)" \
         "WT002A: MATCH" "$(chain_case yes '' '')"
    want "a predecessor that exits non-zero WITH a diagnostic is a REGRESSION naming it, not a graded consumer" \
         "WT002A: DIFF — REGRESSION! (declared predecessor WT001A exited 1: pred-boom)" \
         "$(WITNESS_RC_WT001A=1 WITNESS_STDERR_WT001A=pred-boom chain_case yes '' '')"
    want "a failed predecessor leaves its evidence (stderr) preserved" \
         "pred-boom" "$(cat "$d/forensics/WT002A/WT002A-WT001A-stderr.txt" 2>/dev/null)"
    want "a predecessor that exits non-zero with NO diagnostic is a RUN NO-VERDICT naming it" \
         "WT002A: RUN NO-VERDICT (declared predecessor WT001A rc=1 with NO diagnostic" \
         "$(WITNESS_RC_WT001A=1 chain_case yes '' '')"
    want "a predecessor that times out is a RUN NO-VERDICT naming it" \
         "WT002A: RUN NO-VERDICT (declared predecessor WT001A timeout/kill after ${GUARD_RUN_TIMEOUT:-120}s, rc=124)" \
         "$(WITNESS_RC_WT001A=124 chain_case yes '' '')"
    want "a predecessor killed by a signal is a RUN NO-VERDICT naming it" \
         "WT002A: RUN NO-VERDICT (declared predecessor WT001A killed by signal 11)" \
         "$(WITNESS_RC_WT001A=139 chain_case yes '' '')"
    want "a predecessor with no program and a compile diagnostic is a REGRESSION naming it" \
         "WT002A: DIFF — REGRESSION! (declared predecessor WT001A did not compile: rc=1: pred-syntax)" \
         "$(chain_case no 1 'pred-syntax')"
    want "a predecessor with no program and no compile evidence is a COMPILE NO-VERDICT naming it" \
         "WT002A: COMPILE NO-VERDICT (declared predecessor WT001A: the compile never reported an exit status)" \
         "$(chain_case no '' '')"
    rm -f "$FR/tests/nist/valid/WT002A.txt" "$d/chain.tsv"

    # ── THE WRITTEN-FILES ARM'S OWN FAILURE MODES. A grader that could not
    #    ENUMERATE or COMPARE the files observed nothing, so it must say FILES NO-VERDICT and never score the run on
    #    an empty written set (an empty set reads as a pass for a program that has no golden directory). Each arm is
    #    driven through guard_files_apply itself with the failing step made to fail: a missing marker or run
    #    directory, a `find` that exits non-zero, a canonicalization that fails (`sed`). The control is the same
    #    inputs with nothing failing, which proves the arm does not answer NO-VERDICT for everything. ──
    fa_case() {      # fa_case SHIM-COMMAND-OR-EMPTY MARKER-MODE(present|missing|nodir)  -> "CLASS|VERDICT"
        local shim="$1" mode="$2" fd="$d/fa" shimdir="$d/fa-shim"
        rm -rf "$fd" "$shimdir"; mkdir -p "$fd/run" "$fd/gold" "$shimdir"
        printf 'AB\n' > "$fd/run/xxxxx014.txt"; printf 'AB\n' > "$fd/gold/xxxxx014.txt"
        : > "$fd/marker"; touch -d '2000-01-01 00:00:00' "$fd/marker"       # the file above is newer than the marker
        : > "$fd/stdout"
        case "$mode" in missing) rm -f "$fd/marker" ;; nodir) rm -rf "$fd/run" ;; esac
        if [ -n "$shim" ]; then
            printf '#!/bin/bash\necho "%s: witness-forced failure" >&2\nexit 3\n' "$shim" > "$shimdir/$shim"
            chmod +x "$shimdir/$shim"
        fi
        (
            export PATH="$shimdir:$PATH"
            . "$ROOT/scripts/guard-verdict.sh"
            GUARD_CLASS="match"; GUARD_VERDICT="MATCH"
            guard_files_apply WT001A "$fd/gold" "$fd/run" "$fd/marker" "wt001a.txt" "$fd/stdout" "$fd/problems.txt" 2>/dev/null
            printf '%s|%s' "$GUARD_CLASS" "$GUARD_VERDICT"
        )
    }
    want "files control: the same inputs with nothing failing stay a MATCH" "match|MATCH" "$(fa_case '' present)"
    want "a run directory that is gone is FILES NO-VERDICT, never a pass" \
         "no-verdict|FILES NO-VERDICT (the run directory or its marker is gone" "$(fa_case '' nodir)"
    want "a marker that was never written is FILES NO-VERDICT, never a pass on an empty written set" \
         "no-verdict|FILES NO-VERDICT (the run directory or its marker is gone" "$(fa_case '' missing)"
    want "a find that fails enumerating the written files is FILES NO-VERDICT" \
         "no-verdict|FILES NO-VERDICT (enumerating the files the program wrote failed, rc=3)" "$(fa_case find present)"
    want "a canonicalization that fails is FILES NO-VERDICT, never a difference and never a pass" \
         "no-verdict|FILES NO-VERDICT (canonicalizing xxxxx014.txt for the comparison failed)" "$(fa_case sed present)"

    # ── A RELATIVE OR INDEXED FILE IS COMPARED AS THE TEXT OF WHAT IT HOLDS, which a program renders. A stand-in
    #    for `dotnet` prints that text, so no compiler is needed; the real program is held to real files by
    #    NistKeyedFilesTests. A golden that is the text is a MATCH whatever the bytes of the file are, another text is a
    #    REGRESSION, a program that fails or is not there is NO-VERDICT, and a file that only looks like a keyed one
    #    (the program answers 3) is compared as every other file. ──
    fk_case() {      # fk_case GOLDEN-TEXT RENDERED-TEXT PROGRAM-EXIT PROGRAM(present|missing) -> "CLASS|VERDICT"
        local fd="$d/fk" shimdir="$d/fk-shim"
        rm -rf "$fd" "$shimdir"; mkdir -p "$fd/run" "$fd/gold" "$shimdir"
        { head -c 32 /dev/zero; printf 'CBNFSTR\010I'; } > "$fd/run/tf024.txt"
        printf '%b' "$1" > "$fd/gold/tf024.txt"
        : > "$fd/marker"; touch -d '2000-01-01 00:00:00' "$fd/marker"
        : > "$fd/stdout"; : > "$fd/text.dll"
        printf '#!/bin/bash\nprintf "%%b" "%s"\nexit %s\n' "$2" "$3" > "$shimdir/dotnet"; chmod +x "$shimdir/dotnet"
        [ "$4" = present ] || rm "$fd/text.dll"
        (
            export PATH="$shimdir:$PATH" GUARD_KEYED_FILE_TEXT="$fd/text.dll"
            . "$ROOT/scripts/guard-verdict.sh"
            GUARD_CLASS="match"; GUARD_VERDICT="MATCH"
            guard_files_apply WT001A "$fd/gold" "$fd/run" "$fd/marker" "wt001a.txt" "$fd/stdout" "$fd/problems.txt" 2>/dev/null
            printf '%s|%s' "$GUARD_CLASS" "$GUARD_VERDICT"
        )
    }
    want "an indexed file whose text is its golden is a MATCH" "match|MATCH" "$(fk_case 'INDEXED A' 'INDEXED A' 0 present)"
    want "an indexed file that holds something else is a REGRESSION" "tf024.txt differs" "$(fk_case 'INDEXED A' 'INDEXED B' 0 present)"
    want "a rendering that fails is FILES NO-VERDICT, never a difference and never a pass" \
         "no-verdict|FILES NO-VERDICT (canonicalizing tf024.txt for the comparison failed)" "$(fk_case 'INDEXED A' 'INDEXED A' 1 present)"
    want "a rendering program that is not there is FILES NO-VERDICT, never a pass" \
         "no-verdict|FILES NO-VERDICT (canonicalizing tf024.txt for the comparison failed)" "$(fk_case 'INDEXED A' 'INDEXED A' 0 missing)"
    want "a file that is no keyed one after all is compared as it is" "tf024.txt differs" "$(fk_case 'INDEXED A' '' 3 present)"

    # ── THE COMPILE ARM — unchanged rules, re-witnessed because they now run from the shared library. ──
    want "no .dll and no exit status is a COMPILE NO-VERDICT" \
         "COMPILE NO-VERDICT (the compile never reported an exit status)" "$(compile_case '' '')"
    want "no .dll with rc=0 is a COMPILE NO-VERDICT" \
         "COMPILE NO-VERDICT (rc=0 but no .dll" "$(compile_case 0 '')"
    want "no .dll with rc!=0 and NO diagnostic is a COMPILE NO-VERDICT" \
         "COMPILE NO-VERDICT (rc=1 with NO diagnostic" "$(compile_case 1 '')"
    want "no .dll with rc!=0 AND a diagnostic is a COMPILE FAILURE" \
         "COMPILE FAILED — REGRESSION! (rc=1: syntax error at line 4)" "$(compile_case 1 'syntax error at line 4')"

    # ── THE TERMINATION ARM. A row corpus.tsv declares `TERMINATES EC-…` is scored on how its
    #    run unit ENDS. Two such rows must not score as `RUN NO-VERDICT (produced no report)` or
    #    `DIFF — REGRESSION! (run exited 1: …EC-I-O-LOGIC-ERROR…)` — the two shapes the first two cases fix.
    #    The guard runs at COBOL-85, whose report names the I-O status and no exception; the declared
    #    condition is pinned by its COBOL-85 status class: ST146A's 47 is EC-I-O-LOGIC-ERROR's 4x,
    #    NC401M's 35 EC-I-O-PERMANENT-ERROR's 3x. These two lines are those programs' reports, byte for byte. ──
    local abend="abnormal run-unit termination: I-O status 47 on SQ-FS1 (READ); the file has no FILE STATUS clause and no USE procedure applies (§1985:VII.1.3.5 p3)"
    local abend35="abnormal run-unit termination: I-O status 35 on TFIL (OPEN); the file has no FILE STATUS clause and no USE procedure applies (§1985:VII.1.3.5 p3)"
    want "a declared termination with no report (NC401M's CI shape) is TERMINATES" \
         "WT001A: TERMINATES EC-I-O-LOGIC-ERROR (run exited 1" \
         "$(GUARD_TERMINATES="WT001A=EC-I-O-LOGIC-ERROR" run_case absent 1 "$abend" '')"
    # ⛔ AND THE FILES THE RUN LEFT AT ITS ABNORMAL END ARE GRADED (the owner's
    #    requirement that the abnormal paths are covered as fully as the success paths). No report is separated
    #    out: the print file is a written file like the rest, and the console output counts whenever it printed.
    local partial='FEATURE 1                FAIL\nFEATURE 2                FAIL\n NO TEST(S) FAILED\n'
    gold "wt001a.txt=$partial"
    want "a declared termination after a partial report (ST146A's CI shape) is TERMINATES" \
         "WT001A: TERMINATES EC-I-O-LOGIC-ERROR" \
         "$(GUARD_TERMINATES="WT001A=EC-I-O-LOGIC-ERROR" run_case wrong 1 "$abend" '')"
    gold "wt001a.txt=${partial}X"
    want "a declared termination whose partial print file differs from its golden is a REGRESSION" \
         "DIFF — REGRESSION! (the run ended as declared but 1 written file(s) do not match tests/nist/valid-files/WT001A: wt001a.txt differs" \
         "$(GUARD_TERMINATES="WT001A=EC-I-O-LOGIC-ERROR" run_case wrong 1 "$abend" '')"
    gold
    want "a declared termination that left a print file with NO golden is a REGRESSION" \
         "wt001a.txt has no golden" \
         "$(GUARD_TERMINATES="WT001A=EC-I-O-LOGIC-ERROR" run_case wrong 1 "$abend" '')"
    gold "xxxxx014.txt=AB"
    want "a declared termination whose closed data file equals its golden is TERMINATES" \
         "WT001A: TERMINATES EC-I-O-LOGIC-ERROR" \
         "$(GUARD_TERMINATES="WT001A=EC-I-O-LOGIC-ERROR" WITNESS_FILES="xxxxx014.txt=AB" run_case absent 1 "$abend" '')"
    want "a declared termination whose closed data file lost a record is a REGRESSION (ST146A's SQ-FS1 shape)" \
         "xxxxx014.txt differs" \
         "$(GUARD_TERMINATES="WT001A=EC-I-O-LOGIC-ERROR" WITNESS_FILES="xxxxx014.txt=A" run_case absent 1 "$abend" '')"
    want "a declared termination that never wrote the data file its golden holds is a REGRESSION" \
         "xxxxx014.txt not written" \
         "$(GUARD_TERMINATES="WT001A=EC-I-O-LOGIC-ERROR" run_case absent 1 "$abend" '')"
    gold "(stdout)=HELLO"
    want "a declared termination whose console output equals its golden is TERMINATES" \
         "WT001A: TERMINATES EC-I-O-LOGIC-ERROR" \
         "$(GUARD_TERMINATES="WT001A=EC-I-O-LOGIC-ERROR" WITNESS_STDOUT="HELLO  " run_case absent 1 "$abend" '')"
    want "a declared termination whose console output differs from its golden is a REGRESSION" \
         "(stdout) differs" \
         "$(GUARD_TERMINATES="WT001A=EC-I-O-LOGIC-ERROR" WITNESS_STDOUT="HOLA" run_case absent 1 "$abend" '')"
    gold
    want "a declared termination whose console output has no golden is a REGRESSION (no print file is needed for it to count)" \
         "(stdout) has no golden" \
         "$(GUARD_TERMINATES="WT001A=EC-I-O-LOGIC-ERROR" WITNESS_STDOUT="HELLO" run_case absent 1 "$abend" '')"
    gold "wt001a.txt=$partial"
    want "a declared termination that ran to a normal end is a REGRESSION, even with the golden's report" \
         "DIFF — REGRESSION! (ran to a normal end; corpus.tsv declares it TERMINATES on EC-I-O-LOGIC-ERROR)" \
         "$(GUARD_TERMINATES="WT001A=EC-I-O-LOGIC-ERROR" run_case correct 0 '' '')"
    want "a declared EC-I-O-PERMANENT-ERROR on a 3x status (NC401M's report) is TERMINATES" \
         "WT001A: TERMINATES EC-I-O-PERMANENT-ERROR (run exited 1 on a 3x I-O status" \
         "$(GUARD_TERMINATES="WT001A=EC-I-O-PERMANENT-ERROR" run_case wrong 1 "$abend35" '')"
    want "ending on a status of a DIFFERENT class (a 4x for a declared 3x) is a REGRESSION" \
         "but not on a 3x I-O status, the COBOL-85 class of the declared EC-I-O-PERMANENT-ERROR" \
         "$(GUARD_TERMINATES="WT001A=EC-I-O-PERMANENT-ERROR" run_case absent 1 "$abend" '')"
    want "ending on a 3x for a declared 4x is a REGRESSION" \
         "but not on a 4x I-O status, the COBOL-85 class of the declared EC-I-O-LOGIC-ERROR" \
         "$(GUARD_TERMINATES="WT001A=EC-I-O-LOGIC-ERROR" run_case absent 1 "$abend35" '')"
    want "an I-O status is two characters: a 470 is not a 4x" \
         "but not on a 4x I-O status" \
         "$(GUARD_TERMINATES="WT001A=EC-I-O-LOGIC-ERROR" run_case absent 1 "abnormal run-unit termination: I-O status 470 on F (READ)" '')"
    want "a COBOL-85 report that names an EC- exception (another edition's report) is a REGRESSION" \
         "but a COBOL-85 report names an EC- exception" \
         "$(GUARD_TERMINATES="WT001A=EC-I-O-LOGIC-ERROR" run_case absent 1 "abnormal run-unit termination: EC-I-O-LOGIC-ERROR (fatal): I-O status 47 on SQ-FS1 (READ)" '')"
    want "a declared condition with no COBOL-85 status class (EC-I-O, a level-2 name) is a REGRESSION" \
         "corpus.tsv declares EC-I-O, which corresponds to no critical COBOL-85 I-O status class" \
         "$(GUARD_TERMINATES="WT001A=EC-I-O" run_case absent 1 "$abend" '')"
    want "a declared termination with an EMPTY stderr is NOT scored" \
         "RUN NO-VERDICT (rc=1 with NO diagnostic" \
         "$(GUARD_TERMINATES="WT001A=EC-I-O-LOGIC-ERROR" run_case absent 1 '' '')"
    want "a declared termination that timed out is NOT scored" \
         "RUN NO-VERDICT (timeout/kill" \
         "$(GUARD_TERMINATES="WT001A=EC-I-O-LOGIC-ERROR" run_case absent 124 "$abend" '')"
    want "another program's declaration does not touch this one" \
         "WT001A: MATCH" \
         "$(GUARD_TERMINATES="WT002A=EC-I-O-LOGIC-ERROR" run_case correct 0 '' '')"
    gold

    # ── THE EVIDENCE IS KEPT: a non-MATCH's work dir dies with its group. ──
    rm -rf "$d/forensics"
    out="$(run_case wrong 0 '' '')"
    if [ -f "$d/forensics/WT001A/wt001a.txt" ] && [ -f "$d/forensics/WT001A/VERDICT.txt" ] \
       && [ -f "$d/forensics/WT001A/expected.norm" ] && [ -f "$d/forensics/WT001A/actual.norm" ]; then
        echo "  ok: a non-MATCH preserves its report, its streams and both normalized sides"
    else
        echo "  WITNESS FAILED: a non-MATCH preserved no evidence in $d/forensics"
        ls -R "$d/forensics" 2>&1 | sed 's/^/      /'; rc=1
    fi
    rm -rf "$d/forensics"
    out="$(run_case correct 0 '' '')"
    if [ -d "$d/forensics" ]; then
        echo "  WITNESS FAILED: a MATCH wrote forensics — a green run must cost nothing"; rc=1
    else
        echo "  ok: a MATCH preserves nothing"
    fi

    # ── THE BASELINE AUDIT (scripts/guard-baselines.sh) — the ONE copy, which guard-fast.sh calls.
    # Every arm is fired here, because an allowance nobody has seen refuse is not an allowance, it is a hole.
    local BV="$d/bl"
    mkdir -p "$BV/valid"
    printf 'FEATURE 1                PASS\n NO TEST(S) FAILED\n'   > "$BV/valid/BL001A.txt"
    printf 'FEATURE 1                FAIL*\n 001 TEST(S) FAILED\n' > "$BV/valid/BL002A.txt"
    printf '#name\tsuite\tstatus\tpreds\tgolden\tnote\n' > "$BV/none.tsv"
    printf '#name\tsuite\tstatus\tpreds\tgolden\tnote\nBL002A\tNC\tdivergent\t-\tvalid\tISO 1.1 CCVS-DEFECT: declared\n' > "$BV/ok.tsv"
    printf '#name\tsuite\tstatus\tpreds\tgolden\tnote\nBL002A\tNC\tgreen\t-\tvalid\tCCVS-DEFECT: uncited\n' > "$BV/green.tsv"
    printf '#name\tsuite\tstatus\tpreds\tgolden\tnote\nBL001A\tNC\tdivergent\t-\tvalid\tISO 1.1 CCVS-DEFECT: stale\nBL002A\tNC\tdivergent\t-\tvalid\tISO 1.1 CCVS-DEFECT: declared\n' > "$BV/stale.tsv"
    want "an UNDECLARED baseline carrying a FAIL* is refused" \
         "BL002A.txt contains 1 FAIL*" "$(bash "$ROOT/scripts/guard-baselines.sh" "$BV/valid" "$BV/none.tsv" 2>&1)"
    want "an UNDECLARED baseline carrying a nonzero footer is refused (the IX108A false green)" \
         "BL002A.txt footer reports 001 TEST(S) FAILED" "$(bash "$ROOT/scripts/guard-baselines.sh" "$BV/valid" "$BV/none.tsv" 2>&1)"
    want "a DECLARED CCVS-DEFECT baseline is allowed, and says so" \
         "DECLARED CCVS-DEFECT" "$(bash "$ROOT/scripts/guard-baselines.sh" "$BV/valid" "$BV/ok.tsv" 2>&1)"
    want "a CCVS-DEFECT declaration that is not \`divergent\` is refused (its ISO citation would be unenforced)" \
         "status is not" "$(bash "$ROOT/scripts/guard-baselines.sh" "$BV/valid" "$BV/green.tsv" 2>&1)"
    want "a STALE declaration (declared, but the baseline carries nothing) is refused" \
         "BL001A is declared CCVS-DEFECT but its baseline carries no failure" \
         "$(bash "$ROOT/scripts/guard-baselines.sh" "$BV/valid" "$BV/stale.tsv" 2>&1)"
    : > "$BV/valid/BL003A.txt"
    want "a 0-byte baseline is refused (it would match a crashed run vacuously)" \
         "BL003A.txt is EMPTY" "$(bash "$ROOT/scripts/guard-baselines.sh" "$BV/valid" "$BV/ok.tsv" 2>&1)"
    rm -f "$BV/valid/BL003A.txt"
    if bash "$ROOT/scripts/guard-baselines.sh" "$BV/valid" "$BV/ok.tsv" >/dev/null 2>&1; then
        echo "  ok: the audit EXITS 0 when every baseline is clean or declared"
    else
        echo "  WITNESS FAILED: the baseline audit refuses a clean tree (scripts/guard-baselines.sh)"; rc=1
    fi

    # ── STRUCTURAL: the rule stays in ONE place, and the compare never reads through a pipe it cannot check. ──
    # (Comment lines are exempt — this file and guard-verdict.sh both QUOTE the old construct to explain it.)
    awk '$0 !~ /^[ \t]*#/ && ($0 ~ /diff[ \t]*<\(/ || $0 ~ /comm[ \t].*<\(/) { print FILENAME ":" FNR ": " $0 }' \
        scripts/guard-run-group.sh scripts/guard-fast.sh scripts/guard-verdict.sh scripts/guard-baselines.sh \
        > "$d/procsub.txt" 2>/dev/null
    if [ -s "$d/procsub.txt" ]; then
        echo "  WITNESS FAILED: a verdict-bearing comparison reads through a PROCESS SUBSTITUTION"
        echo "      (a short delivery over /dev/fd/N is indistinguishable from a difference — kb/Work/PB473)"
        sed 's/^/      /' "$d/procsub.txt"; rc=1
    else
        echo "  ok: no verdict-bearing comparison reads through a process substitution"
    fi
    local f=scripts/guard-run-group.sh
    if grep -q 'guard_output_verdict' "$f" && grep -q 'guard_compile_verdict' "$f" \
       && grep -q 'guard_termination_verdict' "$f" && ! grep -q '^ *normalize()' "$f"; then
        echo "  ok: $f scores through the shared evidence rules and defines none of its own"
    else
        echo "  WITNESS FAILED: $f has grown its own copy of the verdict rules (feedback_one_rule_one_place)"
        rc=1
    fi
    # ⛔ ONE RUNNER OF NIST PROGRAMS: a second script that runs them carries its own run directory and
    # its own order, which is how the retired serial guard came to grade IX115A over files IX114A left behind.
    local runners
    runners="$(grep -l -E '^[^#]*dotnet "\$[A-Za-z_]+\.dll"' scripts/guard*.sh | grep -v -x 'scripts/guard-run-group.sh')"
    if [ -z "$runners" ]; then
        echo "  ok: scripts/guard-run-group.sh is the one guard script that runs a NIST program"
    else
        echo "  WITNESS FAILED: another guard script runs NIST programs itself: $runners"; rc=1
    fi

    if [ "$rc" -eq 0 ]; then
        echo "=== WITNESSES: ALL GREEN — every evidence rule proved on the real group runner ==="
    else
        echo "=== WITNESSES: FAILED — the harness's verdicts do not mean what they say ==="
        [ -s "$d/stderr.txt" ] && { echo "--- group-runner stderr ---"; sed 's/^/    /' "$d/stderr.txt"; }
    fi
    return $rc
}

# ── THE ACCEPTANCE BASIS IS ONE RULE IN TWO LANGUAGES. guard_normalize_into and its C# twin,
#    NistRunner.Normalize, are each held to every case of tests/nist/normalization-cases.json (the C# arm by
#    NistWrittenFilesTests). The two had disagreed on a form feed, so SQ101M was a false red here for nine nights
#    while the in-process gate compared a page eject equal to a line advance. The library under test is overridable,
#    like the group runner above, so the witness can be pointed at an OLD copy and shown to fail. ──
VERDICT_LIB="${GUARD_VERDICT_LIB:-$ROOT/scripts/guard-verdict.sh}"
normalization_parity() {
    local d rc=0 py n=0 i name
    d="$(mktemp -d -t guardparity.XXXXXX)"
    trap 'rm -rf "$d"' RETURN
    echo "=== acceptance-basis parity (tests/nist/normalization-cases.json through $VERDICT_LIB) ==="
    py="$(. "$ROOT/scripts/python-resolve.sh" && printf '%s' "$PY")" || {
        echo "  WITNESS FAILED: no Python interpreter to read the parity table (scripts/python-resolve.sh)"; return 1; }
    # Each case's input and stated result as BYTES (UTF-8), one pair of files per case, and its name on a line of
    # its own: the shell compares files, never text it would have to carry through a variable.
    "$py" - "$ROOT/tests/nist/normalization-cases.json" "$d" <<'PY' > "$d/names.txt" || { echo "  WITNESS FAILED: the parity table could not be read"; return 1; }
import json, sys
cases = json.load(open(sys.argv[1], encoding="utf-8"))["cases"]
for i, c in enumerate(cases):
    open(f"{sys.argv[2]}/{i}.in", "wb").write(c["input"].encode("utf-8"))
    open(f"{sys.argv[2]}/{i}.want", "wb").write(c["normalized"].encode("utf-8"))
    print(c["name"])
PY
    i=0
    while IFS= read -r name; do
        name="${name%$'\r'}"                                    # Python on Windows ends its lines CR LF
        if ( . "$VERDICT_LIB"; guard_normalize_into "$d/$i.in" "$d/$i.out" ) && cmp -s "$d/$i.want" "$d/$i.out"; then
            n=$((n + 1))
        else
            echo "  WITNESS FAILED: guard_normalize_into, '$name' (bytes in hex)"
            echo "      produced:       $(od -An -tx1 "$d/$i.out" 2>&1 | tr -s ' \n' ' ')"
            echo "      the table says: $(od -An -tx1 "$d/$i.want" | tr -s ' \n' ' ')"
            rc=1
        fi
        i=$((i + 1))
    done < "$d/names.txt"
    if [ "$i" -eq 0 ]; then echo "  WITNESS FAILED: the parity table holds no case"; rc=1; fi
    [ "$rc" -eq 0 ] && echo "  ok: guard_normalize_into maps all $n parity cases to their stated results"
    return $rc
}

W_RC=0
# ⛔ WHICH COMPILER THE GUARD DRIVES IS PART OF WHAT ITS VERDICTS MEAN, so the identity
# watchdog is proven able to REFUSE in the same seconds-long phase as the evidence rules. Both are instruments;
# neither is believed until it has been shown to fail. Its own output carries the ALL GREEN / FAILED line the
# battery greps.
bash "$ROOT/scripts/guard-compiler.sh" --self-test || W_RC=1
witnesses || W_RC=1
normalization_parity || W_RC=1
exit $W_RC
