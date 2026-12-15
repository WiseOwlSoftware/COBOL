#!/usr/bin/env python3
# SELF-TEST-NEEDS: build — its --self-test asks vstest (`dotnet test --no-build --list-tests`) what the BUILT Conformance and Unit assemblies discover
"""filter_population.py — EVERY TERM of a vstest `--filter` must name a real test.

`test_leg_report.py` already refuses a leg that prints no `Passed!`/`Failed!` verdict line — the guard added
after the `--filter "~X|~Y"` lesson (a term without a property matches NOTHING and exits 0). That guard is
WHOLE-FILTER: it fires only when EVERY term is dead. One dead term OR'd among live ones still selects the
others, still prints a verdict line, and is never named. A gate that runs

    FullyQualifiedName~CorpusManifest|FullyQualifiedName~SpecTraceabilityInventory

against the Conformance assembly reports `Passed! … 1640` every time; the test with that name
is `SpecTraceabilityInventoryDriftTests`, which lives in Unit — the assembly that gate runs UNFILTERED. Anyone who
copies that filter forward believes the inventory drift test goes through the gate's filter. Nothing does.

A gate filter is a CLAIM about which tests ran, so the population assertion belongs per (term, assembly), not
per invocation: `feedback_verdict_evidence_invariant` ("a run must assert its population") and
`feedback_measure_the_selectors_complement` ("a selector is evidence about what it RETURNED, never about what
it dropped").

TWO OUTCOMES, because the two failures do different harm and a guard that cries wolf gets worked around:

  DEAD  the name matches nothing in ANY assembly the invocation runs — a typo or a renamed test. The subject
        the filter claims to cover was never tested by anything. ⛔ The gate does not run.
  INERT the name matches no test in the FILTERED assembly but does match in one the invocation runs WITHOUT
        the filter, so the term selected nothing and could not have. Those tests DID
        run, so the gate proceeds — but the term is named, and the caller stamps the verdict line, because
        the harm is a verdict line that read clean while a false claim travelled with it.

⛔ VSTEST OWNS ITS OWN FILTER LANGUAGE AND THIS SCRIPT DOES NOT RE-IMPLEMENT IT. Each term is handed back to
`dotnet test --list-tests --filter <term>` and vstest answers. Modelling the terms in Python against the
`--list-tests` output is measurably WRONG: those are DISPLAY names carrying theory arguments
(`…DayOfWeek_MondayIs1_SundayIs7(clock: "2026-06-08T09:00:00", expected: "1")`) while `FullyQualifiedName`
carries none — `--filter FullyQualifiedName~clock` selects 1 test in Conformance where the display names contain
"clock" dozens of times, so a substring model would have CLEARED a term vstest calls dead, which is the exact
false-green this guard exists to end. Discovery costs ~1.6 s per term against an already-built tree.

A NEGATED term (`!~X`, `!=X`) is probed through its POSITIVE form: asking vstest for `!~X` returns every test in
the assembly and would call a stale exclusion live, whereas the question that matters is whether the name X is
real at all.

Usage (the wave-local gate applies its filter to ONE assembly and runs the others unfiltered):

    python scripts/filter_population.py --filter "<expanded filter>" \
        --filtered tests/WiseOwl.Cobol.Tests.Conformance \
        --unfiltered tests/WiseOwl.Cobol.Tests.Unit --unfiltered tests/WiseOwl.Cobol.Tests.RepoDrift \
        --unfiltered tests/WiseOwl.Cobol.Tests.Characterization

⛔ `--allow-build` FOR A CALLER THAT HAS NOT BUILT YET. Discovery runs `--no-build` by default,
because the gate callers build the solution themselves and re-building per term would multiply the gate's cost.
A caller whose OWN `dotnet test` does the building — `scripts/gen-diagnostics-doc.ps1`
does — has nothing built at the moment the guard must run, and would get exit 2 on a clean tree (MEASURED, not
assumed: on a fresh worktree the default probe answers "could not discover tests … build the solution first").
`--allow-build` drops `--no-build` from the discovery, so the first probe builds exactly what the caller's own run
was about to build and the guard costs that caller nothing. It is a MODE, not a fallback: the guard never retries
a failed discovery with a build, because a caller that believes it built must hear that it did not.

  exit 0  every term is live in a filtered assembly — each term's count is printed, which IS the population
          evidence the run needs to assert
  exit 1  ⛔ DEAD FILTER TERM(S) — the caller must not run the gate
  exit 2  the discovery itself failed — an error, never a finding (a MISSING observation is not a negative one):
          a non-zero exit, no listing, a listing of no test, or a zero vstest did not answer `No test matches`,
          on the filtered side or the unfiltered one, each named with what vstest said
  exit 3  ⛔ INERT FILTER TERM(S) — the caller may run the gate and must stamp its verdict line

`--self-test` proves every arm FIRES before the guard is trusted (`feedback_prove_the_watchdog_fails`): the live
arm, the dead arm, the mixed `live|dead` filter that is the one-dead-term case (the shape the whole-filter guard passes),
the dead-negative arm, the INERT arm built from a name that really is Unit-only, and the exit-2 arm that must
not masquerade as a finding. Every name it uses is DERIVED from what the assemblies discover, so the self-test
cannot rot into asserting against a term that stopped existing. Its offline cases feed `check` vstest's failure
shapes through the one discovery seam (`Runner`), so each refusal is proven without a build. A discovery that
observed nothing (either derivation listing, or a case vstest answered against its own listing) is `SELF-TEST
CANNOT RUN`, exit 2, naming the project and vstest's answer: never DEAD, never "every class also exists".
"""

from __future__ import annotations

import argparse
import re
import subprocess
import sys
from collections.abc import Callable
from pathlib import Path
from typing import NamedTuple

# The listing's shape and the scrub rule are test_population.py's: ONE parser of a
# `--list-tests` output, and ONE statement of which environment variables may narrow a `dotnet test` run.
from test_population import LISTED_MARK as AVAILABLE, PopulationError, parse_listing, scrubbed_env
from standard_streams import ensure_utf8

# ⛔ The markers below are the ENGLISH strings vstest prints, so the probe pins the CLI's language rather than
# inheriting the machine's. Without this a non-English machine finds no marker, which this script reports as a
# failed DISCOVERY (exit 2) — fail-closed, but for a reason no one would guess. SCRUBBED, like every `dotnet
# test` caller: a stray `VSTestTestCaseFilter` or gate handshake in the environment would narrow the probe.
ENV = {**scrubbed_env(), "DOTNET_CLI_UI_LANGUAGE": "en"}

# A vstest filter term: <property><operator><value>. The operators are ordered so `!=`/`!~` win over `=`/`~`.
TERM_RE = re.compile(r"^(?P<prop>[A-Za-z_][A-Za-z0-9_.]*)(?P<op>!=|!~|=|~)(?P<val>.*)$", re.DOTALL)
# The negated operators, keyed to the positive form that asks "does this name exist at all?".
POSITIVE_OF = {"!~": "~", "!=": "="}
NO_MATCH = "No test matches the given testcase filter"
DEAD, INERT = "DEAD FILTER TERM", "INERT FILTER TERM"
RC_OK, RC_DEAD, RC_ERROR, RC_INERT = 0, 1, 2, 3


def split_terms(text: str) -> list[str]:
    """Split a vstest filter into its terms. `&` and `|` join terms and `()` groups them; a literal one of
    those is backslash-escaped (vstest's own escape), so an escaped operator never splits a value."""
    terms: list[str] = []
    buf: list[str] = []
    i = 0
    while i < len(text):
        c = text[i]
        if c == "\\" and i + 1 < len(text):
            buf.append(text[i:i + 2])
            i += 2
            continue
        if c in "&|":
            terms.append("".join(buf))
            buf = []
            i += 1
            continue
        buf.append(c)
        i += 1
    terms.append("".join(buf))
    return [t for t in (ungroup(t) for t in terms) if t]


def ungroup(term: str) -> str:
    r"""Strip the grouping parentheses vstest allows around a term — never an escaped `\(` / `\)`, which is a
    literal paren inside a value."""
    t = term.strip()
    while t.startswith("("):
        t = t[1:].strip()
    while t.endswith(")") and not t.endswith("\\)"):
        t = t[:-1].strip()
    return t


def positive_form(term: str) -> tuple[str, bool]:
    """The probe to run for `term`, and whether the term was NEGATED."""
    m = TERM_RE.match(term)
    if m is None:
        # Not a property term — a bare "~X" the caller failed to expand, or a syntax this grammar does not
        # cover. Probe it verbatim and let vstest have the last word rather than guessing.
        return term, False
    op = m.group("op")
    return m.group("prop") + POSITIVE_OF.get(op, op) + m.group("val"), op in POSITIVE_OF


def assembly_name(project: str) -> str:
    p = Path(project)
    return p.stem if p.suffix == ".csproj" else p.name


def discovery_cmd(project: str, allow_build: bool) -> list[str]:
    """THE discovery command line — one place, so the two callers cannot disagree about whether a probe builds."""
    return ["dotnet", "test", project, *([] if allow_build else ["--no-build"]), "--list-tests"]


#: How a discovery is run: the command line in, (exit code, stdout + stderr) out. The ONE seam the self-test's offline
#: cases replace, so the refusals below are proven against vstest's failure shapes without a build or a loaded host.
Runner = Callable[[list[str]], tuple[int, str]]


def run_vstest(cmd: list[str]) -> tuple[int, str]:
    proc = subprocess.run(cmd, capture_output=True, text=True, encoding="utf-8", errors="replace", env=ENV)
    return proc.returncode, (proc.stdout or "") + (proc.stderr or "")


def memoized(run: Runner) -> Runner:
    """`run`, answering a command it has already answered from the first answer. A discovery of the
    Conformance assembly lists its 30,000 tests (30 to 45 s at rest, minutes on a loaded gate host), and the self-test
    asks the same question again and again: 22 discoveries, 9 of them distinct. The answer to one command line does not
    change within a run, so each distinct command is asked once; what a case asserts is untouched."""
    answers: dict[tuple[str, ...], tuple[int, str]] = {}

    def ask(cmd: list[str]) -> tuple[int, str]:
        key = tuple(cmd)
        if key not in answers:
            answers[key] = run(cmd)
        return answers[key]
    return ask


def tail(out: str) -> str:
    """What vstest said, kept for the log: the last 1,500 characters of its output."""
    return out.strip()[-1500:]


class DiscoveryFailed(Exception):
    """A discovery that observed nothing: a non-zero exit, no listing, or a listing of no test. A
    MISSING observation, never a negative one: it names the project and keeps what vstest said."""

    def __init__(self, project: str, why: str, said: str):
        super().__init__(f"{project}: {why}" + (f"\n      vstest said: {said}" if said else ""))
        self.project = project


def discover(project: str, term: str | None, allow_build: bool = False,
             run: Runner = run_vstest) -> tuple[int, str]:
    """How many tests does `term` select in `project`? Returns (count, what vstest said). A count of -1 means the
    DISCOVERY failed and nothing at all was observed — never conflated with a term that selected zero.

    ⛔ A ZERO IS AN OBSERVATION ONLY WHEN VSTEST SAYS SO: at rest an unmatched filter exits 0 and
    prints both the listing mark and `No test matches the given testcase filter`. A non-zero exit (a testhost that
    died or timed out under load), a listing that parses to nothing without that sentence, or a listing that cannot
    be parsed is a failed discovery (-1). Every zero and every failure carries vstest's own output, so a DEAD
    verdict in a gate log shows what vstest answered."""
    cmd = discovery_cmd(project, allow_build)
    if term is not None:
        cmd += ["--filter", term]
    rc, out = run(cmd)
    if rc != 0:
        return -1, f"(exit {rc}) {tail(out)}"
    if AVAILABLE not in out:
        return -1, tail(out)
    try:
        n = sum(parse_listing(out, project).values())
    except PopulationError as e:
        return -1, f"{e} {tail(out)}"
    if n == 0 and NO_MATCH not in out:
        return -1, f"(a listing of no test that vstest did not answer `{NO_MATCH}`) {tail(out)}"
    return n, ("" if n else tail(out))


def listed_names(project: str, allow_build: bool = False, run: Runner = run_vstest) -> list[str]:
    """Every test `project` discovers, as printed — display names, theory arguments and all. Raises DiscoveryFailed
    when the discovery observed nothing: an empty list is never an answer, because no assembly this
    script is pointed at holds no test."""
    rc, out = run(discovery_cmd(project, allow_build))
    if rc != 0:
        raise DiscoveryFailed(project, f"the discovery exited {rc}", tail(out))
    try:
        names = list(parse_listing(out, project).elements())
    except PopulationError as e:
        raise DiscoveryFailed(project, str(e), tail(out)) from e
    if not names:
        raise DiscoveryFailed(project, "the discovery listed no test", tail(out))
    return names


class Verdict(NamedTuple):
    """`check`'s answer: its exit code, its report lines, and the terms it found DEAD (the self-test reads them)."""
    rc: int
    lines: list[str]
    dead: list[str]


def check(filter_text: str, filtered: list[str], unfiltered: list[str],
          allow_build: bool = False, run: Runner = run_vstest) -> Verdict:
    """The per-term population assertion."""
    lines: list[str] = []
    terms = split_terms(filter_text)
    if not terms:
        return Verdict(RC_ERROR, [f"FILTER POPULATION CHECK FAILED: {filter_text!r} has no terms"], [])
    how = ("the project failed to build" if allow_build
           else "build the solution first — this check runs --no-build, or pass --allow-build")

    def failed(project: str, said: str) -> Verdict:
        return Verdict(RC_ERROR, lines + [f"FILTER POPULATION CHECK FAILED: could not discover tests in {project} "
                                          f"({how})", said], [])

    dead: list[str] = []
    inert: list[str] = []
    for term in terms:
        probe, negated = positive_form(term)
        counts: dict[str, int] = {}
        answers: dict[str, str] = {}
        for project in filtered:
            n, said = discover(project, probe, allow_build, run)
            if n < 0:
                return failed(project, said)
            counts[assembly_name(project)] = n
            answers[assembly_name(project)] = said
        if sum(counts.values()) > 0:
            verb = "excludes" if negated else "selects"
            lines.append(f"  {term}  →  {verb} " + " · ".join(f"{n} in {a}" for a, n in counts.items()))
            continue

        # Nothing in the assemblies the filter steers. Does the name exist in one this invocation runs
        # WITHOUT the filter? That distinguishes a term that lost coverage from one that never had any.
        # ⛔ A failed discovery here is exit 2 like one on the filtered side: read as "not here",
        # it made a missing observation a DEAD verdict.
        elsewhere = []
        for project in unfiltered:
            n, said = discover(project, probe, allow_build, run)
            if n < 0:
                return failed(project, said)
            answers[assembly_name(project)] = said
            if n > 0:
                elsewhere.append((assembly_name(project), n))
        verb = "excludes no test" if negated else "selects no test"
        if elsewhere:
            inert.append(term)
            lines.append(f"⛔ {INERT}: {term} {verb} in {', '.join(counts)}")
            for name, n in elsewhere:
                lines.append(f"      the name matches {n} test(s) in {name}, which this invocation runs "
                             f"UNFILTERED — those tests ran, but not because of this term, and the filter's "
                             f"claim about them is false. Drop the term or filter that assembly too.")
        else:
            # A zero is a verdict about the NAME only in an assembly that lists tests at all: one that discovers
            # nothing makes every term "dead". One discovery, on this path alone.
            for project in filtered:
                try:
                    listed_names(project, allow_build, run)
                except DiscoveryFailed as e:
                    return Verdict(RC_ERROR, lines + [f"FILTER POPULATION CHECK FAILED: {e}"], [])
            dead.append(term)
            ran = ", ".join(list(counts) + [assembly_name(p) for p in unfiltered])
            lines.append(f"⛔ {DEAD}: {term} {verb} in {', '.join(counts)} — the name matches nothing in "
                         f"{ran}, so whatever it was meant to cover was never tested")
            lines.extend(f"      vstest's answer in {a}: {said}" for a, said in answers.items())

    if dead:
        lines.append(f"⛔ FILTER POPULATION: {len(dead)} of {len(terms)} term(s) DEAD — the gate does not run "
                     f"(kb/Work PB708)")
        return Verdict(RC_DEAD, lines, dead)
    if inert:
        lines.append(f"⛔ FILTER POPULATION: {len(inert)} of {len(terms)} term(s) INERT — the gate runs and its "
                     f"verdict line says so (kb/Work PB708)")
        return Verdict(RC_INERT, lines, [])
    lines.append(f"filter population: {len(terms)} term(s), all live in "
                 f"{', '.join(assembly_name(p) for p in filtered)}")
    return Verdict(RC_OK, lines, [])


def refusal(filter_text: str, project: str, run: Runner, allow_build: bool = False) -> str | None:
    """THE GUARD OF ONE FILTERED RUN: why `dotnet test <project> --filter <filter_text>` may not run (a term that names
    no test of the project, or a discovery that observed nothing), or None. The one call a settler's filtered command
    (scripts/settle.py) and a `pipeline run` case (scripts/pipeline/cli.py) are held to; `run` is the caller's discovery,
    started as the run itself will be."""
    verdict = check(filter_text, [project], [], allow_build=allow_build, run=run)
    if verdict.rc == RC_OK:
        return None
    return "its filter names no test it can run: " + " ".join(line.strip() for line in verdict.lines if line.strip())[:600]


def classes_of(project: str, allow_build: bool = False, run: Runner = run_vstest) -> list[str]:
    """The distinct test-class simple names `project` discovers, in discovery order. Raises DiscoveryFailed."""
    seen: list[str] = []
    for name in listed_names(project, allow_build, run):
        parts = name.split("(", 1)[0].split(".")
        if len(parts) >= 2 and parts[-2] not in seen:
            seen.append(parts[-2])
    return seen


def listing(*names: str, rc: int = 0, extra: str = "") -> tuple[int, str]:
    """A synthetic `--list-tests` answer for the offline cases."""
    return rc, "\n".join([AVAILABLE, *(f"    {n}" for n in names), extra]) + "\n"


def offline_cases() -> int:
    """THE REFUSALS, proven without a build: each shape of a discovery that observed nothing must be
    exit 2 naming the project, never DEAD, INERT or a derived "every class also exists". Returns the failures."""
    fq, live, gone = "FullyQualifiedName", "Ns.Live.Case", "ZzGone"
    no_match = f"{NO_MATCH} `{fq}~{gone}`."

    def runner(answers: dict[tuple[str, bool], tuple[int, str]]) -> Runner:
        """Answer by (project, filtered?) — the project is the command's third word."""
        return lambda cmd: answers[(cmd[2], "--filter" in cmd)]

    healthy = {("F", True): listing(extra=no_match), ("F", False): listing(live),
               ("U", True): listing(extra=no_match), ("U", False): listing(live)}
    cases: list[tuple[str, dict, int]] = [
        ("an empty listing of the unfiltered side is exit 2, not DEAD",
         {**healthy, ("U", True): listing()}, RC_ERROR),
        ("a listing that exits non-zero after its mark is exit 2, not DEAD",
         {**healthy, ("F", True): listing(rc=1, extra="Testhost process exited with error")}, RC_ERROR),
        ("a failed unfiltered discovery is exit 2, not DEAD",
         {**healthy, ("U", True): (1, "The active test run was aborted.")}, RC_ERROR),
        ("a dead term in an assembly that lists no test is exit 2, not DEAD",
         {**healthy, ("F", False): listing()}, RC_ERROR),
        ("vstest's own `no match` on a listing assembly is DEAD, its answer kept", healthy, RC_DEAD),
    ]
    failures = 0
    for label, answers, want in cases:
        v = check(f"{fq}~{gone}", ["F"], ["U"], run=runner(answers))
        ok = v.rc == want and (want != RC_ERROR or not v.dead) and \
            (want != RC_DEAD or any(NO_MATCH in line for line in v.lines))
        failures += 0 if ok else 1
        print(f"  {'PASS' if ok else '⛔ FAIL'}  offline: {label}: rc={v.rc} (want {want})")
        if not ok:
            print("\n".join(f"        {line}" for line in v.lines))
    for label, answers in (("an empty listing is refused, not judged", {("U", False): listing()}),
                           ("a failed listing is refused, not judged", {("U", False): (1, "timed out")})):
        try:
            got = classes_of("U", run=runner(answers))
            ok, said = False, f"answered {got}"
        except DiscoveryFailed as e:
            ok, said = e.project == "U", str(e).splitlines()[0]
        failures += 0 if ok else 1
        print(f"  {'PASS' if ok else '⛔ FAIL'}  offline: {label}: {said}")
    return failures


def self_test(filtered: str, unfiltered: str, allow_build: bool = False) -> int:
    """Prove every arm of the guard fires (or stays silent) against the real assemblies. Every name is DERIVED
    from what they discover, so no arm can rot into asserting against a term that stopped existing.

    ⛔ A MISSING OBSERVATION IS `SELF-TEST CANNOT RUN`, exit 2, never a finding: a derivation listing
    on either side that observed nothing, a case answered exit 2 that wanted a verdict, and a term DERIVED from the
    listing that vstest then answered `no match` (vstest contradicting its own listing, seen under host load) each
    name the project and vstest's answer. The guard's own logic is what the cases judge."""
    failures = offline_cases()
    run = memoized(run_vstest)   # one discovery per distinct command
    try:
        here = classes_of(filtered, allow_build, run)
        # The INERT arm needs a class that really is in the UNFILTERED assembly and really is not in the filtered
        # one — the inert shape, derived rather than hand-named.
        there = classes_of(unfiltered, allow_build, run)
    except DiscoveryFailed as e:
        print(f"⚠ SELF-TEST CANNOT RUN — {e}")
        return 1 if failures else RC_ERROR
    live, other = here[0], (here[1] if len(here) > 1 else here[0])
    ghost = "ZzNoSuchTest_PB708_SelfTest"
    fq = "FullyQualifiedName"
    elsewhere = next((c for c in there if c not in here), None)

    cases = [
        ("a live term is silent", f"{fq}~{live}", [filtered], [unfiltered], RC_OK, ""),
        ("a dead term is named", f"{fq}~{ghost}", [filtered], [unfiltered], RC_DEAD, DEAD),
        # ⛔ THE ONE-DEAD-TERM CASE: one dead term OR'd among live ones. The whole-filter NO-VERDICT-LINE guard passes
        # this filter — it selects the live term's tests and prints `Passed!`.
        ("a dead term OR'd among live ones is named", f"{fq}~{live}|{fq}~{ghost}",
         [filtered], [unfiltered], RC_DEAD, DEAD),
        ("a dead exclusion is named", f"{fq}~{live}&{fq}!~{ghost}", [filtered], [unfiltered], RC_DEAD, DEAD),
        ("a live exclusion is silent", f"{fq}~{live}|{fq}!~{other}", [filtered], [unfiltered], RC_OK, ""),
        ("a grouped live filter is silent", f"({fq}~{live}|{fq}~{other})", [filtered], [unfiltered], RC_OK, ""),
        # A failed discovery is an ERROR, never a finding: a missing observation is not a negative one.
        ("a discovery failure is exit 2, not a finding", f"{fq}~{live}",
         ["tests/WiseOwl.Cobol.Tests.NoSuchProject_PB708"], [], RC_ERROR, ""),
    ]
    if elsewhere:
        # ⛔ THE INERT CASE: a term whose tests live only in the assembly this invocation runs unfiltered.
        cases.insert(4, (f"a term only in {assembly_name(unfiltered)} is named INERT",
                         f"{fq}~{live}|{fq}~{elsewhere}", [filtered], [unfiltered], RC_INERT, INERT))

    cannot_run: list[str] = []
    for label, flt, filt, unf, want_rc, want_marker in cases:
        v = check(flt, filt, unf, allow_build, run)
        want_dead = [t for t in split_terms(flt) if ghost in t]
        if v.rc == RC_ERROR and want_rc != RC_ERROR:
            why = "a discovery observed nothing"
        elif set(v.dead) - set(want_dead):
            why = f"vstest answered no match for {', '.join(sorted(set(v.dead) - set(want_dead)))}, which its listing holds"
        else:
            why = ""
        if why:
            cannot_run.append(label)
            print(f"  ⚠ CANNOT RUN  {label}: {why}   [{flt}]")
            print("\n".join(f"        {line}" for line in v.lines))
            continue
        marker = next((m for m in (DEAD, INERT) if any(m in line for line in v.lines)), "")
        ok = v.rc == want_rc and marker == want_marker and sorted(v.dead) == sorted(want_dead)
        failures += 0 if ok else 1
        print(f"  {'PASS' if ok else '⛔ FAIL'}  {label}: rc={v.rc} (want {want_rc}), "
              f"names {marker or 'nothing'} (want {want_marker or 'nothing'})   [{flt}]")
        if not ok:
            print("\n".join(f"        {line}" for line in v.lines))
    if not elsewhere:
        # A finding only now: both listings observed classes, and every unfiltered one is in the filtered set.
        print(f"  ⚠ the INERT arm was SKIPPED — every one of the {len(there)} classes {assembly_name(unfiltered)} "
              f"lists also exists in {assembly_name(filtered)}, so PB691's shape could not be built")
        failures += 1
    if failures:
        print(f"⛔ {failures} SELF-TEST FAILURE(S) — {len(cases)} cases against {assembly_name(filtered)}")
        return 1
    if cannot_run:
        print(f"⚠ SELF-TEST CANNOT RUN — {len(cannot_run)} of {len(cases)} case(s) observed nothing (above); "
              f"no finding about the guard")
        return RC_ERROR
    print(f"ALL GREEN — {len(cases)} cases against {assembly_name(filtered)}")
    return 0


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--filter", help="the EXPANDED vstest filter (every term carries its property)")
    ap.add_argument("--filtered", action="append", default=[],
                    help="a test project the filter IS applied to (repeatable); a term must be live in one")
    ap.add_argument("--unfiltered", action="append", default=[],
                    help="a test project the invocation runs WITHOUT the filter (repeatable); a term live "
                         "only here is INERT, not dead")
    ap.add_argument("--self-test", action="store_true", help="prove every arm of the guard fires")
    ap.add_argument("--allow-build", action="store_true",
                    help="the discovery may BUILD (drop --no-build) — for a caller whose own `dotnet test` "
                         "does the building, so nothing is built yet when the guard must run (kb/Work PB751)")
    args = ap.parse_args()

    if args.self_test:
        return self_test(args.filtered[0] if args.filtered else "tests/WiseOwl.Cobol.Tests.Conformance",
                         args.unfiltered[0] if args.unfiltered else "tests/WiseOwl.Cobol.Tests.Unit",
                         args.allow_build)
    if not args.filter or not args.filtered:
        ap.error("--filter and at least one --filtered are required (or --self-test)")

    verdict = check(args.filter, args.filtered, args.unfiltered, args.allow_build)
    for line in verdict.lines:
        print(line)
    return verdict.rc


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
