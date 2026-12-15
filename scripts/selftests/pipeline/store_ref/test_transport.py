#!/usr/bin/env python3
"""Cases of the store ref (scripts/pipeline/store_ref.py; DESIGN-test-build-ci.md 3.14.14), end to end on fixtures (a
bare remote, a publishing clone, a second publisher and a blob:none clone as CI checks out), never the live repository
or its remote: a target record of the one store (`keys.Store.record_target`) published from the host is read back by a
partial clone with only the published fields; a record is held to `keys.is_pass`; two publishers' records are a union;
a lost lease re-reads and re-sends; a record past PRUNE_DAYS is pruned.
Run: python scripts/self_tests.py --only scripts/selftests/pipeline/store_ref/test_transport.py"""
from __future__ import annotations

import subprocess
import sys
from datetime import datetime, timedelta, timezone

import selftest_cases
from scratch_repo import ScratchRepo, scratch_dir
from standard_streams import ensure_utf8

store_ref = selftest_cases.subject(__file__)   # scripts/pipeline/store_ref.py
keys, git = store_ref.keys, store_ref.git

NOW = datetime(2026, 11, 10, 12, 0, tzinfo=timezone.utc)
STAMP = f"{NOW:%Y-%m-%dT%H:%M:%SZ}"
FACETS = {"platform": "windows", "configuration": "Debug", "toolchain": "t1"}
K1, K2, K3, K4 = "1" * 64, "2" * 64, "3" * 64, "4" * 64
TARGETS = ("conformance", "unit")


def _fixture():
    root = scratch_dir("store-ref-")
    host = ScratchRepo.init(root / "t-host")
    remote = host.origin(root / "t-remote.git")
    remote.git("config", "uploadpack.allowFilter", "true")
    host.commit("base", {"src/A.cs": "class A {}\n"})
    host.git("push", "-q", "origin", "HEAD:refs/heads/main")
    ci = ScratchRepo.clone(f"file://{remote.path.as_posix()}", root / "t-ci")
    ci.git("config", "remote.origin.partialclonefilter", "blob:none")   # the partial clone CI's `changes` checkout is
    ci.git("config", "remote.origin.promisor", "true")
    return root, host, ci


def _unit(store: keys.Store, k: str, run: str) -> None:
    store.record_target("unit", k, {"assembly": "Unit", "facets": FACETS, "run": run, "head": "e" * 40,
                                    "tree": "b" * 40, "when": STAMP, "counts": {"ran": 4}})


def case_a_a_record_published_from_the_store_is_read_back_by_a_partial_clone(expect):
    root, host, ci = _fixture()
    store = keys.Store(root / "t-store")
    store.record_target("conformance", K1, {
        "assembly": "Conformance", "facets": FACETS, "worktree": "E:/secret/wt", "evidence": "E:/secret/wt/run",
        "run": "000007", "head": "f" * 40, "tree": "a" * 40, "when": STAMP,
        "counts": {"discovered": 9, "ran": 9, "skipped": 0, "carried": 0}})
    said: list[str] = []
    first = store_ref.publish(host.path, store, TARGETS, "origin", NOW, say=said.append)
    got = store_ref.fetch_published(ci.path, "origin")
    rec = got.target_record("conformance", K1) or {}
    expect.equal("the record comes back with the published fields only (no worktree or evidence path)",
                 (got.commit == first, sorted(rec)),
                 (True, sorted(("assembly", "counts", "facets", "head", "key", "result", "run", "target", "tree",
                                "when"))))
    expect("at its key and at no other",
           got.target_record("conformance", K2) is None and got.target_record("unit", K1) is None, sorted(got.records))
    expect("the store holds it as its target record", store.target_record("conformance", K1) is not None)


def case_b_a_record_read_from_the_ref_is_held_to_the_stores_one_rule(expect):
    forged = store_ref.Published({("unit", K1): {"target": "unit", "key": K2, "result": "pass"},
                                  ("conformance", K1): {"target": "conformance", "key": K1, "result": "red"}}, "x")
    expect("one filed under a key it does not name, or one that is not a pass, is no pass",
           forged.target_record("unit", K1) is None and forged.target_record("conformance", K1) is None)


def case_c_two_publishers_are_a_union_and_a_lost_lease_re_reads(expect):
    root, host, ci = _fixture()
    said: list[str] = []
    first_store = keys.Store(root / "t-store")
    first_store.record_target("conformance", K1, {"assembly": "Conformance", "facets": FACETS, "run": "000007",
                                                  "head": "f" * 40, "tree": "a" * 40, "when": STAMP})
    first = store_ref.publish(host.path, first_store, TARGETS, "origin", NOW, say=said.append)
    other = keys.Store(root / "t-store-2")
    _unit(other, K2, "000002")
    second = store_ref.publish(host.path, other, TARGETS, "origin", NOW, say=said.append)
    both = store_ref.fetch_published(ci.path, "origin")
    stale = git.run("push", "--quiet", f"--force-with-lease={store_ref.STORE_REF}:{first}", "origin",
                    f"{store_ref.write_records(host.path, {})}:{store_ref.STORE_REF}", check=False, text=False,
                    cwd=host.path)
    again = store_ref.publish(host.path, other, TARGETS, "origin", NOW, say=said.append)
    expect("two publishers' records are a union on the ref; a push leased on a commit the ref no longer names is "
           "refused; publishing nothing new pushes nothing",
           set(both.records) == {("conformance", K1), ("unit", K2)} and stale.returncode != 0 and again == second
           and any("nothing pushed" in s for s in said), f"{sorted(both.records)} {stale.returncode} {said}")
    mine, racer = keys.Store(root / "t-store-mine"), keys.Store(root / "t-store-racer")
    _unit(mine, K3, "000003")
    _unit(racer, K4, "000004")
    real_run, raced = git.run, []

    def racing_run(*args, **kw) -> subprocess.CompletedProcess:
        if args[:1] == ("push",) and not raced:
            raced.append(True)
            git.run = real_run
            try:
                store_ref.publish(host.path, racer, TARGETS, "origin", NOW, say=said.append)
            finally:
                git.run = racing_run
        return real_run(*args, **kw)

    git.run = racing_run
    try:
        recovered = store_ref.publish(host.path, mine, TARGETS, "origin", NOW, say=said.append)
    finally:
        git.run = real_run
    after = store_ref.fetch_published(ci.path, "origin")
    expect("a publisher that loses its lease mid-publish re-reads and re-sends: the ref holds both and every earlier",
           bool(raced) and recovered == after.commit and any("re-reading" in s for s in said)
           and set(after.records) == {("conformance", K1), ("unit", K2), ("unit", K3), ("unit", K4)},
           f"{raced} {recovered} {after.commit} {sorted(after.records)}")
    later = store_ref.publish(host.path, keys.Store(root / "t-store-empty"), TARGETS, "origin",
                              NOW + timedelta(days=store_ref.PRUNE_DAYS + 1), say=said.append)
    pruned = store_ref.fetch_published(ci.path, "origin")
    expect("a record older than PRUNE_DAYS is pruned, leaving the ref on an empty tree",
           later is not None and pruned.commit == later and pruned.records == {}
           and store_ref.remote_store_commit(ci.path, "origin") == later, f"{later} {pruned.commit}")


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
