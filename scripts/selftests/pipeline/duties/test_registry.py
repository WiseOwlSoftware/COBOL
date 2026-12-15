#!/usr/bin/env python3
"""Cases of scripts/pipeline/duties.py (DESIGN-pipeline.md 5.3, section 6): the real registry holds every rule and maps
every id of the inventory it replaced; a duty with no owner, a duty with two owners, two duties naming one effect, a step
no duty names, a step owner the design does not name and an inventory id neither mapped nor retired are each refused; a
person's tool and a built step's code are held to the code; the documents' sections and section 6 are held to the data;
and the overdue report prints every unchecked duty, never reads it as on time.
Run: python scripts/self_tests.py --only scripts/selftests/pipeline/duties/test_registry.py"""
from __future__ import annotations

import copy
import json
import sys

import selftest_cases
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

du = selftest_cases.subject(__file__)   # scripts/pipeline/duties.py


def _step(i: str, step: str, effect: str) -> dict:
    return {"id": i, "duty": f"duty {i}", "kind": "step", "step": step, "trigger": "t", "effect": effect,
            "deadline": "d", "overdue": "o"}


def _rows() -> list[dict]:
    """A small valid registry: two steps, one person, one outside owner, one retired duty."""
    return [
        _step("S01", "alpha", "the alpha effect"),
        _step("S02", "beta", "the beta effect"),
        {"id": "L01", "duty": "release", "kind": "person", "person": "the operator", "via": ["pipeline release"],
         "trigger": "t", "effect": "a hold is released", "deadline": "d", "overdue": "o"},
        {"id": "E01", "duty": "probe", "kind": "outside", "system": "the session", "document": "OWN.md",
         "section": "Start here", "trigger": "t", "effect": "the probe runs", "deadline": "d", "overdue": "o"},
        {"id": "E02", "duty": "handoff", "kind": "retired", "reason": "no units"},
    ]


STEPS = {"alpha": du.Step("5.1", 8), "beta": du.Step("5.10", 9)}
BEFORE = ["S01", "S02", "L01", "E01", "E02"]


def _findings(rows: list[dict], before=BEFORE, steps=STEPS) -> list[str]:
    duties, bad = du.parse(rows)
    return bad + du.findings(duties, before, steps)


def case_a_real_registry_holds_every_rule(expect):
    duties, bad = du.load()
    expect.equal("every row of duties.json declares one owner", bad, [])
    before = du.before_ids()
    expect.equal("the inventory the registry replaced holds 72 duties", len(before), 72)
    expect.equal("the registry breaks no rule and maps every inventory id", du.findings(duties, before), [])
    expect.equal("every person's tool exists and every built step names its duties", du.code_findings(duties), [])
    expect.equal("the registry's duties by owner kind", du.counts(duties), "43 step, 9 person, 11 outside, 9 retired")
    expect("every step of STEPS names a build step of section 8 (1 to 10)",
           all(1 <= s.build <= 10 for s in du.STEPS.values()))


def case_b_fixture_registry_is_clean(expect):
    expect.equal("the fixture registry breaks no rule", _findings(_rows()), [])


def case_c_duty_with_no_owner_refused(expect):
    for label, mutate in (
        ("no kind", lambda r: r.pop("kind")),
        ("an unknown kind", lambda r: r.update(kind="nobody")),
        ("a step owner with no step", lambda r: r.pop("step")),
        ("a step owner with an empty step", lambda r: r.update(step="  ")),
    ):
        rows = _rows()
        mutate(rows[0])
        got = _findings(rows)
        expect(f"{label} is refused as no owner", any(g.startswith("S01: no owner") for g in got), str(got))
    rows = _rows()
    rows[2]["via"] = []
    got = _findings(rows)
    expect("a person with no verb or tool is refused as no owner", any(g.startswith("L01: no owner") for g in got), str(got))
    rows = _rows()
    rows[3].pop("document")
    got = _findings(rows)
    expect("an outside owner with no document is refused as no owner", any(g.startswith("E01: no owner") for g in got),
           str(got))
    rows = _rows()
    rows[4].pop("reason")
    got = _findings(rows)
    expect("a retired duty with no reason is refused", any(g.startswith("E02: no owner") for g in got), str(got))


def case_d_two_owners_refused(expect):
    rows = _rows()
    rows[0]["via"] = ["pipeline release"]
    got = _findings(rows)
    expect("a step duty that also names a person's verb is refused as two owners",
           any(g.startswith("S01: two owners") for g in got), str(got))
    rows = _rows()
    rows[4]["step"] = "alpha"
    got = _findings(rows)
    expect("a retired duty that also names a step is refused as two owners",
           any(g.startswith("E02: two owners") for g in got), str(got))
    rows = _rows()
    rows[4]["effect"] = "something"
    got = _findings(rows)
    expect("a retired duty that names an effect is refused", any(g.startswith("E02: fields") for g in got), str(got))


def case_e_two_duties_one_effect_refused(expect):
    rows = _rows()
    rows[1]["effect"] = "The  alpha effect."
    got = _findings(rows)
    expect("two duties naming one effect (case, spacing and a final period aside) are refused",
           any(g.startswith("S01 and S02 name one effect") for g in got), str(got))
    rows = _rows()
    rows[2]["effect"] = "the probe runs"
    got = _findings(rows)
    expect("a person and an outside duty naming one effect are refused",
           any(g.startswith("L01 and E01 name one effect") for g in got), str(got))


def case_f_step_named_by_no_duty_refused(expect):
    steps = dict(STEPS, gamma=du.Step("5.4", 4))
    got = _findings(_rows(), steps=steps)
    expect.equal("a step of STEPS that no duty names is refused", got, ["step 'gamma' is named by no duty"])
    rows = _rows()
    rows[1]["step"] = "delta"
    got = _findings(rows)
    expect("a step owner the design does not name is refused",
           "S02: step owner 'delta' is no step the design names (STEPS)" in got, str(got))
    expect("and the step it left is then named by no duty", "step 'beta' is named by no duty" in got, str(got))


def case_g_inventory_id_neither_mapped_nor_retired_refused(expect):
    got = _findings(_rows(), before=BEFORE + ["W09"])
    expect.equal("an inventory id the registry neither maps nor retires is refused", got,
                 ["W09: an id of duties-before.json the registry neither maps nor retires"])
    rows = _rows()
    rows.append(copy.deepcopy(rows[4]))
    got = _findings(rows)
    expect("an id declared twice is refused", "E02: declared twice" in got, str(got))


def case_h_person_via_held_to_verbs_and_code(expect):
    rows = _rows()
    rows[2]["via"] = ["pipeline frobnicate"]
    got = _findings(rows)
    expect("a verb the design does not name is refused", any("pipeline frobnicate" in g for g in got), str(got))
    repo = scratch_dir("duties-code-")
    (repo / "tools").mkdir()
    (repo / "tools" / "grant.py").write_text("def record_grant():\n    pass\n", encoding="utf-8", newline="\n")
    rows = _rows()
    rows[2]["via"] = ["tools/grant.py#record_grant", "tools/grant.py#revoke", "tools/none.py#record_grant"]
    duties, bad = du.parse(rows)
    expect.equal("a tool <path>#<function> is a valid via", bad + du.findings(duties, BEFORE, STEPS), [])
    got = du.code_findings(duties, repo, STEPS)
    expect.equal("a tool whose function or file is missing is refused", got, [
        "L01: tool 'tools/grant.py#revoke': tools/grant.py defines no top-level revoke",
        "L01: tool 'tools/none.py#record_grant': tools/none.py does not exist",
    ])


def case_i_built_step_names_its_duties(expect):
    repo = scratch_dir("duties-step-")
    (repo / "alpha.py").write_text('"""The alpha step: performs S01."""\n', encoding="utf-8", newline="\n")
    duties, _ = du.parse(_rows())
    built = {"alpha": du.Step("5.1", 8, "alpha.py"), "beta": du.Step("5.10", 9, "beta.py")}
    got = du.code_findings(duties, repo, built)
    expect.equal("a built step's missing module is refused, a module naming its duty passes", got,
                 ["step 'beta': its code beta.py does not exist"])
    (repo / "beta.py").write_text('"""The beta step: performs S021."""\n', encoding="utf-8", newline="\n")
    got = du.code_findings(duties, repo, built)
    expect.equal("a built step whose module does not name a duty it owns is refused", got,
                 ["step 'beta': beta.py does not name S02, a duty it owns"])


def _design(rows_md: str, counts: str) -> str:
    return ("# Design\n\n## 5. Before\n\n## 6. The duty registry\n\n| Id | Duty | Owner kind | Owner |\n|---|---|---|---|\n"
            f"{rows_md}\nCounts: {counts}. More text.\n\n## 7. After\n")


GOOD_ROWS = ("| S01 | a | step | `alpha`: the alpha step |\n| S02 | b | step | `beta` (5.10) |\n"
             "| L01 | c | person | `pipeline release` |\n| E01 | d | outside | the session |\n| E02 | e | retired | no units |\n")
GOOD_COUNTS = "2 step, 1 person, 1 outside, 1 retired"


def case_j_documents_held_to_the_data(expect):
    repo = scratch_dir("duties-docs-")
    (repo / "OWN.md").write_text("# Own\n\n## Start here\n\ntext\n", encoding="utf-8", newline="\n")
    (repo / "D.md").write_text(_design(GOOD_ROWS, GOOD_COUNTS), encoding="utf-8", newline="\n")
    duties, _ = du.parse(_rows())
    expect.equal("documents that agree with the data pass", du.document_findings(duties, repo, "D.md"), [])
    (repo / "OWN.md").write_text("# Own\n\n## Start\n", encoding="utf-8", newline="\n")
    expect.equal("an outside owner's missing section is refused", du.document_findings(duties, repo, "D.md"),
                 ["E01: OWN.md has no section 'Start here'"])
    (repo / "OWN.md").unlink()
    expect.equal("an outside owner's missing document is refused", du.document_findings(duties, repo, "D.md"),
                 ["E01: its owner's document OWN.md does not exist"])
    (repo / "OWN.md").write_text("## Start here\n", encoding="utf-8", newline="\n")
    bad_rows = GOOD_ROWS.replace("`beta` (5.10)", "`alpha` (5.10)").replace("| e | retired |", "| e | outside |")
    (repo / "D.md").write_text(_design(bad_rows + "| W01 | f | step | `alpha` |\n", "9 step"), encoding="utf-8", newline="\n")
    expect.equal("section 6 disagreeing on a kind, a step, an id or the counts is refused",
                 du.document_findings(duties, repo, "D.md"), [
                     "W01: in D.md section 6 and not in the registry",
                     "E02: D.md section 6 says outside, the registry retired",
                     "S02: D.md section 6 names step 'alpha', the registry 'beta'",
                     f"D.md section 6 counts '9 step', the registry '{GOOD_COUNTS}'",
                 ])


def case_k_section_labels(expect):
    text = "# T\n## 9. The wave planner\n### 9.1 The campaign lane\n## 10a. Starting\n## Start here\n"
    for label, want in (("9", True), ("9.1", True), ("10a", True), ("10", False), ("Start here", True), ("Start", False),
                        ("9.2", False)):
        expect.equal(f"section {label!r} found", du.has_section(text, label), want)


def case_l_overdue_report_prints_every_unchecked_duty(expect):
    duties, _ = du.parse(_rows())
    lines = du.overdue_report(duties, (), ())
    expect.equal("with no check run, every step and person duty is NOT CHECKED; outside and retired are not printed",
                 [x.split(" [")[0] for x in lines], ["NOT CHECKED L01", "NOT CHECKED S01", "NOT CHECKED S02"])
    late = [du.Overdue("S02", "branch topic", "12:00", "no verdict")]
    lines = du.overdue_report(duties, late, {"S01", "S02"})
    expect.equal("a late item prints with its owner; a checked duty with nothing late prints nothing", lines, [
        "NOT CHECKED L01 [the operator via pipeline release]: o",
        "OVERDUE S02 [step beta] branch topic since 12:00: no verdict",
    ])
    for duty, checked in (("E01", {"E01"}), ("S01", set()), ("X99", {"X99"})):
        try:
            du.overdue_report(duties, [du.Overdue(duty, "s", "t", "d")], checked)
            expect(f"a late item of {duty} with checks {sorted(checked)} is refused", False)
        except ValueError:
            expect(f"a late item of {duty} with checks {sorted(checked)} is refused", True)


def case_m_registry_file_shape(expect):
    root = scratch_dir("duties-load-")
    f = root / "duties.json"
    f.write_text(json.dumps({"S01": {}}), encoding="utf-8", newline="\n")
    expect.equal("a registry file that is not a list is refused", du.load(f), ([], ["duties.json: not a JSON list"]))
    f.write_text(json.dumps(_rows()), encoding="utf-8", newline="\n")
    duties, bad = du.load(f)
    expect.equal("a list loads every duty", ([d.id for d in duties], bad), (BEFORE, []))


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
