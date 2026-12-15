#!/usr/bin/env python3
"""Cases of scripts/pipeline/subject.py (DESIGN-pipeline.md 5.4): every state is reached; the fold walks a submission from
SUBMITTED to LANDED through its train; a subject is landed at the head its carrier carried, and a commit past it is a new
submission (H1); a carrier that ends without landing gives the subject back; one subject is never carried by two live
carriers (a train and its bisected subset); a terminal state takes no fact; a hold overlays a state and its
release restores it; the journal writes only what the fold admits. The one rule of nothing to land is replayed on the
recorded shapes against the ancestry test the landing, the train readiness and the MAIN RED fix check read before it
(a branch whose merge leaves main's tree as it is; a branch that only deletes a stamped DEVLOG entry), and the ancestry of
the old lanes' carriage (contains, landed_at, shares_unlanded) beside it, and its batched form over one ancestry graph
(held, carries) against contains. Each replayed
record and its source are listed in the fold inventory of the pipeline redesign's work note.
Run: python scripts/pipeline/cli.py run --cases selftest:scripts/selftests/pipeline/subject/test_fold.py"""
from __future__ import annotations

import sys

import selftest_cases
from scratch_repo import ScratchRepo, scratch_dir
from standard_streams import ensure_utf8

sj = selftest_cases.subject(__file__)   # scripts/pipeline/subject.py
E, F, S = sj.Event, sj.Fact, sj.State

H = "a" * 40
H2 = "b" * 40
T = "c" * 40


def _member(*more: "sj.Event") -> list:
    return [E(F.SUBMIT, H, data={"branch": "b-a"}), E(F.VALIDATING, H), E(F.VALIDATED, H), *more]


def _carried(by: str = "T1") -> "sj.Event":
    return E(F.CARRIED, H, data={"by": by, "carrier_kind": sj.Kind.TRAIN.value})


def _train(*more: "sj.Event") -> "sj.Subject":
    return sj.fold("T1", [E(F.SUBMIT, T, data={"subject_kind": "train", "branch": "train-T1", "members": {"b-a": H}}),
                          *more])


def case_a_every_state_is_reached(expect):
    expect.equal("every State is left by a fact or by a carrier's end", sj.self_check(), [])
    expect.equal("the terminal states", sorted(s.name for s in sj.TERMINAL),
                 ["ABANDONED", "BYPASS", "LANDED", "NOTHING_TO_LAND"])


def case_b_a_submission_walks_to_landed_through_its_train(expect):
    steps = [(_member(), S.VALIDATED),
             (_member(E(F.REVIEWING, H)), S.IN_REVIEW),
             (_member(E(F.REVIEWING, H), E(F.REVIEWED, H)), S.REVIEWED)]
    for events, want in steps:
        expect.equal(f"{events[-1].fact.value} leaves {want.value}", sj.fold("b-a@x", events).state, want)
    events = _member(E(F.REVIEWED, H), _carried())
    expect.equal("carried by a train still being gated: IN TRAIN, its carrier named",
                 (lambda s: (s.state, s.carrier))(sj.fold("m", events, {"T1": _train(E(F.VALIDATING, T))})),
                 (S.IN_TRAIN, "T1"))
    expect.equal("its train queued: QUEUED", sj.fold("m", events, {"T1": _train(E(F.QUEUED, T))}).state, S.QUEUED)
    landed = sj.fold("m", events, {"T1": _train(E(F.LANDED, T))})
    expect.equal("its train landed: LANDED at the head the train carried, on main, terminal",
                 (landed.state, landed.landed_head, landed.on_main, landed.terminal), (S.LANDED, H, True, True))
    expect.equal("a carrier carried by no subject the fold was given is still carrying",
                 sj.fold("m", events).state, S.IN_TRAIN)


def case_c_landed_at_the_carried_head_and_a_commit_past_it_is_a_new_submission(expect):
    """H1 (DESIGN-pipeline.md 5.1): a commit pushed to a member's branch after its train was built is not in the landing."""
    landed = sj.fold(sj.submission_id("b-a", H), _member(_carried()), {"T1": _train(E(F.LANDED, T))})
    expect.equal("the member lands at H, the head its train merged", (landed.state, landed.landed_head), (S.LANDED, H))
    expect.equal("a branch tip past H is not the landed subject's head", (landed.covers(H), landed.covers(H2)),
                 (True, False))
    expect("the commits past H are a new submission, its own subject",
           sj.submission_id("b-a", H2) != sj.submission_id("b-a", H))
    try:
        sj.fold("b-a@x", [*_member(), E(F.SUBMIT, H2)], strict=True)
        expect("a second SUBMIT on one subject is refused", False)
    except sj.Refused as e:
        expect("a second SUBMIT on one subject is refused: a commit past the head is a new submission",
               "new submission" in str(e), str(e))


def case_d_a_carrier_that_ends_without_landing_gives_the_subject_back(expect):
    for end in (E(F.RED, T), E(F.ABANDONED, T, data={"why": "shelved"}), E(F.BOUNCED, T, data={"class": "change"})):
        s = sj.fold("m", _member(_carried()), {"T1": _train(end)})
        expect.equal(f"the train {end.fact.value}: the member is VALIDATED at H again, carried by none",
                     (s.state, s.head, s.carrier), (S.VALIDATED, H, None))
    s = sj.fold("m", _member(_carried(), E(F.UNCARRIED)))
    expect.equal("UNCARRIED gives one member back", (s.state, s.carrier), (S.VALIDATED, None))
    s = sj.fold("m", _member(_carried("T1"), _carried("T2")), {"T1": _train(E(F.RED, T))}, strict=True)
    expect.equal("a member whose train went RED may ride the next train: the red carrier no longer holds it",
                 (s.state, s.carrier), (S.IN_TRAIN, "T2"))


def case_e_one_subject_is_never_carried_by_two_live_carriers(expect):
    """The recorded train carried a member and its bisected subset carried the same member again, and both landed (the
    names below are the record's). The fold refuses the second carrier while the first is live."""
    first = E(F.CARRIED, H, data={"by": "20261212T074209Z"})
    second = E(F.CARRIED, H, data={"by": "20261212T074209Z-b1"})
    try:
        sj.fold("worktree-wf_6973dfb2-66e-1@x", [*_member(), first, second], strict=True)
        expect("the second live carrier is refused", False)
    except sj.Refused as e:
        expect("the second live carrier is refused, naming both", "20261212T074209Z-b1" in str(e)
               and "while 20261212T074209Z carries it" in str(e), str(e))
    s = sj.fold("m", [*_member(), first, second])
    expect.equal("a reader's fold keeps the first carrier", s.carrier, "20261212T074209Z")
    s = sj.fold("m", [*_member(), first, E(F.UNCARRIED), second])
    expect.equal("after the first carrier lets it go, another may carry it", s.carrier, "20261212T074209Z-b1")


def case_f_terminal_states_and_holds(expect):
    try:
        sj.fold("m", [*_member(), E(F.LANDED, H), E(F.VALIDATING, H2)], strict=True)
        expect("a fact after LANDED is refused", False)
    except sj.Refused as e:
        expect("a fact after LANDED is refused", "after LANDED" in str(e), str(e))
    held = sj.fold("m", [*_member(), E(F.HELD, data={"why": "the owner's hold"})])
    expect.equal("a hold overlays the state, the state kept beneath it",
                 (held.state, held.progress, held.held), (S.HELD, S.VALIDATED, "the owner's hold"))
    released = sj.fold("m", [*_member(), E(F.HELD, data={"why": "w"}), E(F.RELEASED)])
    expect.equal("its release restores the state", released.state, S.VALIDATED)
    landed_held = sj.fold("m", [*_member(), E(F.LANDED, H), E(F.HELD, data={"why": "w"})])
    expect.equal("a terminal state is never HELD", landed_held.state, S.LANDED)
    nothing = sj.fold("m", [*_member(), E(F.NOTHING, H, data={"evidence": "merging it into main changes nothing"})])
    expect.equal("NOTHING TO LAND is terminal at its head, with the rule's words",
                 (nothing.state, nothing.landed_head, nothing.evidence),
                 (S.NOTHING_TO_LAND, H, "merging it into main changes nothing"))
    try:
        sj.fold("m", [*_member(_carried()), E(F.QUEUED, H)], strict=True)
        expect("a carried subject's own QUEUED is refused", False)
    except sj.Refused as e:
        expect("a carried subject's own progress is refused: its carrier's facts decide it", "carrier" in str(e), str(e))


def case_g_the_journal_writes_only_what_the_fold_admits(expect):
    root = scratch_dir("subject-journal-")
    j = sj.Journal(root, "worktree-a/b")
    j.record(E(F.SUBMIT, H, data={"branch": "worktree-a/b"}))
    s = j.record(E(F.VALIDATED, H))
    expect.equal("two facts recorded, the fold's answer returned", (s.state, len(j.events())), (S.VALIDATED, 2))
    try:
        j.record(E(F.SUBMIT, H2))
        expect("a refused fact raises", False)
    except sj.Refused:
        expect.equal("a refused fact writes nothing", len(j.events()), 2)
    expect.equal("events round-trip through the file", [e.fact for e in j.events()], [F.SUBMIT, F.VALIDATED])
    expect("every recorded event is dated", all(e.at for e in j.events()))
    expect("`a/b` and `a~2fb` never share a file",
           sj.journal_path(root, "a/b") != sj.journal_path(root, "a~2fb")
           and sj.journal_path(root, "a/b").parent == root / sj.SUBJECTS_DIR)


def _scratch(name: str) -> ScratchRepo:
    d = scratch_dir(name)
    origin = ScratchRepo.init(d / "origin.git", bare=True)
    repo = ScratchRepo.init(d / "repo")
    repo.commit("base", {"src/A.cs": "class A {}\n", "DEVLOG/0001-pb1-the-fix.md": "## PB1: the fix\n\nFixed A.\n"})
    repo.git("remote", "add", "origin", str(origin.path))
    repo.git("push", "-q", "origin", "main")
    repo.git("fetch", "-q", "origin")
    return repo


def _ancestor(repo: ScratchRepo, rev: str) -> bool:
    """The test the landing (enqueue.land), the train readiness (train.landed) and the MAIN RED fix check
    (train_lane.on_main) read before the one rule: the tip is an ancestor of origin/main."""
    return repo.run("merge-base", "--is-ancestor", rev, "origin/main").returncode == 0


def case_h_the_one_rule_of_nothing_to_land_against_the_ancestry_test(expect):
    repo = _scratch("subject-nothing-")
    # on main: the queue merged it
    repo.git("switch", "-q", "-c", "merged", "main")
    repo.commit("merged work", {"src/M.cs": "class M {}\n"})
    repo.git("switch", "-q", "main")
    repo.git("merge", "-q", "--no-ff", "-m", "Merge pull request #1 from merged", "merged")
    # A branch whose successor landed the same change, and whose finisher then merged main: the merged tree is main's.
    repo.git("switch", "-q", "-c", "carried", "main")
    repo.commit("the fix", {"src/C.cs": "class C {}\n"})
    repo.git("switch", "-q", "main")
    repo.commit("a successor lands the same fix", {"src/C.cs": "class C {}\n"})
    repo.git("push", "-q", "origin", "main")
    repo.git("fetch", "-q", "origin")
    repo.git("switch", "-q", "carried")
    repo.git("merge", "-q", "--no-edit", "origin/main")
    # A landed subset's branch, where a later merge of main deleted a stamped DEVLOG entry.
    repo.git("switch", "-q", "-c", "drops-entry", "origin/main")
    repo.git("rm", "-q", "DEVLOG/0001-pb1-the-fix.md")
    repo.commit("Merge origin/main: drop the duplicate entry")
    repo.git("switch", "-q", "-c", "real-work", "origin/main")
    repo.commit("more", {"src/D.cs": "class D {}\n"})
    repo.git("switch", "-q", "main")
    got = {b: sj.nothing_to_land(b, repo.path) for b in ("merged", "carried", "drops-entry", "real-work", "no-such-branch")}
    anc = {b: _ancestor(repo, b) for b in ("merged", "carried", "drops-entry", "real-work")}
    expect.equal("a tip on main: both rules read nothing to land", (got["merged"], anc["merged"]), ("", True))
    expect.equal("a branch main carries by other commits: the one rule reads nothing to land; the ancestry test read work to land (the "
                 "disagreement: a train gated its empty diff)", (got["carried"], anc["carried"]), ("", False))
    expect("a branch that only deletes a stamped entry has nothing to land; the ancestry test read work",
           "deletes DEVLOG/0001-pb1-the-fix.md" in (got["drops-entry"] or "") and not anc["drops-entry"],
           str(got["drops-entry"]))
    expect.equal("real work, and a ref git cannot read, are never read landed", (got["real-work"], got["no-such-branch"]),
                 (None, None))
    expect.equal("subject.landed reads a local branch by the one rule",
                 (sj.landed("carried", repo.path), sj.landed("real-work", repo.path)), (True, False))


def case_i_the_ancestry_of_the_old_lanes_carriage(expect):
    """subject.contains, landed_at and shares_unlanded: the ancestry the train's solo refusal, the train lane's lone wait
    and the measurements read, through the reader's own git runner, in the door's shape. A head whose work main received as other commits is
    NOTHING TO LAND by the one rule and has no landing time of its own (the measurements' disagreement with the survey:
    kb/Work PB7203's readers addendum)."""
    repo = _scratch("subject-carriage-")
    repo.git("switch", "-q", "-c", "lone", "main")
    repo.commit("lone", {"src/L.cs": "class L {}\n"})
    repo.git("switch", "-q", "-c", "stacked", "lone")
    repo.commit("stacked", {"src/S.cs": "class S {}\n"})
    repo.git("switch", "-q", "-c", "beside", "main")
    repo.commit("beside", {"src/B.cs": "class B {}\n"})
    repo.git("switch", "-q", "-c", "picked", "main")
    repo.commit("the fix", {"src/P.cs": "class P {}\n"})
    repo.git("switch", "-q", "main")
    repo.commit("a successor lands the same fix", {"src/P.cs": "class P {}\n"})
    repo.git("merge", "-q", "--no-ff", "-m", "Merge pull request #2 from beside", "beside")
    repo.git("push", "-q", "origin", "main")
    repo.git("fetch", "-q", "origin")

    git = repo.run   # the fixture's door, unchecked: the runner shape subject's readers take

    tip = {b: repo.git("rev-parse", b) for b in ("lone", "stacked", "beside", "picked", "main")}
    expect.equal("contains: a carrier holds the commit itself; a branch cut beside it, an unknown commit and a successor "
                 "that replays the work as other commits are not held",
                 (sj.contains(tip["stacked"], tip["lone"], git), sj.contains(tip["lone"], tip["stacked"], git),
                  sj.contains(tip["stacked"], "0" * 40, git), sj.contains("origin/main", tip["picked"], git),
                  sj.contains(tip["lone"], tip["lone"], git)),
                 (True, False, False, False, True))
    expect.equal("landed_at: the merge that took a head is its time; a head main does not hold has none, though the one "
                 "rule reads it NOTHING TO LAND",
                 (bool(sj.landed_at(tip["beside"], git)), sj.landed_at(tip["lone"], git),
                  sj.landed_at(tip["picked"], git), sj.nothing_to_land("picked", repo.path)),
                 (True, None, None, ""))
    expect.equal("shares_unlanded: a branch built on another shares its commit main lacks; one cut from main shares none; "
                 "a commit git does not know answers nothing",
                 (sj.shares_unlanded(tip["main"], tip["lone"], tip["stacked"], git),
                  sj.shares_unlanded(tip["main"], tip["lone"], tip["beside"], git),
                  sj.shares_unlanded(tip["main"], tip["lone"], "0" * 40, git)),
                 (True, False, False))


def case_j_the_batched_carriage_over_one_ancestry_graph(expect):
    """subject.held and subject.carries: the survey's and the planner's carriage over ONE batched ancestry graph
    (git_batch.Ancestry.read, one resolve and one `git log` of every tip). With the graph's repository taken away after
    that read, every pair is still answered (no git process per pair), and `held` answers each pair of tips beyond main
    as `contains` does through git; a commit main holds is held by nothing. Two names for one commit carry nothing, but a
    carrier by construction (a train, a hand integration) carries a subject of another kind at its very commit."""
    import git_batch  # noqa: PLC0415  (scripts/: the batched ancestry graph)
    repo = _scratch("subject-batched-")
    repo.git("switch", "-q", "-c", "lone", "main")
    repo.commit("lone", {"src/L.cs": "class L {}\n"})
    repo.git("switch", "-q", "-c", "stacked", "lone")
    repo.commit("stacked", {"src/S.cs": "class S {}\n"})
    repo.git("switch", "-q", "-c", "twin", "lone")
    repo.git("switch", "-q", "-c", "beside", "main")
    repo.commit("beside", {"src/B.cs": "class B {}\n"})
    repo.git("switch", "-q", "-c", "merged", "main")
    repo.commit("merged", {"src/M.cs": "class M {}\n"})
    repo.git("switch", "-q", "main")
    repo.git("merge", "-q", "--no-ff", "-m", "Merge pull request #3 from merged", "merged")
    repo.git("push", "-q", "origin", "main")
    repo.git("fetch", "-q", "origin")
    names = ("lone", "stacked", "twin", "beside")
    graph = git_batch.Ancestry.read(repo.path, [*names, "merged"])
    tip = {b: repo.git("rev-parse", b) for b in (*names, "merged")}
    graph.repo = None   # every answer below is read from memory, or it fails to resolve and reads False

    git = repo.run   # the fixture's door, unchecked: the runner shape subject's readers take

    pairs = [(c, r) for c in names for r in names]
    expect.equal("held answers every pair of tips beyond main as contains does through git",
                 [sj.held(tip[c], tip[r], graph) for c, r in pairs], [sj.contains(tip[c], tip[r], git) for c, r in pairs])
    expect.equal("held by a branch name and by an abbreviation; a commit main holds is held by nothing",
                 (sj.held("stacked", tip["lone"][:9], graph), sj.held(tip["stacked"], "lone", graph),
                  sj.held(tip["stacked"], tip["merged"], graph), sj.contains("origin/main", tip["merged"], git)),
                 (True, True, False, True))
    K = sj.Kind
    expect.equal("carries: a descendant carries; two names for one commit carry nothing; a train or an integration "
                 "carries a submission at its very commit; two integrations there carry nothing; a branch cut beside "
                 "carries nothing",
                 (sj.carries((tip["stacked"], K.SUBMISSION), (tip["lone"], K.SUBMISSION), graph),
                  sj.carries((tip["twin"], K.SUBMISSION), (tip["lone"], K.SUBMISSION), graph),
                  sj.carries((tip["twin"], K.TRAIN), (tip["lone"], K.SUBMISSION), graph),
                  sj.carries((tip["twin"], K.INTEGRATION), (tip["lone"], K.SUBMISSION), graph),
                  sj.carries((tip["twin"], K.INTEGRATION), (tip["lone"], K.INTEGRATION), graph),
                  sj.carries((tip["beside"], K.SUBMISSION), (tip["lone"], K.SUBMISSION), graph)),
                 (True, False, True, True, False, False))


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
