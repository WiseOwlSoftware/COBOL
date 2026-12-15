#!/usr/bin/env python3
"""Cases of scripts/pipeline/keys.py (DESIGN-pipeline.md 5.2): every key holds the key code and the environment, which no
caller can leave out; a change to the key code changes every key; a key narrows below its floor only by a family's
declaration, with exactly its parts, and a suspended family is keyed at its floor; the store keeps every observation at a
key; the carry rule carries a key only with a PASS and every red or UNJUDGED observation named by a kb/Work defect; a case
with no key runs; the sampling is seeded and per case; an uncarried red where the store carries the key is a key defect.
Run: python scripts/pipeline/cli.py run --cases selftest:scripts/selftests/pipeline/keys/test_keys.py"""
from __future__ import annotations

import sys
from pathlib import Path

import selftest_cases
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

k = selftest_cases.subject(__file__)   # scripts/pipeline/keys.py
P, O = k.Part, k.Outcome

KC = k.key_code_digest(lambda p: "1" * 40)
ENV = k.environment("dotnet 11.0.100", env={"WISEOWL_COBOL_X": "1", "PATH": "a"}, cwd="/r")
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
    expect.equal("the key code names this module, impact.py, buildgraph.py, gate_differential.py, build_targets.json",
                 set(k.KEY_CODE), {"scripts/pipeline/keys.py", "scripts/pipeline/impact.py", "scripts/buildgraph.py",
                                   "scripts/gate_differential.py", "scripts/build_targets.json"})
    expect.equal("the environment reads WISEOWL_COBOL_* variables and the working directory, not PATH",
                 (k.environment("d", env={"WISEOWL_COBOL_X": "2", "PATH": "a"}, cwd="/r") != ENV,
                  k.environment("d", env={"WISEOWL_COBOL_X": "1", "PATH": "b"}, cwd="/r")
                  == k.environment("d", env={"WISEOWL_COBOL_X": "1", "PATH": "a"}, cwd="/r"),
                  k.environment("d", env={}, cwd="/s") != k.environment("d", env={}, cwd="/r")),
                 (True, True, True))
    expect.equal("the case is in its key: two cases of one target never share a key",
                 _keyer().floor("c2", "unit", "floor1").digest != key.digest, True)
    expect("an empty part is refused", _raised(k.KeyRefused, lambda: _keyer().floor("c1", "unit", "")))


def case_b_a_key_narrows_only_by_a_declaration(expect):
    kr = _keyer()
    expect("a family with no declaration cannot narrow (it is keyed at its floor)",
           _raised(k.KeyRefused, lambda: kr.narrowed("c1", "audit", "floor1", {P.FACETS: "f", P.OWN: "o"})))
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


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
