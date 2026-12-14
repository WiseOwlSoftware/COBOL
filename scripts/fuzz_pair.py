#!/usr/bin/env python3
"""fuzz_pair.py — PAIR MODE of the differential fuzz (kb/Work PB6847, PB6838 plan r2 section 4.1 row W1-7): two back ends of the ONE
WiseOwl compiler judge each other, so the Cecil back end's agreement with the C# back end is measured on programs, with no
GnuCOBOL and no adjudication. It is a mode of scripts/differential_fuzz.py, reached by its flags:

    python scripts/differential_fuzz.py --pair wiseowl:csharp,wiseowl:cecil --model qwen3-coder:30b --count 40   # fresh programs
    python scripts/differential_fuzz.py --pair wiseowl:csharp,wiseowl:cecil --replay RUN... [--limit 500]       # stored programs
    python scripts/differential_fuzz.py --pair ... --replay RUN... --families Move,Display                       # (needs W1-2)

THE TWO SIDES. Both run through conformance-suite/adapters/wiseowl.json, each with `--backend NAME` added to the adapter's
compile and flag commands; side A is `we` and side B is `they` in every verdict class (differential_fuzz.classify), so a
class keeps its meaning with A as the reference: THEY_REJECT is "B refused a program A compiled", OUTPUT_DIFFERS "the two
outputs differ", and so on. Pair mode adds ONE class, THEY_CRASH (B's compiler or program crashed and A's did not), which the
GnuCOBOL differential has no use for. A program whose output differs between two RUNS OF SIDE A is UNDEFINED_RESULT (the
program's, not a lead: CURRENT-DATE, a random number), found by re-running A once on a difference. No display fold and no
undefined-results analysis: the two sides are one compiler, so every difference is a lead.

WHAT IS A LEAD. Every verdict in LEAD_CLASSES is a csharp/cecil disagreement to be read, except a THEY_REJECT whose error codes
are EVERY one a CIL code (CilRefusal, "CIL0001"): the back end names a program it does not compile YET, an admission gap counted
by its message under "B refused" and not a disagreement. A refusal that also carries a front-end code is a lead.

GENERATION is the local model's (Ollama) only: pair mode refuses --writer claude and --writer files, so it never spends the
Anthropic quota. REPLAY calls no model: it re-judges the programs stored under run directories (a `programs/*.cob`, never a
correction round's `.rN.cob`), one judgement per distinct program text (SHA-256 of the text with its line ends read as LF). A
text is left out as the model's failure only when EVERY stored copy of it was recorded BOTH_REJECT or NO_PROGRAM. A rerun over the
same --out judges what it does not hold, and judges again a program whose row there is a RUNNER_ERROR (the harness's failure).

--families F keeps a replayed program only when its emit tree uses family F, read through the compiler's hidden `--emit-tree`
option (PB6838 W1-2). F must be names of EmitFamily (src/WiseOwl.Cobol.Lowering/Tree/EmitFamily.cs, the vocabulary of the
dump); an empty or unknown name is refused. Until that option exists the flag refuses, naming W1-2: it never keeps everything
silently. A program whose tree the compiler cannot build is counted in the report, never dropped unseen.

A pair run's report is pair-report.md, written where the GnuCOBOL differential writes report.md (every REPORT_EVERY rows and at
the end); a pair run writes no report.md.
"""
from __future__ import annotations

import argparse
import dataclasses
import hashlib
import json
import random
import re
import shutil
import subprocess
import threading
import sys
import tempfile
import typing
from concurrent.futures import ThreadPoolExecutor, as_completed
from datetime import datetime
from pathlib import Path
from typing import Any, Callable

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import differential_fuzz as df  # noqa: E402  (when run through differential_fuzz.py this is the running module: main() registers it)
from differential_fuzz import Observation  # noqa: E402
from detached import open_shared_text  # noqa: E402  (THE one opener of a file several processes append to)

#: The back ends a pair may name: the spellings of `cobol --backend` (BackendNames, src/WiseOwl.Cobol.Compiler/Backend/CodeGenBackend.cs;
#: the self-test reads that file and fails when the two differ).
BACKENDS = ("auto", "csharp", "srm", "cecil")
COMPILER = "wiseowl"
BACKEND_NAMES_SOURCE = df.REPO / "src/WiseOwl.Cobol.Compiler/Backend/CodeGenBackend.cs"

#: B's compiler or program crashed and A's did not (the one class pair mode adds to differential_fuzz.classify's).
THEY_CRASH = "THEY_CRASH"
#: the classes that are a disagreement of the two sides (a lead), pair mode's reading of differential_fuzz.LEAD_CLASSES
LEADS = (*df.LEAD_CLASSES, THEY_CRASH)
#: One reason a back end gives for not compiling a program yet (src/WiseOwl.Cobol.Backend.Cil/Families/CilRefusal.cs): `error CIL0001:
#: the cecil back end does not compile the MOVE statement: a receiving operand ... yet; ...`. The reason is the text up to the second colon.
ERROR_CODE = re.compile(r"\berror ((?:COBOL|CBL|CIL)\d{4})\b")     # an error's code; a warning's is not a refusal's (COBOL1662 warns on both sides)
CIL_REASON = re.compile(r"error CIL\d{4}: (the \w+ back end does not compile [^:\n]*)")


def parse_pair(text: str) -> tuple[str, str]:
    """`wiseowl:csharp,wiseowl:cecil` as its two back end names; ValueError for anything else (two sides of one compiler, two
    different back ends)."""
    sides = [s.strip() for s in text.split(",")]
    if len(sides) != 2:
        raise ValueError(f"--pair names two sides, `wiseowl:A,wiseowl:B` (got {text!r})")
    names = []
    for side in sides:
        compiler, _, backend = side.partition(":")
        if compiler != COMPILER:
            raise ValueError(f"--pair side {side!r}: the only compiler is {COMPILER!r} (GnuCOBOL's differential is the default mode)")
        if backend not in BACKENDS:
            raise ValueError(f"--pair side {side!r}: the back end must be one of {', '.join(BACKENDS)}")
        names.append(backend)
    if names[0] == names[1]:
        raise ValueError(f"--pair needs two different back ends (got {names[0]} twice)")
    return names[0], names[1]


def side_run(backend: str, root: Path, work: Path, cobol_exe: str, keep: bool) -> df.suite_run.Run:
    """The WiseOwl adapter's Run with `--backend NAME` added to the commands that compile (adapters/wiseowl.json: compile, flag)."""
    run = df.load_compiler(COMPILER, root, work, {"cobol": cobol_exe}, keep)
    commands = dict(run.adapter.commands)
    for op in ("compile", "flag"):
        template = commands[op]
        assert template is not None, f"the {COMPILER} adapter has no {op} command"
        commands[op] = (*template, "--backend", backend)
    run.adapter = dataclasses.replace(run.adapter, commands=commands)
    return run


@dataclasses.dataclass(frozen=True)
class PairMode:
    """The judge Settings.pair holds (differential_fuzz.Settings.pair)."""
    a: str
    b: str

    def names(self) -> str:
        return f"{self.a},{self.b}"

    def load(self, out: Path, work: Path, s: df.Settings) -> tuple[df.suite_run.Run, df.suite_run.Run]:
        return (side_run(self.a, out, work / self.a, s.cobol_exe, s.keep), side_run(self.b, out, work / self.b, s.cobol_exe, s.keep))

    def judge(self, we: Observation, they: Observation, again: Callable[[], Observation]) -> str:
        """The class of one program from side A's observation `we` and side B's `they`; `again` observes A once more."""
        verdict = THEY_CRASH if they.crashed and not we.crashed else df.classify(we, they)
        if verdict in ("OUTPUT_DIFFERS", "EXIT_DIFFERS"):
            second = again()
            if second.compiled and second.ran and (second.output != we.output or second.run_rc != we.run_rc):
                return "UNDEFINED_RESULT"       # A disagrees with itself: nothing to hold against B
        return verdict

    @staticmethod
    def refusals(diagnostics: str) -> list[str]:
        """The distinct reasons B's diagnostics give for not compiling the program yet, with the parenthesised item name taken out
        so one reason is one entry however many items it names."""
        return sorted({re.sub(r"\s+yet\b.*$", "", re.sub(r"\s*\([^)]*\)", "", m.group(1))).strip() for m in CIL_REASON.finditer(diagnostics)})

    def annotate(self, row: dict[str, Any], they: Observation) -> None:
        """What a pair row records beyond a GnuCOBOL row: the pair, and about side B its codes, whether it crashed and the reasons
        it refused the program."""
        row["pair"] = self.names()
        row["they"].update(error_codes=sorted(set(ERROR_CODE.findall(they.diagnostics))), crashed=they.crashed,
                           refusals=self.refusals(they.diagnostics))

    def write_report(self, out: Path) -> Path:
        """The run's report, where Fuzz writes the GnuCOBOL differential's report.md: pair-report.md, and no report.md."""
        return write_pair_report(out, self, {})

    def repair_request(self, we: Observation, program: str) -> str:
        """The correction asked when both sides refuse a program: side A's first errors beside their source lines."""
        errors = df.with_source(df.error_lines(we.diagnostics, df.REPAIR_WISEOWL_LINES), program) or we.diagnostics.strip()[:600]
        return ("The compiler (free format, standard COBOL 2014) refused that program:\n\n" + errors
                + "\n\nFix every error with the smallest change: correct the quoted lines and keep the rest of the program as it is. "
                  "Use only standard COBOL 2014 (do not drop the clause under test). "
                  "Reply with the whole corrected program in one ```cobol fenced block.")


# ── the programs of a replay ─────────────────────────────────────────────────────────────────────────────────────────

#: a correction round's earlier program, `fz00007.r0.cob`: superseded by the program the row's verdict is about
ROUND_FILE = re.compile(r"\.r\d+\.cob$")
#: the recorded verdicts of a program the model wrote badly: both compilers refused it, or no program came back
MODEL_REFUSED = ("BOTH_REJECT", "NO_PROGRAM")


class Stored(typing.NamedTuple):
    """One distinct stored program."""
    digest: str         # SHA-256 of the text, line ends read as LF
    path: Path
    clause: str         # the row's clause when its run recorded one, else ""
    recorded: str       # the verdict its run recorded (the GnuCOBOL differential's), else ""


def text_digest(text: bytes) -> str:
    return hashlib.sha256(text.replace(b"\r\n", b"\n")).hexdigest()


def stored_programs(dirs: list[Path]) -> tuple[list[Stored], int]:
    """The distinct programs under the directories (a run directory, or a folder of them), in path order, and how many files were
    duplicates of an earlier one. Each run's own record (`results.jsonl`, wherever under a directory) supplies its programs'
    clause and recorded verdict; a `.cob` no record lists is still a program. A text stored more than once is represented by its
    first copy NOT recorded as the model's failure (MODEL_REFUSED), so it reads as refused only when every copy was: a text one
    night's compilers both refused and a later night's WiseOwl compiled is a program to judge."""
    seen: dict[str, Stored] = {}
    duplicates = 0
    for root in dirs:
        if not root.is_dir():
            raise SystemExit(f"--replay: {root} is not a directory")
        recorded: dict[str, tuple[str, str]] = {}
        for record in sorted(root.rglob("results.jsonl")):
            for line in record.read_text(encoding="utf-8").splitlines():
                if line.strip():
                    row = json.loads(line)
                    if row.get("source"):
                        recorded[(record.parent / row["source"]).as_posix()] = (row.get("clause", ""), row.get("verdict", ""))
        for path in sorted(root.rglob("*.cob")):
            relative = path.relative_to(root).parts
            if ROUND_FILE.search(path.name) or "work" in relative[:-1]:
                continue
            digest = text_digest(path.read_bytes())
            copy = Stored(digest, path, *recorded.get(path.as_posix(), ("", "")))
            if digest in seen:
                duplicates += 1
                if seen[digest].recorded in MODEL_REFUSED and copy.recorded not in MODEL_REFUSED:
                    seen[digest] = copy
                continue
            seen[digest] = copy
    return list(seen.values()), duplicates


def sample(programs: list[Stored], limit: int | None, seed: int) -> list[Stored]:
    """All of them, or a seeded sample of `limit` (the same seed picks the same programs from the same corpus)."""
    if limit is None or limit >= len(programs):
        return programs
    return sorted(random.Random(seed).sample(programs, limit), key=lambda p: p.digest)


# ── --families: the emit tree ────────────────────────────────────────────────────────────────────────────────────────

#: The line of `cobol --emit-tree`'s canonical dump (EmitTreeDump, PB6838 W1-2) that names a node's family: `family: NAME`.
#: W1-2 writes the dump; when its spelling differs, this is the one place to change and the self-test pins it.
FAMILY_LINE = re.compile(r"^\s*family\s*[:=]\s*([A-Za-z][\w.-]*)\s*$", re.MULTILINE)
TREE_PROBE = "IDENTIFICATION DIVISION.\nPROGRAM-ID. PROBE.\nPROCEDURE DIVISION.\n    STOP RUN.\n"
#: The families a dump can name: the members of EmitFamily, the dump's vocabulary (kb/Work PB6834)
FAMILIES_SOURCE = df.REPO / "src/WiseOwl.Cobol.Lowering/Tree/EmitFamily.cs"


def known_families(source: Path = FAMILIES_SOURCE) -> tuple[str, ...]:
    """The member names of `enum EmitFamily` in its source file; SystemExit when the enum cannot be read (never an empty list
    that would refuse every name, or accept any)."""
    body = re.search(r"\benum EmitFamily\b[^{]*\{(.*?)\n\}", source.read_text(encoding="utf-8"), re.DOTALL)
    # `None = 0` is no family (a node built outside every scope); every other member, with or without an explicit value, is one.
    names = tuple(n for n in re.findall(r"^\s*([A-Z]\w*)\s*(?:=\s*\d+)?\s*,?\s*$", re.sub(r"//.*", "", body.group(1)), re.MULTILINE)
                  if n != "None") if body else ()
    if not names:
        raise SystemExit(f"--families: no `enum EmitFamily` members read from {source}")
    return names


def parse_families(text: str, known: tuple[str, ...]) -> set[str]:
    """`Move,Display` as a set of family names; ValueError for an empty set or a name not in `known`."""
    wanted = {f.strip() for f in text.split(",") if f.strip()}
    if not wanted:
        raise ValueError(f"--families names no family (got {text!r})")
    unknown = sorted(wanted - set(known))
    if unknown:
        raise ValueError(f"--families: unknown famil{'y' if len(unknown) == 1 else 'ies'} {', '.join(unknown)} "
                         f"(the families are EmitFamily's: {', '.join(known)})")
    return wanted


def tree_dump(cobol: str, source: Path, run: Callable[..., Any] = subprocess.run) -> tuple[int, str]:
    """`cobol SOURCE --emit-tree`: its exit code and output (stdout then stderr)."""
    done = run([cobol, str(source), "--std", df.EDITION, "--source-format", df.SOURCE_FORMAT, "--emit-tree"],
               capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=df.HANG_GUARD)
    return done.returncode, done.stdout + "\n" + done.stderr


def require_emit_tree(cobol: str, run: Callable[..., Any] = subprocess.run) -> None:
    """Refuse, naming W1-2, when the compiler has no `--emit-tree`: a family filter over a tree that cannot be read must stop the
    run, never keep every program."""
    with tempfile.TemporaryDirectory() as d:
        probe = Path(d) / "probe.cob"
        probe.write_text(TREE_PROBE, encoding="utf-8", newline="\n")
        rc, text = tree_dump(cobol, probe, run)
    if "Unrecognized command or argument" in text and "--emit-tree" in text:
        raise SystemExit("--families needs `cobol --emit-tree`, the canonical emit-tree dump that kb/Work PB6838 package W1-2 adds; "
                         f"{cobol} does not have it yet, so no program can be filtered by family (nothing was run)")
    if not FAMILY_LINE.search(text):
        raise SystemExit(f"--families: `{cobol} --emit-tree` exited {rc} but its dump names no `family: NAME` line "
                         f"(fuzz_pair.FAMILY_LINE, the contract with PB6838 W1-2); nothing was run")


def tree_families(cobol: str, source: Path, run: Callable[..., Any] = subprocess.run) -> set[str] | None:
    """The families the program's emit tree uses; None when the compiler cannot build its tree (counted by the caller)."""
    rc, text = tree_dump(cobol, source, run)
    return {m.group(1) for m in FAMILY_LINE.finditer(text)} if rc == 0 else None


def by_families(programs: list[Stored], wanted: set[str], families: Callable[[Path], set[str] | None]) -> tuple[list[Stored], int, int]:
    """The programs whose tree uses a wanted family, how many had no tree, and how many used none of the wanted families."""
    kept: list[Stored] = []
    no_tree = unwanted = 0
    for p in programs:
        used = families(p.path)
        if used is None:
            no_tree += 1
        elif wanted & used:
            kept.append(p)
        else:
            unwanted += 1
    return kept, no_tree, unwanted


# ── the run ──────────────────────────────────────────────────────────────────────────────────────────────────────────

def is_admission_gap(row: dict[str, Any]) -> bool:
    """A THEY_REJECT that is the back end saying it does not compile this program YET, not a disagreement: every error code B gave
    is a CIL code (a warning's code is not an error's). A refusal that also carries a front-end code (COBOLnnnn, CBLnnnn) is a lead."""
    if row["verdict"] != "THEY_REJECT":
        return False        # a RUNNER_ERROR or NO_PROGRAM row has no `they`
    codes = row["they"].get("error_codes") or []
    return bool(codes) and all(c.startswith("CIL") for c in codes)


def observed(obs: Observation) -> dict[str, Any]:
    return {"compiled": obs.compiled, "codes": obs.codes, "run_rc": obs.run_rc, "crashed": obs.crashed, "hung": obs.hung,
            "first_error": df.first_error(obs.diagnostics) if obs.compiled is False or obs.crashed else "",
            "output": obs.output[:df.RECORDED_OUTPUT], "runner_error": obs.runner_error}


def replay_one(pair: PairMode, sides: tuple[df.suite_run.Run, df.suite_run.Run], program: Stored, name: str, source: str,
               keep: bool) -> dict[str, Any]:
    """One stored program, judged by both sides. A failure of the harness inside it is a RUNNER_ERROR row, never the run's end."""
    row: dict[str, Any] = {"id": name, "digest": program.digest, "origin": program.path.as_posix(), "clause": program.clause,
                           "source": source, "pair": pair.names()}
    entry = {"id": name, "source": source, "files": [], "source-format": df.SOURCE_FORMAT}
    try:
        we = df.observe_fresh(sides[0], entry, name)
        they = df.observe_fresh(sides[1], entry, name)
        verdict = pair.judge(we, they, lambda: df.observe_fresh(sides[0], entry, name))
        row.update(verdict=verdict, signature=f"{verdict}:{program.clause or '-'}", we=observed(we), they=observed(they))
        pair.annotate(row, they)
    except Exception as e:  # noqa: BLE001 — a failure of the harness itself is recorded, never a verdict
        row.update(verdict="RUNNER_ERROR", reason=f"harness: {e!r}")
    if not keep:
        for run in sides:
            shutil.rmtree(run.work / name, ignore_errors=True)
    return row


def render_pair_report(rows: list[dict[str, Any]], pair: PairMode, extra: dict[str, Any]) -> str:
    counts: dict[str, int] = {}
    for r in rows:
        counts[r["verdict"]] = counts.get(r["verdict"], 0) + 1
    gaps = [r for r in rows if is_admission_gap(r)]
    leads = [r for r in rows if r["verdict"] in LEADS and not is_admission_gap(r)]
    lines = [f"# Fuzz pair report: {pair.a} (A, reference) against {pair.b} (B)", "",
             " · ".join(f"{k}: {v}" for k, v in extra.items()) + (" · " if extra else "") + f"judged: {len(rows)}", "",
             "## Verdict counts", ""]
    lines += [f"- {k}: {counts[k]}" for k in sorted(counts, key=lambda k: (-counts[k], k))]
    lines += ["", f"## B refused a program it does not compile yet (admission gaps, not disagreements): {len(gaps)}",
              "", "Programs per reason (a program counts under each reason it was given):", ""]
    by_reason: dict[str, int] = {}
    for r in gaps:
        for reason in r["they"].get("refusals") or ["(no reason read)"]:
            by_reason[reason] = by_reason.get(reason, 0) + 1
    lines += [f"- {n} x {msg}" for msg, n in sorted(by_reason.items(), key=lambda kv: (-kv[1], kv[0]))[:30]]
    lines += ["", f"## Disagreements, each a lead: {len(leads)}", ""]
    for r in sorted(leads, key=lambda r: (r["verdict"], r["id"])):
        lines.append(f"- {r['id']} {r['verdict']} clause {r.get('clause') or '-'} · {r.get('origin') or r['source']}"
                     + (f" · B: {r['they']['first_error'][:120]}" if r["they"].get("first_error") else ""))
    return "\n".join(lines) + "\n"


def write_pair_report(out: Path, pair: PairMode, extra: dict[str, Any]) -> Path:
    results = out / "results.jsonl"
    rows = [json.loads(line) for line in results.read_text(encoding="utf-8").splitlines() if line.strip()] if results.exists() else []
    path = out / "pair-report.md"
    path.write_text(render_pair_report(rows, pair, extra), encoding="utf-8", newline="\n")
    return path


def judged(results: Path) -> set[str]:
    """The digests a run directory's results already judge. A RUNNER_ERROR row is the harness's failure, not a judgement: it is
    removed from the file, so the rerun judges that program again and the report counts its new row alone."""
    if not results.exists():
        return set()
    rows = [line for line in results.read_text(encoding="utf-8").splitlines() if line.strip()]
    kept = [line for line in rows if json.loads(line)["verdict"] != "RUNNER_ERROR"]
    if len(kept) != len(rows):
        results.write_text("".join(line + "\n" for line in kept), encoding="utf-8", newline="\n")
    return {json.loads(line)["digest"] for line in kept}


def replay(a: argparse.Namespace, ap: argparse.ArgumentParser, pair: PairMode, out: Path, wanted: set[str] | None = None) -> int:
    """Judge the stored programs under `a.replay`; `wanted`: the families a program's tree must use (main parsed --families)."""
    stored, duplicates = stored_programs([Path(d) for d in a.replay])
    # A program both compilers refused when it was written is the model's failure, not a program to run through two back ends.
    corpus = [p for p in stored if p.recorded not in MODEL_REFUSED]
    left_out = len(stored) - len(corpus)
    family_counts: dict[str, Any] = {}
    if wanted is not None:
        require_emit_tree(a.cobol)
        corpus, no_tree, unwanted = by_families(corpus, wanted, lambda path: tree_families(a.cobol, path))
        family_counts = {"families": ",".join(sorted(wanted)), "no emit tree, left out": no_tree, "no wanted family, left out": unwanted}
    chosen = sample(corpus, a.limit, a.seed)
    out.mkdir(parents=True, exist_ok=True)
    (out / "programs").mkdir(exist_ok=True)
    results = out / "results.jsonl"
    done = judged(results)
    sides = (side_run(pair.a, out, out / "work" / pair.a, str(Path(a.cobol).resolve()), a.keep),
             side_run(pair.b, out, out / "work" / pair.b, str(Path(a.cobol).resolve()), a.keep))
    todo = [p for p in chosen if p.digest not in done]
    print(f"replay {pair.names()}: {len(stored)} distinct programs in {len(stored) + duplicates} files ({left_out} "
          f"recorded as refused by both compilers left out{''.join(f', {k}: {v}' for k, v in family_counts.items())}), {len(chosen)} chosen, {len(done)} already judged, {len(todo)} to judge · jobs {a.jobs} · out {out}", flush=True)
    lock = threading.Lock()
    count = 0

    def work(p: Stored) -> dict[str, Any]:
        name = "p" + p.digest[:12]
        source = f"programs/{name}.cob"
        shutil.copyfile(p.path, out / source)
        return replay_one(pair, sides, p, name, source, a.keep)

    with ThreadPoolExecutor(max_workers=max(1, a.jobs)) as pool:
        for fut in as_completed([pool.submit(work, p) for p in todo]):
            row = fut.result()
            with lock, open_shared_text(results) as f:
                f.write(json.dumps(row, ensure_ascii=False) + "\n")
                count += 1
                print(f"[{count}/{len(todo)}] {row['id']} {row['verdict']}", flush=True)
    report = write_pair_report(out, pair, {"program files": len(stored) + duplicates, "distinct": len(stored),
                                                  "recorded as refused by both compilers, left out": left_out,
                                                  **family_counts, "sampled": len(chosen)})
    print(f"report: {report}")
    return 0


def main(a: argparse.Namespace, ap: argparse.ArgumentParser) -> int:
    """The `--pair` / `--replay` / `--families` / `--limit` flags of differential_fuzz.py, parsed into `a`."""
    if not a.pair:
        ap.error("--replay, --families and --limit are modes of --pair: give --pair wiseowl:csharp,wiseowl:cecil")
    try:
        pair = PairMode(*parse_pair(a.pair))
    except ValueError as e:
        ap.error(str(e))
    if a.writer != "ollama":
        ap.error("--pair generates with the local model only (--writer ollama), never the Anthropic quota")
    if a.bake_off or a.report:
        ap.error("--pair is not a bake-off or a report")
    if a.limit is not None and not a.replay:
        ap.error("--limit samples a --replay")
    if a.families is not None and not a.replay:
        ap.error("--families filters stored programs: give --replay (a generated program is judged whatever its tree)")
    wanted = None
    if a.families is not None:
        try:
            wanted = parse_families(a.families, known_families())
        except ValueError as e:
            ap.error(str(e))
    if not Path(a.cobol).exists():
        ap.error(f"compiler not found: {a.cobol} (build src/WiseOwl.Cobol.Cli first, or pass --cobol)")
    out = Path(a.out) if a.out else df.SUITE / "results" / f"pair-{datetime.now().strftime('%Y%m%d-%H%M%S')}"
    if a.replay:
        if a.model or a.count is not None or a.hours is not None:
            ap.error("--replay calls no model: no --model, --count or --hours")
        return replay(a, ap, pair, out, wanted)
    if not a.model:
        ap.error("--pair without --replay needs --model, the local model that writes the programs")
    if a.count is None and a.hours is None:
        ap.error("--count or --hours is required")
    s = df.Settings(model=a.model, out=out, jobs=a.jobs, count=a.count, hours=a.hours,
                    prefixes=tuple(p.strip() for p in a.clauses.split(",") if p.strip()), temperature=a.temperature,
                    cobol_exe=str(Path(a.cobol).resolve()), keep=a.keep, repairs=max(0, a.repairs), seed=a.seed, in_order=a.in_order,
                    writer="ollama", pair=pair)
    df.Fuzz(s).run()
    print(f"pair report: {out / 'pair-report.md'}")
    return 0
