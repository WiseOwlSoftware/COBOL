#!/usr/bin/env python3
"""carry_retired_registers.py — CARRY A MERGE'S EDITS OF A RETIRED SINGLE-FILE REGISTER INTO ITS PER-ENTRY FILES
(the finisher's CONFLICT stop, .claude/skills/workstream/templates/finisher-brief.md; DESIGN-conformance-suite.md section 8).

    python scripts/carry_retired_registers.py [--repo DIR]           # in a merge left in progress (`git merge <ref>`)
    python scripts/carry_retired_registers.py --split [--repo DIR]   # convert the single files a tree still holds
    python scripts/carry_retired_registers.py --self-test

WHY. Every register a landing edits is one file per entry, so two branches that add neighbouring entries add two files
and plain git merges them. A RETIRED register is a single file whose entries a directory of per-entry files holds
(REGISTERS, each read and written through the register's own reader and writer):

    conformance-suite/wiseowl/diagnostics.json             conformance-suite/wiseowl/diagnostics/<test id>.json
    conformance-suite/wiseowl/options.json                 conformance-suite/wiseowl/options/<test id>.json
    each held edition's traceability-inventory file        its store, tests/version-matrix/inventory*/<rule-id>.json
    conformance-suite/baselines/gnucobol.json              conformance-suite/baselines/gnucobol/<edition>/<test id>.json
    conformance-suite/measurements/gnucobol.json           conformance-suite/measurements/gnucobol/<edition>/<test id>.json
                                                           and its header, conformance-suite/measurements/gnucobol/record.json
    conformance-suite/wiseowl/status-reads/<edition>.json  conformance-suite/wiseowl/status-reads/<edition>/<test id>.json

A branch that edits the single file meets, at its merge of a tree that holds the directory, a MODIFY/DELETE conflict (git's
DU or UD): one side deleted the file and the other changed entries in it, which no merge driver sees. Resolving it is
mechanical, so this script does it, and it re-records nothing: it runs no test and no compiler, and every entry it writes is
an entry one side holds, as that side holds it.

THE RULE, for each register whose single file is unmerged with exactly one side still holding it (index stages 1 and 2,
or 1 and 3): BASE is stage 1 (the merge base's file), EDITED is the stage that still holds it, CURRENT is the per-entry
directory in the working tree (the deleting side's files, as git merged them). For every key whose entry differs between
BASE and EDITED: an entry EDITED adds is written as its file; one EDITED changes is written over its file, and one it removes
has its file removed, when CURRENT still equals BASE; CURRENT equal to EDITED needs nothing; anything else is a REAL conflict
(both sides changed that entry differently), reported with the editing side's entry and the file that holds the other
side's. Every key not in conflict is carried, the directory is staged and read back, and the counts are printed (added,
changed, removed, conflicts). A register with no key in conflict has its single file removed from the index and the tree.
One with a key in conflict keeps it unmerged, so the merge cannot be committed until the finisher resolves ONLY the files
named, `git add`s them and then `git rm`s the single file (the entries carried are already in the tree, so nothing the
editing side changed is lost). The refusal file's `$comment` header, and the `$comment` and `compiler` fields of the
baseline and the measurement, are no entries and are not carried. A single file both sides still hold is not this script's:
that is a content conflict.

--split converts a tree that holds a single file and no entry of its directory: the entries are written through the
register's writer and read back, the directory is staged and the single file removed, so a conversion is this script's
output and reproducible from the tree it started from.

CONDITION OF USE. A row of REGISTERS stays while a branch of origin or a worktree holds its single file (`git ls-tree -r
--name-only` of every origin branch, and `git ls-files` of every worktree, names it), and is deleted with its readers once
none does; the script goes with its last row.

EXIT: 0, nothing it carries is left unmerged (--split: every single file converted); 1, a key in conflict, a single file
unmerged in a shape it does not carry, a per-entry directory its reader refuses (a stray or unreadable file), or a
directory that does not read back as written, each named; 2, not inside a merge in which a retired register's single file
is unmerged (--split: a merge in progress, or no single file to convert).
"""
from __future__ import annotations

import argparse
import json
import pathlib
import subprocess
import sys
from typing import Any, Callable, NamedTuple

HERE = pathlib.Path(__file__).resolve().parent
REPO = HERE.parent
sys.path.insert(0, str(HERE / "spec"))
sys.path.insert(0, str(REPO / "conformance-suite" / "harness"))
import config  # noqa: E402  (the harness's one rule, reader and writer of a registry of one file per test)
import critical_status  # noqa: E402  (a status read's entry)
import inventory_schema  # noqa: E402  (each edition's store and the single file that holds it in the retired shape)
import inventory_store  # noqa: E402
import measurements  # noqa: E402  (a measurement's entry, header, reader and writer)
from standard_streams import ensure_utf8  # noqa: E402

NL = chr(10)
Entries = dict[str, Any]
#: The key of a measurement's header among its entries (its file is `<key>.json`, like every entry's).
HEADER_KEY = measurements.HEADER.removesuffix(".json")
#: The editions whose status reads the retired shape holds in one file each, `wiseowl/status-reads/<edition>.json`.
STATUS_EDITIONS = ("85", "2002", "2014", "2023")


def _sidecars_of(text: str) -> Entries:
    """A one-file-per-test registry's retired single file (`diagnostics.json`, `options.json`): key -> entry. The `$comment`
    header the refusals' file carries is no entry."""
    return {k: v for k, v in json.loads(text).items() if not k.startswith("$")}


def _read_sidecars(directory: pathlib.Path) -> Entries:
    entries, problems = config.load_sidecars(directory, directory.parent)
    if problems:
        raise SystemExit("carry: " + "; ".join(f"{where}: {why}" for where, why in problems))
    return entries


def _write_sidecars(directory: pathlib.Path, _before: Entries, after: Entries) -> None:
    config.write_sidecars(directory, after)


def _rows_of(edition: inventory_schema.Edition) -> Callable[[str], Entries]:
    """The reader of `edition`'s retired single file: its rows as the store records they are, a row's
    catalog copies and its state not the store's, and a row with no adjudication no record."""
    def rows_of(text: str) -> Entries:
        return {r["rule-id"]: rec for r in json.loads(text)
                if (rec := inventory_store.record_of(r, edition.adjudicated)) is not None}
    return rows_of


def _read_rows(directory: pathlib.Path) -> Entries:
    return inventory_store.read_store(directory)


def _write_rows(directory: pathlib.Path, _before: Entries, after: Entries) -> None:
    inventory_store.write_store(after.values(), directory)


def _baseline_of(text: str) -> Entries:
    """The retired `baselines/<compiler>.json`: `<edition>/<test id>` -> the test's file at that edition."""
    return {f"{e}/{t}": {"verdict": v} for e, tests in json.loads(text)["verdicts"].items() for t, v in tests.items()}


def _read_baseline(directory: pathlib.Path) -> Entries:
    verdicts, problems = config.load_baseline(directory.parent.parent, directory.name)
    if problems:
        raise SystemExit("carry: " + "; ".join(problems))
    return {f"{e}/{t}": {"verdict": v} for e, tests in (verdicts or {}).items() for t, v in tests.items()}


def _write_baseline(directory: pathlib.Path, _before: Entries, after: Entries) -> None:
    verdicts: dict[str, dict[str, str]] = {}
    for key, entry in after.items():
        edition, test = key.split("/", 1)
        verdicts.setdefault(edition, {})[test] = entry["verdict"]
    config.write_baseline(directory.parent.parent, directory.name, verdicts)


def _measured(version: str, editions: dict[str, Any]) -> Entries:
    """A measurement in `measurements.load`'s shape as entries: `<edition>/<test id>` -> the test's file, and HEADER_KEY ->
    the header."""
    out: Entries = {f"{e}/{t}": measurements.entry_of(v, body["failures"].get(t))
                    for e, body in editions.items() for t, v in body["verdicts"].items()}
    out[HEADER_KEY] = {"version": version, measurements.COMPLETE: sorted(
        (e for e, body in editions.items() if body.get(measurements.COMPLETE)), key=int)}
    return out


def _measurement_of(text: str) -> Entries:
    """The retired `measurements/<compiler>.json` as the entries of its directory."""
    doc = json.loads(text)
    return _measured(doc["version"], doc["editions"])


def _read_measurement(directory: pathlib.Path) -> Entries:
    raw, problems = measurements.load(directory.parent.parent, directory.name)
    if problems:
        raise SystemExit("carry: " + "; ".join(f"{where}: {why}" for where, why in problems))
    return _measured(raw["version"], raw["editions"]) if raw is not None else {}


def _write_measurement(directory: pathlib.Path, _before: Entries, after: Entries) -> None:
    header = after.get(HEADER_KEY) or {"version": "", measurements.COMPLETE: []}
    editions: dict[str, Any] = {}
    for key, entry in after.items():
        if key == HEADER_KEY:
            continue
        edition, test = key.split("/", 1)
        body = editions.setdefault(edition, {"verdicts": {}, "failures": {}})
        body["verdicts"][test] = entry["verdict"]
        if failure := {k: entry[k] for k in measurements.FAILURE_FIELDS if k in entry}:
            body["failures"][test] = failure
    for edition in header[measurements.COMPLETE]:
        if edition in editions:
            editions[edition][measurements.COMPLETE] = True
    measurements.write(directory.parent.parent, directory.name, header["version"], editions)


def _status_of(text: str) -> Entries:
    """The retired `wiseowl/status-reads/<edition>.json`: test id -> its file, which names the reading the record names."""
    doc = json.loads(text)
    return {t: critical_status.entry_of(e["inputs"], doc["reading"], e["verdict"], e.get("why", ""))
            for t, e in doc["tests"].items()}


class Register(NamedTuple):
    """A register that is one file per entry, and the single file that holds it in the retired shape: where each lives,
    how each is read and written, and the name of a key's file."""
    single: str                                              # the retired single file, repository-relative
    directory: str                                           # its per-entry directory, repository-relative
    entries_of: Callable[[str], Entries]                     # the single file's text -> key -> entry
    read: Callable[[pathlib.Path], Entries]                  # the directory -> key -> entry
    write: Callable[[pathlib.Path, Entries, Entries], None]  # (directory, before, after): make it hold `after`
    name_of: Callable[[str], str]                            # a key -> its file, relative to the directory


def _json_name(key: str) -> str:
    return f"{key}.json"


SUITE_DIR = "conformance-suite"
#: The conformance suite's three records of the tests each landing adds: a compiler's baseline and measurement, and the
#: status reads of each edition.
BASELINE = Register(f"{SUITE_DIR}/{config.BASELINES}/gnucobol.json", f"{SUITE_DIR}/{config.BASELINES}/gnucobol",
                    _baseline_of, _read_baseline, _write_baseline, _json_name)
MEASUREMENT = Register(f"{SUITE_DIR}/{measurements.DIRECTORY}/gnucobol.json",
                       f"{SUITE_DIR}/{measurements.DIRECTORY}/gnucobol",
                       _measurement_of, _read_measurement, _write_measurement, _json_name)
STATUS_READS = tuple(Register(f"{SUITE_DIR}/{critical_status.DIRECTORY.as_posix()}/{e}.json",
                              f"{SUITE_DIR}/{critical_status.DIRECTORY.as_posix()}/{e}",
                              _status_of, _read_sidecars, _write_sidecars, config.sidecar_name) for e in STATUS_EDITIONS)
REGISTERS = (
    Register(f"{SUITE_DIR}/wiseowl/diagnostics.json", f"{SUITE_DIR}/wiseowl/diagnostics",
             _sidecars_of, _read_sidecars, _write_sidecars, config.sidecar_name),
    Register(f"{SUITE_DIR}/wiseowl/options.json", f"{SUITE_DIR}/wiseowl/options",
             _sidecars_of, _read_sidecars, _write_sidecars, config.sidecar_name),
    *(Register(ed.legacy_file, ed.store, _rows_of(ed), _read_rows, _write_rows, inventory_store.row_name)
      for ed in inventory_schema.EDITIONS if ed.legacy_file),
    BASELINE, MEASUREMENT, *STATUS_READS,
)


def three_way(base: Entries, edited: Entries, current: Entries) -> tuple[Entries, list[tuple[str, str]], list[str]]:
    """(CURRENT with EDITED's changes since BASE carried in, the carried keys with how, the keys in conflict)."""
    out = dict(current)
    carried: list[tuple[str, str]] = []
    conflicts: list[str] = []
    for key in sorted(base.keys() | edited.keys()):
        was, now, here = base.get(key), edited.get(key), current.get(key)
        if was == now or here == now:
            continue
        if here != was:
            conflicts.append(key)
        elif now is None:
            del out[key]
            carried.append((key, "removed"))
        else:
            out[key] = now
            carried.append((key, "added" if was is None else "changed"))
    return out, carried, conflicts


def _git(repo: pathlib.Path, *args: str) -> subprocess.CompletedProcess:
    return subprocess.run(["git", *args], cwd=repo, capture_output=True, text=True, encoding="utf-8")


def _stages(repo: pathlib.Path, path: str) -> dict[int, str]:
    """The unmerged index stages of `path`: stage number -> blob id (empty when `path` is not unmerged)."""
    listing = subprocess.run(["git", "ls-files", "-u", "--", path], cwd=repo, capture_output=True, text=True,
                             encoding="utf-8", check=True).stdout
    return {int(meta.split()[2]): meta.split()[1] for meta, _ in (ln.split("\t", 1) for ln in listing.splitlines())}


def _blob(repo: pathlib.Path, blob: str) -> str:
    return subprocess.run(["git", "cat-file", "blob", blob], cwd=repo, capture_output=True, check=True).stdout.decode("utf-8")


def _counts(carried: list[tuple[str, str]], conflicts: list[str]) -> str:
    return ", ".join(f"{how} {sum(h == how for _, h in carried)}" for how in ("added", "changed", "removed")) + \
        f", conflicts {len(conflicts)}"


def _merging(repo: pathlib.Path) -> bool:
    return _git(repo, "rev-parse", "-q", "--verify", "MERGE_HEAD").returncode == 0


def carry(repo: pathlib.Path, out=print) -> int:
    """Carry every retired register's modify/delete in the merge in progress in `repo` (module doc); the exit code."""
    if not _merging(repo):
        out("carry: no merge in progress: run `git merge <ref>` first, and this in the merge it leaves")
        return 2
    unmerged = [(reg, stages) for reg in REGISTERS if (stages := _stages(repo, reg.single))]
    if not unmerged:
        out("carry: no retired register's single file is in conflict in this merge: nothing to carry")
        return 2
    worst = 0
    for reg, stages in unmerged:
        if set(stages) not in ({1, 2}, {1, 3}):
            out(f"carry: {reg.single} is unmerged with stages {sorted(stages)}, not a modify/delete: a content conflict")
            worst = 1
            continue
        directory = repo / reg.directory
        if not directory.is_dir():
            out(f"carry: {reg.single} is a modify/delete but the tree has no {reg.directory}/ to carry it into")
            worst = 1
            continue
        current = reg.read(directory)
        edited_side = "HEAD (ours)" if 2 in stages else "MERGE_HEAD (theirs)"
        edited = reg.entries_of(_blob(repo, stages[max(stages)]))
        after, carried, conflicts = three_way(reg.entries_of(_blob(repo, stages[1])), edited, current)
        reg.write(directory, current, after)                 # every entry that is not in conflict is carried, either way
        _git(repo, "add", "-A", "--", reg.directory)
        if reg.read(directory) != after:
            out(f"carry: {reg.directory}/ does not read back as written: its writer and reader disagree")
            worst = 1
            continue
        listing = "".join(f"{NL}  {how}: {reg.directory}/{reg.name_of(key)}" for key, how in carried)
        if conflicts:
            # The single file stays unmerged as the reminder: the finisher resolves ONLY the files named (each holds the
            # deleting side's entry; the editing side's is shown here and in `git show :{stage}:{single}`), then `git rm`s it.
            named = "".join(f"{NL}  conflict: {reg.directory}/{reg.name_of(key)}, and {edited_side} holds "
                            f"{json.dumps(edited.get(key), ensure_ascii=False)} in `git show :{max(stages)}:{reg.single}`"
                            for key in conflicts)
            out(f"carry: {reg.single} -> {reg.directory}/: {_counts(carried, conflicts)}; the entries in conflict are left "
                f"for you: resolve each file against both sides' intent, `git add` it, then `git rm {reg.single}`"
                + named + listing)
            worst = 1
            continue
        _git(repo, "rm", "-q", "--", reg.single)
        out(f"carry: {reg.single} -> {reg.directory}/: {_counts(carried, conflicts)}; {edited_side}'s changes carried, the "
            f"single file takes its deletion" + listing)
    return worst


def split(repo: pathlib.Path, out=print) -> int:
    """Convert every retired register's single file the tree at `repo` holds into its directory (module doc); the exit
    code."""
    if _merging(repo):
        out("split: a merge is in progress: a single file in a merge is carried (run this script without --split)")
        return 2
    held = [reg for reg in REGISTERS if _git(repo, "ls-files", "--error-unmatch", "--", reg.single).returncode == 0]
    if not held:
        out("split: the tree holds no retired register's single file: nothing to convert")
        return 2
    worst = 0
    for reg in held:
        directory = repo / reg.directory
        if reg.read(directory):
            out(f"split: {reg.directory}/ already holds entries: {reg.single} is a merge's to carry, not a split's")
            worst = 1
            continue
        entries = reg.entries_of((repo / reg.single).read_text(encoding="utf-8"))
        reg.write(directory, {}, entries)
        if reg.read(directory) != entries:
            out(f"split: {reg.directory}/ does not read back as written: its writer and reader disagree")
            worst = 1
            continue
        _git(repo, "add", "-A", "--", reg.directory)
        _git(repo, "rm", "-q", "--", reg.single)
        out(f"split: {reg.single} -> {reg.directory}/: {len(entries)} entr{'y' if len(entries) == 1 else 'ies'} written "
            f"and read back equal; the single file removed")
    return worst


# ── self-test ─────────────────────────────────────────────────────────────────────────────────────────────────────
#: THE INCIDENT'S KEY PAIRS (the replay): two recorded merges of 1985 slices met a content conflict in all three records,
#: because in each record one side's added tests end where the other side's begin, with no recorded test between them. The
#: ids are the incident's, each slice's prefix made neutral and the order kept; `reads` are the status reads' pairs.
SELFTEST_INCIDENT = (
    {"ours": ["s30_unstring_forms_85"], "theirs": ["s34_code_and_control_clauses_85"],
     "ours reads": ["s29-redefines-file-and-communication-sections-85"],
     "theirs reads": ["s34_code_and_control_clauses_85"]},
    {"ours": ["s30_unstring_forms_85", "s34_code_and_control_clauses_85"],
     "theirs": ["s33_call_forms_85", "s33_sort_sd_forms_85"],
     "ours reads": ["s29-redefines-file-and-communication-sections-85", "s34_code_and_control_clauses_85"],
     "theirs reads": ["s33_exit_program_forms_85", "s33_sort_sd_forms_85"]},
)
SELFTEST_RECORDS = (BASELINE, MEASUREMENT, STATUS_READS[0])


def _selftest_records(baseline: dict[str, dict[str, str]], measured: dict[str, Any], reads: dict[str, Any]) -> dict[str, str]:
    """The three records in the retired shape, as their writers spell them: one line per entry."""
    return {BASELINE.single: json.dumps({"$comment": ["planted"], "compiler": "gnucobol", "verdicts": baseline},
                                        indent=2) + NL,
            MEASUREMENT.single: json.dumps({"$comment": ["planted"], "compiler": "gnucobol",
                                            "version": "cobc (GnuCOBOL) 3.2.0", "editions": measured}, indent=2) + NL,
            STATUS_READS[0].single: json.dumps({"reading": "r1", "tests": reads}, indent=1) + NL}


def _selftest_write(repo_path: pathlib.Path, records: tuple[dict, dict, dict]) -> None:
    """The three records written one file per test, through each register's own writer."""
    texts = _selftest_records(*records)
    for reg in SELFTEST_RECORDS:
        directory = repo_path / reg.directory
        reg.write(directory, reg.read(directory), reg.entries_of(texts[reg.single]))


def _selftest_with(base: tuple[dict, dict, dict], tests: list[str], reads: list[str], verdict: str = "PASS",
                   drop: tuple[str, ...] = ()) -> tuple[dict, dict, dict]:
    """`base`'s three records with `tests` recorded at 85 (each a FAIL with its bucket when `verdict` is FAIL) and `reads`
    read, and the tests of `drop` removed from all three."""
    baseline, measured, status = json.loads(json.dumps(base))
    for t in tests:
        baseline["85"][t] = verdict
        measured["85"]["verdicts"][t] = verdict
        if verdict == "FAIL":
            measured["85"]["failures"][t] = {"bucket": f"output: {t}", "cause": measurements.UNCLASSIFIED}
    for t in reads:
        status[t] = {"inputs": f"i-{t}", "verdict": critical_status.USE_ENDS_RUN}
    for t in drop:
        baseline["85"].pop(t, None)
        measured["85"]["verdicts"].pop(t, None)
        measured["85"]["failures"].pop(t, None)
        status.pop(t, None)
    for body in measured.values():
        body["verdicts"] = dict(sorted(body["verdicts"].items()))
        body["failures"] = dict(sorted(body["failures"].items()))
    return ({e: dict(sorted(v.items())) for e, v in baseline.items()}, measured, dict(sorted(status.items())))


def _selftest_read_back(repo_path: pathlib.Path) -> tuple[dict, dict, dict]:
    """The three records of the per-test shape, read back through the harness's readers into the retired documents'
    structure: the baseline's verdicts, the measurement's editions and the status reads' tests."""
    suite = repo_path / SUITE_DIR
    verdicts, problems = config.load_baseline(suite, "gnucobol")
    raw, more = measurements.load(suite, "gnucobol")
    records, rest = config.load_editions(suite / critical_status.DIRECTORY, suite)
    status = (records or {}).get("85", {})
    readings = {e["reading"] for e in status.values()}
    if problems or more or rest or not readings <= {"r1"}:
        return ({"problems": problems, "measurement": more, "status reads": rest, "readings": sorted(readings)}, {}, {})
    return (verdicts or {}, (raw or {}).get("editions", {}),
            {t: {k: v for k, v in e.items() if k != "reading"} for t, e in status.items()})


def _selftest_records_cases(check: Callable[[bool, str], None]) -> None:
    """A branch that still writes the three records' single files merges a main that holds them one file per test, and
    the resolver carries what the branch did, entry by entry, by value."""
    from scratch_repo import ScratchRepo, scratch_dir  # noqa: PLC0415  (scripts/: the one scratch fixture)
    base = ({"85": {"t10_add_forms_85": "PASS", "t20_move_forms_85": "FAIL", "t90_write_forms_85": "PASS"},
             "2002": {"t10_add_forms_85": "PASS"}},
            {"85": {"verdicts": {"t10_add_forms_85": "PASS", "t20_move_forms_85": "FAIL", "t90_write_forms_85": "PASS"},
                    "failures": {"t20_move_forms_85": {"bucket": "output: VI.6", "cause": measurements.UNCLASSIFIED}},
                    "complete": True},
             "2002": {"verdicts": {"t10_add_forms_85": "PASS"}, "failures": {}}},
            {"t10_add_forms_85": {"inputs": "i-t10", "verdict": "none"},
             "t20_move_forms_85": {"inputs": "i-t20", "verdict": "use-ends-run"},
             "t90_write_forms_85": {"inputs": "i-t90", "verdict": "none"}})
    repo = ScratchRepo.init(scratch_dir("carry-records-") / "repo")
    repo.commit("the records, one file each", _selftest_records(*base))
    said: list[str] = []
    check(split(repo.path, said.append) == 0 and len(said) == 3, f"--split converts the three records ({said})")
    check(not any((repo.path / reg.single).exists() for reg in SELFTEST_RECORDS),
          "--split removes the single files")
    check(_selftest_read_back(repo.path) == base, "--split is content-equal: the files read back into the documents' "
                                                  "verdicts, failures and status reads, every one by value")
    check(json.loads((repo.path / MEASUREMENT.directory / "85" / "t20_move_forms_85.json").read_text("utf-8"))
          == {"verdict": "FAIL", "bucket": "output: VI.6", "cause": measurements.UNCLASSIFIED},
          "a measured failure is one file: its verdict, bucket and cause")
    # main: the split, then a test of its own, and t90 re-recorded.
    main_t90 = {"verdict": "FAIL", "bucket": "output: VIII.4", "cause": measurements.UNCLASSIFIED}
    repo.commit("main: the records split, a test of its own, t90 re-recorded", {
        f"{BASELINE.directory}/85/m50_read_forms_85.json": json.dumps({"verdict": "PASS"}) + NL,
        f"{MEASUREMENT.directory}/85/m50_read_forms_85.json": json.dumps({"verdict": "PASS"}) + NL,
        f"{STATUS_READS[0].directory}/m50_read_forms_85.json": json.dumps(critical_status.entry_of("i-m50", "r1", "none")) + NL,
        f"{BASELINE.directory}/85/t90_write_forms_85.json": json.dumps({"verdict": "FAIL"}) + NL,
        f"{MEASUREMENT.directory}/85/t90_write_forms_85.json": json.dumps(main_t90) + NL,
        f"{STATUS_READS[0].directory}/t90_write_forms_85.json":
            json.dumps(critical_status.entry_of("i-t90", "r1", critical_status.RESUME)) + NL})
    main_head = repo.git("rev-parse", "HEAD").strip()
    main_records = _selftest_read_back(repo.path)
    first = repo.git("rev-list", "--max-parents=0", "HEAD").strip()

    def branch(name: str, records: tuple[dict, dict, dict], edited: int = 3) -> list[str]:
        """A branch from the base that writes `records` in the retired shape, merging main: what the resolver says.
        `edited`: how many of the three single files `records` changes, each a modify/delete conflict of the merge."""
        repo.git("checkout", "-q", "-b", name, first)
        repo.commit(f"{name}: the single files edited", _selftest_records(*records))
        started = repo.run("merge", "--no-ff", "--no-commit", main_head)
        check(started.returncode != 0 and started.stdout.count("CONFLICT (modify/delete)") == edited,
              f"{name}: the merge is a modify/delete conflict in each of the {edited} records it edited "
              f"({started.stdout.strip()[:200]})")
        out: list[str] = []
        out.append(str(carry(repo.path, out.append)))
        return out

    # (a) A branch that ADDS a test to each record.
    added = _selftest_with(base, ["b30_inspect_forms_85"], ["b30_inspect_forms_85"], verdict="FAIL")
    said = branch("adds", added)
    check(said[-1] == "0" and all("added 1, changed 0, removed 0, conflicts 0" in s for s in said[:3]),
          f"(a) the resolver carries each added entry and says so in its counts ({said})")
    check(not repo.git("ls-files", "-u").strip()
          and not any((repo.path / r.single).exists() for r in SELFTEST_RECORDS),
          "(a) nothing is left unmerged, and the old files are gone from the index and the tree")
    check(json.loads((repo.path / MEASUREMENT.directory / "85" / "b30_inspect_forms_85.json").read_text("utf-8"))
          == {"verdict": "FAIL", "bucket": "output: b30_inspect_forms_85", "cause": measurements.UNCLASSIFIED}
          and json.loads((repo.path / STATUS_READS[0].directory / "b30_inspect_forms_85.json").read_text("utf-8"))
          == critical_status.entry_of("i-b30_inspect_forms_85", "r1", critical_status.USE_ENDS_RUN),
          "(a) each added entry is its own file holding the branch's exact entry")
    union = tuple(json.loads(json.dumps(main_records)))     # the read-back is a tuple, and JSON gives back a list
    union[0]["85"]["b30_inspect_forms_85"] = "FAIL"
    union[1]["85"]["verdicts"] = dict(sorted({**union[1]["85"]["verdicts"], "b30_inspect_forms_85": "FAIL"}.items()))
    union[1]["85"]["failures"] = dict(sorted({**union[1]["85"]["failures"], "b30_inspect_forms_85": {
        "bucket": "output: b30_inspect_forms_85", "cause": measurements.UNCLASSIFIED}}.items()))
    union[2]["b30_inspect_forms_85"] = {"inputs": "i-b30_inspect_forms_85", "verdict": critical_status.USE_ENDS_RUN}
    check(_selftest_read_back(repo.path) == union, "(a) the merged records are the union, by value: main's own test and "
                                                   "re-record, the branch's test, and every base entry")
    repo.git("commit", "-q", "--no-edit")
    # (a) A branch that added a test to ONE record alone (a status read): that record is the merge's only conflict, and
    # the other two single files take main's deletion in the merge itself.
    one = json.loads(json.dumps(base))
    one[2]["b50_open_forms_85"] = {"inputs": "i-b50", "verdict": critical_status.USE_ENDS_RUN}
    said = branch("one-record", tuple(one), edited=1)
    check(said[-1] == "0" and len(said) == 2 and said[0].startswith(f"carry: {STATUS_READS[0].single} -> ")
          and "added 1, changed 0, removed 0, conflicts 0" in said[0],
          f"(a) a branch that touched one record alone: that record is carried, and only it ({said})")
    check(not repo.git("ls-files", "-u").strip()
          and not any((repo.path / r.single).exists() for r in SELFTEST_RECORDS),
          "(a) one record alone: nothing is left unmerged, and no single file stays")
    got = _selftest_read_back(repo.path)
    check(got[:2] == main_records[:2] and got[2] == {**main_records[2], "b50_open_forms_85": one[2]["b50_open_forms_85"]},
          "(a) one record alone: the status reads gain the branch's entry, and the other two records are main's")
    repo.git("commit", "-q", "--no-edit")
    # (b) A branch that CHANGES an entry main left as it was.
    changed = json.loads(json.dumps(base))
    changed[0]["85"]["t20_move_forms_85"] = "PASS"
    changed[1]["85"]["verdicts"]["t20_move_forms_85"] = "PASS"
    del changed[1]["85"]["failures"]["t20_move_forms_85"]
    changed[2]["t20_move_forms_85"] = {"inputs": "i-t20-new", "verdict": "none"}
    said = branch("changes", tuple(changed))
    check(said[-1] == "0" and all("added 0, changed 1, removed 0, conflicts 0" in s for s in said[:3]),
          f"(b) the resolver carries each changed entry ({said})")
    got = _selftest_read_back(repo.path)
    check(got[0]["85"]["t20_move_forms_85"] == "PASS" and got[1]["85"]["verdicts"]["t20_move_forms_85"] == "PASS"
          and "t20_move_forms_85" not in got[1]["85"]["failures"]
          and got[2]["t20_move_forms_85"] == {"inputs": "i-t20-new", "verdict": "none"}
          and got[0]["85"]["t90_write_forms_85"] == "FAIL",
          "(b) the changed entry's file holds the branch's value, and main's re-record of another stands")
    repo.git("commit", "-q", "--no-edit")
    # (c) A branch that REMOVES an entry.
    said = branch("removes", _selftest_with(base, [], [], drop=("t10_add_forms_85",)))
    check(said[-1] == "0" and all("added 0, changed 0, removed 1, conflicts 0" in s for s in said[:3]),
          f"(c) the resolver carries each removal ({said})")
    got = _selftest_read_back(repo.path)
    check("t10_add_forms_85" not in got[0]["85"] and "t10_add_forms_85" not in got[1]["85"]["verdicts"]
          and "t10_add_forms_85" not in got[2] and got[0]["2002"] == {"t10_add_forms_85": "PASS"},
          "(c) the removed entry's file is gone at 85, and the same test's 2002 entry stays")
    repo.git("commit", "-q", "--no-edit")
    # (d) The same test changed on both sides: reported, nothing written over.
    both = _selftest_with(base, ["b40_string_forms_85"], [], verdict="FAIL")
    both[0]["85"]["t90_write_forms_85"] = "NO VERDICT"
    both[1]["85"]["verdicts"]["t90_write_forms_85"] = "NO VERDICT"
    both[1]["85"]["failures"]["t90_write_forms_85"] = {"bucket": "hang: the program exceeded the hang guard",
                                                       "cause": measurements.UNCLASSIFIED}
    both[2]["t90_write_forms_85"] = {"inputs": "i-t90-branch", "verdict": critical_status.USE_ENDS_RUN}
    said = branch("both", both)
    t90 = f"{MEASUREMENT.directory}/85/t90_write_forms_85.json"
    check(said[-1] == "1" and all("conflicts 1" in s for s in said[:3]) and any(
          f"conflict: {t90}, and HEAD (ours) holds" in s and '"bucket": "hang: the program exceeded the hang guard"' in s
          for s in said), f"(d) a test both sides changed is reported with the branch's entry and main's file ({said})")
    check(json.loads((repo.path / t90).read_text("utf-8")) == main_t90, "(d) main's file is not written over")
    check(all(r.single in repo.git("ls-files", "-u") for r in SELFTEST_RECORDS),
          "(d) each single file stays unmerged, so the merge cannot be committed until the finisher resolves")
    check(json.loads((repo.path / BASELINE.directory / "85" / "b40_string_forms_85.json").read_text("utf-8"))
          == {"verdict": "FAIL"}, "(d) the branch's other added entry is carried all the same")
    repo.run("merge", "--abort")
    said = []
    check(carry(repo.path, said.append) == 2 and len(said) == 1 and "no merge" in said[0],
          f"outside a merge it refuses, in one line ({said})")
    repo.git("checkout", "-q", "-b", "plain", main_head)
    repo.commit("a branch of main's shape", {"README.md": "x" + NL})
    repo.git("checkout", "-q", "-b", "other", main_head)
    repo.commit("another", {"README.md": "y" + NL})
    repo.run("merge", "--no-ff", "--no-commit", "plain")
    said = []
    check(carry(repo.path, said.append) == 2 and len(said) == 1 and "no retired register" in said[0],
          f"in a merge where no retired register's single file conflicts it refuses, in one line ({said})")
    repo.run("merge", "--abort")


def _selftest_replay(check: Callable[[bool, str], None]) -> None:
    """THE REPLAY: the incident's two merges, on the base (the records one file each) and after (one file per test)."""
    from scratch_repo import ScratchRepo, scratch_dir  # noqa: PLC0415  (scripts/: the one scratch fixture)
    base = ({"85": {"s10_add_forms_85": "PASS", "s90_write_forms_85": "PASS"}},
            {"85": {"verdicts": {"s10_add_forms_85": "PASS", "s90_write_forms_85": "PASS"}, "failures": {}}},
            {"s10_add_forms_85": {"inputs": "i-s10", "verdict": "none"},
             "s90_write_forms_85": {"inputs": "i-s90", "verdict": "none"}})
    for n, pairs in enumerate(SELFTEST_INCIDENT, 1):
        ours = _selftest_with(base, pairs["ours"], pairs["ours reads"])
        theirs = _selftest_with(base, pairs["theirs"], pairs["theirs reads"])
        union = _selftest_with(base, pairs["ours"] + pairs["theirs"], pairs["ours reads"] + pairs["theirs reads"])
        for shape in ("one file each", "one file per test"):
            repo = ScratchRepo.init(scratch_dir(f"carry-replay-{n}-") / "repo")
            repo.commit("base", _selftest_records(*base))
            if shape == "one file per test":
                split(repo.path, lambda _: None)
                repo.commit("the records split")
            first = repo.git("rev-parse", "HEAD").strip()
            for side, records in (("ours", ours), ("theirs", theirs)):
                repo.git("checkout", "-q", "-b", side, first)
                if shape == "one file per test":
                    _selftest_write(repo.path, records)
                    repo.commit(f"{side}: its tests recorded")
                else:
                    repo.commit(f"{side}: its tests recorded", _selftest_records(*records))
            repo.git("checkout", "-q", "ours")
            merged = repo.run("merge", "--no-ff", "-m", "the recorded merge", "theirs")
            conflicted = sorted(repo.git("diff", "--name-only", "--diff-filter=U").split())
            if shape == "one file each":
                check(merged.returncode != 0 and conflicted == sorted(
                    r.single for r in SELFTEST_RECORDS),
                      f"replay {n} on the base: plain git merge conflicts in each of the three records ({conflicted})")
                repo.run("merge", "--abort")
            else:
                check(merged.returncode == 0 and not conflicted and _selftest_read_back(repo.path) == union,
                      f"replay {n} after: plain git merge is clean, and the records hold both sides' entries by value "
                      f"({conflicted}; {merged.stdout.strip()[:200]})")
        # Both sides changing one test's entry is still a conflict, on that test's file alone.
        repo = ScratchRepo.init(scratch_dir(f"carry-replay-{n}-same-") / "repo")
        repo.commit("base", _selftest_records(*base))
        split(repo.path, lambda _: None)
        repo.commit("the records split")
        first = repo.git("rev-parse", "HEAD").strip()
        for side, verdict in (("ours", "FAIL"), ("theirs", "NO VERDICT")):
            repo.git("checkout", "-q", "-b", side, first)
            repo.commit(f"{side}: s90 re-recorded", {f"{BASELINE.directory}/85/s90_write_forms_85.json":
                                                     json.dumps({"verdict": verdict}) + NL})
        repo.git("checkout", "-q", "ours")
        merged = repo.run("merge", "--no-ff", "-m", "the same test on both sides", "theirs")
        conflicted = repo.git("diff", "--name-only", "--diff-filter=U").split()
        check(merged.returncode != 0 and conflicted == [f"{BASELINE.directory}/85/s90_write_forms_85.json"],
              f"replay {n}: one test's entry changed on both sides is a conflict on its file alone ({conflicted})")
        repo.run("merge", "--abort")


def self_test() -> int:
    from scratch_repo import ScratchRepo, scratch_dir  # noqa: PLC0415  (scripts/: the one scratch fixture)
    failures: list[str] = []

    def check(ok: bool, what: str) -> None:
        if not ok:
            failures.append(what)

    refusals, options, inventory = REGISTERS[:3]
    tests = [f"t{i:02}" for i in range(24)]                  # enough entries that git pairs no entry file with the
    base_refusals = {"$comment": "header", **{t: {"refuse-at": ["85"], "expect": f"COBOL{1000 + i}"}  # single file
                                              for i, t in enumerate(tests)}}
    base_options = {t: {"numeric-display": "digits", "n": i} for i, t in enumerate(tests)}
    base_rows = [{"rule-id": f"GR-4.4-{i}", "section": "4.4", "ordinal": i, "verdict": "", "notes": f"n{i}"}
                 for i in range(1, 25)]

    def singles(ref: dict[str, Any], opts: dict[str, Any], rows: list[dict[str, Any]]) -> dict[str, str]:
        return {refusals.single: json.dumps(ref, indent=1) + NL, options.single: json.dumps(opts, indent=1) + NL,
                inventory.single: json.dumps(rows, indent=1) + NL}

    t = scratch_dir("carry-retired-")
    repo = ScratchRepo.init(t / "repo")
    repo.commit("base", singles(base_refusals, base_options, base_rows))
    # main edits the single files: a refusal added, one reworded, one removed; an option set changed and one added; a
    # row re-sited.
    main_refusals = {**base_refusals, "t99": {"refuse-at": ["2023"], "expect": "COBOL5563"},
                     "t01": {"refuse-at": ["85", "2002"], "expect": "COBOL1001"}}
    del main_refusals["t02"]
    main_options = {**base_options, "t03": {"sign-encoding": "ascii"}, "t98/step.cbl": {"flag-extensions": "on"}}
    main_rows = [dict(r, notes="moved") if r["rule-id"] == "GR-4.4-3" else r for r in base_rows]
    repo.git("checkout", "-q", "-b", "edits")
    repo.commit("main edits the single files", singles(main_refusals, main_options, main_rows))
    edits_head = repo.git("rev-parse", "HEAD")
    repo.git("checkout", "-q", "main")
    repo.git("checkout", "-q", "-b", "split")
    check(split(repo.path, lambda _: None) == 0, "--split converts the refusals, the options and the inventory")
    repo.commit("split the registers")
    split_head = repo.git("rev-parse", "HEAD")
    want_refusals = _sidecars_of(json.dumps(main_refusals))
    want_rows = inventory.entries_of(json.dumps(main_rows))

    def merged(side: str, other: str, label: str) -> str:
        repo.git("checkout", "-q", side)
        started = repo.run("merge", "--no-ff", "--no-commit", other)
        check(started.returncode != 0 and "CONFLICT (modify/delete)" in started.stdout,
              f"{label}: the merge is a modify/delete conflict ({started.stdout.strip()[:120]})")
        said: list[str] = []
        code = carry(repo.path, said.append)
        check(code == 0, f"{label}: carry exits 0 ({said})")
        check(not repo.git("ls-files", "-u").strip(), f"{label}: nothing is left unmerged")
        check(not any((repo.path / reg.single).exists() for reg in REGISTERS), f"{label}: the single files take their deletion")
        check(_read_sidecars(repo.path / refusals.directory) == want_refusals,
              f"{label}: the refusals equal the edited single file's")
        check(_read_sidecars(repo.path / options.directory) == main_options,
              f"{label}: the options equal the edited single file's")
        check(_read_rows(repo.path / inventory.directory) == want_rows, f"{label}: the rows equal the edited single file's")
        repo.git("commit", "-q", "--no-edit")
        return repo.git("rev-parse", "HEAD^{tree}").strip()

    # The direction in which the branch split and main edited (DU) and the one in which the branch edited and main
    # split (UD) give the same tree.
    check(merged("split", edits_head, "DU") == merged("edits", split_head, "UD"), "both directions merge to one tree")

    # A refusal both sides changed differently is a real conflict: named, and the single file stays unmerged. The
    # editing side's OTHER entries (t99 added, t02 removed) are still carried, staged and not lost when the finisher
    # resolves the named key and removes the single file.
    repo.git("checkout", "-q", "-b", "split2", split_head)
    repo.write({f"{refusals.directory}/t01.json": json.dumps({"refuse-at": ["2014"], "expect": "COBOL1001"}) + NL})
    repo.commit("the split side rewords t01 too")
    repo.run("merge", "--no-ff", "--no-commit", edits_head)
    said: list[str] = []
    check(carry(repo.path, said.append) == 1 and any(f"conflict: {refusals.directory}/t01.json" in s for s in said),
          f"a both-sides change is refused, naming the file ({said})")
    check(refusals.single in repo.git("ls-files", "-u"), "the refused register's single file stays unmerged")
    for other in (options, inventory):
        check(other.single not in repo.git("ls-files", "-u"), f"the {other.directory} register is still carried")
    kept = _read_sidecars(repo.path / refusals.directory)
    check(kept.get("t99") == main_refusals["t99"] and "t02" not in kept,
          "the entries not in conflict are carried although another one is")
    check(kept.get("t01") == {"refuse-at": ["2014"], "expect": "COBOL1001"}, "the conflicting key is left as the split side had it")
    check(not repo.git("diff", "--name-only", "--", refusals.directory).strip(), "the carried entries are staged")
    repo.git("rm", "-q", "--", refusals.single)
    check(not repo.git("ls-files", "-u").strip(), "removing the single file ends the conflict")
    repo.git("commit", "-q", "--no-edit")
    check(_read_sidecars(repo.path / refusals.directory).get("t99") == main_refusals["t99"],
          "the committed merge keeps the carried entry")
    check(three_way({"a": 1}, {"a": 1}, {"a": 2}) == ({"a": 2}, [], []), "an entry only the directory changed stays")
    _selftest_records_cases(check)
    _selftest_replay(check)
    for f in failures:
        print(f"FAIL: {f}")
    print(f"carry_retired_registers self-test: {'FAIL' if failures else 'OK'}")
    return 1 if failures else 0


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__.split(NL, 1)[0])
    ap.add_argument("--repo", type=pathlib.Path, default=pathlib.Path.cwd())
    ap.add_argument("--split", action="store_true", help="convert the single files the tree holds (module doc)")
    ap.add_argument("--self-test", action="store_true")
    a = ap.parse_args()
    if a.self_test:
        return self_test()
    return split(a.repo.resolve()) if a.split else carry(a.repo.resolve())


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
