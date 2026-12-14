#!/usr/bin/env python3
"""Cases of settle.py (DESIGN-landing-pipeline.md section 5.3): after a planted clean merge the settler commits one `settle:` commit equal to a fresh
computation on the merged tree; a second run changes nothing; a settler that fails or adds an entry has its writes put
back; a path outside its files that changes while it runs ends the settle and is left as it is, and a put-back git
refuses raises; a merge in progress, an uncommitted path, main and a detached HEAD refuse, the harness's settings file
aside; the commit waits for the caller's word and holds the settlers' writes alone; the table may hold no settler that
writes a source file or a classification or may grow, and its edges row is the drift test's own ratchet command over
the build of the target that reads the file; the edges file's identity excuses a fall and nothing else; the design's
merge (both branches lower a count 18 to 17, the tree holds 16) is settled to 16; a filtered settler runs only when its
filter names a test; no caller's test channel reaches a settler's command; and the semgrep baseline's row is verify.py's
own --update-baseline, a commit of it excused only where it drops findings.
Run: python scripts/self_tests.py --only scripts/selftests/settle/test_settle.py"""
from __future__ import annotations

import json
import os
import re
import sys

import selftest_cases
from scratch_repo import ScratchRepo, isolate, scratch_dir
from standard_streams import ensure_utf8

st = selftest_cases.subject(__file__)   # scripts/settle.py

#: A planted settler: the baseline lists, per source, the tokens `BAD-<n>` the source still holds; it drops the ones
#: gone and refuses (exit 1) to add one, the shape of audit_code_citations.write_baseline. `--stray` also writes a source;
#: `--edit` rewrites the tracked `src/a.txt` as it ends (a person's edit made while a settler runs looks the same);
#: `--lock` leaves `.git/index.lock` behind (another git process of the worktree holding its index); `--grow` adds a
#: token the source does not hold and exits 0 (a command that grows its file); `--when-set` writes nothing unless the
#: environment carries PLANTED_SETTLE=1.
SETTLER = """import json, os, pathlib, re, sys
root = pathlib.Path('.')
base = root / 'baseline'
if '--when-set' in sys.argv and os.environ.get('PLANTED_SETTLE') != '1':
    sys.exit(0)
for f in sorted(base.glob('*.json')):
    src = root / 'src' / f.name[:-len('.json')]
    held = set(re.findall(r'BAD-[0-9]+', src.read_text() if src.exists() else ''))
    listed = json.loads(f.read_text())
    if held - set(listed):
        print('REFUSED: a new failure', sorted(held - set(listed))); sys.exit(1)
    keep = [t for t in listed if t in held] + (['BAD-99'] if '--grow' in sys.argv else [])
    if keep != listed:
        if keep: f.write_text(json.dumps(keep) + '\\n')
        else: f.unlink()
if '--stray' in sys.argv:
    (root / 'src' / 'stray.txt').write_text('a settler wrote a source')
if '--edit' in sys.argv:
    (root / 'src' / 'a.txt').write_text('BAD-2\\nan edit made while the settler ran\\n')
if '--lock' in sys.argv:
    (root / '.git' / 'index.lock').write_text('')
"""


def _tokens(doc: object) -> list:
    """The planted baseline's entries: its tokens (an absent file holds none)."""
    return [] if doc is None else list(doc)


def _merged_world(name: str):
    """A scratch repository whose work branch `train` merges two branches clean: each repairs one failure in its own
    source and leaves the baseline the other's base had, so the merged baseline lists both repaired failures."""
    isolate()
    root = scratch_dir(f"settle-{name}-")
    repo = ScratchRepo.init(root / "repo")
    repo.commit("base", {"settler.py": SETTLER, "src/a.txt": "BAD-1 BAD-2\n", "src/b.txt": "BAD-3\n",
                         "baseline/a.txt.json": json.dumps(["BAD-1", "BAD-2"]) + "\n",
                         "baseline/b.txt.json": json.dumps(["BAD-3"]) + "\n"})
    repo.git("checkout", "-q", "-b", "one")
    repo.commit("repair BAD-1", {"src/a.txt": "BAD-2\n"})
    repo.git("checkout", "-q", "main")
    repo.git("checkout", "-q", "-b", "two")
    repo.commit("repair BAD-3", {"src/b.txt": "fixed\n"})
    repo.git("checkout", "-q", "main")
    repo.git("checkout", "-q", "-b", "train")
    repo.git("merge", "-q", "--no-ff", "-m", "merge one", "one")
    repo.git("merge", "-q", "--no-ff", "-m", "merge two", "two")
    return repo


def _planted(name: str, *args: str) -> tuple:
    return (st.Settler(name, (st.PYTHON, "settler.py", *args), ("baseline/",),
                       "drops a token the source no longer holds; refuses one it does not list", _tokens),)


PLANTED = _planted("planted")
PLANTED_DICT = (st.Settler("planted", (st.PYTHON, "settler.py"), ("baseline/",), "a baseline of entries by citation",
                           st.citation_entries),)


def case_a_clean_merge_settled_once(expect):
    repo = _merged_world("once")
    head = repo.git("rev-parse", "HEAD")
    said: list[str] = []
    out = st.run(repo.path, settlers=PLANTED, say=said.append)
    expect("the settler commits one mechanical commit, `settle: planted`, on the merged head",
           out.commit is not None and repo.git("rev-parse", "HEAD^") == head
           and repo.git("log", "-1", "--format=%s").startswith(f"{st.SUBJECT} planted"), str(said))
    files = repo.git("show", "--name-only", "--format=", "HEAD").split()
    expect("it wrote only its own files", files == ["baseline/a.txt.json", "baseline/b.txt.json"], str(files))
    expect("its output equals a fresh computation on the merged tree",
           json.loads((repo.path / "baseline" / "a.txt.json").read_text()) == ["BAD-2"]
           and not (repo.path / "baseline" / "b.txt.json").exists())
    again = st.run(repo.path, settlers=PLANTED, say=said.append)
    expect("a second run changes nothing and commits nothing",
           again.commit is None and again.ran == ["planted"] and repo.git("rev-parse", "HEAD") == out.commit, str(said))


def _settle_error(repo: ScratchRepo, settlers: tuple, **kw) -> str:
    """The SettleError `run` raises, or '' when it returns."""
    try:
        st.run(repo.path, settlers=settlers, say=lambda s: None, **kw)
    except st.SettleError as e:
        return str(e)
    return ""


def case_b_outside_failed_and_grown_put_back(expect):
    repo = _merged_world("outside")
    head = repo.git("rev-parse", "HEAD")
    why = _settle_error(repo, _planted("stray", "--stray"))
    expect("a path outside the settler's files that changes while it runs ends the settle: SettleError naming it, the "
           "path left as it is, the settler's own writes put back, nothing committed",
           "outside the files of stray" in why and "src/stray.txt" in why and repo.git("rev-parse", "HEAD") == head
           and st.changed_paths(repo.path) == ["src/stray.txt"], why)
    (repo.path / "src" / "stray.txt").unlink()
    why = _settle_error(repo, _planted("edit", "--edit"))
    expect("an edit of a tracked source made while the settler runs is never put back: it keeps its text (a person's "
           "edit looks the same as a stray write), and only the settler's own files go back to HEAD",
           "src/a.txt" in why and (repo.path / "src" / "a.txt").read_text() == "BAD-2\nan edit made while the settler ran\n"
           and repo.git("rev-parse", "HEAD") == head and st.changed_paths(repo.path) == ["src/a.txt"], why)
    repo.git("checkout", "-q", "--", "src/a.txt")
    lock = repo.path / ".git" / "index.lock"
    why = _settle_error(repo, _planted("locked", "--grow", "--lock"), may_commit=lock.unlink)
    expect("a put-back git refuses (another process holds the index) raises before the commit is asked for: the "
           "rejected write never rides a settle commit once the index is free again",
           "could not be put back" in why and lock.exists() and repo.git("rev-parse", "HEAD") == head, why)
    lock.unlink()
    repo.git("checkout", "-q", "--", "baseline")
    repo.git("clean", "-q", "-f", "--", "baseline")
    grown = st.run(repo.path, settlers=_planted("grow", "--grow"), say=lambda s: None)
    expect("a command that exits 0 having ADDED an entry to its file is put back and commits nothing: a settler only "
           "shrinks, whatever its command does",
           grown.commit is None and "added an entry to baseline/a.txt.json" in grown.failed.get("grow", "")
           and repo.git("rev-parse", "HEAD") == head and not st.changed_paths(repo.path), str(grown))
    repo.commit("a new failure", {"src/a.txt": "BAD-1 BAD-2 BAD-9\n"})
    head = repo.git("rev-parse", "HEAD")
    refused = st.run(repo.path, settlers=PLANTED, say=lambda s: None)
    expect("a settler that refuses to add an entry fails, writes nothing and the gate judges the tree as merged",
           refused.commit is None and "planted" in refused.failed and "exit 1" in refused.failed["planted"]
           and repo.git("rev-parse", "HEAD") == head and not st.changed_paths(repo.path), str(refused))


def case_c_never_beside_a_conflict_nor_on_main(expect):
    repo = _merged_world("conflict")
    repo.git("checkout", "-q", "-b", "left")
    repo.commit("left", {"src/a.txt": "left\n"})
    repo.git("checkout", "-q", "train")
    repo.commit("right", {"src/a.txt": "right\n"})
    repo.run("merge", "left")

    def refusal() -> str:
        try:
            st.run(repo.path, settlers=PLANTED, say=lambda s: None)
        except st.SettleError as e:
            return str(e)
        return ""

    expect("a merge in progress (a conflict) refuses: a settler never resolves one", "merge in progress" in refusal())
    repo.git("merge", "--abort")
    (repo.path / "src" / "a.txt").write_text("uncommitted\n", newline="\n")
    expect("an uncommitted path refuses", "uncommitted" in refusal())
    repo.git("checkout", "-q", "--", "src/a.txt")
    repo.git("checkout", "-q", "main")
    expect("main checked out refuses: a settle commit rides a branch of work", "main checked out" in refusal())
    repo.git("checkout", "-q", "--detach", "train")
    expect("a detached HEAD refuses", "detached HEAD" in refusal())
    repo.git("checkout", "-q", "train")
    expect("each refusal left the tree as it was", not st.changed_paths(repo.path))


def case_d_the_commit_waits_for_the_callers_word(expect):
    """`may_commit` (the gate's wait for the audits of the head it began with): asked once, only when a settler changed
    something; an answer puts every write back. The command runs under the environment and the keywords handed to
    `run` (the gate's environment, its slot's `spawn`), less every variable that narrows a `dotnet test` run, whatever
    the caller hands it."""
    repo = _merged_world("word")
    head = repo.git("rev-parse", "HEAD")
    asked: list[str] = []
    when_set = _planted("planted", "--when-set")
    unset = st.run(repo.path, settlers=when_set, say=lambda s: None, env=_base_env(),
                   may_commit=lambda: asked.append("unset") or None)
    expect("a settler that changes nothing commits nothing, and the caller is never asked",
           unset.commit is None and unset.ran == ["planted"] and asked == [], str(unset))
    spawned: list[dict] = []

    def spawn(**kw) -> dict:
        spawned.append(kw)
        return kw

    channel = {"VSTEST_CONNECTION_TIMEOUT": "1", "WISEOWL_COBOL_GATE_PLANTED": "1", "RunSettingsFilePath": "x.runsettings"}
    refused = st.run(repo.path, settlers=when_set, say=lambda s: None,
                     env={"PLANTED_SETTLE": "1", **_base_env(), **channel},
                     spawn=spawn, may_commit=lambda: asked.append("refused") or "the audits at the head are RED")
    expect("the command ran under the environment handed to `run`, through its `spawn`, and its change asked the caller "
           "once; the caller's answer put every write back and committed nothing",
           refused.commit is None and refused.failed.get("commit") == "the audits at the head are RED"
           and asked == ["refused"] and spawned and spawned[0]["env"].get("PLANTED_SETTLE") == "1"
           and repo.git("rev-parse", "HEAD") == head and not st.changed_paths(repo.path), str(refused))
    expect("a variable that narrows a `dotnet test` run, handed in the caller's environment, never reaches the command",
           spawned and not set(channel) & set(spawned[0]["env"]), str(sorted(set(channel) & set(spawned[0]["env"]))))
    done = st.run(repo.path, settlers=when_set, say=lambda s: None, env={"PLANTED_SETTLE": "1", **_base_env()},
                  may_commit=lambda: None)
    expect("the caller's None lets the commit through", done.commit is not None and "commit" not in done.failed, str(done))


def _base_env() -> dict:
    """The environment a planted command needs to start (this process's, less the planted switch)."""
    return {k: v for k, v in os.environ.items() if k != "PLANTED_SETTLE"}


def case_e_the_table(expect):
    expect("the real table holds no settler that writes a source file or may grow", st.table_findings() == [],
           str(st.table_findings()))
    edges = next(s for s in st.SETTLERS if s.name == "architecture-edges")
    bad = (st.Settler("src", (st.PYTHON, "x.py"), ("scripts/x.py",), "p", _tokens),
           st.Settler("grow", (st.PYTHON, "x.py", "--grow"), ("d/",), "p", _tokens),
           st.Settler("none", (st.PYTHON, "x.py"), (), " ", _tokens), st.Settler("anon", (st.PYTHON, "x.py"), ("d/",), "p", None),
           st.Settler("unread", edges.argv, ("docs/unread.json",), "p", _tokens, built="RepoDrift"),
           st.Settler("nobody", edges.argv, ("docs/rearchitecture/architecture-edges.json",), "p", _tokens,
                      built="NoSuchAssembly"),
           st.Settler("members", (st.PYTHON, "x.py"), ("tests/WiseOwl.Cobol.Tests.Unit/Listing/string-parameter-members.json",),
                      "p", _tokens),
           st.Settler("listing", (st.PYTHON, "x.py"), ("tests/WiseOwl.Cobol.Tests.Unit/Listing/",), "p", _tokens))
    found = st.table_findings(bad)
    expect("a settler that writes source, runs with --grow, names no file, carries no proof or names no entry identity "
           "is refused; so is a built one whose file the target of its build does not read, or whose build is no "
           "test target's", len(found) == 10 and any("source" in f for f in found) and any("--grow" in f for f in found)
           and any("identity" in f for f in found) and any("docs/unread.json" in f and "repo-drift" in f for f in found)
           and any("NoSuchAssembly" in f for f in found), str(found))
    expect("a settler that may write a classification (a pin the declaration gives a kind of "
           "pin_growth.CLASSIFICATIONS), by its file or by a directory that holds it, is refused: each entry is a decision",
           sorted(f.split(":")[0] for f in found if "a classification" in f) == ["listing", "listing", "members"]
           and any(f.startswith("members: may write tests/WiseOwl.Cobol.Tests.Unit/Listing/string-parameter-members.json, "
                                "a classification (members)") for f in found)
           and any("name-comparisons.json, a classification (sites)" in f for f in found), str(found))
    import pin_growth
    expect("the classification kinds are kinds the pin declaration's audit reads",
           set(pin_growth.CLASSIFICATIONS) <= set(pin_growth.KINDS), str(pin_growth.CLASSIFICATIONS))
    expect("RuntimeAbi.pin has no settler: its counters are decisions",
           not any("RuntimeAbi" in w for s in st.SETTLERS for w in s.writes))
    expect("a merge runs only the settlers that read the tree alone; the gate runs the edges ratchet when it tests "
           "RepoDrift, and no settler for a target that reads no settled file",
           edges not in st.MERGED and all(s.built is None for s in st.MERGED) and st.MERGED
           and st.built_for(["Unit", "RepoDrift"]) == (edges,) and st.built_for(["Unit", "Conformance"]) == ())


def case_f_the_edges_row_is_the_drift_tests_ratchet(expect):
    """The edges row's command is ArchitectureEdgesDriftTests.RatchetCommand, the one spelling a person runs: its
    variables and words, read from the C# source."""
    import pathlib  # noqa: PLC0415
    cs = (pathlib.Path(st.__file__).resolve().parents[1] / "tests" / "WiseOwl.Cobol.Tests.RepoDrift"
          / "ArchitectureEdgesDriftTests.cs").read_text(encoding="utf-8")
    m = re.search(r"RatchetCommand =\s*(.*?);", cs, re.S)
    command = "".join(re.findall(r'"([^"]*)"', m.group(1))) if m else ""
    edges = next(s for s in st.SETTLERS if s.name == "architecture-edges")
    spelled = " ".join([*(f"{k}={v}" for k, v in edges.env), *edges.argv])
    expect("the edges settler runs the drift test's RatchetCommand, word for word, over the RepoDrift build",
           command != "" and spelled == command and edges.built == "RepoDrift"
           and edges.writes == ("docs/rearchitecture/architecture-edges.json",), f"{spelled!r} vs {command!r}")


def case_g_review_excuses_only_a_settled_shrink(expect):
    """settled_commit (prune_worktrees.mechanical's excuse): the settlers' subject AND every change a shrink of a
    settler's file. A grown baseline under the settlers' subject, a shrink under another subject, a new file with
    entries, a path no settler owns, content that is not a list of entries and an entry given a `file` of its own (its
    toleration moved to another source) are all read by a reviewer."""
    isolate()
    repo = ScratchRepo.init(scratch_dir("settle-excuse-") / "repo")
    entry = lambda line, cit: {"line": line, "citation": cit, "kind": "k", "reason": "r"}   # noqa: E731
    two = json.dumps([entry(1, "A"), entry(2, "B")]) + "\n"
    repo.commit("base", {"baseline/a.txt.json": two, "src/a.txt": "x\n"})

    def judged(subject: str, files: dict) -> bool:
        before = repo.git("rev-parse", "HEAD")
        repo.commit(subject, files)
        after = repo.git("rev-parse", "HEAD")
        ok = st.settled_commit(repo.path, after, before, subject, sorted(files), settlers=PLANTED_DICT)
        repo.git("reset", "-q", "--hard", before)
        return ok

    one_moved = json.dumps([entry(7, "B")]) + "\n"
    grown = json.dumps([entry(1, "A"), entry(2, "B"), entry(3, "C")]) + "\n"
    expect("the settlers' subject over a shrink (an entry dropped, a line moved) is excused",
           judged("settle: planted", {"baseline/a.txt.json": one_moved}))
    expect("the settlers' subject over a GROWN baseline is not excused",
           not judged("settle: planted", {"baseline/a.txt.json": grown}))
    expect("a shrink under any other subject is not excused",
           not judged("baseline: drop B", {"baseline/a.txt.json": one_moved}))
    expect("a new baseline file holding an entry is growth",
           not judged("settle: planted", {"baseline/b.txt.json": json.dumps([entry(1, "A")]) + "\n"}))
    expect("a new baseline file holding no entry is no growth",
           judged("settle: planted", {"baseline/b.txt.json": "[]\n"}))
    expect("a change beside a path no settler owns is not excused",
           not judged("settle: planted", {"baseline/a.txt.json": one_moved, "src/a.txt": "y\n"}))
    expect("content that is not a list of entries is not excused",
           not judged("settle: planted", {"baseline/a.txt.json": json.dumps({"count": 1}) + "\n"}))
    expect("an entry given a `file` of its own (its toleration moved to another source, its citation and kind kept) is "
           "not excused: the identity reader refuses a key the format does not have",
           not judged("settle: planted", {"baseline/a.txt.json": json.dumps([{**entry(1, "A"), "file": "docs/other.md"},
                                                                             entry(2, "B")]) + "\n"}))
    expect("an entry the baseline listed twice, listed twice again, is no growth; a third is",
           judged("settle: planted", {"baseline/a.txt.json": json.dumps([entry(5, "A"), entry(6, "B")]) + "\n"})
           and not judged("settle: planted", {"baseline/a.txt.json": json.dumps([entry(1, "A"), entry(4, "A"), entry(2, "B")]) + "\n"}))


def case_h_the_citation_identity_is_the_audit_key(expect):
    """The citation baseline's settler identifies an entry as audit_code_citations does (Resolved.key less the file
    its baseline file's path names), so the shrink the review excuses is the shrink the audit measures."""
    import importlib  # noqa: PLC0415
    import pathlib  # noqa: PLC0415
    sys.path.insert(0, str(pathlib.Path(st.__file__).resolve().parent / "spec"))
    acc = importlib.import_module("audit_code_citations")
    s = next(x for x in st.SETTLERS if any(w.startswith("scripts/spec/data/cite-resolve-baseline") for w in x.writes))
    resolved = acc.Resolved(file="src/a.cs", line=7, citation="<citation>", kind="<kind>", message="m",
                            suggestion=None, edition=2023)
    entry = {"line": resolved.line, "citation": resolved.citation, "kind": resolved.kind, "reason": "r"}
    (identity,) = s.entries([entry])
    expect("the settler's entry identity is audit_code_citations.Resolved.key without the file",
           (resolved.file, *identity) == resolved.key(), f"{identity} vs {resolved.key()}")


EDGES = "docs/rearchitecture/architecture-edges.json"


def _pair(i: int, removers=("PB1",)) -> dict:
    return {"from": f"A.Low.T{i:02}", "to": f"A.High.U{i:02}", "removedBy": list(removers)}


def _row(pairs: list[dict], uses: int | None = None, plan: str = "PB1 moves the low types up") -> dict:
    return {"from": "A.Low", "to": "A.High", "uses": len(pairs) if uses is None else uses, "walkUses": len(pairs),
            "removedBy": sorted({n for p in pairs for n in p["removedBy"]}), "plan": plan, "pairs": pairs}


def _edges(rows: list[dict], census: str = "c1", allowed: list | None = None) -> dict:
    """A planted architecture edges file of the real one's shape (its keys in its order)."""
    return {"schema": 1, "rule": "a layer depends only on the layers below it", "census": census,
            "layers": [{"id": "Low", "namespaces": ["A.Low.*"]}, {"id": "High", "namespaces": ["A.High.*"]}],
            "compositionRoots": [], "excluded": [], "allowed": allowed or [], "tolerated": rows, "assemblies": {}}


def _text(doc: dict) -> bytes:
    return (json.dumps(doc, indent=2) + "\n").encode("utf-8")


def case_i_the_edges_identity_excuses_a_fall_and_nothing_else(expect):
    """The edges settler's identity (settle.edges_entries): a pair deleted with its remover, a count lowered, a row
    deleted and the file keyed to a newer census are shrinks; a pair, a row, a remover or a raised count added, a plan or
    a layer rule changed, the file deleted or created, are growth, which `run` puts back and review reads."""
    edges = next(s for s in st.SETTLERS if s.name == "architecture-edges")
    three = _edges([_row([_pair(1), _pair(2), _pair(3, ("PB2",))])])
    fell = _edges([_row([_pair(1), _pair(2)])], census="c2")
    other = {**_row([_pair(4)]), "from": "A.Low.Sub", "to": "A.High"}

    def shrinks(after: dict | None, before: dict | None = three) -> bool:
        return st.shrinks(edges, None if before is None else _text(before), None if after is None else _text(after))

    expect("a fall is a shrink: a pair the walk lost deleted with its remover, walkUses and uses lowered, the file keyed "
           "to the newer census", shrinks(fell))
    expect("the census key alone moving is no growth: it is the tree's newest record, which the census drift test checks",
           shrinks({**three, "census": "c9"}))
    expect("a row deleted (zero in both observers) is a shrink", shrinks(_edges([]), _edges([_row([_pair(1)]), other])))
    grown = {
        "a pair added": _edges([_row([_pair(1), _pair(2), _pair(3, ("PB2",)), _pair(4)])]),
        "a remover added to a pair": _edges([_row([_pair(1, ("PB1", "PB3")), _pair(2), _pair(3, ("PB2",))])]),
        "a raised count": _edges([_row([_pair(1), _pair(2), _pair(3, ("PB2",))], uses=4)]),
        "a changed plan": _edges([_row([_pair(1), _pair(2), _pair(3, ("PB2",))], plan="PB9 moves them")]),
        "a layer rule changed": _edges([_row([_pair(1), _pair(2), _pair(3, ("PB2",))])], allowed=[["Low", "High"]]),
        "a row added": _edges([_row([_pair(1), _pair(2), _pair(3, ("PB2",))]), other]),
        "the file deleted": None,
    }
    expect("growth is no shrink: " + ", ".join(grown), not any(shrinks(doc) for doc in grown.values()),
           str([k for k, doc in grown.items() if shrinks(doc)]))
    expect("the file created is no shrink, and a negative count is no count", not shrinks(three, None)
           and not shrinks(_edges([{**_row([_pair(1)]), "uses": -1}])))


#: THE DESIGN'S MERGE (DESIGN-landing-pipeline.md section 5.3): a row of 18 walked pairs; branch `one` removes the code
#: of pair 3 and ratchets (walkUses 18 to 17), branch `two` removes pair 15's and ratchets (18 to 17). Git merges the two
#: clean: walkUses reads 17 (one edit both made) over 16 pairs, a pin nobody mis-edited that the drift test refuses. The
#: planted ratchet stands in for ArchitectureEdges.Ratchet over the built tree's walk (`walked.json`): it keeps the pairs
#: the walk still measures and lowers walkUses to them; it writes nothing when nothing falls.
RATCHET = """import json, pathlib
root = pathlib.Path('.')
path = root / 'docs' / 'rearchitecture' / 'architecture-edges.json'
edges = json.loads(path.read_text())
walked = json.loads((root / 'walked.json').read_text())
rows = []
for row in edges['tolerated']:
    still = {tuple(p) for p in walked.get(row['from'] + ' -> ' + row['to'], [])}
    kept = [p for p in row['pairs'] if (p['from'], p['to']) in still]
    if not kept and row['uses'] == 0:
        continue
    removers = sorted({n for p in kept for n in p['removedBy']}) if kept else row['removedBy']
    rows.append({**row, 'walkUses': min(row['walkUses'], len(kept)), 'pairs': kept, 'removedBy': removers})
text = json.dumps({**edges, 'tolerated': rows}, indent=2) + '\\n'
if text != path.read_text():
    path.write_text(text)
"""


def case_j_the_designs_merge_is_settled(expect):
    isolate()
    repo = ScratchRepo.init(scratch_dir("settle-edges-") / "repo")
    pairs = [_pair(i) for i in range(1, 19)]

    def tree(kept: list[dict], walk_uses: int) -> dict:
        row = {**_row(kept, uses=18), "walkUses": walk_uses}
        return {EDGES: _text(_edges([row])).decode("utf-8"),
                "walked.json": json.dumps({"A.Low -> A.High": [[p["from"], p["to"]] for p in kept]}, indent=2) + "\n"}

    repo.commit("base", {"ratchet.py": RATCHET, **tree(pairs, 18)})
    for branch, gone in (("one", 3), ("two", 15)):
        repo.git("checkout", "-q", "-b", branch, "main")
        repo.commit(f"remove pair {gone}; ratchet", tree([p for p in pairs if p != _pair(gone)], 17))
    repo.git("checkout", "-q", "-b", "train", "main")
    repo.git("merge", "-q", "--no-ff", "-m", "merge one", "one")
    repo.git("merge", "-q", "--no-ff", "-m", "merge two", "two")
    merged = json.loads((repo.path / EDGES).read_text(encoding="utf-8"))["tolerated"][0]
    expect("git merges the two clean into a wrong value: walkUses 17 over the 16 pairs the tree holds",
           merged["walkUses"] == 17 and len(merged["pairs"]) == 16, str((merged["walkUses"], len(merged["pairs"]))))
    edges = next(s for s in st.SETTLERS if s.name == "architecture-edges")
    planted = (st.Settler("architecture-edges", (st.PYTHON, "ratchet.py"), edges.writes, edges.proof, edges.entries,
                          built=edges.built),)
    head = repo.git("rev-parse", "HEAD")
    out = st.run(repo.path, settlers=planted, say=lambda s: None)
    settled = json.loads((repo.path / EDGES).read_text(encoding="utf-8"))["tolerated"][0]
    walked = json.loads((repo.path / "walked.json").read_text(encoding="utf-8"))["A.Low -> A.High"]
    expect("the settler lowers walkUses to 16 in one `settle:` commit over the merge, equal to a fresh count of the walk",
           out.commit is not None and repo.git("rev-parse", "HEAD^") == head and settled["walkUses"] == 16
           and settled["walkUses"] == len(settled["pairs"]) == len(walked)
           and repo.git("show", "--name-only", "--format=", "HEAD").split() == [EDGES], str(out))
    expect("review excuses the commit: the edges file only fell, by the edges identity",
           st.settled_commit(repo.path, out.commit, head, repo.git("log", "-1", "--format=%s"), [EDGES]))
    again = st.run(repo.path, settlers=planted, say=lambda s: None)
    expect("a second run changes nothing and commits nothing", again.commit is None and not again.failed
           and repo.git("rev-parse", "HEAD") == out.commit, str(again))


def case_k_a_filtered_settler_asserts_its_population_first(expect):
    """A settler whose command is a filtered vstest run runs only when the population guard finds a test its filter
    names in the project it runs (vstest would answer a dead filter with a passing run of no test, read as nothing to
    settle); the guard's discovery (its own `discovery_cmd`) names the project inside the worktree."""
    import filter_population as fp
    TERM = "FullyQualifiedName~Planted.Tests.EveryProductDependency"
    asked: list[list[str]] = []

    def vstest(live: bool):
        def run(cmd: list[str]) -> tuple[int, str]:
            asked.append(cmd)
            if st.FILTER in cmd and not live:
                return fp.listing(extra=fp.NO_MATCH)
            return fp.listing("Planted.Tests.EveryProductDependency")
        return run

    def filtered(name: str) -> tuple:
        return (st.Settler(name, (st.PYTHON, "settler.py", "tests/Planted", st.FILTER, TERM), ("baseline/",),
                           "drops a token the source no longer holds; refuses one it does not list", _tokens),)

    repo = _merged_world("population")
    head = repo.git("rev-parse", "HEAD")
    dead = st.run(repo.path, settlers=filtered("dead"), say=lambda s: None, vstest=vstest(False))
    expect("a filter that names no test refuses the settler before it runs: nothing written, nothing committed",
           dead.commit is None and dead.ran == [] and "DEAD FILTER TERM" in dead.failed.get("dead", "")
           and repo.git("rev-parse", "HEAD") == head and not st.changed_paths(repo.path), str(dead))
    expect("the guard asked vstest about the project inside the worktree, filtered by the settler's own filter",
           asked and asked[0] == [*fp.discovery_cmd(str(repo.path / "tests/Planted"), False), st.FILTER, TERM],
           str(asked[:1]))
    live = st.run(repo.path, settlers=filtered("live"), say=lambda s: None, vstest=vstest(True))
    expect("a filter that names a test lets the settler run and commit", live.commit is not None and live.ran == ["live"],
           str(live))
    expect("a settler with no filter asks the guard nothing", st.filter_refusal(PLANTED[0], repo.path, vstest(False)) is None)


def case_l_the_commit_holds_the_settlers_writes_and_nothing_else(expect):
    """The harness's tracked settings file, modified in every agent's worktree (`coord.NEVER_WORK`), neither refuses a
    settle nor rides its commit; a path another process stages while the commit waits stays out of it."""
    repo = _merged_world("never-work")
    settings = repo.path / ".claude" / "settings.local.json"
    repo.write({".claude/settings.local.json": "{}\n"})
    repo.git("add", "-f", ".claude/settings.local.json")   # tracked as the repository tracks it, whatever ignores it
    repo.commit("the harness's settings")
    settings.write_text('{"permissions": {}}\n', newline="\n")
    head = repo.git("rev-parse", "HEAD")

    def staged_beside() -> None:
        (repo.path / "src" / "b.txt").write_text("staged while the commit waited\n", newline="\n")
        repo.git("add", "src/b.txt")

    out = st.run(repo.path, settlers=PLANTED, say=lambda s: None, may_commit=lambda: staged_beside())
    files = repo.git("show", "--name-only", "--format=", "HEAD").split()
    expect("a worktree whose one uncommitted path is the harness's settings file settles, and the commit holds the "
           "settler's files alone: the settings file stays modified, the path staged beside it stays staged",
           out.commit is not None and repo.git("rev-parse", "HEAD^") == head
           and files == ["baseline/a.txt.json", "baseline/b.txt.json"]
           and repo.git("status", "--porcelain", "--", ".claude").strip() == "M .claude/settings.local.json"
           and repo.git("diff", "--cached", "--name-only").split() == ["src/b.txt"], f"{out} {files}")


def case_m_the_semgrep_row_is_verifys_own_shrink(expect):
    """The semgrep baseline's settler runs verify.py's own --update-baseline over its one file after a clean merge, and
    a settle of it is proven by verify.py's own identity of an entry: a dropped finding or a reworded reason is a shrink;
    an added finding, or one whose match or ordinal moved, is growth, read by a reviewer."""
    semgrep = next(s for s in st.SETTLERS if s.name == "semgrep-baseline")
    expect("the row runs `verify.py --update-baseline` after a clean merge, writes the baseline alone, and identifies an "
           "entry as verify.py does",
           semgrep.argv == (st.PYTHON, "scripts/semgrep/verify.py", "--update-baseline") and semgrep in st.MERGED
           and semgrep.writes == ("scripts/semgrep/baseline.json",)
           and semgrep.entries is st.semgrep_verify.baseline_identities, str(semgrep))
    isolate()
    repo = ScratchRepo.init(scratch_dir("settle-semgrep-") / "repo")
    path = "scripts/semgrep/baseline.json"

    def row(match: str, ordinal: int = 1, reason: str = "a site that stands") -> dict:
        return {"rule": "wiseowl-cobol-no-biginteger", "path": "src/a.cs", "match": match, "ordinal": ordinal,
                "reason": reason}
    repo.commit("base", {path: json.dumps({"note": "n", "findings": [row("A"), row("B"), row("B", 2)]}, indent=2) + "\n"})

    def judged(findings: object) -> bool:
        before = repo.git("rev-parse", "HEAD")
        doc = {"note": "n", "findings": findings} if isinstance(findings, list) else findings
        repo.commit("settle: semgrep-baseline", {path: json.dumps(doc, indent=2) + "\n"})
        ok = st.settled_commit(repo.path, repo.git("rev-parse", "HEAD"), before, "settle: semgrep-baseline", [path])
        repo.git("reset", "-q", "--hard", before)
        return ok

    expect("a finding dropped and a reason reworded are a settle the review excuses",
           judged([row("A", reason="reworded"), row("B")]))
    expect("an added finding, an ordinal that moved and a count per rule are not",
           [judged([row("A"), row("B"), row("B", 2), row("C")]), judged([row("A"), row("B"), row("B", 3)]),
            judged({"wiseowl-cobol-no-biginteger": 2})] == [False, False, False])


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
