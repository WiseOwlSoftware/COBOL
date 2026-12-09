#!/usr/bin/env python3
"""Self-test for ledger_state.py: owed until the current stamp is marked published, owed again after an input-touching
commit, and NOT owed after a commit that touches no input (the stamp rule is gen_ledger's, never a copy); and PER ACCOUNT
(kb/Work PB2481): each account has its own artifact URL and stamp, the first mark needs --url, a legacy record anchors
no account; and against MAIN (kb/Work PB2987): a landing pushed from another clone makes the next check owed while the
checkout the supervisor passes is still behind, mark-published refuses a page rendered from that stale checkout, and a
fast-forward lets it mark.
Run: python scripts/orchestrator/test_ledger_state.py   (a fabricated repo and its bare origin in a temp directory)."""
import json
import pathlib
import subprocess
import sys

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "spec"))
sys.path.insert(0, str(HERE.parent))
import gen_ledger  # noqa: E402
from scratch_repo import ScratchRepo, remove_tree, scratch_dir  # noqa: E402  (scripts/: the one scratch fixture)
from standard_streams import ensure_utf8  # noqa: E402

ensure_utf8()

TMP = scratch_dir("ledger-state-test-")
REPO, COORD, ORIGIN, LANDER = TMP / "repo", TMP / "coord", TMP / "origin.git", TMP / "lander"
fails = []


def check(name, got, want):
    if got != want:
        fails.append(f"{name}: got {got!r}, want {want!r}")


def land(msg, at=None):
    """Commit the working tree of `at` (the checkout, unless a lander's clone) and push it to main, as a landing does."""
    clone = at or scratch
    clone.commit(msg)
    clone.git("push", "-q", "origin", "main")


def run(cmd, *extra, acct="account1", want=0):
    r = subprocess.run([sys.executable, str(HERE / "ledger_state.py"), cmd, "--repo", str(REPO), "--coord", str(COORD),
                        "--json", "--account", acct, *extra], capture_output=True, text=True)
    check(f"exit of {cmd} {' '.join(extra)} ({acct})", r.returncode, want)
    return json.loads(r.stdout.splitlines()[-1]) if cmd == "owed" and want == 0 else r.stdout + r.stderr


URL1, URL2 = "https://claude.ai/code/artifact/one", "https://claude.ai/artifact/two"
COORD.mkdir(parents=True)
(COORD / "ledger-published.json").write_text(json.dumps({"stamp": "legacy", "published_at": "2026-10-07"}), encoding="utf-8", newline="\n")


scratch = ScratchRepo.init(REPO)
scratch.origin(ORIGIN)
input_file = REPO / "kb" / "Work" / "PB1.md"                     # kb/Work is one of gen_ledger.STAMP_PATHS
check("kb/Work is an input of the page", "kb/Work" in gen_ledger.STAMP_PATHS, True)
input_file.parent.mkdir(parents=True)
input_file.write_text("a", encoding="utf-8", newline="\n")
land("input")

s = run("owed")
check("never published is owed (a legacy record anchors no account)", (s["state"], s["published_stamp"], s["url"]), ("owed", "", None))
check("the first mark without --url is refused", "--url" in run("mark-published", want=2), True)
check("url before any publish says to start one", "no ledger artifact yet for account1" in run("url"), True)
run("mark-published", "--url", URL1)
check("current after marking", run("owed")["state"], "current")
check("the url is recorded", run("owed")["url"], URL1)
check("url names it", URL1 in run("url"), True)
# account 2: the same stamp is still owed there, with no artifact; marking it leaves account 1's record alone
check("another account is still owed", (run("owed", acct="account2")["state"], run("owed", acct="account2")["url"]), ("owed", None))
run("mark-published", "--url", URL2, acct="account2")
check("account 2 current at its own url", (run("owed", acct="account2")["state"], run("owed", acct="account2")["url"]), ("current", URL2))
check("account 1's record kept", run("owed")["url"], URL1)
saved = json.loads((COORD / "ledger-published.json").read_text(encoding="utf-8"))
check("the file is keyed by account, the legacy record gone", sorted(saved), ["accounts"])

(REPO / "unrelated.txt").write_text("x", encoding="utf-8", newline="\n")        # touches no input
land("unrelated")
check("an unrelated commit does not make it owed", run("owed")["state"], "current")

input_file.write_text("b", encoding="utf-8", newline="\n")                     # touches an input
land("input again")
s = run("owed")
check("an input-touching commit makes it owed", s["state"], "owed")
check("the published stamp is the old one", s["published_stamp"] != s["stamp"], True)
run("mark-published")
check("a later mark keeps the recorded url", (run("owed")["state"], run("owed")["url"]), ("current", URL1))

# the 1985 transcription is an input of the page's text in no catalog row (kb/Work PB5994): changing it is owed ...
transcription = gen_ledger.spec_pdf.markdown(1985, REPO)
transcription.parent.mkdir(exist_ok=True)
transcription.write_text("# SECTION I: X\n", encoding="utf-8", newline="\n")
land("the 1985 transcription")
check("a commit to the 1985 transcription makes it owed", run("owed")["state"], "owed")
run("mark-published")
# ... and the fix lane's population is no longer on the page (the 2023-only WHAT REMAINS block was removed)
(REPO / ".agent-fleet.json").write_text('{"kind": "defect"}', encoding="utf-8", newline="\n")
land("the fix lane's population")
check("a commit to .agent-fleet.json no longer makes it owed", run("owed")["state"], "current")
# the held architecture review's evidence is no longer on the page: its folders are not inputs
(REPO / "docs" / "rearchitecture" / "evidence" / "arch-census").mkdir(parents=True)
(REPO / "docs" / "rearchitecture" / "evidence" / "arch-census" / "x.json").write_text("{}", encoding="utf-8", newline="\n")
land("a census record")
check("a census record no longer makes it owed", run("owed")["state"], "current")

# kb/Work PB2987: a landing pushed from ANOTHER clone (a lander's worktree) while the checkout stays behind
lander = ScratchRepo.clone(ORIGIN, LANDER)
(LANDER / "kb" / "Work" / "PB2.md").write_text("landed elsewhere", encoding="utf-8", newline="\n")
land("a train landed from a lander's worktree", at=lander)
shared = scratch.git("rev-parse", "origin/main").strip()
s = run("owed")
check("a landing pushed from another clone is owed (main's stamp, fetched)", s["state"], "owed")
# kb/Work PB6580: the fetch writes only its own ref, so it never races the landing driver's lane ticks on the shared one
check("the fetch leaves the shared remote-tracking ref alone and reads its own",
      (scratch.git("rev-parse", "origin/main").strip() == shared, s["main_ref"]), (True, "refs/ledger-state/origin/main"))
check("the stale checkout is named", (s["checkout_current"], s["checkout_stamp"] == s["published_stamp"]), (False, True))
check("mark-published refuses a page rendered from the stale checkout", "merge --ff-only" in run("mark-published", want=2), True)
check("still owed after the refusal", run("owed")["state"], "owed")
scratch.git("merge", "-q", "--ff-only", s["main_ref"])   # what the stale line names
run("mark-published")
check("current once the checkout is fast-forwarded and marked", (run("owed")["state"], run("owed")["checkout_current"]),
      ("current", True))
check("a main ref that names nothing is refused, never read as current",
      "names no commit" in run("owed", "--main-ref", "origin/no-such-branch", want=2), True)

remove_tree(TMP)   # the scratch repository, its origin, the lander's clone and the coordination
if fails:
    print("\n".join("FAIL: " + f for f in fails))
    sys.exit(1)
print("ledger_state self-test: all checks OK")
