#!/usr/bin/env python3
"""Cases of inflight.waits, the ONE producer of a collision wait (the owner's rule: a shared FILE never holds work, only a
shared MEMBER does; kb/Work PB4452, PB6517, PB6971), and of the population cut that asks it before any grouping
(clusters.without_held): what an active owner holds, what an idle one does not, what an unknown claim never does, and, over
claims generated at random, the two properties of the rule: every parked note's OWN claim meets its holder at a member, and
no free note is parked, by the cut or by a group packed from the free notes.
Run: python scripts/self_tests.py --only scripts/selftests/orchestrator/inflight/test_waits.py"""
from __future__ import annotations

import random
import sys

import selftest_cases
from standard_streams import ensure_utf8

inf = selftest_cases.subject(__file__)   # scripts/orchestrator/inflight.py
import clusters as cl  # noqa: E402  (scripts/orchestrator/, on the path the subject put there)
import source_units  # noqa: E402  (scripts/arch/: the unit match the oracle reads)

FILES = ["src/a.cs", "src/b.cs", "src/c.cs", "docs/d.md"]
MEMBERS = ["T.A", "T.B", "T", "U.A", "U.B"]
STATES = ["IN FLIGHT", "DECISION", "BOUNCED", "RUNNING", "DISPATCHED, NO REPORT YET", "OTHER ACCOUNT"]


def _claim(files, members=None):
    return inf.Claim.of(files, members)


def _owner(files, members=None, state="IN FLIGHT", branch="wt", notes=(), finished=None):
    return inf.InFlight(set(files), branch, set(notes), finished, state,
                        {f: frozenset(m) for f, m in (members or {}).items()})


def _member_meeting(mine, theirs):
    """THE ORACLE, written from the rule and not from `hold`: two claims meet at a member when they share a file that is not
    prose, both name members of it, and a member of one matches a member of the other (source_units.meet)."""
    for f in sorted(mine.files & theirs.files):
        if source_units.is_prose(f):
            continue
        if f in mine.members and f in theirs.members:
            if any(source_units.meet(frozenset({a}), frozenset({b})) for a in mine.members[f] for b in theirs.members[f]):
                return f
    return None


def _holds(x, note, own):
    """Whether owner `x` holds `note`, whose own claim is `own`: active (not finished, not idle), not the note's own work, and
    a member in common."""
    return x.finished is None and x.state not in inf.IDLE_STATES and note not in x.notes and bool(_member_meeting(own, x.claim))


def _random_claim(rng, whole_bias=0.3):
    files = rng.sample(FILES, rng.randint(1, 3))
    members = {f: rng.sample(MEMBERS, rng.randint(1, 3)) for f in files if rng.random() > whole_bias}
    return _claim(files, members)


def _random_running(rng):
    out = {}
    for k in range(rng.randint(0, 4)):
        c = _random_claim(rng)
        out[f"o{k}"] = _owner(c.files, c.member_lists(), state=rng.choice(STATES),
                           notes={f"PB{rng.randint(1, 30)}"} if rng.random() < 0.2 else ())
    return out


def case_010_a_note_waits_only_on_a_member_an_active_owner_shares(expect):
    mine = _claim(["src/a.cs"], {"src/a.cs": ["T.A"]})
    expect.equal("the same member of one file holds, and the hit names the owner with its state and `file#member`",
                 inf.waits(mine, {"o": _owner(["src/a.cs"], {"src/a.cs": ["T.A"]})}), [("o [IN FLIGHT]", "src/a.cs#T.A")])
    expect.equal("another member of the same file holds nothing",
                 inf.waits(mine, {"o": _owner(["src/a.cs"], {"src/a.cs": ["T.B"]})}), None)
    expect.equal("an owner that changes the file WHOLE holds nothing, and neither does a note that claims it whole",
                 (inf.waits(mine, {"o": _owner(["src/a.cs"])}),
                  inf.waits(_claim(["src/a.cs"]), {"o": _owner(["src/a.cs"], {"src/a.cs": ["T.A"]})})), (None, None))
    expect.equal("an UNKNOWN claim (no file, or a note with no site block) is parked by nothing",
                 (inf.waits(_claim([]), {"o": _owner(["src/a.cs"], {"src/a.cs": ["T.A"]})}),
                  inf.waits(_claim(["src/a.cs"], None), {"o": _owner(["src/a.cs"], {"src/a.cs": ["T.A"]})})), (None, None))
    expect.equal("a prose unit never holds", inf.waits(_claim(["docs/d.md"], {"docs/d.md": ["S"]}),
                                                      {"o": _owner(["docs/d.md"], {"docs/d.md": ["S"]})}), None)


def case_020_a_hold_expires_with_its_holders_activity(expect):
    mine = _claim(["src/a.cs"], {"src/a.cs": ["T.A"]})
    theirs = lambda state, **kw: {"o": _owner(["src/a.cs"], {"src/a.cs": ["T.A"]}, state=state, **kw)}
    expect.equal("a DECISION branch (a SPLIT report's, an idle one) and a BOUNCED one hold nothing",
                 (inf.waits(mine, theirs("DECISION")), inf.waits(mine, theirs("BOUNCED"))), (None, None))
    expect.equal("a branch in flight, a dispatch with no report, and another account's branch still hold",
                 [bool(inf.waits(mine, theirs(s))) for s in ("IN FLIGHT", "DISPATCHED, NO REPORT YET", "OTHER ACCOUNT")],
                 [True, True, True])
    expect.equal("finished work is continued, never waited for",
                 inf.waits(mine, theirs("WAITING TO LAND", finished=object())), None)
    expect.equal("a note is never held by the work that carries it itself",
                 inf.waits(mine, theirs("IN FLIGHT", notes={"PB1"}), "PB1"), None)


def case_030_the_cut_decides_each_note_on_its_own_claim_before_any_grouping(expect):
    f = "src/X.cs"
    declared = {"PB1": _claim([f], {f: ["T.Held"]}), "PB2": _claim([f], {f: ["T.Free"]}), "PB3": _claim([f])}
    cs = [{"file": f, "harm": 3, "files": [f], "members": {},
           "notes": [{"id": i, "area": "a", "harm": 1, "title": ""} for i in declared]}]
    cl.set_claim(cs[0], cl.collision_set(f, list(declared.values())))
    free, parked = cl.without_held(cs, declared, {"o": _owner([f], {f: ["T.Held"]})})
    expect.equal("one cluster holds three notes on one file: only the note on the held member is parked",
                 (sorted(parked), [[n["id"] for n in c["notes"]] for c in free]), (["PB1"], [["PB2", "PB3"]]))
    expect.equal("the rebuilt cluster's claim is the kept notes' (the held member left it, PB3's whole claim erases no "
                 "member) and its harm their sum",
                 (free[0]["members"], free[0]["harm"]), ({f: ["T.Free"]}, 2))
    only, none = cl.without_held([{**cs[0], "notes": cs[0]["notes"][:1]}], declared, {"o": _owner([f], {f: ["T.Held"]})})
    expect.equal("a cluster that loses every note is dropped", (only, sorted(none)), ([], ["PB1"]))


def case_040_over_generated_claims_a_parked_note_meets_its_holder_and_no_free_note_is_parked(expect):
    rng = random.Random(6971)
    bad: list[str] = []
    parked_n = free_n = group_n = 0
    for trial in range(400):
        running = _random_running(rng)
        clusters, by_note = [], {}
        for k in range(rng.randint(1, 5)):
            f = rng.choice(FILES)
            ids = [f"PB{100 * k + j}" for j in range(rng.randint(1, 4))]
            for i in ids:
                if rng.random() > 0.15:   # a note with no file reads as an unknown claim
                    by_note[i] = _random_claim(rng)
            c = {"file": f, "harm": len(ids), "files": [],
                 "notes": [{"id": i, "area": rng.choice(["a", "b", ""]), "harm": 1, "title": ""} for i in ids]}
            cl.set_claim(c, cl.collision_set(f, [by_note[i] for i in ids if i in by_note]))
            clusters.append(c)
        file_of = {n["id"]: c["file"] for c in clusters for n in c["notes"]}

        def own(i):
            return cl.collision_set(file_of[i], [by_note[i]] if i in by_note else [])
        free, parked = cl.without_held(clusters, by_note, running)
        for i, hits in parked.items():
            parked_n += 1
            owners = {o: x for o, x in running.items() if any(h[0] == f"{o} [{x.state}]" for h in hits)}
            if not hits or not owners or not all(_holds(x, i, own(i)) for x in owners.values()):
                bad.append(f"trial {trial}: {i} parked on {hits} though its own claim meets no active holder at a member")
        kept = [n["id"] for c in free for n in c["notes"]]
        for i in kept:
            free_n += 1
            if any(_holds(x, i, own(i)) for x in running.values()):
                bad.append(f"trial {trial}: {i} kept free though its own claim meets an active owner at a member")
        if sorted(kept + list(parked)) != sorted(file_of):
            bad.append(f"trial {trial}: the cut lost or invented a note")
        for g in cl.pack_by_cost(free, rng.randint(1, 8), 12):
            group_n += 1
            ids = {n["id"] for n in g["notes"]}   # an owner carrying one of the group's notes is that note's own work
            if any(x.finished is None and x.state not in inf.IDLE_STATES and not x.notes & ids
                   and _member_meeting(cl.cluster_claim(g), x.claim) for x in running.values()):
                bad.append(f"trial {trial}: a packed group {[n['id'] for n in g['notes']]} is held by running work")
    expect.equal("every parked note meets its holder at a member, no free note is parked, nothing is lost, no packed group waits",
                 bad[:3], [])
    expect("the generator exercised parked notes, free notes and packed groups", parked_n > 100 and free_n > 100 and group_n > 100,
           f"{parked_n} parked, {free_n} free, {group_n} groups")


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
