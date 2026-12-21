#!/usr/bin/env python3
"""A record's test-ref names its file as the tree spells it (kb/Work PB7511): a reference a case-insensitive file
system resolves is refused on every host, as Linux refuses it."""
import sys

import selftest_cases
from standard_streams import ensure_utf8

T = selftest_cases.subject(__file__)   # scripts/spec/record_verdicts.py


def _tree():
    from scratch_repo import scratch_dir  # noqa: PLC0415
    root = scratch_dir("record-verdicts-spelling-")
    case = root / "conformance-suite" / "cases" / "8.8.4.1.1@2002-RELATION-CONDITIONS"
    case.mkdir(parents=True)
    (case / "t1.cob").write_text("x", encoding="utf-8")
    return root


def case_01_a_reference_spelled_as_the_tree_spells_it_stands(expect):
    root, schema = _tree(), T.load_schema()
    rec = {"rule-id": "2002-SR-1.1-1", "test-ref": "conformance:cases/8.8.4.1.1@2002-RELATION-CONDITIONS/t1"}
    expect.equal("exact spelling", T._reference_errors(rec, "b[0]", schema, root), [])


def case_02_a_reference_in_another_case_or_to_no_file_is_refused(expect):
    root, schema = _tree(), T.load_schema()
    T._entries.cache_clear()
    other = T._reference_errors({"rule-id": "r", "test-ref": "conformance:cases/8.8.4.1.1@2002-Relation-conditions/t1"},
                                "b[0]", schema, root)
    expect("another case is refused, naming the tree's spelling",
           len(other) == 1 and "8.8.4.1.1@2002-RELATION-CONDITIONS" in other[0], other)
    missing = T._reference_errors({"rule-id": "r", "test-ref": "conformance:cases/8.8.4.1.1@2002-RELATION-CONDITIONS/t2"},
                                  "b[0]", schema, root)
    expect("a reference to no file is refused", len(missing) == 1 and "names no file" in missing[0], missing)
    expect.equal("a form that names no file is not looked up",
                 T._reference_errors({"rule-id": "r", "test-ref": "unit:SomeTests.SomeMethod"}, "b[0]", schema, root), [])


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
