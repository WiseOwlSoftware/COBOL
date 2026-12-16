#!/usr/bin/env python3
"""Cases of scripts/pipeline/keys.py (DESIGN-pipeline.md 5.2): every key holds the key code and the environment, which no
caller can leave out; a change to the key code changes every key; a key narrows below its floor only by a family's
declaration, with exactly its parts, and a suspended family is keyed at its floor; the store keeps every observation at a
key; the carry rule carries a key only with a PASS and every red or UNJUDGED observation named by a kb/Work defect; a case
with no key runs; the sampling is seeded and per case; an uncarried red where the store carries the key is a key defect; the key code is
closed under import.
Run: python scripts/pipeline/cli.py run --cases selftest:scripts/selftests/pipeline/keys/test_keys.py"""
from __future__ import annotations

import sys
from pathlib import Path

import selftest_cases
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

k = selftest_cases.subject(__file__)   # scripts/pipeline/keys.py
P, O = k.Part, k.Outcome
REPO = selftest_cases.REPO

KC = k.key_code_digest(lambda p: "1" * 40)
ENV = k.environment("dotnet 11.0.100", env={"WISEOWL_COBOL_X": "1", "PATH": "a"})
CONF = {P.FACETS: "f", P.HARNESS: "h", P.EXPECTED: "e", P.OWN: "program-bytes"}


def _keyer(suspended=frozenset(), key_code=KC):
    return k.Keyer(key_code, ENV, frozenset(suspended))


def _store() -> "k.Store":
    return k.Store(Path(scratch_dir("keys-store-")))


def _raised(error, fn) -> bool:
    """Whether `fn()` raises `error`."""
    try:
        fn()
    except error:
        return True
    return False


def _obs(outcome, case="c1", run="r1", defect=""):
    return k.Observation(outcome, case, at="2026-12-15T00:00:00+00:00", run=run, defect=defect)


def case_a_every_key_holds_the_key_code_and_the_environment(expect):
    key = _keyer().floor("c1", "unit", "floor1")
    expect.equal("the Keyer adds the key code and the environment to a floor key",
                 (key.part(P.KEY_CODE), key.part(P.ENVIRONMENT), key.part(P.FLOOR)), (KC, ENV, "floor1"))
    other = k.key_code_digest(lambda p: "2" * 40 if p == "scripts/buildgraph.py" else "1" * 40)
    expect.equal("a change to one key-code file changes every key, floor and narrowed",
                 (_keyer(key_code=other).floor("c1", "unit", "floor1").digest != key.digest,
                  _keyer(key_code=other).narrowed("c1", "conformance-carried", "floor1", CONF).digest
                  != _keyer().narrowed("c1", "conformance-carried", "floor1", CONF).digest),
                 (True, True))
    expect("the key code names this module, impact.py, buildgraph.py, gate_differential.py, build_targets.json and "
           "the traced reads of a self-test", {"scripts/pipeline/keys.py", "scripts/pipeline/impact.py",
                                               "scripts/buildgraph.py", "scripts/gate_differential.py",
                                               "scripts/build_targets.json", "scripts/self_test_inputs.py"}
           <= set(k.KEY_CODE), repr(k.KEY_CODE))
    expect.equal("the environment reads WISEOWL_COBOL_* variables and the .NET builds, not PATH",
                 (k.environment("dotnet 11.0.100", env={"WISEOWL_COBOL_X": "2", "PATH": "a"}) != ENV,
                  k.environment("d", env={"WISEOWL_COBOL_X": "1", "PATH": "b"})
                  == k.environment("d", env={"WISEOWL_COBOL_X": "1", "PATH": "a"}),
                  k.environment("d2", env={}) != k.environment("d", env={})),
                 (True, True, True))
    expect.equal("a plumbing variable (a lease id, a run's ledger file) is no part of the environment: two gates on one "
                 "host key alike",
                 [k.environment("d", env={"WISEOWL_COBOL_X": "1", name: "gate-1"})
                  == k.environment("d", env={"WISEOWL_COBOL_X": "1", name: "gate-2"}) for name in k.NOT_ENVIRONMENT],
                 [True] * len(k.NOT_ENVIRONMENT))
    import os  # noqa: PLC0415
    here = os.getcwd()
    try:
        os.chdir(Path(__file__).parent)
        elsewhere = k.environment("d", env={})
    finally:
        os.chdir(here)
    expect.equal("the working directory is no part of the environment: every checkout of a host shares its keys",
                 elsewhere, k.environment("d", env={}))
    expect.equal("the case is in its key: two cases of one target never share a key",
                 _keyer().floor("c2", "unit", "floor1").digest != key.digest, True)
    expect("an empty part is refused", _raised(k.KeyRefused, lambda: _keyer().floor("c1", "unit", "")))


def case_b_a_key_narrows_only_by_a_declaration(expect):
    kr = _keyer()
    expect("a family with no declaration cannot narrow (it is keyed at its floor)",
           _raised(k.KeyRefused, lambda: kr.narrowed("c1", "unit", "floor1", {P.FACETS: "f", P.OWN: "o"})))
    expect("a declared family given other parts than its declaration's is refused",
           _raised(k.KeyRefused,
                   lambda: kr.narrowed("c1", "conformance-carried", "floor1", {P.FACETS: "f", P.OWN: "o"})))
    narrow = kr.narrowed("c1", "conformance-carried", "floor1", CONF)
    expect.equal("a narrowed key has no floor part and says it is narrowed",
                 (narrow.narrowed, narrow.part(P.FLOOR), narrow.part(P.OWN)), (True, None, "program-bytes"))
    expect.equal("a narrowed key does not move with the floor; a floor key does",
                 (kr.narrowed("c1", "conformance-carried", "floor2", CONF).digest == narrow.digest,
                  kr.floor("c1", "conformance-carried", "floor2").digest
                  == kr.floor("c1", "conformance-carried", "floor1").digest),
                 (True, False))
    held = _keyer({"conformance-carried"}).narrowed("c1", "conformance-carried", "floor1", CONF)
    expect.equal("a suspended family is keyed at its floor: the floor key exactly",
                 (held.narrowed, held.digest), (False, kr.floor("c1", "conformance-carried", "floor1").digest))
    expect.equal("the declarations hold the module's rules", k.self_check(), [])
    bad = k.Declaration("x", frozenset({P.FLOOR, P.OWN}), "", "")
    k.DECLARATIONS["x"] = bad
    try:
        expect.equal("a declaration with no drift test, requiring the floor and no facets, is named three times",
                     len(k.self_check()), 3)
    finally:
        del k.DECLARATIONS["x"]


def case_c_the_carry_rule(expect):
    rows = [
        ("no observation: runs", [], False),
        ("a PASS: carries", [_obs(O.PASS)], True),
        ("a PASS and a RED: runs", [_obs(O.PASS), _obs(O.RED)], False),
        ("a RED, then a PASS (a flake): runs", [_obs(O.RED), _obs(O.PASS)], False),
        ("a PASS and an UNJUDGED: runs", [_obs(O.PASS), _obs(O.UNJUDGED)], False),
        ("a RED named by a defect, then a PASS: carries", [_obs(O.RED), _obs(O.NAMED, defect="PB1"), _obs(O.PASS)],
         True),
        ("a PASS, a RED, the RED named: carries (the earlier PASS stands)",
         [_obs(O.PASS), _obs(O.RED), _obs(O.NAMED, defect="PB1")], True),
        ("a named RED and a RED after the naming: runs",
         [_obs(O.PASS), _obs(O.RED), _obs(O.NAMED, defect="PB1"), _obs(O.RED)], False),
        ("a named RED and no PASS: runs", [_obs(O.RED), _obs(O.NAMED, defect="PB1")], False),
    ]
    for label, obs, want in rows:
        expect.equal(label, k.carry(obs).carries, want)
    expect.equal("the reason names the unnamed observations",
                 "no kb/Work defect names them" in k.carry([_obs(O.PASS), _obs(O.RED)]).why, True)


def case_d_the_store_keeps_every_observation(expect):
    store = _store()
    key = _keyer().floor("c1", "unit", "floor1")
    for o in (_obs(O.PASS), _obs(O.RED, run="r2"), _obs(O.PASS, run="r3")):
        store.record(key, o)
    expect.equal("every observation, in the order written", [o.outcome for o in store.observations(key)],
                 [O.PASS, O.RED, O.PASS])
    expect.equal("a red among them: the key does not carry", store.carry(key).carries, False)
    store.name(key, "PB7203", run="r4")
    expect.equal("named by a defect: it carries", store.carry(key).carries, True)
    path = store.path(key.digest)
    with open(path, "a", encoding="utf-8", newline="\n") as fh:
        fh.write('{"schema": 99, "outcome": "RED", "case": "c1"}\nnot json\n')
    expect.equal("a line of another schema, or no JSON, is no observation", store.carry(key).carries, True)
    expect("an observation of another case at this key is refused",
           _raised(ValueError, lambda: store.record(key, _obs(O.PASS, case="c2"))))
    expect("a NAMED observation names a kb/Work defect",
           _raised(ValueError, lambda: store.record(key, _obs(O.NAMED, defect="flaky"))))
    expect.equal("an unwritten key has no observation", store.observations(_keyer().floor("c9", "unit", "f")), [])
    detailed = k.Observation(O.PASS, "c1", run="r5", detail={"reads": {"a.py": "1" * 40}})
    store.record(key, detailed)
    expect.equal("an observation keeps its family's detail", store.observations(key)[-1].detail,
                 {"reads": {"a.py": "1" * 40}})


def case_da_a_traced_case_is_indexed_by_case(expect):
    store = _store()
    kr = _keyer()
    keys_ = [kr.narrowed("scripts/t.py", "selftest", "tree", {P.FACETS: "windows", P.OWN: f"reads{i}"})
             for i in range(k.HISTORY_KEEP + 2)]
    expect.equal("an untraced record is in no case's history", (store.record(keys_[0], _obs(O.PASS, "scripts/t.py")),
                                                                store.history("selftest", "scripts/t.py"))[1], [])
    store.record(keys_[0], _obs(O.PASS, "scripts/t.py"), index=True)
    store.record(keys_[1], _obs(O.PASS, "scripts/t.py"), index=True)
    store.record(keys_[0], _obs(O.PASS, "scripts/t.py", run="r2"), index=True)
    expect.equal("the history lists each key once, newest first", store.history("selftest", "scripts/t.py"),
                 [keys_[0].digest, keys_[1].digest])
    expect.equal("a digest from the history reads its observations", len(store.at(keys_[0].digest, "scripts/t.py")), 3)
    expect.equal("another family's case of the same name has its own history", store.history("audit", "scripts/t.py"),
                 [])
    for key in keys_[2:]:
        store.record(key, _obs(O.PASS, "scripts/t.py"), index=True)
    hist = store.history("selftest", "scripts/t.py")
    expect.equal("the history keeps the newest HISTORY_KEEP keys",
                 (len(hist), hist[0], keys_[1].digest in hist), (k.HISTORY_KEEP, keys_[-1].digest, False))
    expect.equal("a key dropped from the history is removed with its observations",
                 (store.path(keys_[1].digest).exists(), store.path(keys_[-1].digest).exists()), (False, True))


def case_db_the_store_prunes_what_no_writer_wrote_for_prune_days_once_a_day(expect):
    import os
    store = k.Store(scratch_dir("keys-prune-"))
    ky = k.Keyer("k" * 64, "e" * 64)
    old_key, new_key = ky.floor("t/old", "conformance", "f" * 64), ky.floor("t/new", "conformance", "f" * 64)
    store.record(old_key, k.Observation(k.Outcome.PASS, "t/old"))
    store.record(new_key, k.Observation(k.Outcome.PASS, "t/new"))
    now = store.path(new_key.digest).stat().st_mtime
    os.utime(store.path(old_key.digest), (now - (k.PRUNE_DAYS + 1) * 86400,) * 2)
    first = store.prune(now)
    old_gone, new_kept = not store.carry(old_key).carries, store.carry(new_key).carries
    store.record(old_key, k.Observation(k.Outcome.PASS, "t/old"))
    os.utime(store.path(old_key.digest), (now - (k.PRUNE_DAYS + 1) * 86400,) * 2)
    again = store.prune(now + 3600)
    expect.equal("a file not written for PRUNE_DAYS is removed and a recent one kept; a second prune within the day "
                 "does nothing", (first, old_gone, new_kept, again, store.path(old_key.digest).is_file()),
                 (1, True, True, None, True))
    expect.equal("past the day it prunes again", store.prune(now + 86400 + 1), 1)


def case_e_decisions_and_the_sampling(expect):
    store = _store()
    kr = _keyer()
    keys = {f"c{i}": kr.floor(f"c{i}", "unit", "floor1") for i in range(2000)}
    for c, key in keys.items():
        store.record(key, _obs(O.PASS, case=c))
    store.record(keys["c0"], _obs(O.RED, case="c0", run="r2"))
    cases = {**keys, "new": kr.floor("new", "unit", "floor1"), "keyless": None}
    d = k.decide(cases, store, seed="head-1")
    expect.equal("a case with no key runs, saying so", (d["keyless"].runs, d["keyless"].why), (True, "no declared key"))
    expect.equal("a case with no observation at its key runs", d["new"].runs, True)
    expect.equal("a case red at its key runs", d["c0"].runs, True)
    sampled = {c for c, x in d.items() if x.sampled}
    expect.equal("the sampling draws only carried cases, and each runs", all(d[c].runs for c in sampled)
                 and "c0" not in sampled and "new" not in sampled, True)
    expect.equal("about 2 % of 1,999 carried cases are drawn (20 to 60)", 20 <= len(sampled) <= 60, True)
    expect.equal("the same seed draws the same cases; another seed others",
                 ({c for c, x in k.decide(cases, store, seed="head-1").items() if x.sampled} == sampled,
                  {c for c, x in k.decide(cases, store, seed="head-2").items() if x.sampled} != sampled),
                 (True, True))
    expect.equal("a rate of 0 draws none, 1 draws all",
                 (len(k.sample(list(keys), "s", 0.0)), len(k.sample(list(keys), "s", 1.0))), (0, 2000))
    expect("a rate outside 0..1 is refused", _raised(ValueError, lambda: k.sample([], "s", 2.0)))


def case_f_a_key_defect(expect):
    store = _store()
    kr = _keyer()
    carried = kr.narrowed("c1", "conformance-carried", "floor1", CONF)
    store.record(carried, _obs(O.PASS))
    fresh = kr.floor("c2", "unit", "floor1")
    uncarried = [(carried, _obs(O.RED, run="nightly-1")), (fresh, _obs(O.RED, case="c2", run="nightly-1")),
                 (carried, _obs(O.UNJUDGED, run="nightly-1"))]
    found = k.key_defects(uncarried, store)
    expect.equal("a RED uncarried where the store carries the key is a key defect; a RED at a key with no PASS is "
                 "not (it is an ordinary red), nor is an UNJUDGED (it judged nothing)",
                 [(d.case, d.family, d.narrowed, d.run) for d in found],
                 [("c1", "conformance-carried", True, "nightly-1")])
    store.record(carried, _obs(O.RED, run="nightly-1"))
    expect.equal("the uncarried observation itself, once stored, does not hide the defect",
                 [d.case for d in k.key_defects([(carried, _obs(O.RED, run="nightly-1"))], store)], ["c1"])


def case_g_a_suspended_family(expect):
    store = _store()
    s = k.Suspensions(store)
    s.suspend("conformance-carried", "PB9001", "the nightly found c1 red uncarried")
    s.suspend("conformance-carried", "PB9002", "a second defect")
    s.resume("conformance-carried", "PB9001", "its fix landed")
    expect.equal("a family stays suspended while any of its defects is open", s.suspended(),
                 {"conformance-carried": ("PB9002",)})
    s.resume("conformance-carried", "PB9002", "its fix landed")
    expect.equal("resumed when every defect's fix landed", s.suspended(), {})
    expect("a suspension names a kb/Work defect", _raised(ValueError, lambda: s.suspend("x", "soon", "why")))


def _local_imports(rel: str) -> set[str]:
    """Every module of the repository the file `rel` imports, anywhere in it, as a repository path."""
    import ast  # noqa: PLC0415
    path = REPO / rel
    found: set[str] = set()

    def resolve(name: str) -> str | None:
        for base in (path.parent, REPO / "scripts"):
            target = base.joinpath(*name.split("."))
            for cand in (target.with_suffix(".py"), target / "__init__.py"):
                if cand.is_file():
                    return cand.relative_to(REPO).as_posix()
        return None

    for node in ast.walk(ast.parse(path.read_text(encoding="utf-8"))):
        names = []
        if isinstance(node, ast.Import):
            names = [a.name for a in node.names]
        elif isinstance(node, ast.ImportFrom) and node.level == 0 and node.module:
            names = [f"{node.module}.{a.name}" for a in node.names] + [node.module]
        for name in names:
            if (hit := resolve(name)) is not None and hit != rel:
                found.add(hit)
                if isinstance(node, ast.ImportFrom):
                    break
    return found


def case_h_the_key_code_is_closed_under_import(expect):
    code = [p for p in k.KEY_CODE if p.endswith(".py")]
    expect.equal("every key-code file is tracked", [p for p in k.KEY_CODE if not (REPO / p).is_file()], [])
    expect.equal("no module is both key code and not", sorted(set(k.KEY_CODE) & set(k.NOT_KEY_CODE)), [])
    missing = sorted(f"{rel} imports {m}" for rel in code for m in _local_imports(rel)
                     if m not in k.KEY_CODE and m not in k.NOT_KEY_CODE)
    expect.equal("every module a key-code module imports is key code or says why it decides no key", missing, [])
    imported = {m for rel in code for m in _local_imports(rel)}
    expect.equal("every NOT_KEY_CODE entry is imported by key code (a stale entry exempts nothing)",
                 sorted(set(k.NOT_KEY_CODE) - imported), [])
    expect("the drift test sees an import: buildgraph imports lane_classification and test_population",
           {"scripts/lane_classification.py", "scripts/test_population.py"} <= _local_imports("scripts/buildgraph.py"),
           repr(sorted(_local_imports("scripts/buildgraph.py"))))


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
