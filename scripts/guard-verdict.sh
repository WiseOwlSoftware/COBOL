#!/bin/bash
# THE NIST VERDICT-EVIDENCE RULES — ONE implementation, SOURCED by the guard's program runner. Not executable alone.
#
#   . "$(dirname "$0")/guard-verdict.sh"
#
# Caller: scripts/guard-run-group.sh, the one runner of NIST programs (scripts/guard-fast.sh's per-program worker).
# The rules that turn evidence into a verdict live here, apart from the plumbing that gathers it,
# so a second runner could never grow its own copy (`feedback_one_rule_one_place`), which would drift.
#
# ⛔ THE EVIDENCE RULES (plan §11 A12b; DESIGN-test-build-ci.md §3.10). A verdict about the COMPILER is produced
# ONLY from an observation the harness actually made. The defect this closes is one sentence:
# A MISSING OBSERVATION WAS BEING READ AS A NEGATIVE OBSERVATION.
#   · COMPILE — a missing .dll is not itself a verdict. FAILED needs a non-zero rc AND diagnostic text; anything
#     else is COMPILE NO-VERDICT.
#   · RUN — a program that was killed, timed out, or exited non-zero with NO diagnostic did not finish. Its
#     report is a lost result, not a wrong answer: RUN NO-VERDICT.
#   · COMPARE — ⭐ THE THIRD ARM. The compare must not read EVERY non-zero
#     `diff` exit as "not this file", since four different ways of failing to OBSERVE anything — an absent report,
#     `diff` itself failing (exit 2), a normalization that does not complete, a process substitution delivering
#     short data — would all arrive at `DIFF — REGRESSION!` beside the one case that is a genuine wrong answer.
#     A red can be manufactured exactly this way: the report is byte-identical to its
#     golden and `cmp` proves it in the same shell where the three `diff <(normalize …)` comparisons just failed
#     (seen about 1 in 640 under a -P32 fan-out).
# A NO-VERDICT is never MATCH and never REGRESSION — it is an explicit statement that the run learned nothing.
# scripts/guard-nist-audit.sh treats it as a finding, and scripts/guard-fast.sh step 3b RE-OBSERVES it serially,
# which is the one and only retry mechanism (re-taking a measurement that was never made discards no result).
#
# ⭐ AND THE COMPARE'S ROOT CAUSE IS REMOVED, NOT MERELY DETECTED (CLAUDE.md rule 4). The old compare read both
# sides through PROCESS SUBSTITUTIONS — `diff <(normalize A) <(normalize B)` — whose data is delivered by a
# forked child over /dev/fd/N. Under the battery's concurrent `dotnet` load that delivery can come up short, and
# a short read is indistinguishable from a difference: `diff` prints NOTHING on stderr and reports a difference
# from input that has none. The compare alone, hammered 3000 times at -P32 with no other load, never failed;
# the same loop under the battery's load failed 1 in 640. So the normalized text is now MATERIALIZED INTO REAL
# FILES whose writes complete before `diff` opens them, and the pipeline's own exit status is checked. The
# exit-status discrimination below is defence in depth on top of that, not the fix.
#
# Every function sets shell options FUNCTION-LOCALLY (`local -`) and never aborts its caller: a caller may run
# under `set -e`, and a scoring routine that can kill the guard is not a scoring routine.
#
# Outputs (globals, so nothing runs in a subshell and the caller keeps its own recording/counting):
#   GUARD_VERDICT  the verdict TEXT, without the "NAME: " prefix — exactly what the guard prints
#   GUARD_CLASS    match | regression | no-verdict — what the caller scores it as (a declared TERMINATES that
#                  happened is a `match`: it is the outcome the manifest predicts)
#   GUARD_ACTUAL   the candidate file that matched (empty unless GUARD_CLASS came from a match)
# Vocabulary note: any new verdict WORD must be taught to scripts/guard-nist-audit.sh (actual_class), which refuses
# to classify a word it does not know, loudly.

# `local -` (function-local shell options) needs bash 4.4+. Fail LOUDLY rather than mis-score under `set -e`.
if [ "${BASH_VERSINFO[0]:-0}" -lt 4 ] || { [ "${BASH_VERSINFO[0]:-0}" -eq 4 ] && [ "${BASH_VERSINFO[1]:-0}" -lt 4 ]; }; then
    echo "guard-verdict.sh: bash 4.4+ required (found ${BASH_VERSION:-unknown}) — 'local -' is load-bearing" >&2
    exit 90
fi

# Where a non-MATCH's evidence is kept. The guard sets a RUN-SCOPED directory; this default is for a standalone
# guard-run-group.sh invocation, named for that process (one fixed name was every run's on the host). Nothing is written
# here on a green run; guard_preserve names the directory when it writes.
GUARD_FORENSICS="${GUARD_FORENSICS:-${TMPDIR:-/tmp}/nist-forensics.$$}"

# One line of a log/diagnostic file, flattened for a verdict line. A verdict line is PARSED (by the audit and by
# guard-verify), so it must stay one line and stay short.
guard_first_line() {
    local -
    set +e
    [ -f "$1" ] || return 0
    head -1 "$1" 2>/dev/null | tr -d '\r' | cut -c1-110
    return 0
}

# The comparison normalization (the NIST acceptance basis), ONE rule in two languages: this and
# NistRunner.Normalize (tests/WiseOwl.Cobol.Tests.Conformance/NistRunner.cs), each held to every case of
# tests/nist/normalization-cases.json (guard-verify.sh's parity witness and NistWrittenFilesTests).
#   's/ *\r//g' FIRST: it drops every CR together with the spaces before it (CRLF golden vs LF program output on
#   Linux; and a print stream's OVERPRINT, `marker   \rtext`, whose record sequential records are written whole;
#   the spaces before the return strike nothing, as the trailing spaces of any line). It must precede
#   's/ *$//', which is a no-op while a trailing \r remains. Idempotent on Windows.
#   's/ *\f/\f/g': the spaces before a FORM FEED go, for the same reason: a whole record's padding precedes the page
#   eject an ADVANCING PAGE writes after it (SQ101M). The form feed itself STAYS — a page eject is not a line advance.
#   Then each line's trailing spaces go and the time-dependent COMPUTED= values are masked; the second sed drops the
#   trailing empty lines and the last step the final line end, so the result is the C# arm's string byte for byte.
# $1 = source file, $2 = destination file. Returns 0 only if the source existed AND the whole pipeline
# completed — a normalization that did not finish is a LOST observation, never an empty one.
guard_normalize_into() {
    local -
    set +e -o pipefail
    [ -f "$1" ] || return 2
    local last
    sed 's/ *\r//g; s/ *\f/\f/g; s/ *$//; s/COMPUTED=  [0-9]*/COMPUTED=  XXXXXXXXX/g' < "$1" \
        | sed -e ':a' -e '/^\n*$/{$d;N;ba' -e '}' > "$2" || return
    [ -s "$2" ] || return 0
    last="$(tail -c 1 "$2" | od -An -tx1)" || return
    [ "${last// /}" = "0a" ] || return 0
    truncate -s -1 "$2"
}

# COMPILE ARM.  guard_compile_verdict TEST CRC CLOG
# Called when the .dll the compile claimed to produce is NOT there. CRC may be empty: guard-run-group.sh reads it
# from a file that a lost compile never wrote.
guard_compile_verdict() {
    local -
    set +e
    local test="$1" crc="$2" clog="$3"
    GUARD_VERDICT=""; GUARD_CLASS=""; GUARD_ACTUAL=""
    if [ -n "$crc" ] && [ "$crc" != "0" ] && [ -s "$clog" ]; then
        GUARD_CLASS="regression"
        GUARD_VERDICT="COMPILE FAILED — REGRESSION! (rc=$crc: $(guard_first_line "$clog"))"
    elif [ -z "$crc" ]; then
        GUARD_CLASS="no-verdict"
        GUARD_VERDICT="COMPILE NO-VERDICT (the compile never reported an exit status) — NOT SCORED"
    elif [ "$crc" = "0" ]; then
        GUARD_CLASS="no-verdict"
        GUARD_VERDICT="COMPILE NO-VERDICT (rc=0 but no .dll — contradictory evidence) — NOT SCORED"
    else
        GUARD_CLASS="no-verdict"
        GUARD_VERDICT="COMPILE NO-VERDICT (rc=$crc with NO diagnostic — a rejection with no reason is a lost result) — NOT SCORED"
    fi
    return 0
}

# RUN + COMPARE ARMS.
#   guard_output_verdict TEST VALIDFILE RRC ERRFILE RUN_TIMEOUT CMPDIR CANDIDATE...
# CMPDIR is a writable scratch directory OUTSIDE the program's run directory (the normalized copies must not
# become inputs to the next test in a chain). CANDIDATEs are tried in preference order; the callers pass exactly ONE,
# the program's report (guard_report_file) — a listing that does not match must not be rescued by another stream.
guard_output_verdict() {
    local -
    set +e
    local test="$1" validfile="$2" rrc="$3" errfile="$4" timeout_s="$5" cmpdir="$6"
    shift 6
    GUARD_VERDICT=""; GUARD_CLASS=""; GUARD_ACTUAL=""
    local exp="$cmpdir/expected.norm" act="$cmpdir/actual.norm"
    local cand rc nrc derr note="" trouble=0 content=0

    mkdir -p "$cmpdir" 2>/dev/null
    guard_normalize_into "$validfile" "$exp"; nrc=$?
    if [ "$nrc" -ne 0 ]; then
        # The golden is committed and the baseline check proves it non-empty, so failing to read it is a
        # harness fault — never evidence about the compiler.
        GUARD_CLASS="no-verdict"
        GUARD_VERDICT="COMPARE NO-VERDICT (the golden could not be normalized, rc=$nrc — absent golden, or an unwritable compare scratch) — NOT SCORED"
        echo "  ⚠ $test: cannot normalize golden $validfile into $cmpdir (rc=$nrc)" >&2
        return 0
    fi

    for cand in "$@"; do
        # A candidate that does not exist is not a difference — most tests legitimately write only one of the
        # three. Whether ANY candidate had bytes is what separates "wrong answer" from "no answer".
        [ -f "$cand" ] || continue
        if [ -s "$cand" ]; then content=1; fi
        guard_normalize_into "$cand" "$act"; nrc=$?
        if [ "$nrc" -ne 0 ]; then
            trouble=1; note="normalizing $(basename "$cand") did not complete (rc=$nrc)"
            echo "  ⚠ $test: $note" >&2
            continue
        fi
        # diff's own exit status, read explicitly: 0 = same, 1 = a real content difference, ANYTHING ELSE =
        # trouble (it could not tell), and its stderr is KEPT instead of going to /dev/null.
        derr="$(diff "$exp" "$act" 2>&1 >/dev/null)"; rc=$?
        if [ "$rc" -eq 0 ]; then GUARD_ACTUAL="$cand"; break; fi
        if [ "$rc" -ne 1 ]; then
            derr="$(printf '%s' "$derr" | tr '\n\r' '  ' | cut -c1-110)"
            trouble=1; note="diff exited $rc on $(basename "$cand")${derr:+ — }$derr"
            echo "  ⚠ $test: $note" >&2
        fi
    done

    # ⛔ THE EXIT STATUS DECIDES BEFORE THE REPORT DOES. NistRunner fails a run that did not exit zero
    # before it reads the report, and this arm does not score a matching report MATCH whatever the exit status is, or
    # a run that crashed after writing its last line would be green on this leg and red on the C# one. A matched report
    # is a MATCH only from a run that ended normally; otherwise the RUN arm below decides, the report's match named. (A
    # row corpus.tsv declares TERMINATES never reaches here: guard_termination_verdict scores it.)
    local matched="$GUARD_ACTUAL"
    if [ -n "$matched" ] && [ "$rrc" -ne 0 ]; then GUARD_ACTUAL=""; fi

    if [ -n "$GUARD_ACTUAL" ]; then
        # A FAIL* detail line is a real failure; the AUTHORITATIVE signal is the report footer total, which can
        # be non-zero with no FAIL* line at all (the IX108A false green). "NO TEST(S) FAILED" is not [0-9]+.
        # ⛔ THE ALLOWANCE COMES FROM THE GOLDEN, NOT FROM THE CONSTANT 0. This arm is reached only after a
        # candidate matched the golden byte-for-byte, so the output's footer IS the golden's footer: comparing
        # it to 0 was auditing the BASELINE, not the run. A golden may legitimately carry a failure (a CCVS defect: a test whose own expectation contradicts the
        # standard) and scoring that as a regression would turn a CONFORMING compiler red; none does today (NC201A
        # included). Which goldens may carry one is not decided here: tests/nist/corpus.tsv declares them CCVS-DEFECT
        # and CorpusManifestTests asserts that the declared set equals the goldens that actually carry a footer, in BOTH
        # directions — so a golden cannot quietly acquire a failure, and this comparison cannot quietly stop noticing
        # one.
        local fc ff ffexp
        fc=$(grep -c "FAIL\*" "$GUARD_ACTUAL" 2>/dev/null); fc=${fc:-0}
        ff=$(grep -oE "[0-9]+ TEST\(S\) FAILED" "$GUARD_ACTUAL" 2>/dev/null | grep -oE "^[0-9]+" | head -1); ff=${ff:-0}
        ffexp=$(grep -oE "[0-9]+ TEST\(S\) FAILED" "$validfile" 2>/dev/null | grep -oE "^[0-9]+" | head -1); ffexp=${ffexp:-0}
        if [ "$ff" -gt "$ffexp" ] 2>/dev/null; then
            GUARD_CLASS="regression"; GUARD_VERDICT="FOOTER ${ff} TEST(S) FAILED, golden allows ${ffexp} — REGRESSION!"
        elif [ "$fc" -gt 0 ] 2>/dev/null; then
            GUARD_CLASS="match"; GUARD_VERDICT="MATCH (${fc} FAIL*, golden allows ${ffexp})"
        else
            GUARD_CLASS="match"; GUARD_VERDICT="MATCH"
        fi
        return 0
    fi

    # NOTHING MATCHED. Before calling that a REGRESSION, ask what was actually observed. The order is
    # strongest-evidence-first: a process that never finished explains everything after it.
    if [ "$rrc" -eq 124 ] || [ "$rrc" -eq 137 ]; then
        GUARD_CLASS="no-verdict"
        GUARD_VERDICT="RUN NO-VERDICT (timeout/kill after ${timeout_s}s, rc=$rrc) — NOT SCORED"
    elif [ "$rrc" -gt 128 ]; then
        GUARD_CLASS="no-verdict"
        GUARD_VERDICT="RUN NO-VERDICT (killed by signal $((rrc - 128))) — NOT SCORED"
    elif [ -n "$matched" ] && [ -s "$errfile" ]; then
        GUARD_CLASS="regression"
        GUARD_VERDICT="RUN FAILED — REGRESSION! (exit $rrc: $(guard_first_line "$errfile"); the report matched its golden)"
    elif [ "$trouble" -ne 0 ]; then
        # The COMPARE arm's own rule: the harness could not carry out the comparison, so it observed nothing.
        GUARD_CLASS="no-verdict"
        GUARD_VERDICT="COMPARE NO-VERDICT (the comparison did not complete: $note) — NOT SCORED"
    elif [ "$content" -eq 0 ]; then
        # No candidate had a single byte. A wrong answer HAS bytes; this is a lost result.
        GUARD_CLASS="no-verdict"
        GUARD_VERDICT="RUN NO-VERDICT (produced no report — nothing was observed) — NOT SCORED"
    elif [ "$rrc" -ne 0 ] && [ ! -s "$errfile" ]; then
        # The RUN arm aligned with the COMPILE arm: a failure with no reason is a lost result on both or on
        # neither. This is the shape battery #43's iteration produced (rc=1, empty stderr, perfect report).
        GUARD_CLASS="no-verdict"
        GUARD_VERDICT="RUN NO-VERDICT (rc=$rrc with NO diagnostic — a failure with no reason is a lost result) — NOT SCORED"
    elif [ "$rrc" -ne 0 ]; then
        GUARD_CLASS="regression"
        GUARD_VERDICT="DIFF — REGRESSION! (run exited $rrc: $(guard_first_line "$errfile"))"
    else
        # The run finished, it produced bytes, and the comparison completed and said they differ. THAT is a
        # wrong answer. (A TRUNCATED report with rc=0 belongs here: the process ran to completion, so short
        # output is an answer, not a lost observation — and it is indistinguishable from one by design.)
        GUARD_CLASS="regression"
        GUARD_VERDICT="DIFF — REGRESSION!"
    fi
    return 0
}

# THE REPORT.  guard_report_file RUN_DIR REPORT_NAME STDOUT_FILE  -> prints the path
# A CCVS program's report is its print file, `<test>.txt` in the run directory; a DISPLAY-only program has no print
# file and its report is its stdout. That is the whole discovery rule, shared with NistDifferentialTests (NistRunner):
# the former candidate list (`<test>.txt`, `print-file.txt`, stdout, any of which could match) let a stream the
# program did not mean as its report rescue a wrong one, and `print-file.txt` is written by no program in the corpus.
guard_report_file() {
    if [ -f "$1/$2" ]; then printf '%s' "$1/$2"; else printf '%s' "$3"; fi
}

# THE WRITTEN-FILES ARM.  guard_files_apply TEST GOLDEN_DIR RUN_DIR MARKER REPORT_NAME STDOUT_FILE PROBLEMS_FILE
# The report is ONE file of the run, and grading only it left every other file a CCVS program writes outside the
# evidence base: RW104A's report-writer output (xxxxx049.txt), the contents of the sequential, relative and indexed
# files the SQ/RL/IX/ST programs write, the console output beside a print file. A report field's COLUMN 20
# can be lost in xxxxx049.txt while rw104a.txt stays byte-identical to its golden and the battery stays green.
# So when the report MATCHED, every file the program WROTE — created or modified since MARKER, a file the caller
# touched just before the run and after the compile and any predecessor — is compared BYTE-FOR-BYTE (a text file's
# host newline aside, guard_canonical_into) with
# GOLDEN_DIR/<name> (tests/nist/valid-files/<TEST>/), and the two sets must be EQUAL: a file written with no golden,
# and a golden the program does not write, are as red as a different byte. The program's stdout counts as a written
# file named `(stdout)` beside a print file and after an abnormal end (no report), compared on the acceptance basis (guard_normalize_into)
# because a console's line ends are the host's.
# This is the shell arm of NistOutputs.Grade (tests/WiseOwl.Cobol.Tests.Conformance/NistRunner.cs); scripts/guard-verify.sh
# holds the two to the same cases. Every problem is listed in PROBLEMS_FILE (kept as evidence by guard_preserve).
# Applies only to a verdict already scored `match`, and rewrites it: a clean files arm leaves MATCH untouched.
# A run that ENDED ABNORMALLY (a row corpus.tsv declares TERMINATES, scored by guard_termination_verdict) has no report
# to separate out: the caller passes REPORT_NAME "" and EVERY file the run wrote is graded, the print file among
# them, and the console output whenever it printed anything. The files an abnormal end leaves are graded as fully as a
# normal end's (the owner's campaign PB3353 requirement: the abnormal paths as fully as the success paths).
#
# THE FORM TWO FILES ARE COMPARED IN.  guard_canonical_into SRC DEST   (NistOutputs.Canonical's twin)
# A line sequential file ends each record with the HOST's newline — CR LF on Windows, LF on Linux (docs/CONFORMANCE.md
# DOC-A.1-114; ISO §2023:12.4.5.10.3 GR2, "an implementor-defined line delimiter") — and the goldens hold LF so they read the
# same on both. A TEXT file (only HT LF FF CR and printable ASCII) is compared with each CR LF taken as LF; a CR not
# followed by LF is record data and stays. Any other file is a BINARY file and is compared as written: a record file's
# bytes do not depend on the host, so a newline translation in one is a defect this must see.
guard_canonical_into() {
    local -
    set +e -o pipefail
    [ -f "$1" ] || return 2
    if [ "$(LC_ALL=C tr -d '\011\012\014\015\040-\176' < "$1" | wc -c)" -eq 0 ]; then
        LC_ALL=C sed -z 's/\r\n/\n/g' "$1" > "$2"
    else
        cp "$1" "$2"
    fi
}

# WHAT A WRITTEN FILE IS COMPARED AS.  guard_written_into SRC DEST   (NistOutputs.Written's twin)
# A relative or indexed file is compared as the text of what it holds, which GUARD_KEYED_FILE_TEXT renders (the program
# of tests/WiseOwl.Cobol.Tests.KeyedFileText, the one rendering both arms use): its bytes are not the same in every run.
# Every other file in its canonical form. Such a file has "CBNFSTR" at offset 32 of one of its first pages; the program
# decides, and answers 3 for a file that only looks like one. A golden is never rendered: it is the text.
guard_written_into() {
    local - rc
    set +e -o pipefail
    [ -f "$1" ] || return 2
    if head -c 65536 "$1" | LC_ALL=C grep -qaF CBNFSTR; then
        [ -f "${GUARD_KEYED_FILE_TEXT:-}" ] || { echo "guard_written_into: GUARD_KEYED_FILE_TEXT names no program" >&2; return 2; }
        dotnet "$GUARD_KEYED_FILE_TEXT" "$1" > "$2"; rc=$?
        [ "$rc" -eq 3 ] || return "$rc"
    fi
    guard_canonical_into "$1" "$2"
}

guard_files_apply() {
    local -
    set +e -o pipefail
    local test="$1" gdir="$2" rundir="$3" marker="$4" report="$5" stdoutfile="$6" probfile="$7"
    local written name g sout gout rc crc names="" n=0 scratch
    scratch="$(dirname "$probfile")"
    : > "$probfile" 2>/dev/null     # a previous program's problems are never this one's evidence
    [ "$GUARD_CLASS" = "match" ] || return 0
    if [ ! -d "$rundir" ] || [ ! -f "$marker" ]; then
        GUARD_CLASS="no-verdict"
        GUARD_VERDICT="FILES NO-VERDICT (the run directory or its marker is gone — nothing to enumerate) — NOT SCORED"
        return 0
    fi
    written="$(find "$rundir" -maxdepth 1 -type f -newer "$marker" -printf '%f\n' | LC_ALL=C sort)"; rc=$?
    if [ "$rc" -ne 0 ]; then
        GUARD_CLASS="no-verdict"
        GUARD_VERDICT="FILES NO-VERDICT (enumerating the files the program wrote failed, rc=$rc) — NOT SCORED"
        return 0
    fi
    guard_files_problem() { printf '%s: %s\n' "$1" "$2" >> "$probfile"; names="${names:+$names; }$1 $3"; n=$((n + 1)); }
    while IFS= read -r name; do
        [ -n "$name" ] && [ "$name" != "$report" ] || continue
        if [ ! -f "$gdir/$name" ]; then
            guard_files_problem "$name" "written by the program ($(wc -c < "$rundir/$name") bytes) and it has no golden in $gdir" "has no golden"
        else
            guard_canonical_into "$gdir/$name" "$scratch/files.golden.canon"; crc=$?
            guard_written_into "$rundir/$name" "$scratch/files.actual.canon"; rc=$?
            if [ "$crc" -ne 0 ] || [ "$rc" -ne 0 ]; then
                GUARD_CLASS="no-verdict"
                GUARD_VERDICT="FILES NO-VERDICT (canonicalizing $name for the comparison failed) — NOT SCORED"
                return 0
            fi
            cmp -s "$scratch/files.golden.canon" "$scratch/files.actual.canon" ||
                guard_files_problem "$name" "differs from its golden: $(cmp "$scratch/files.golden.canon" "$scratch/files.actual.canon" 2>&1 | head -1)" "differs"
        fi
    done <<< "$written"
    if [ -d "$gdir" ]; then
        for g in "$gdir"/*; do
            [ -f "$g" ] || continue
            name="$(basename "$g")"
            [ "$name" = "(stdout)" ] && continue
            grep -qxF -- "$name" <<< "$written" || guard_files_problem "$name" "it has a golden in $gdir but the program did not write it" "not written"
        done
    fi
    # The console output, beside a print file or after an abnormal end (a normally ended DISPLAY-only program's stdout IS its report).
    sout="$scratch/stdout.actual.basis"; gout="$scratch/stdout.golden.basis"
    : > "$sout"
    if { [ -z "$report" ] || [ -f "$rundir/$report" ]; } && [ -f "$stdoutfile" ]; then
        guard_normalize_into "$stdoutfile" "$sout"; rc=$?
        if [ "$rc" -ne 0 ]; then
            GUARD_CLASS="no-verdict"
            GUARD_VERDICT="FILES NO-VERDICT (normalizing the console output for the comparison failed) — NOT SCORED"
            return 0
        fi
    fi
    if [ -s "$sout" ]; then
        if [ ! -f "$gdir/(stdout)" ]; then
            guard_files_problem "(stdout)" "the program printed $(wc -c < "$sout") bytes and it has no golden in $gdir" "has no golden"
        else
            guard_normalize_into "$gdir/(stdout)" "$gout"; rc=$?
            if [ "$rc" -ne 0 ]; then
                GUARD_CLASS="no-verdict"
                GUARD_VERDICT="FILES NO-VERDICT (normalizing the golden of the console output failed) — NOT SCORED"
                return 0
            fi
            cmp -s "$gout" "$sout" || guard_files_problem "(stdout)" "differs from its golden: $(cmp "$gout" "$sout" 2>&1 | head -1)" "differs"
        fi
    elif [ -f "$gdir/(stdout)" ]; then
        guard_files_problem "(stdout)" "it has a golden in $gdir but the program printed nothing" "not written"
    fi
    if [ "$n" -gt 0 ]; then
        local lead="the report matched"
        [ -n "$report" ] || lead="the run ended as declared"
        GUARD_CLASS="regression"
        GUARD_VERDICT="DIFF — REGRESSION! ($lead but $n written file(s) do not match tests/nist/valid-files/$test: $(printf '%s' "$names" | cut -c1-90))"
    fi
    return 0
}

# THE TERMINATION ARM.  guard_termination_verdict TEST EC RRC ERRFILE RUN_TIMEOUT
# For a row tests/nist/corpus.tsv declares `TERMINATES EC-…` (read through scripts/guard-population.sh), the
# observation that counts is the run unit's END, not its report: the golden records a run that continued past a
# fatal I-O status nothing covers, and Wise Owl COBOL's documented choice under ISO §2023:9.1.13.1 ends the run unit
# there (Annex A.1 item 103). So the run must exit non-zero on the declared ending — the same two facts
# NistDifferentialTests asserts for the row (CorpusManifest.AssertAbnormalEndNames). The guard compiles at the NIST
# edition, COBOL-85, whose report names the I-O status and no exception, so the ending is read as
# CorpusManifest reads an 85 run: an I-O status of the declared condition's COBOL-85 class
# (guard_cobol85_status_class, scripts/guard-population.sh) and no `EC-` name. The evidence rules hold here as on every other arm: a timeout, a
# signal, or a non-zero exit with nothing on stderr observed nothing, so none of them is scored.
guard_termination_verdict() {
    local -
    set +e
    local test="$1" ec="$2" rrc="$3" errfile="$4" timeout_s="$5"
    local class; class="$(guard_cobol85_status_class "$ec")"
    GUARD_VERDICT=""; GUARD_CLASS=""; GUARD_ACTUAL=""
    if [ -z "$class" ]; then
        GUARD_CLASS="regression"
        GUARD_VERDICT="DIFF — REGRESSION! (corpus.tsv declares $ec, which corresponds to no critical COBOL-85 I-O status class, so no COBOL-85 run can end on it)"
    elif [ "$rrc" -eq 124 ] || [ "$rrc" -eq 137 ]; then
        GUARD_CLASS="no-verdict"
        GUARD_VERDICT="RUN NO-VERDICT (timeout/kill after ${timeout_s}s, rc=$rrc) — NOT SCORED"
    elif [ "$rrc" -gt 128 ]; then
        GUARD_CLASS="no-verdict"
        GUARD_VERDICT="RUN NO-VERDICT (killed by signal $((rrc - 128))) — NOT SCORED"
    elif [ "$rrc" -eq 0 ]; then
        GUARD_CLASS="regression"
        GUARD_VERDICT="DIFF — REGRESSION! (ran to a normal end; corpus.tsv declares it TERMINATES on $ec)"
    elif [ ! -s "$errfile" ]; then
        GUARD_CLASS="no-verdict"
        GUARD_VERDICT="RUN NO-VERDICT (rc=$rrc with NO diagnostic — a failure with no reason is a lost result) — NOT SCORED"
    elif grep -q "EC-" "$errfile"; then
        # COBOL-85 has no exception conditions: a report naming one is another edition's report.
        GUARD_CLASS="regression"
        GUARD_VERDICT="DIFF — REGRESSION! (exited $rrc, but a COBOL-85 report names an EC- exception: $(guard_first_line "$errfile"))"
    elif grep -qE "I-O status ${class}[0-9]([^0-9]|\$)" "$errfile"; then
        GUARD_CLASS="match"
        GUARD_VERDICT="TERMINATES $ec (run exited $rrc on a ${class}x I-O status, as corpus.tsv declares)"
    else
        GUARD_CLASS="regression"
        GUARD_VERDICT="DIFF — REGRESSION! (exited $rrc, but not on a ${class}x I-O status, the COBOL-85 class of the declared $ec: $(guard_first_line "$errfile"))"
    fi
    return 0
}

# THE CHAIN-PREDECESSOR ARMS. A consumer's declared predecessors (corpus.tsv's chain-preds column) run
# ungraded in the consumer's directory before it, to leave the files it reads; NistRunner FAILS the consumer when one
# does not run to a normal end (`[chain p] run exit non-zero`, `[chain p] compile …`). A predecessor that did not
# finish — or never compiled — leaves a partial file or none, so the consumer's report is no observation of the
# compiler: its verdict is the PREDECESSOR's failure, named, under the same evidence rules as every other arm. In a
# full guard run the predecessor is also graded as its own population member, but a GUARD_TESTS subset that names only
# the consumer compiles the predecessor without grading it (guard_with_predecessors), so has nowhere else to see it fail. Both functions leave GUARD_CLASS EMPTY when the predecessor was fine, and
# set GUARD_CLASS/GUARD_VERDICT (the words the audit and guard-verify already classify) when the consumer must not be
# graded.
#   guard_predecessor_verdict PRED PRC ERRFILE RUN_TIMEOUT   — the predecessor's RUN
guard_predecessor_verdict() {
    local -
    set +e
    local pred="$1" prc="$2" errfile="$3" timeout_s="$4"
    GUARD_VERDICT=""; GUARD_CLASS=""; GUARD_ACTUAL=""
    if [ "$prc" -eq 0 ]; then
        return 0
    elif [ "$prc" -eq 124 ] || [ "$prc" -eq 137 ]; then
        GUARD_CLASS="no-verdict"
        GUARD_VERDICT="RUN NO-VERDICT (declared predecessor $pred timeout/kill after ${timeout_s}s, rc=$prc) — NOT SCORED"
    elif [ "$prc" -gt 128 ]; then
        GUARD_CLASS="no-verdict"
        GUARD_VERDICT="RUN NO-VERDICT (declared predecessor $pred killed by signal $((prc - 128))) — NOT SCORED"
    elif [ ! -s "$errfile" ]; then
        GUARD_CLASS="no-verdict"
        GUARD_VERDICT="RUN NO-VERDICT (declared predecessor $pred rc=$prc with NO diagnostic — a failure with no reason is a lost result) — NOT SCORED"
    else
        GUARD_CLASS="regression"
        GUARD_VERDICT="DIFF — REGRESSION! (declared predecessor $pred exited $prc: $(guard_first_line "$errfile"))"
    fi
    return 0
}

#   guard_predecessor_compile_verdict PRED CRC CLOG   — the predecessor has NO program (guard_compile_verdict's rules)
guard_predecessor_compile_verdict() {
    local -
    set +e
    local pred="$1" crc="$2" clog="$3" reason
    guard_compile_verdict "$pred" "$crc" "$clog"
    if [ "$GUARD_CLASS" = "regression" ]; then
        reason="${GUARD_VERDICT#COMPILE FAILED — REGRESSION! (}"
        GUARD_VERDICT="DIFF — REGRESSION! (declared predecessor $pred did not compile: ${reason%)})"
    else
        reason="${GUARD_VERDICT#COMPILE NO-VERDICT (}"
        GUARD_VERDICT="COMPILE NO-VERDICT (declared predecessor $pred: ${reason%) — NOT SCORED}) — NOT SCORED"
    fi
    return 0
}

# KEEP THE EVIDENCE on any non-MATCH. Attributing a red costs hours when
# the group's working directory has already been deleted by its own EXIT trap. Nothing is copied on a green run.
#   guard_preserve TEST VERDICT FILE...
guard_preserve() {
    local -
    set +e
    local test="$1" verdict="$2"; shift 2
    local dest="$GUARD_FORENSICS/$test" f
    mkdir -p "$dest" 2>/dev/null || return 0
    printf '%s\n' "$verdict" > "$dest/VERDICT.txt" 2>/dev/null
    for f in "$@"; do
        if [ -f "$f" ]; then cp -p "$f" "$dest/" 2>/dev/null; fi
    done
    echo "  ⚑ $test: evidence preserved in $dest" >&2
    return 0
}
