#!/usr/bin/env python3
"""Cases of settle.py (DESIGN-landing-pipeline.md section 5.3): after a planted clean merge the settler commits one `settle:` commit equal to a fresh
computation on the merged tree; a second run changes nothing; a settler that writes outside its files, or fails, has its
writes put back; a merge in progress or an uncommitted path refuses; the table may hold no settler that writes a source
file or may grow.
Run: python scripts/self_tests.py --only scripts/selftests/settle/test_settle.py"""
from __future__ import annotations

import json
import sys

import selftest_cases
from scratch_repo import ScratchRepo, isolate, scratch_dir
from standard_streams import ensure_utf8

st = selftest_cases.subject(__file__)   # scripts/settle.py

#: A planted settler: the baseline lists, per source, the tokens `BAD-<n>` the source still holds; it drops the ones
#: gone and refuses (exit 1) to add one, the shape of audit_code_citations.write_baseline.
SETTLER = """import json, pathlib, re, sys
root = pathlib.Path('.')
base = root / 'baseline'
for f in sorted(base.glob('*.json')):
    src = root / 'src' / f.name[:-len('.json')]
    held = set(re.findall(r'BAD-[0-9]+', src.read_text() if src.exists() else ''))
    listed = json.loads(f.read_text())
    if held - set(listed):
        print('REFUSED: a new failure', sorted(held - set(listed))); sys.exit(1)
    keep = [t for t in listed if t in held]
    if keep != listed:
        if keep: f.write_text(json.dumps(keep) + '\\n')
        else: f.unlink()
if len(sys.argv) > 1 and sys.argv[1] == '--stray':
    (root / 'src' / 'stray.txt').write_text('a settler wrote a source')
"""


def _merged_world(name: str):
    """A scratch repository whose `main` merges two branches clean: each repairs one failure in its own source and
    leaves the baseline the other's base had, so the merged baseline lists both repaired failures."""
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
    repo.git("merge", "-q", "--no-ff", "-m", "merge one", "one")
    repo.git("merge", "-q", "--no-ff", "-m", "merge two", "two")
    return repo


PLANTED = (st.Settler("planted", ("settler.py",), ("baseline/",), "drops a token the source no longer holds; refuses one it does not list"),)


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


def case_b_outside_and_failed_put_back(expect):
    repo = _merged_world("outside")
    head = repo.git("rev-parse", "HEAD")
    stray = (st.Settler("stray", ("settler.py", "--stray"), ("baseline/",), "planted"),)
    out = st.run(repo.path, settlers=stray, say=lambda s: None)
    expect("a settler that writes outside its files has every write put back and commits nothing",
           out.commit is None and "stray" in out.failed and "outside" in out.failed["stray"]
           and repo.git("rev-parse", "HEAD") == head and not st.changed_paths(repo.path), str(out))
    repo.commit("a new failure", {"src/a.txt": "BAD-1 BAD-2 BAD-9\n"})
    head = repo.git("rev-parse", "HEAD")
    grew = st.run(repo.path, settlers=PLANTED, say=lambda s: None)
    expect("a settler that refuses to add an entry fails, writes nothing and the gate judges the tree as merged",
           grew.commit is None and "planted" in grew.failed and "exit 1" in grew.failed["planted"]
           and repo.git("rev-parse", "HEAD") == head and not st.changed_paths(repo.path), str(grew))


def case_c_never_beside_a_conflict(expect):
    repo = _merged_world("conflict")
    repo.git("checkout", "-q", "-b", "left")
    repo.commit("left", {"src/a.txt": "left\n"})
    repo.git("checkout", "-q", "main")
    repo.commit("right", {"src/a.txt": "right\n"})
    repo.run("merge", "left")
    try:
        st.run(repo.path, settlers=PLANTED, say=lambda s: None)
        expect("a merge in progress (a conflict) refuses: a settler never resolves one", False)
    except st.SettleError as e:
        expect("a merge in progress (a conflict) refuses: a settler never resolves one", "merge in progress" in str(e))
    repo.git("merge", "--abort")
    (repo.path / "src" / "a.txt").write_text("uncommitted\n", newline="\n")
    try:
        st.run(repo.path, settlers=PLANTED, say=lambda s: None)
        expect("an uncommitted path refuses", False)
    except st.SettleError as e:
        expect("an uncommitted path refuses", "uncommitted" in str(e))


def case_d_the_table(expect):
    expect("the real table holds no settler that writes a source file or may grow", st.table_findings() == [],
           str(st.table_findings()))
    bad = (st.Settler("src", ("x.py",), ("scripts/x.py",), "p"), st.Settler("grow", ("x.py", "--grow"), ("d/",), "p"),
           st.Settler("none", ("x.py",), (), " "))
    found = st.table_findings(bad)
    expect("a settler that writes source, runs with --grow, names no file or carries no proof is refused",
           len(found) == 4 and any("source" in f for f in found) and any("--grow" in f for f in found), str(found))
    expect("RuntimeAbi.pin has no settler: its counters are decisions",
           not any("RuntimeAbi" in w for s in st.SETTLERS for w in s.writes))


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
