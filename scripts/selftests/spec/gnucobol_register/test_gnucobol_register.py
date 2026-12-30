#!/usr/bin/env python3
"""The register of GnuCOBOL's faults (scripts/spec/gnucobol_register.py): the bar of a record, the order of versions, what each
failing test's link must name, the counts of the summary, and the registers written from the records. Every case builds its own
records and measurements; none reads kb or the committed measurements."""
import json
import sys

import selftest_cases
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

U = selftest_cases.subject(__file__)   # scripts/spec/gnucobol_register.py
DEV = "3.3-dev r5751"
NL = chr(10)


def _note(ident, **fm):
    return {"id": ident, "upstream_project": "GnuCOBOL", "upstream_version": "3.2.0",
            "upstream_in": ["3.2.0", DEV], "upstream_not_in": [], "upstream_class": "wrong-output",
            "upstream_status": "unreported", "upstream_edition": "2014", **fm}


def _measured(*failures, version="cobc (GnuCOBOL) 3.2.0"):
    """A suite's measurement of the compiler `gnucobol` at 2023 whose tests a, b, ... failed as `failures` say, as the module
    reads it."""
    root = scratch_dir("gnucobol-register-") / "suite"
    at = root / "measurements" / "gnucobol"
    (at / "2023").mkdir(parents=True)
    (at / "record.json").write_text(json.dumps({"version": version, "complete": [], "owed": {"2023": 9}}), encoding="utf-8", newline="\n")
    for name, failure in zip("abcdefgh", failures):
        entry = {"verdict": "FAIL", "bucket": "compile: x", "cause": "gnucobol-nonconformance", "citation": "§2023:8.1", **failure}
        (at / "2023" / f"{name}.json").write_text(json.dumps({k: v for k, v in entry.items() if v is not None}), encoding="utf-8", newline="\n")
    measured, bad = U.measured_failures(root)
    assert not bad, bad
    return measured


def case_01_versions_have_one_order(expect):
    spelled = ["3.1.2", "3.2.0", "3.3-dev r5751", "3.3-dev r5758", "3.3.0", "4.0-early-dev r100"]
    keys = [U.version_key(v) for v in spelled]
    expect("a release, the development line after it and the next release are in order", None not in keys and keys == sorted(keys), str(keys))
    for bad in ("3.2", "3.3-dev", "trunk", "v3.2.0", ""):
        expect.equal(f"{bad!r} is no version: a development build is named by its revision", U.version_key(bad), None)


def case_02_a_record_names_the_versions_with_and_without_the_defect(expect):
    for what, note, want in (
            ("both lists present", _note("PB1"), ""),
            ("the lists absent", {k: v for k, v in _note("PB1").items() if k not in (U.IN, U.NOT_IN)}, "has upstream_in None"),
            ("a version spelled freely", _note("PB1", upstream_in=["3.2.0", "3.3-dev"]), "'3.3-dev'"),
            ("a version in both lists", _note("PB1", upstream_not_in=["3.2.0"]), "in both"),
            ("the version of the repro in neither", _note("PB1", upstream_in=[DEV]), "which upstream_in does not name"),
            ("a fix in no named version", _note("PB1", upstream_status="fixed-upstream"), "names no version without the defect"),
            ("a fix in a named one", _note("PB1", upstream_status="fixed-upstream", upstream_not_in=["3.3-dev r5758"]), "")):
        problems = U.version_problems(note)
        expect(f"{what}: {want or 'no problem'}", any(want in p for p in problems) if want else not problems, str(problems))


def case_03_what_a_record_says_of_a_version_is_its_newest_word_not_newer(expect):
    fixed = _note("PB1", upstream_not_in=["3.3-dev r5758"])
    regression = _note("PB2", upstream_in=[DEV], upstream_not_in=["3.2.0"])
    for note, version, want in ((fixed, "3.2.0", True), (fixed, DEV, True), (fixed, "3.3-dev r5758", False), (fixed, "3.3.0", False),
                                (fixed, "3.1.2", None), (regression, "3.2.0", False), (regression, "3.3.0", True)):
        expect.equal(f"{note['id']} at {version}", U.has_defect(note, version), want)
    old = _note("PB3", upstream_in=["3.2.0"])
    expect.equal("a release says nothing of a development line nobody tried", U.has_defect_at(old, DEV), None)


def case_04_a_link_that_does_not_hold_is_named(expect):
    notes = [_note("PB1"), _note("PB4", upstream_in=["3.2.0"], upstream_not_in=["3.3-dev r5758"]), _note("PB5", upstream_project="Other"),
             _note("PB6", upstream_in=[DEV], upstream_not_in=["3.2.0"]),
             _note("PB7", upstream_edition="2023", upstream_class="feature-missing")]
    unclaimed = {"cause": "gnucobol-edition-unclaimed"}
    for what, failure, version, want in (
            ("a record of the measured version", {"defects": ["PB1"]}, "3.2.0", ""),
            ("no link", {}, "3.2.0", ""),
            ("no such note", {"defects": ["PB99"]}, "3.2.0", "PB99 is no record of conformance-suite/gnucobol"),
            ("another project's record", {"defects": ["PB5"]}, "3.2.0", "PB5 is no record of gnucobol"),
            ("a defect fixed after the measured version", {"defects": ["PB4"]}, "3.2.0", ""),
            ("a defect fixed in a version not newer than the measured one", {"defects": ["PB4"]}, "3.3.0", "PB4 does not say that 3.3.0"),
            ("a defect the measured version never had", {"defects": ["PB6"]}, "3.2.0", "PB6 does not say that 3.2.0"),
            ("a feature request of the unclaimed edition", {"defects": ["PB7"], **unclaimed}, "3.2.0", ""),
            ("a feature request called a nonconformance", {"defects": ["PB7"]}, "3.2.0", "disagrees with PB7"),
            ("a defect called an unclaimed edition's facility", {"defects": ["PB1"], **unclaimed}, "3.2.0", "disagrees with PB1"),
            ("a defect beside a feature request is a nonconformance", {"defects": ["PB1", "PB7"]}, "3.2.0", "")):
        problems = U.link_problems(notes, _measured(failure, version=f"cobc (GnuCOBOL) {version}"))
        expect(f"{what}: {want or 'no problem'}", len(problems) == 1 and want in problems[0] if want else not problems, str(problems))
    many = U.link_problems(notes, _measured({"defects": ["PB99"]}, {"defects": ["PB99"]}, {"defects": ["PB99"]}))
    expect("one bad note is one problem, whatever the tests that name it", len(many) == 1 and "2023 a and 2 more" in many[0], str(many))


def case_05_the_summary_counts_defects_requests_and_what_is_owed(expect):
    notes = [_note("PB1", upstream_status="reported"), _note("PB2"),
             _note("PB4", upstream_edition="2023", upstream_class="feature-missing")]
    measured = _measured({"defects": ["PB1"]}, {"defects": ["PB1", "PB2"]}, {}, {"cause": "unclassified", "citation": None},
                         {"cause": "gnucobol-edition-unclaimed", "defects": ["PB4"]},
                         {"cause": "non-portable-test", "citation": None}, {"cause": "gnucobol-edition-unclaimed"},
                         {"cause": "gnucobol-edition-unclaimed"})
    expect.equal("each record's tests", U.shown_by(measured), {"PB1": ["a", "b"], "PB2": ["b"], "PB4": ["e"]})
    [s] = U.summary(notes, measured)
    expect.equal("a request is counted apart from the defects", (s["defects"], s["requests"]),
                 ({"known": 2, "unreported": 1, "without a test": 0}, {"known": 1, "unreported": 1, "without a test": 0}))
    at = s["versions"]["3.2.0"]
    expect.equal("the nonconformances linked, unlinked and the failures unclassified", (at["linked"], at["unlinked"], at["unclassified"]),
                 (2, {"2023": 1}, {"2023": 1}))
    expect.equal("a facility of an edition the compiler has no mode for is counted apart, linked and not",
                 (at["requests linked"], at["requests unlinked"]), (1, {"2023": 2}))
    line = U.headline(s)
    expect("the one line says both numbers and that they are a lower bound while failures are owed",
           "2 defects and missing features known, 1 of them not reported" in line and "at least so many, since 1 measured nonconformances" in line and "2 more failures show a facility" in line, line)
    [done] = U.summary(notes, _measured({"defects": ["PB1"]}))
    expect("with nothing owed the line claims no bound", "at least" not in U.headline(done), U.headline(done))
    expect.equal("and a record no test shows is counted", done["defects"]["without a test"], 1)


def case_06_each_version_measured_is_answered_for_by_itself(expect):
    trunk = "4.0-dev r5800"
    fails = {"cause": "gnucobol-nonconformance", "citation": "§2023:8.1"}
    root = scratch_dir("gnucobol-register-versions-") / "suite"
    at = root / "measurements" / "gnucobol"
    (at / "2023").mkdir(parents=True)
    (at / "record.json").write_text(json.dumps({"version": "cobc (GnuCOBOL) 3.2.0", "complete": [], "owed": {"2023": 0},
                                                "versions": {trunk: {"complete": [], "owed": {"2023": 1}}}}), encoding="utf-8", newline="\n")
    for name, own, there, judged in (("still", "x", "x", {}), ("fixed", "x", None, {}), ("other", "x", "y", {"y": {"cause": "unclassified"}})):
        note = {"still": "PB1", "fixed": "PB2", "other": "PB3"}[name]
        entry = {"verdict": "FAIL", "bucket": own, **fails, "defects": [note],
                 "versions": {trunk: {"verdict": "FAIL", "bucket": there} if there else {"verdict": "PASS"}}}
        (at / "2023" / f"{name}.json").write_text(json.dumps({**entry, **({"judged": judged} if judged else {})}), encoding="utf-8", newline="\n")
    measured, bad = U.measured_failures(root)
    assert not bad, bad
    notes = [_note("PB1", upstream_in=["3.2.0"]), _note("PB2", upstream_in=["3.2.0"]), _note("PB3", upstream_in=["3.2.0"]),
             _note("PB4", upstream_in=["3.2.0", trunk], upstream_status="reported")]
    expect.equal("no link is wrong", U.link_problems(notes, measured), [])
    [s] = U.summary(notes, measured)
    expect.equal("on trunk: a test shows PB1 and a repro PB4, PB2's test passes, and PB3's test fails otherwise",
                 {k: s["versions"][trunk][k] for k in ("there", "there and unreported", "gone", "not known", "unclassified")},
                 {"there": 2, "there and unreported": 1, "gone": 1, "not known": 1, "unclassified": {"2023": 1}})
    expect("the line says so", U.version_line(trunk, s["versions"][trunk]).startswith(
        f"{trunk}: 2 of the defects are there, 1 of those not reported; 1 are gone, 1 not known"), U.version_line(trunk, s["versions"][trunk]))
    expect("and that its first measurement goes on", "its first measurement is not complete at 2023" in U.version_line(trunk, s["versions"][trunk]))
    gone = [_note("PB1", upstream_in=["3.2.0"], upstream_not_in=[trunk]), *notes[1:]]
    problems = U.link_problems(gone, measured)
    expect("a failure shared with a version whose record says the defect is gone is asked for again",
           len(problems) == 1 and "fails too, and PB1" in problems[0], str(problems))


def case_07_a_test_diagnosed_away_from_the_mark_shows_no_defect_gone(expect):
    """UNLOCATED (DESIGN-conformance-suite decision 9) is no pass: the version that reports elsewhere is not one without
    the defect."""
    trunk, words = "4.0-dev r5800", ["a.cob:9: error: x"]
    root = scratch_dir("gnucobol-register-unlocated-") / "suite"
    at = root / "measurements" / "gnucobol"
    (at / "2023").mkdir(parents=True)
    (at / "record.json").write_text(json.dumps({"version": "cobc (GnuCOBOL) 3.2.0", "complete": [], "owed": {"2023": 0},
                                                "versions": {trunk: {"complete": [], "owed": {"2023": 0}}}}), encoding="utf-8", newline="\n")
    (at / "2023" / "a.json").write_text(json.dumps(
        {"verdict": "FAIL", "bucket": "x", "cause": "gnucobol-nonconformance", "citation": "§2023:8.1", "defects": ["PB1"],
         "versions": {trunk: {"verdict": "UNLOCATED", "diagnostics": words}}}), encoding="utf-8", newline="\n")
    measured, bad = U.measured_failures(root)
    assert not bad, bad
    [s] = U.summary([_note("PB1", upstream_in=["3.2.0"])], measured)
    expect.equal("the defect is not known gone there, and the test counts among those the version measured",
                 {k: s["versions"][trunk][k] for k in ("there", "gone", "not known", "tests")},
                 {"there": 0, "gone": 0, "not known": 1, "tests": 1})


def _record(**changes: str | None) -> bytes:
    """The file of one well-formed record; `changes` replaces a frontmatter line by key (a `None` drops it) or a body
    section's text by `section_<index into SECTIONS>` (a `None` drops the whole section)."""
    fm = {"title": '"PB9100 - a record"', "id": "PB9100", "spec_refs": '["14.9.25"]', "editions": "[2002, 2014]",
          "upstream_project": "GnuCOBOL", "upstream_version": "3.2.0", "upstream_in": '["3.2.0"]', "upstream_not_in": "[]",
          "upstream_class": "wrong-output", "upstream_status": "unreported", "upstream_edition": "2014"}
    fm = {k: v for k, v in {**fm, **{k: v for k, v in changes.items() if not k.startswith("section_")}}.items()
          if v is not None}
    lines = ["---", *(f"{k}: {v}" for k, v in fm.items()), "---", "", "# PB9100 — a record", ""]
    fence = "`" * 3
    for i, name in enumerate(U.SECTIONS):
        default = {0: f"{fence}{NL}MOVE A TO B.{NL}{fence}", 7: f"**Title:** a title{NL}{NL}stated"}.get(i, "stated")
        text = changes.get(f"section_{i}", default)
        if text is not None:
            lines += [f"## {name}", "", text, ""]
    return NL.join(lines).encode("utf-8")


def case_08_a_record_is_held_to_its_bar(expect):
    # A well-formed record passes, and each way of failing the bar is reported by name.
    fence = "`" * 3
    long_block = fence + NL + NL.join("X" for _ in range(U.MAX_FENCE_LINES + 1)) + NL + fence
    cases: list[tuple[str, dict, str]] = [
        ("a well-formed record", {}, ""),
        ("an id that is not the file's", {"id": "PB9101"}, "a record's file is named by its id"),
        ("a key of the work register", {"cluster": '["PB3838"]'}, "has the key `cluster`"),
        ("another project", {"upstream_project": "Other"}, "not GnuCOBOL"),
        ("no title", {"title": None}, "has no `title`"),
        ("no editions", {"editions": None}, "has editions None"),
        ("an empty list of editions", {"editions": "[]"}, "has editions []"),
        ("an edition twice", {"editions": "[2014, 2014]"}, "each once"),
        ("no edition of the standard", {"editions": "[2014, 2015]"}, "has editions"),
        ("a report at an edition the record does not list", {"editions": "[2002]"}, "which its editions [2002] do not name"),
        ("a cited edition that is not listed", {"section_3": "§1985:VI.6.2.3 GR5a"}, "cites the text of [1985]"),
        ("one a recorded judgment leaves out", {"section_3": f"§1985:VI.6.2.3 GR5a{NL}{NL}**editions:** [2002, 2014] (was [])"}, ""),
        ("no version", {"upstream_version": None}, "no `upstream_version`"),
        ("no versions with the defect", {"upstream_in": None}, "has upstream_in None"),
        ("an unknown class", {"upstream_class": "bug"}, "upstream_class 'bug'"),
        ("an unknown status", {"upstream_status": "filed"}, "upstream_status 'filed'"),
        ("a 2023-only behaviour filed as a bug", {"upstream_edition": "2023", "editions": "[2023]"}, "feature request"),
        ("a 2023-only behaviour filed as a feature", {"upstream_edition": "2023", "editions": "[2023]", "upstream_class": "feature-missing"}, ""),
        ("no citation", {"spec_refs": "[]"}, "has `spec_refs`"),
        ("reported with no ticket", {"upstream_status": "reported"}, "no `upstream_ref`"),
        ("reported with a ticket", {"upstream_status": "reported", "upstream_ref": "https://example.test/t/1"}, ""),
        ("unreported with a ticket", {"upstream_ref": "https://example.test/t/1"}, "is `unreported` but carries"),
        ("declined with a ticket", {"upstream_status": "declined", "upstream_ref": "t/2"}, ""),
        ("withdrawn, which is no state: such a record is deleted", {"upstream_status": "withdrawn"}, "upstream_status 'withdrawn'"),
        ("fixed upstream in no named version", {"upstream_status": "fixed-upstream", "upstream_ref": "t/2"},
         "names no version without the defect"),
        ("no observed result", {"section_2": None}, "no `## Observed result` section"),
        ("an empty fix-site section", {"section_5": ""}, "empty `## Fix site` section"),
        ("a pasted testsuite-sized program", {"section_0": long_block}, "fenced block of"),
        ("a filer's instruction ahead of the draft's title",
         {"section_7": f"**Corrected before filing:** delete X.{NL}{NL}**Title:** t{NL}{NL}body"},
         "does not open with its one-line `**Title:**"),
        ("a draft title wrapped onto a second line", {"section_7": f"**Title:** a long{NL}title{NL}{NL}b"},
         "does not open with its one-line `**Title:**"),
        ("a draft with no title", {"section_7": "body only"}, "does not open with its one-line `**Title:**"),
        ("a correction stated beside the text it contradicts",
         {"section_2": "Corrected: X. Where it differs, this paragraph governs."}, "apply the correction in place"),
        # every way Markdown fences a block, so a program hides in none of them, and a `## ` line inside one is no section
        ("a short repro in a tilde fence", {"section_0": f"~~~{NL}MOVE A TO B.{NL}~~~"}, ""),
        ("a testsuite-sized program in a tilde fence", {"section_0": long_block.replace("`", "~")}, "fenced block of"),
        ("an unclosed fence", {"section_7": f"**Title:** t{NL}{NL}{fence}{NL}MOVE A TO B."}, "has an unclosed fence"),
        ("a testsuite-sized program in an unclosed fence",
         {"section_7": f"**Title:** t{NL}{NL}{long_block.removesuffix(fence)}"}, "fenced block of"),
        ("a tilde block holding a section heading",
         {"section_0": f"~~~{NL}## Observed result{NL}X{NL}~~~", "section_2": None}, "no `## Observed result` section"),
        ("a long fence not closed by a shorter run", {"section_0": f"`{long_block}`".replace(f"{NL}X{NL}", f"{NL}{fence}{NL}", 1)},
         "fenced block of"),
        ("a tilde fence not closed by backticks",
         {"section_0": f"~~~{NL}{fence}{NL}{NL.join('X' for _ in range(U.MAX_FENCE_LINES))}{NL}~~~"},
         "fenced block of"),
        ("a backtick run whose info string holds a backtick is no fence", {"section_1": f"{fence}a`b{fence}"}, ""),
    ]
    root = scratch_dir("gnucobol-register-bar-")
    for n, (name, changes, want) in enumerate(cases):
        d = root / str(n)
        d.mkdir()
        (d / "PB9100.md").write_bytes(_record(**changes))
        [it], unread = U.work.read_notes(d)
        problems = unread + U.record_problems(it)
        if want:
            expect(f"{name}: a problem names {want!r}", any(want in p for p in problems), str(problems))
        else:
            expect.equal(f"{name}: no problem", problems, [])


def _records(**records: dict):
    """A directory of records `{id: the changes of _record}`, two levels down as in the repository."""
    at = scratch_dir("gnucobol-register-files-") / "records"
    at.mkdir()
    for ident, changes in records.items():
        (at / f"{ident}.md").write_bytes(_record(**{"id": ident, "title": f'"{ident} - fault {ident}"', **changes}))
    return at


def _rows(text: str) -> list[tuple[str, list[str]]]:
    """`(the heading, the cells)` of each record's row of a register."""
    out, heading = [], ""
    for line in text.splitlines():
        if line.startswith("## "):
            heading = line[3:]
        elif line.startswith("| [PB"):
            out.append((heading, [c.strip() for c in line.strip("|").split(" | ")]))
    return out


def case_09_each_edition_has_a_register_of_its_own_faults(expect):
    at = _records(
        PB1={"editions": "[2002, 2014]", "section_3": "§2002:14.8.4.1 and §2014:14.9.4.2 and §2014:14.9.4.2"},
        PB2={"editions": "[1985]", "upstream_edition": "1985", "section_3": "§1985:X.5.2.3 SR3"},
        PB3={"editions": "[1985, 2014]", "section_3": "§1985:VI.6.2.3 GR5a, §2014:8.8.1"},
        PB4={"editions": "[2014, 2023]", "upstream_edition": "2023", "upstream_class": "feature-missing", "section_3": "§2023:14.9.4.2"},
        PB5={"editions": "[2014]", "upstream_class": "crash", "section_3": "§2014:14.9.40"},
        PB6={"editions": "[2014]", "section_3": "§2014:14.9.40"},
        PB7={"editions": "[2014]", "section_3": "§2014:14.9.5"})
    expect.equal("every register is written, and a second time none changes", (U.write(at), U.write(at)),
                 (["1985.md", "2002.md", "2014.md", "2023.md"], []))
    listed = {y: [(h, c[0].split("]")[0][1:], c[1]) for h, c in _rows((at.parent / f"{y}.md").read_text(encoding="utf-8"))]
              for y in (1985, 2002, 2014, 2023)}
    wrong = U.CLASSES["wrong-output"]
    expect.equal("a register lists the records that name its edition and no other, each with the rule of its text, by clause in the "
                 "text's order: VI comes before X, and 14.9.5 before 14.9.40",
                 listed, {
                     1985: [(wrong, "PB3", "§1985:VI.6.2.3 GR5a"), (wrong, "PB2", "§1985:X.5.2.3 SR3")],
                     2002: [(wrong, "PB1", "§2002:14.8.4.1")],
                     2014: [(U.CLASSES["crash"], "PB5", "§2014:14.9.40"), (wrong, "PB3", "§2014:8.8.1"), (wrong, "PB1", "§2014:14.9.4.2"),
                            (wrong, "PB7", "§2014:14.9.5"), (wrong, "PB6", "§2014:14.9.40"), (U.REQUESTS, "PB4", "§2023:14.9.4.2")],
                     2023: [(U.REQUESTS, "PB4", "§2023:14.9.4.2")]})
    text = (at.parent / "2014.md").read_text(encoding="utf-8")
    expect("the totals count each class and all", f"| {wrong} | 4 | 4 |" in text and "| All | 6 | 6 |" in text, text[:1500])


def case_10_a_row_says_the_versions_and_the_report(expect):
    at = _records(PB1={"title": '"PB1 - MOVE | of `A | B` * <C>"', "upstream_in": f'["3.2.0", "{DEV}"]', "upstream_not_in": '["4.0-early-dev r5825"]',
                       "upstream_status": "reported", "upstream_ref": '"https://sourceforge.net/p/gnucobol/bugs/1287/"'})
    [(_, cells)] = _rows(U.render(2014, U.work.load(at)))
    expect.equal("the row", cells, ["[PB1](records/PB1.md)", "", r"MOVE \| of `A \| B` \* \<C>", f"3.2.0, {DEV}", "4.0-early-dev r5825",
                                    "reported: [bugs 1287](https://sourceforge.net/p/gnucobol/bugs/1287/)"])
    text = U.render(2014, U.work.load(at))
    expect("the versions are counted, one tried and one not", "| 3.2.0 | 1 | 0 | 0 |" in text and "| 4.0-early-dev r5825 | 0 | 1 | 0 |" in text, text)


def case_11_a_register_that_is_not_what_the_records_give_is_refused(expect):
    at = _records(PB1={}, PB2={})
    U.write(at)
    expect.equal("the registers as written", U.problems(at)[1], [])
    (at / "PB1.md").write_bytes(_record(id="PB1", title='"PB1 - another fault"'))
    expect.equal("a changed record makes the registers that list it stale", [p.split(" is not")[0] for p in U.problems(at)[1]], ["2002.md", "2014.md"])
    U.write(at)
    (at.parent / "2023.md").unlink()
    expect.equal("a register that is missing", [p.split(" is not")[0] for p in U.problems(at)[1]], ["2023.md"])
    (at / "PB2.md").write_bytes(b"no frontmatter")
    expect("a record that cannot be read", any("PB2.md" in p for p in U.problems(at)[1]), str(U.problems(at)[1]))
    expect("no record at all", any("holds no record" in p for p in U.problems(scratch_dir("gnucobol-register-none-"))[1]))


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
