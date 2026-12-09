#!/usr/bin/env python3
"""Cases of clusters.pack_by_cost (kb/Work PB6357 item 2, the owner's correction of 2026-11-28: grouping is by cost, not one
group per file): the hard invariant (clusters whose claims share a file are one group, transitively), the split of an
oversize union BY MEMBER (same-member work stays together; the pieces share a file but never a member), the packing of
related file-unions of one area up to the notes and files caps, and what packing never does (merge across areas, merge an
unsited area, exceed a cap, split a cluster).
Run: python scripts/self_tests.py --only scripts/selftests/orchestrator/clusters/test_pack.py"""
from __future__ import annotations

import sys

import selftest_cases
from standard_streams import ensure_utf8

cl = selftest_cases.subject(__file__)   # scripts/orchestrator/clusters.py


def _c(notes: str, files: list[str], area: str = "a", members: dict | None = None, harm: int = 1) -> dict:
    return {"file": files[0], "harm": harm, "files": files, "members": members or {},
            "notes": [{"id": n, "area": area, "harm": harm, "title": ""} for n in notes.split()]}


def _ids(groups: list[dict]) -> list[list[str]]:
    return [[n["id"] for n in g["notes"]] for g in groups]


def case_010_clusters_sharing_a_file_are_one_group_whatever_the_members(expect):
    a = _c("PB1", ["src/X.cs"], members={"src/X.cs": ["T.A"]}, area="")
    b = _c("PB2", ["src/X.cs"], members={"src/X.cs": ["T.B"]}, area="")      # same file, another member
    expect.equal("two clusters on different MEMBERS of one file are one group (the invariant is the FILE)",
                 _ids(cl.pack_by_cost([a, b], 8, 12)), [["PB1", "PB2"]])
    c = _c("PB3", ["src/Y.cs", "src/X.cs"], area="")
    d = _c("PB4", ["src/Y.cs"], area="")
    e = _c("PB5", ["src/Z.cs"], area="")
    got = _ids(cl.pack_by_cost([a, c, d, e], 8, 12))
    expect.equal("the union is transitive: PB1 shares X with PB3, PB3 shares Y with PB4; PB5 shares nothing",
                 sorted(sorted(g) for g in got), [["PB1", "PB3", "PB4"], ["PB5"]])
    merged = cl.pack_by_cost([a, b], 8, 12)[0]
    expect.equal("the merged group claims the union of the files and members, the highest harm, the first primary file",
                 (merged["files"], merged["members"], merged["harm"], merged["file"]),
                 (["src/X.cs"], {"src/X.cs": ["T.A", "T.B"]}, 1, "src/X.cs"))


def case_020_an_oversize_union_splits_by_member_never_by_file(expect):
    f = "src/X.cs"
    cs = [_c("PB1 PB2", [f], members={f: ["T.A"]}, area=""), _c("PB3 PB4", [f], members={f: ["T.B"]}, area=""),
          _c("PB5 PB6", [f], members={f: ["T.A"]}, area=""), _c("PB7 PB8", [f], members={f: ["T.B"]}, area="")]
    got = _ids(cl.pack_by_cost(cs, 4, 12))
    expect.equal("8 notes over a cap of 4 split into two groups of 4, each holding ONE member's work together "
                 "(T.A: PB1-2 and PB5-6; T.B: PB3-4 and PB7-8)", sorted(sorted(g) for g in got),
                 [["PB1", "PB2", "PB5", "PB6"], ["PB3", "PB4", "PB7", "PB8"]])
    whole = [_c("PB1 PB2 PB3", [f], area=""), _c("PB4 PB5 PB6", [f], area="")]
    expect.equal("a union whose claims are whole files has no members to split by: it stays ONE group over the cap (the planner's "
                 "own overflow, notes_cap, splits what one implementer cannot hold), never split by file",
                 [len(g) for g in _ids(cl.pack_by_cost(whole, 4, 12))], [6])
    expect.equal("a cluster is never split, even past the cap on its own", _ids(cl.pack_by_cost([_c("PB1 PB2 PB3", [f])], 2, 12)),
                 [["PB1", "PB2", "PB3"]])


def case_030_related_unions_of_one_area_pack_into_one_group_up_to_the_caps(expect):
    cs = [_c("PB1", ["src/A.cs"], area="parser"), _c("PB2", ["src/B.cs"], area="parser"), _c("PB3", ["src/C.cs"], area="emitter"),
          _c("PB4", ["src/D.cs"], area="parser"), _c("PB5", ["src/E.cs"], area="")]
    expect.equal("file-unions of the SAME area merge (fewer, larger groups); another area and an unsited one stay apart",
                 _ids(cl.pack_by_cost(cs, 8, 12)), [["PB1", "PB2", "PB4"], ["PB3"], ["PB5"]])
    expect.equal("the notes cap stops the packing", _ids(cl.pack_by_cost(cs, 2, 12)),
                 [["PB1", "PB2"], ["PB3"], ["PB4"], ["PB5"]])
    expect.equal("the files cap stops it too", _ids(cl.pack_by_cost(cs, 8, 2)), [["PB1", "PB2"], ["PB3"], ["PB4"], ["PB5"]])
    expect.equal("two unsited clusters are related to nothing", _ids(cl.pack_by_cost([_c("PB1", ["a"], area=""), _c("PB2", ["b"], area="")], 8, 12)),
                 [["PB1"], ["PB2"]])
    expect.equal("nothing to pack is nothing", cl.pack_by_cost([], 8, 12), [])
    one = _c("PB1", ["src/A.cs"])
    expect.equal("a cluster that merges with nothing is returned as it was", cl.pack_by_cost([one], 8, 12), [one])


def case_035_a_union_running_work_holds_is_never_packed_beside_a_free_one(expect):
    """Branch review R1-3: the planner parks every note of a held group, so packing a free union into it makes the free one wait."""
    cs = [_c("PB1", ["src/A.cs"], area="parser"), _c("PB2", ["src/B.cs"], area="parser"), _c("PB3", ["src/C.cs"], area="parser")]
    held_a = lambda claim: "src/A.cs" in claim.files          # running work holds A.cs
    expect.equal("the held union stays its own group; the free unions still pack together",
                 _ids(cl.pack_by_cost(cs, 8, 12, held=held_a)), [["PB1"], ["PB2", "PB3"]])
    expect.equal("with nothing held all three pack", _ids(cl.pack_by_cost(cs, 8, 12)), [["PB1", "PB2", "PB3"]])


def case_036_a_held_member_unit_is_never_split_into_a_bin_beside_a_free_one(expect):
    """kb/Work PB6915: the oversize split (step 1) binned member units first-fit with no hold check, so one note held on
    another account's member parked every free note binned beside it, and wave 20262384 planned no group at all."""
    f = "src/X.cs"
    cs = [_c("PB1 PB2 PB3", [f], members={f: ["T.Held"]}, area=""), _c("PB4", [f], members={f: ["T.B"]}, area=""),
          _c("PB5 PB6", [f], members={f: ["T.C"]}, area="")]
    held = lambda claim: "T.Held" in claim.members.get(f, ())   # running work holds T.Held
    groups = lambda **kw: sorted(sorted(g) for g in _ids(cl.pack_by_cost(cs, 4, 12, **kw)))
    expect.equal("the held unit is its own group; the free unit that first-fit would bin beside it joins the free one",
                 groups(held=held), [["PB1", "PB2", "PB3"], ["PB4", "PB5", "PB6"]])
    expect.equal("with nothing held the split stays first-fit, largest first", groups(),
                 [["PB1", "PB2", "PB3", "PB4"], ["PB5", "PB6"]])


def case_037_a_free_cluster_never_shares_a_group_with_a_held_one_through_a_file(expect):
    """kb/Work PB6971: step 1 united clusters by a shared FILE before asking what running work holds, so a free cluster
    (here one claiming the file WHOLE, as a note with no site block does) was one group with a cluster held on another
    member of that file, and the planner parked both: the file-level hold the owner's rule forbids (PB4452, PB6517)."""
    f = "src/X.cs"
    held_one = _c("PB1", [f, "src/H.cs"], members={f: ["T.A"], "src/H.cs": ["H.Run"]}, area="")
    whole = _c("PB2", [f], area="")                                   # no members: the whole file
    other = _c("PB3", [f, "src/Y.cs"], members={f: ["T.B"]}, area="")
    held = lambda claim: "H.Run" in claim.members.get("src/H.cs", ())   # running work holds H.Run only
    groups = lambda cs, cap, **kw: sorted(sorted(g) for g in _ids(cl.pack_by_cost(cs, cap, 12, **kw)))
    expect.equal("under the cap: the held cluster is its own group, the free ones that share its file run together",
                 groups([held_one, whole, other], 8, held=held), [["PB1"], ["PB2", "PB3"]])
    expect.equal("over the cap: the whole-file claim chains the free clusters to each other, never into the held one's group",
                 groups([held_one, whole, other], 1, held=held), [["PB1"], ["PB2", "PB3"]])
    expect.equal("with nothing held the file still makes them one group", groups([held_one, whole, other], 8),
                 [["PB1", "PB2", "PB3"]])


def case_040_the_area_of_a_group_is_the_one_most_of_its_notes_name(expect):
    c = {"notes": [{"id": "1", "area": "x"}, {"id": "2", "area": "y"}, {"id": "3", "area": "y"}]}
    expect.equal("the most common wins, the first on a tie, none when no note names one",
                 (cl.group_area(c), cl.group_area({"notes": [{"id": "1", "area": "q"}, {"id": "2", "area": "r"}]}),
                  cl.group_area({"notes": [{"id": "1"}]})), ("y", "q", ""))


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
