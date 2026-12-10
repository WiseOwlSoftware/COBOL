#!/usr/bin/env python3
"""Cases of clusters.member_units and clusters.pack_by_cost (kb/Work PB6357 item 2, grouping by cost; kb/Work PB6985, the
owner's rule that only a shared MEMBER makes two pieces of work one, kb/Work PB6517): the one hard rule (clusters whose
claims share a member are one unit, transitively, never split), the packing PREFERENCE (a shared file first, then a shared
area, within the notes and files caps), what an unknown claim does (a file claimed whole meets nothing), and, over claims
generated at random, the properties: every note is packed once, no two groups share a member, and only a single member
unit is ever over a cap.
Run: python scripts/self_tests.py --only scripts/selftests/orchestrator/clusters/test_pack.py"""
from __future__ import annotations

import random
import sys

import selftest_cases
from standard_streams import ensure_utf8

cl = selftest_cases.subject(__file__)   # scripts/orchestrator/clusters.py
import source_units  # noqa: E402  (scripts/arch/: the unit match the oracle reads)


def _c(notes: str, files: list[str], area: str = "a", members: dict | None = None, harm: int = 1) -> dict:
    return {"file": files[0], "harm": harm, "files": files, "members": members or {},
            "notes": [{"id": n, "area": area, "harm": harm, "title": ""} for n in notes.split()]}


def _ids(groups: list[dict]) -> list[list[str]]:
    return [[n["id"] for n in g["notes"]] for g in groups]


def _share_member(a: dict, b: dict) -> bool:
    """THE ORACLE, written from the rule and not from `hold`: two clusters share a member when they name members of one
    file that is not prose and a member of one matches a member of the other (source_units.match)."""
    return any(not source_units.is_prose(f) and f in b.get("members", {})
               and any(source_units.match(x, y) for x in ms for y in b["members"][f])
               for f, ms in a.get("members", {}).items())


def case_010_same_member_work_is_one_unit_a_shared_file_is_only_a_preference(expect):
    f = "src/X.cs"
    a = _c("PB1", [f], members={f: ["T.A"]}, area="")
    b = _c("PB2", [f], members={f: ["T.B"]}, area="")
    expect.equal("two clusters on different MEMBERS of one file pack into one group while it has room (the preference)",
                 _ids(cl.pack_by_cost([a, b], 8, 12)), [["PB1", "PB2"]])
    expect.equal("... and past the cap they run side by side: a shared file never forces two clusters together",
                 _ids(cl.pack_by_cost([_c("PB1 PB2", [f], members={f: ["T.A"]}, area=""),
                                       _c("PB3 PB4", [f], members={f: ["T.B"]}, area="")], 3, 12)),
                 [["PB1", "PB2"], ["PB3", "PB4"]])
    same = [_c("PB1 PB2", [f], members={f: ["T.A"]}, area=""), _c("PB3 PB4", ["src/Y.cs"], area=""),
            _c("PB5 PB6", [f], members={f: ["A"]}, area="")]
    expect.equal("two clusters on ONE member (qualified or bare) are one group even past the cap; the unit never splits",
                 _ids(cl.pack_by_cost(same, 3, 12)), [["PB1", "PB2", "PB5", "PB6"], ["PB3", "PB4"]])
    chain = [_c("PB1", [f], members={f: ["T.A"]}, area=""), _c("PB2", ["src/Y.cs"], members={"src/Y.cs": ["U.B"]}, area=""),
             _c("PB3", [f, "src/Y.cs"], members={f: ["T.A"], "src/Y.cs": ["U.B"]}, area="")]
    expect.equal("the member units are transitive: PB3 shares T.A with PB1 and U.B with PB2, so the three are one unit, "
                 "fused at the place of the first", [_ids(u) for u in cl.member_units(chain)], [[["PB1"], ["PB2"], ["PB3"]]])
    expect.equal("... packed as one group past a cap of 2", _ids(cl.pack_by_cost(chain, 2, 12)), [["PB1", "PB2", "PB3"]])
    merged = cl.pack_by_cost([a, b], 8, 12)[0]
    expect.equal("the merged group claims the union of the files and members, the highest harm, the first primary file",
                 (merged["files"], merged["members"], merged["harm"], merged["file"]),
                 (["src/X.cs"], {"src/X.cs": ["T.A", "T.B"]}, 1, "src/X.cs"))


def case_020_an_unknown_claim_meets_nothing(expect):
    f = "src/X.cs"
    whole = [_c("PB1 PB2 PB3", [f], area=""), _c("PB4 PB5 PB6", [f], area="")]
    expect.equal("clusters that claim one file WHOLE (no members: an unknown claim) are no unit: past the cap they are two "
                 "groups, never one held over it", _ids(cl.pack_by_cost(whole, 4, 12)), [["PB1", "PB2", "PB3"], ["PB4", "PB5", "PB6"]])
    expect.equal("... and a whole claim beside a member claim on one file meets it neither",
                 [len(u) for u in cl.member_units([_c("PB1", [f], area=""), _c("PB2", [f], members={f: ["T.A"]}, area="")])],
                 [1, 1])
    expect.equal("a cluster is never split, even past the cap on its own", _ids(cl.pack_by_cost([_c("PB1 PB2 PB3", [f])], 2, 12)),
                 [["PB1", "PB2", "PB3"]])


def case_030_the_packing_prefers_a_shared_file_then_a_shared_area_within_the_caps(expect):
    cs = [_c("PB1", ["src/A.cs"], area="parser"), _c("PB2", ["src/B.cs"], area="parser"), _c("PB3", ["src/C.cs"], area="emitter"),
          _c("PB4", ["src/D.cs"], area="parser"), _c("PB5", ["src/E.cs"], area="")]
    expect.equal("clusters of the SAME area merge (fewer, larger groups); another area and an unsited one stay apart",
                 _ids(cl.pack_by_cost(cs, 8, 12)), [["PB1", "PB2", "PB4"], ["PB3"], ["PB5"]])
    expect.equal("the notes cap stops the packing", _ids(cl.pack_by_cost(cs, 2, 12)),
                 [["PB1", "PB2"], ["PB3"], ["PB4"], ["PB5"]])
    expect.equal("the files cap stops it too", _ids(cl.pack_by_cost(cs, 8, 2)), [["PB1", "PB2"], ["PB3"], ["PB4"], ["PB5"]])
    pref = [_c("PB1", ["src/A.cs"], area="parser"), _c("PB2", ["src/B.cs"], area="emitter"),
            _c("PB3", ["src/B.cs"], area="parser")]
    expect.equal("a shared FILE is preferred over a shared area: PB3 joins PB2's group on src/B.cs, not PB1's area",
                 _ids(cl.pack_by_cost(pref, 8, 12)), [["PB1"], ["PB2", "PB3"]])
    expect.equal("two unsited clusters are related to nothing", _ids(cl.pack_by_cost([_c("PB1", ["a"], area=""), _c("PB2", ["b"], area="")], 8, 12)),
                 [["PB1"], ["PB2"]])
    expect.equal("nothing to pack is nothing", cl.pack_by_cost([], 8, 12), [])
    one = _c("PB1", ["src/A.cs"])
    expect.equal("a cluster that merges with nothing is returned as it was", cl.pack_by_cost([one], 8, 12), [one])


def case_040_the_area_of_a_group_is_the_one_most_of_its_notes_name(expect):
    c = {"notes": [{"id": "1", "area": "x"}, {"id": "2", "area": "y"}, {"id": "3", "area": "y"}]}
    expect.equal("the most common wins, the first on a tie, none when no note names one",
                 (cl.group_area(c), cl.group_area({"notes": [{"id": "1", "area": "q"}, {"id": "2", "area": "r"}]}),
                  cl.group_area({"notes": [{"id": "1"}]})), ("y", "q", ""))


def case_050_over_generated_claims_only_a_shared_member_makes_two_clusters_one(expect):
    rng = random.Random(6985)
    files, members, areas = ["src/a.cs", "src/b.cs", "src/c.cs", "docs/d.md"], ["T.A", "T.B", "T", "U.A"], ["p", "q", ""]
    bad: list[str] = []
    packed_with_room = same_file_units = 0
    for trial in range(400):
        clusters = []
        for k in range(rng.randint(1, 8)):
            fs = rng.sample(files, rng.randint(1, 2))
            ms = {f: rng.sample(members, rng.randint(1, 2)) for f in fs if rng.random() > 0.35}
            clusters.append(_c(" ".join(f"PB{10 * k + j}" for j in range(rng.randint(1, 3))), fs, rng.choice(areas), ms))
        notes_limit, files_limit = rng.randint(1, 7), rng.randint(1, 4)
        groups = cl.pack_by_cost(clusters, notes_limit, files_limit)
        got = sorted(n for g in _ids(groups) for n in g)
        if got != sorted(n["id"] for c in clusters for n in c["notes"]):
            bad.append(f"trial {trial}: a note was lost or packed twice")
        home = {n["id"]: k for k, g in enumerate(groups) for n in g["notes"]}
        for i, a in enumerate(clusters):
            for b in clusters[i + 1:]:
                if _share_member(a, b) and home[a["notes"][0]["id"]] != home[b["notes"][0]["id"]]:
                    bad.append(f"trial {trial}: {_ids([a, b])} share a member but are packed apart")
        for x, gx in enumerate(groups):
            for gy in groups[x + 1:]:
                if _share_member(gx, gy):
                    bad.append(f"trial {trial}: two groups share a member (check_practices O2 would refuse the wave)")
            parts = [c for c in clusters if home[c["notes"][0]["id"]] == x]
            over = len(gx["notes"]) > notes_limit or len(gx["files"]) > files_limit
            if over and len(parts) > 1 and len(cl.member_units(parts)) > 1:
                bad.append(f"trial {trial}: group {_ids([gx])} is over a cap yet holds more than one member unit")
            if len(parts) > 1 and len(cl.member_units(parts)) > 1:
                packed_with_room += 1
        units = cl.member_units(clusters)
        if any(not _share_member(a, b) and set(a["files"]) & set(b["files"])
               for u in units for v in units if u is not v for a in u for b in v):
            same_file_units += 1
    expect.equal("every note packed once; clusters that share a member in one group; no two groups share a member; a group "
                 "over a cap is one member unit", bad[:3], [])
    expect("the generator exercised the preference packing and same-file clusters that are separate units",
           packed_with_room > 100 and same_file_units > 50,
           f"{packed_with_room} preference packs, {same_file_units} trials with same-file separate units")


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
