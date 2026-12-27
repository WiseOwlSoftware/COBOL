#!/usr/bin/env python3
"""Audit `docs/CONFORMANCE.md` §7 against Annex A.1 — the implementor-defined documentation register.

    python scripts/spec/audit_annex_a1.py             # report coverage + findings
    python scripts/spec/audit_annex_a1.py --check     # exit non-zero on any finding (gate form)
    python scripts/spec/audit_annex_a1.py --json      # + one machine-readable `JSON {...}` line
    python scripts/spec/audit_annex_a1.py --self-test # prove every check can fail, for its own reason

⛔ WHY THIS EXISTS. ISO §2023:4.2.5 requires the implementor to SPECIFY every A.1 element identified as *required*
and to DOCUMENT every element identified as *requiring user documentation*; owner decision D13 makes those part
of the definition of v1.0. `docs/CONFORMANCE.md` §7 is that register. Its rows are keyed by A.1 ITEM NUMBER,
and nothing checked those numbers — so an entry could sit under the wrong obligation indefinitely, which
CONFORMANCE.md §7's own preamble calls the worse failure: "an undocumented determination and a wrongly-
documented one are both non-conformance, and the second is worse."

⚙ THE KEY IS NOW THE INVENTORY RULE-ID `DOC-A.1-<n>`, not the bare number, because the P14 inventory row for
item *n* carries `docs/CONFORMANCE.md#DOC-A.1-<n>` as a code-location COMPUTED from its own rule-id
(`inventory-schema.json` → `kinds.DOC.anchor-template`). Three checks follow from that and are here rather than
in the C# gate, because they are about THIS document: every key is `DOC-A.1-<n>`, the rule-id of a real A.1 item, or
`DOC-A.1-<n><letter>` for a further determination of that item (no inventory rule-id: the inventory row's computed
code-location resolves the bare key, and a lettered key needs a bare row of its item and must be unique); the set
of `DOC-A.1-<n>` TOKENS in the whole file equals the set of §7 row keys, so a prose mention can never masquerade
as a filed determination; and each row's `Pinned by` cell AGREES with the inventory row's own spec-derived
`test-ref`, so a determination and its evidence are one artifact instead of two that drift apart.

⭐ IT FOUND ONE ON ITS FIRST RUN. The determination for the maximum fractional-seconds precision (§2023:15.3.3.2)
was filed as **item 87**; item 87 is *FORMATTED-CURRENT-DATE (accuracy of returned time)* — a different, still
undocumented obligation. The determination belongs to **item 202**, "Time formats and corresponding function
values (maximum precision not less than nine fractional digits)". That is the INHERITED-CITATION failure mode:
the quoted text was genuinely in the standard and the NUMBER was never re-derived.

The authority is `docs/rearchitecture/spec-rule-catalog.json`'s DOC rows, which `extract_rule_catalog.py`
parses straight out of Annex A.1 — so this script adds no second copy of the register (feedback_one_rule_one_place).
"""
from __future__ import annotations

import collections
import json
import pathlib
import re
import subprocess
import sys

# ⛔ THE §7 TABLE PARSER IS NOT WRITTEN HERE: `conformance_source.py` is the ONE reader of docs/CONFORMANCE.md, and
# this audit, which CHECKS the rows, asks it for them like every other reader of the register.
import conformance_source
from inventory_schema import NEWEST, load_schema, raw_schema
sys.path.append(str(pathlib.Path(__file__).resolve().parents[1]))  # scripts/, for standard_streams
from standard_streams import ensure_utf8  # noqa: E402

ROOT = pathlib.Path(__file__).resolve().parents[2]

#: Words that must appear in a §7 row for it to be judged as naming the same element as the catalog. Kept
#: deliberately weak — this checks that the NUMBER and the ELEMENT are not wildly divorced, which is the defect
#: class observed; it is not a prose-similarity metric, and pretending otherwise would produce noise nobody reads.
STOPWORDS = {'the', 'of', 'a', 'an', 'and', 'or', 'for', 'in', 'to', 'is', 'not', 'when', 'clause',
             'statement', 'item', 'data', 'this', 'that', 'with', 'by', 'be', 'may', 'shall', 'its'}


def words(text: str) -> set[str]:
    return {w for w in re.findall(r'[a-z0-9-]+', text.lower()) if w not in STOPWORDS and len(w) > 2}


def clauses(text: str) -> set[str]:
    """Every dotted clause number in a string — `§15.3.3.2`, `(15.4.1, Numeric …)`, `13.18.60.4 GR11`."""
    return set(re.findall(r'\b(\d+(?:\.\d+)+)\b', text))


def corresponds(element: str, entry: dict, register: dict[int, dict] | None = None) -> bool:
    """Does a §7 row name the A.1 item it is filed under?

    ⚠ THE CLAUSE IS THE IDENTITY, not the prose. The first draft of this check compared WORDS only, and
    promptly rejected a correct row ("Evaluation of an exact-family intrinsic whose ARGUMENT is
    floating-point") against A.1-92's paraphrase ("Function returned values (characteristics,
    representation, …)") — the register's own preamble says its headers are a *paraphrase* of the normative
    detail, so demanding lexical overlap with a paraphrase is demanding the wrong thing. A row that cites a
    clause A.1 cross-references for that item is naming that item, whatever words it chose.

    ⛔ AND THE OVERLAP IS RELATIVE, not absolute — the lesson of DOC-A.1-209. That row carried the **USAGE
    BIT** determination under item 209 (**USAGE DISPLAY**) and this check printed `ok` for it from the day it
    landed, because a bare "≥ 2 shared words" threshold cannot separate siblings inside one A.1 family: the
    row shared `usage` + `representation` with item 209 and that was the whole test. Words like those are
    near-universal in A.1's own headers (`character` 26, `value` 23, `representation` 16, `usage` 14 subjects
    each), so an absolute threshold measures vocabulary, not identity — and a green check that never looked
    at what it was checking is what let a misfiled determination ship, and then propagated the wrong item
    number into a landed golden's comment.

    So the row must fit the item it is filed under **at least as well as it fits every other A.1 item**. No
    tuned constant: a misfiled row scoring 2 against its item 209 and 3 against each of 205/208/210/211/215 is
    the finding. Every correctly filed row is a best (or tied)
    match for its own item, so the rule adds no noise, and it generalizes: any future determination whose
    prose fits some other A.1 element better than its own number is flagged without an edit here.
    """
    if clauses(element) & clauses(entry['text']):
        return True
    mine = len(words(element) & words(entry['subject']))
    if mine < 2:
        return False
    if register is None:
        return True
    return not any(len(words(element) & words(e['subject'])) > mine for e in register.values())


def load_register() -> dict[int, dict]:
    return {r['ordinal']: r for r in NEWEST.rules() if r.get('kind') == 'DOC'}


#: A §7 row key: the inventory rule-id of the A.1 item the row discharges (`DOC-A.1-92`), or — for a SECOND
#: determination of the same item — that id plus one lowercase letter (`DOC-A.1-92b`). A row key
#: is UNIQUE: a code comment that cites a determination names exactly one row. Group 1 is the item number, group 2
#: the determination letter ('' for the item's first determination, the one its inventory row anchors on).
ITEM_KEY_RX = re.compile(r'^DOC-A\.1-(\d+)([a-z]?)$')
#: The same token ANYWHERE in the file. The set of these must equal the set of row keys — a determination is
#: filed by being a ROW, and a passing prose mention that resolved as an anchor would be a silent false claim.
#: The letter is inside the token, so `DOC-A.1-92` never matches within `DOC-A.1-92b` (no word boundary between
#: the digit and the letter): each row key is counted on its own.
#: An older edition's own item (`2014-DOC-A.1-<n>`) is another row's key, never this register's token.
TOKEN_RX = re.compile(r'(?<!\d{4}-)\bDOC-A\.1-\d+[a-z]?\b')


def unreachable_items() -> dict[int, str]:
    """A.1 items that CANNOT ARISE, because the feature they document is one we decline.

    ⛔ THE STANDARD SAYS SO ITSELF, in Annex A.1's own preamble — this is not an inference from §2023:4.2.7:

        "Required: The element shall be provided by the implementor. When the element is part of a feature
         that is optional or processor-dependent, the item is not required if the optional or
         processor-dependent feature is not implemented."   (cite.py --check A.1 → OK)

    §2023:4.2.5 ¶1 and A.4.1's closing line say the same from the other side ("The provisions of this clause apply
    to required normative elements … and to optional language elements for which an implementor claims
    support"). So DOC-A.1-84's own sentence "This item is required" is answered head-on: it is required only
    while the FORMAT clause is claimed, and it is not.

    ⛔ AND THE LIST IS NOT WRITTEN HERE. It is DERIVED from the `derived-verdicts` selectors in
    `inventory-schema.json` — the same predicate the batch generator and the C# drift test read. A list written
    here drifts from the inventory: the A.4 derived landing stamps DOC-A.1-84, -85, -173 and -86
    DOCUMENTED-NON-SUPPORT in the traceability inventory, and this script's REMAINING counter — which
    CONFORMANCE.md §7 names as the count's owner — would go on counting them open. One item, two registers, two
    answers, which is exactly the harm CLAUDE.md rule 8 exists to stop. Deriving it means the next declined
    module is handled with no edit here at all.

    ⛔ AND A DECLINED ITEM §7 DOES DOCUMENT IS NOT WITHDRAWN. The verdict alone is not
    the discriminator, because DOCUMENTED-NON-SUPPORT has a second DOC-row ground: an item that
    is OPTIONAL and NOT PROVIDED carries a §7 determination *stating the non-provision*, which is a discharged
    obligation, not a withdrawn one. Counting it here would remove it from the denominator while it stayed in
    the numerator — REMAINING would fall by two for no work done — and would print "⊘ CANNOT ARISE" about an
    element this register documents in full. The presence of the row is the test, and it is the same fact
    `Schema.anchor_obliged` keys on, read through the same parser.
    """
    schema = load_schema()
    rules = NEWEST.rules()
    determined = schema.register_items()
    out: dict[int, str] = {}
    for name, sel in schema.derived.items():
        if sel.verdict != 'DOCUMENTED-NON-SUPPORT':
            continue
        for rid in sel.select(rules):
            if rid.startswith('DOC-A.1-') and rid not in determined:
                out[int(rid.rsplit('-', 1)[1])] = name
    return out


GLOSS_RX = re.compile(r'`\s*\([^)]*\)\s*$')


def pins_of(cell: str) -> list[str]:
    """The test-refs a `Pinned by` cell names — backticks are legibility, not content."""
    if cell.strip() in ('', '—', '-'):
        return []
    # A ref may carry a trailing gloss OUTSIDE its backticks (`conformance:cases/14.9.8-COMPUTE/x` (out-of-range half)); the gloss
    # is prose for the reader, not part of the ref, so it is dropped before the ref is compared or resolved.
    refs = [GLOSS_RX.sub('`', p.strip()).strip('`').strip() for p in cell.split(';') if p.strip()]
    return [r for r in refs if r]


SELF_TEST_HEADER = ('## 7. Annex A.1\n\n| A.1 item | Element | Our determination | Pinned by |\n'
                    '|---|---|---|---|\n')

#: A fabricated §8 DERIVATION register carrying one row keyed for A.1 item 2 — the second legitimate home a
#: `DOC-A.1-<n>` token has. The heading is read from the SCHEMA so renaming
#: the section cannot leave this fixture silently testing a section that does not exist.
DERIVATION_SELF_TEST_ROWS = (
    '\n' + load_schema().derivation.heading + '\n\n'
    '| Rule | Arm | Names | The derivation | Signed |\n|---|---|---|---|---|\n'
    '| DRV-DOC-A.1-2 | undefined-A.2 | A.2 item 4 | a fabricated derivation | owner: 2026-09-03 |\n')

#: A fabricated §8 row of the `unfalsifiable-under-determination` arm (kb/Work PB5831), whose Names cell is the key of
#: the §7 row of item 2: a third legitimate home of the token.
REGISTER_KEY_SELF_TEST_ROWS = (
    '\n' + load_schema().derivation.heading + '\n\n'
    '| Rule | Arm | Names | The derivation | Signed |\n|---|---|---|---|---|\n'
    '| DRV-1985-GR-VI.5.13.4-3 | unfalsifiable-under-determination | DOC-A.1-2 | a fabricated derivation | '
    'owner: 2026-09-03 |\n')


def self_test() -> int:
    """Prove every check can FAIL, and for its OWN reason (feedback_green_gates_arent_evidence).

    A gate that has never been shown to fail is not evidence — and one that fails for the wrong reason is
    worse, because it reads as working. Each case below breaks exactly one rule.
    """
    register = load_register()
    good = '| DOC-A.1-2 | ACCEPT statement device used when FROM is unspecified, §2023:14.9.1 GR5 | det | — |'  # citation-audit: example
    cases = [
        ('control: a correct row passes', good, None),
        ('a wrong item number is caught',
         '| DOC-A.1-87 | **Maximum digit positions in the decimal fraction of the seconds subfield**, '
         '§2023:15.3.3.2 | det | — |',
         'do not correspond'),
        # ⛔ THE MISFILING CASE, a row filed under item 209 and replayed verbatim. It shares
        # TWO words with its own item — `usage`, `representation` — so an absolute "≥ 2 shared words"
        # threshold printed `ok` for it. It shares THREE with items 205/208/210/211/215, and that is the
        # finding: a row must fit its own item at least as well as it fits any other.
        ('a SIBLING-FAMILY misfiling (2 shared words, another item fits better) is caught',
         '| DOC-A.1-209 | **USAGE BIT clause — alignment and representation of data**, §2023:13.18.60.4 GR5 + '
         '§2023:8.5.1.6.3 | det | — |',
         'do not correspond'),
        ('an item number outside A.1 is caught',
         '| DOC-A.1-999 | Something, §2023:14.9.1 | det | — |', 'not an A.1 item number'),
        ('an unnumbered row is caught',
         '| — (§2023:15.4.1) | Something voluntary | det | — |', 'carry no A.1 item number'),
        # ⚙ THE KEY FORM ITSELF. A bare number is not a row key at all:
        # it cannot be an anchor (`#7` matched the digit 7 anywhere in the file), so a row still spelling it
        # discharges nothing and must be reported rather than silently skipped.
        ('the OLD bare-number key form is caught',
         '| 2 | ACCEPT statement device used when FROM is unspecified, §2023:14.9.1 GR5 | det | — |',  # citation-audit: example
         'carry no A.1 item number'),
        # ⛔ THE TOKEN SET: a `DOC-A.1-<n>` token anywhere but a row key would resolve as a filed determination
        # under the C# gate's word search over the whole file.
        ('a DOC-A.1 token for an ITEM WITH NO ROW is caught',
         good + '\n\nSee DOC-A.1-19 for the CANCEL case.', 'outside a row key'),
        # ⚠ THE CASE THE FIRST IMPLEMENTATION MISSED. A set difference stayed green here, because the row key
        # already put this token in the set; only a COUNT sees a second occurrence — and a second occurrence is
        # precisely what survives the row it shadows being deleted.
        ('a DOC-A.1 token DUPLICATING an item that does have a row is caught',
         good + '\n\nSee DOC-A.1-2 for the ACCEPT case.', 'appears 2×'),
        # ⚙ AND THE WIDENING. §8 keys a signed DERIVATION by `DRV-` plus the
        # inventory rule-id, so a `DOC-A.1-<n>` token now has TWO legitimate homes. The pair below is what
        # proves the widening does not blunt the check: the same §8 row that must be ACCEPTED is present in both
        # cases, and the prose mention beside it is still caught.
        # ⛔ A ROW KEY IS UNIQUE. The repeated key is the exact shape that shipped as DOC-A.1-92
        # twice; the lettered key is the legitimate way to file a second determination, and it needs the item's row.
        ('a DUPLICATE row key is caught', good + '\n' + good, 'appears on 2 rows'),
        ('a second determination under a LETTERED key is accepted',
         good + '\n' + good.replace('DOC-A.1-2 ', 'DOC-A.1-2b'), None),
        ('a lettered key whose item has no row of its own is caught',
         good.replace('DOC-A.1-2 ', 'DOC-A.1-2b'), 'no row "DOC-A.1-2"'),
        ('a §8 DERIVATION row key is a legitimate SECOND occurrence of its item token',
         good + '\n' + DERIVATION_SELF_TEST_ROWS, None),
        ('…and a PROSE mention beside that §8 row is STILL caught',
         good + '\n' + DERIVATION_SELF_TEST_ROWS + '\nSee DOC-A.1-2 for the ACCEPT case.', 'appears 3×'),
        # ⚙ A `register-key` ARM'S NAMES CELL (kb/Work PB5831): the key of the determination the derivation rests on.
        ('a §8 row of a register-key arm naming the item is a legitimate occurrence of its token',
         good + '\n' + REGISTER_KEY_SELF_TEST_ROWS, None),
        ('…and the same token in the Names cell of an arm that does not name a register key is caught',
         good + '\n' + REGISTER_KEY_SELF_TEST_ROWS.replace('unfalsifiable-under-determination', 'unpopulatable-antecedent'),
         'appears 2×'),
        # ⚙ A ROW'S BODY: the `#### <key>` heading of a row's extended prose is the row's own key.
        ('a row BODY heading is a legitimate second occurrence of its row key',
         good + '\n\n#### DOC-A.1-2\n\nThe rest of the determination.', None),
        ('…and a PROSE mention inside that body is STILL caught',
         good + '\n\n#### DOC-A.1-2\n\nSee DOC-A.1-2 for the ACCEPT case.', 'appears 3×'),
    ]
    rc = 0
    print('=== audit_annex_a1 --self-test ===')
    for name, row, want in cases:
        text = SELF_TEST_HEADER + row + '\n'
        findings = evaluate(register, text)[0]
        if want is None:
            ok = not findings
        else:
            ok = any(want in f for f in findings)
        if ok:
            print(f'  ok: {name}')
        else:
            print(f'  SELF-TEST FAILED: {name} -> {findings}')
            rc = 1

    # ── the `Pinned by` ↔ inventory agreement check, driven on a fabricated pair ──────────────────────
    from inventory_schema import load_schema
    schema = load_schema()
    # ⚠ Every fabricated row carries a `kind` AND a `verdict`, because `check_pins` now asks
    # `schema.anchor_obliged` — a row with neither is exempt by accident and every case below would pass
    # vacuously. That is not hypothetical: the first version of these fixtures omitted both, and when the
    # exemption was added two cases silently stopped testing anything until the fixtures were
    # made real rows.
    def doc_row(test_ref: str, verdict: str = 'CONFORMS') -> dict:
        return {'rule-id': 'DOC-A.1-87', 'kind': 'DOC', 'verdict': verdict, 'test-ref': test_ref}

    pin_cases = [
        ('control: the row names the test the inventory closes on',
         {87: ['unit:CobolDateWindowingTests.NowFunctions_OnePinnedClock_OneInstant']},
         [doc_row('unit:CobolDateWindowingTests.NowFunctions_OnePinnedClock_OneInstant')], None),
        # ⛔ THE A11 SHAPE ONE LAYER DOWN — the evidence half. Item 171's test closing item 87 is exactly what
        # the first back-fill did, and it is invisible to every check that asks only whether the method exists.
        ('a test the row does not name is caught',
         {87: ['unit:CobolDateWindowingTests.NowFunctions_OnePinnedClock_OneInstant']},
         [doc_row('unit:CobolDateWindowingTests.SecondsPastMidnight_PinnedClock_ExactTicks')],
         'does not name in'),
        ('an inventory row closing with no §7 row at all is caught',
         {}, [doc_row('conformance:cases/14.9.8-COMPUTE/whatever')], 'no row for item 87'),
        ('a NON-spec-derived ref is not required to be named (it can never close a row)',
         {87: []}, [doc_row('characterization:positive/char_arithmetic')], None),
        ('a row with no verdict evidence at all is silent',
         {87: []}, [doc_row('')], None),
        # ⛔ THE WITHDRAWN-ITEM ARM. A DOCUMENTED-NON-SUPPORT DOC row whose module withdrew the
        # item has NO §7 row — demanding one reported three correctly-closed rows as findings. The control above
        # proves the check still fires for a claiming row.
        ('a DECLINED item closing on its witness needs no §7 row',
         {}, [doc_row('conformance:wiseowl/cases/13.4.5-File-description/a48-format-clause-declined', 'DOCUMENTED-NON-SUPPORT')], None),
        # ⛔ AND ITS TWIN, WHICH IS WHY THE SKIP IS KEYED ON THE REGISTER AND NOT ON THE VERDICT (PB280 Q1). An
        # OPTIONAL element §7 records as "Not provided." carries the SAME verdict and a REAL determination, so
        # its witness is held to that row's `Pinned by` like any other. Keyed on the verdict, this case passes
        # vacuously — the exact shape of a gate that reads as working while inspecting nothing.
        ('a DECLINED item that §7 DOES document still owes the agreement',
         {87: ['unit:Cls.TheWitness']},
         [doc_row('unit:Cls.SomeOtherTest', 'DOCUMENTED-NON-SUPPORT')], 'does not name in'),
    ]
    for name, pinned, inv, want in pin_cases:
        got = check_pins(pinned, inv, schema)
        ok = (not got) if want is None else any(want in f for f in got)
        if ok:
            print(f'  ok: {name}')
        else:
            print(f'  SELF-TEST FAILED: {name} -> {got}')
            rc = 1
    # The `Pinned by` resolution check, proven able to fail for each of its reasons.
    pin_resolution_cases = [
        ('a pin naming a real xUnit method resolves',
         {70: ['unit:CarrierLandingFormTests.Store_PastTheCarrier_KeepsTheLowOrderDigits']}, None),
        ('a pin naming a method the class no longer declares is caught',
         {70: ['unit:CarrierLandingFormTests.ToScaled_PastTheCarrier_RaisesChecked_SaturatesIntermediate_X']},
         'declares no method'),
        ('a bare class pin (the whole family) resolves', {70: ['unit:CarrierLandingFormTests']}, None),
        # Each gloss case is ONE real ref plus a gloss: with the gloss kept in the ref (the origin/main pins_of)
        # the ref names no file, so the case fails and nothing else can make it pass.
        ('a gloss outside the backticks after an xUnit class pin is not part of the ref',
         {70: pins_of('`unit:CarrierLandingFormTests` (the family)')}, None),
        ('a gloss outside the backticks after a golden pin is not part of the ref',
         {70: pins_of('`conformance:cases/_unassigned/pb3017_sdidi_divide_remainder_beyond_the_int128_carrier` (the half)')},
         None),
        ('a pin naming a missing class is caught', {70: ['unit:NoSuchTestClass.Whatever']}, 'no NoSuchTestClass.cs'),
        ('a pin naming a missing golden is caught', {70: ['conformance:cases/14.9.8-COMPUTE/no_such_case_at_all']}, 'does not exist'),
        ('a pin of an unknown form is caught', {70: ['vibes:it-looked-right']}, 'not a test-ref form'),
        ('a NIST program is no test-ref form: the crosswalk is the one NIST map (PB4696)', {70: ['nist:IF128A']}, 'not a test-ref form'),
    ]
    for name, pins, want in pin_resolution_cases:
        got = check_pin_resolution(pins, schema, ROOT)
        ok = (not got) if want is None else any(want in f for f in got)
        if ok:
            print(f'  ok: {name}')
        else:
            print(f'  SELF-TEST FAILED: {name} -> {got}')
            rc = 1
    # kb/Work R23 — the source-citation sweep, proven able to fail for BOTH of its reasons.
    import tempfile
    with tempfile.TemporaryDirectory() as td:
        subprocess.run(['git', 'init', '-q', td], check=True)
        (pathlib.Path(td) / '.gitignore').write_text('bin/\nobj/\n', encoding='utf-8', newline='\n')
        fake = pathlib.Path(td) / 'WiseOwl.Cobol.Fake' / 'X.cs'
        fake.parent.mkdir(parents=True)
        fake.write_text('// precision (implementor item 999)\n// and the real one (implementor item 2)\n',
                        encoding='utf-8', newline="\n")
        copy = fake.parent / 'bin' / 'Copy.cs'
        copy.parent.mkdir()
        copy.write_text('// implementor item 998\n', encoding='utf-8', newline='\n')
        sweep_cases = [
            ('a file of the build output is not read',
             [f for f in sweep_source_citations(register, {2: 'x'}, pathlib.Path(td)) if '998' in f], None),
            ('a citation of a nonexistent A.1 item is caught',
             sweep_source_citations(register, {2: 'x'}, pathlib.Path(td)), 'no item 999'),
            ('a citation §7 does not discharge is caught',
             sweep_source_citations(register, {}, pathlib.Path(td)), 'undischarged'),
            ('a discharged citation passes',
             [f for f in sweep_source_citations(register, {2: 'x', 999: 'y'}, pathlib.Path(td))
              if 'item 2' in f], None),
        ]
        # A lettered determination cited in code must be a real row key.
        lettered = pathlib.Path(td) / 'lettered'
        (lettered / 'src').mkdir(parents=True)
        (lettered / 'src' / 'Y.cs').write_text('// the floating arm (DOC-A.1-92b)\n', encoding='utf-8', newline='\n')
        sweep_cases += [
            ('a citation of a lettered determination that is no row is caught',
             sweep_lettered_citations({'DOC-A.1-92'}, lettered), 'no row key'),
            ('a citation of a lettered determination that is a row passes',
             sweep_lettered_citations({'DOC-A.1-92', 'DOC-A.1-92b'}, lettered), None),
        ]
        doc_rows = [{'kind': 'DOC', 'rule-id': 'DOC-A.1-5', 'verdict': 'CONFORMS'},
                    {'kind': 'DOC', 'rule-id': 'DOC-A.1-6', 'verdict': ''},
                    {'kind': 'GR', 'rule-id': 'GR-1.2-3', 'verdict': 'CONFORMS'}]
        sweep_cases += [
            ('a verdicted DOC row with no §7 row and no withdrawal is caught',
             orphan_verdicts(doc_rows, set(), set()), 'carry an inventory verdict'),
            ('a verdicted DOC row with a §7 row passes', orphan_verdicts(doc_rows, {5}, set()), None),
            ('a verdicted DOC row a declined module withdraws passes', orphan_verdicts(doc_rows, set(), {5}), None),
            ('no verdicted DOC row at all measures nothing and is caught',
             orphan_verdicts([doc_rows[1], doc_rows[2]], {5}, set()), 'measured nothing'),
        ]
        for name, got, want in sweep_cases:
            ok = (not got) if want is None else any(want in f for f in got)
            if ok:
                print(f'  ok: {name}')
            else:
                print(f'  SELF-TEST FAILED: {name} -> {got}')
                rc = 1
    rc |= self_test_grounds()
    print('=== audit_annex_a1 --self-test: ' + ('ALL GREEN (every check proven able to fail)' if not rc else 'FAILED') + ' ===')
    return rc


def evaluate(register: dict[int, dict], text: str) -> tuple[list[str], dict[int, str], list[str], dict[int, list[str]]]:
    """The checks, over a §7 body — separated from reporting so --self-test can drive them."""
    findings: list[str] = []
    numbered: dict[int, str] = {}
    unnumbered: list[str] = []
    pinned: dict[int, list[str]] = {}
    keys: collections.Counter[str] = collections.Counter()
    conformance = conformance_source.parse(text)
    for key, element, _determination, pins in conformance.a1_rows():
        if (m := ITEM_KEY_RX.match(key)) is not None:
            n = int(m.group(1))
            keys[key] += 1
            if n not in register:
                findings.append(f'§7 row "{key}" is not an A.1 item number (A.1 has {len(register)} items)')
                continue
            numbered[n] = element
            pinned.setdefault(n, []).extend(pins_of(pins))
            if not corresponds(element, register[n], register):
                findings.append(
                    f'§7 item {n} says "{element[:70]}" but A.1-{n} is "{register[n]["subject"][:70]}" — the '
                    f'NUMBER and the ELEMENT do not correspond, and neither do their clauses')
        else:
            unnumbered.append(element)
    if unnumbered:
        findings.append(f'{len(unnumbered)} §7 row(s) carry no A.1 item number, so no obligation is discharged '
                        f'by them and nothing can check them')

    # ⛔ A ROW KEY IS UNIQUE. `DOC-A.1-92` once named two different determinations — the text
    # image of a function's returned value, and the evaluation of a function with a floating-point argument — and
    # the ten code sites that cited it could not say which one they relied on. An item that needs a second
    # determination files it under the item's id plus a letter (`DOC-A.1-92b`); a repeated key is refused here, so
    # the next such item cannot reintroduce the ambiguity. A lettered key needs the item's own (unlettered) row
    # too: the letter says "ANOTHER determination of this item", and the item's inventory row anchors on the first.
    for key, count in sorted(keys.items()):
        if count > 1:
            findings.append(f'§7 row key "{key}" appears on {count} rows — a row key names ONE determination; '
                            f'file the second determination of an item under the item id plus a letter '
                            f'(DOC-A.1-<n>b)')
    for key in sorted(keys):
        m = ITEM_KEY_RX.match(key)
        if m is not None and m.group(2) and f'DOC-A.1-{m.group(1)}' not in keys:
            findings.append(f'§7 row key "{key}" is a further determination of item {m.group(1)}, but §7 carries '
                            f'no row "DOC-A.1-{m.group(1)}" for the item itself')

    # ⛔ THE TOKEN COUNT — not the token SET. `DOC-A.1-<n>` is the ANCHOR an inventory row computes and the C#
    # gate resolves by a word search over this WHOLE file, so a stray occurrence outside a §7 row key lets a
    # passing prose mention satisfy a traceability claim. A determination is filed by BEING A ROW, so the number
    # of occurrences of each token equals the number of §7 rows keyed by it — ONE, since a row key is unique (a
    # second determination of an item is keyed `DOC-A.1-<n>b`, its own token).
    #
    # ⚠ IT WAS WRITTEN AS A SET DIFFERENCE FIRST, AND THAT VERSION HAD A HOLE THIS FOUND: driven against the
    # real file with `See DOC-A.1-50 for the DELETE FILE case.` inserted as prose, it stayed GREEN, because
    # item 50's own row key put the same token in the set. A set cannot see a DUPLICATE, and the duplicate is
    # exactly the shape that survives the row it shadows being deleted.
    #
    # ⚙ AND IT MUST KNOW THE SECOND REGISTER. §8 keys a signed DERIVATION
    # by the inventory rule-id it closes, so `DRV-DOC-A.1-19` is a second, LEGITIMATE occurrence of the item-19
    # token. The invariant is therefore stated over BOTH registers — a row key here or a row key there — which
    # keeps it exactly as sharp against the thing it is written for: a PROSE mention, which is a key of neither.
    # ⚙ AND A §8 ROW'S `Names` CELL ON AN ARM WHOSE CHECK IS `register-key` (kb/Work PB5831,
    # `unfalsifiable-under-determination`): the cell IS the key of the determination the derivation rests on, alone, and the
    # arm's check refuses it unless that key is a register row, so the occurrence names a row that exists; a prose
    # mention is still a key of neither.
    if (deriv := load_schema().derivation) is not None:
        keyed_arms = {name for name, arm in deriv.arms.items() if arm["check"] == "register-key"}
        for row in conformance.derivation_rows(conformance_source.number_of(deriv.heading)):
            if row.key.startswith('DRV-') and ITEM_KEY_RX.match(row.key[len('DRV-'):]):
                keys[row.key[len('DRV-'):]] += 1
            if row.arm in keyed_arms and ITEM_KEY_RX.fullmatch(row.names.strip()):
                keys[row.names.strip()] += 1
    # ⚙ AND A ROW'S BODY: a row whose determination runs past one cell carries the rest under a
    # `#### <key>` heading after the table, and that heading is the row's own key a second time — the same row, never a
    # prose mention.
    if conformance.find_section(conformance_source.A1_SECTION) is not None:
        for body in conformance.shape(conformance_source.A1_SECTION).bodies:
            keys[body.key] += 1
    # ⚙ AND AN OLDER ANNEX ROW'S SHARES CELL: §10 and §12 name the §7 row whose determination a 2002 B.1 or 2014 A.1 item shares by its
    # key, a reference the register audit (`docchecks/register.py`) holds to an existing §7 row, so it is no prose mention either.
    for annex in conformance_source.OLDER_ANNEXES:
        for row in conformance.annex_rows(annex):
            for key in row.shared_keys():
                if ITEM_KEY_RX.match(key):
                    keys[key] += 1

    seen_tokens = collections.Counter(TOKEN_RX.findall(text))
    for token, count in sorted(seen_tokens.items()):
        if count != keys[token]:
            findings.append(
                f'"{token}" appears {count}× in CONFORMANCE.md but is the key of {keys[token]} register row(s) '
                f'(§7 determinations + §8 derivations) — an inventory row anchors on that token by a word '
                f'search over the WHOLE file, so an occurrence outside a row key resolves as a filed '
                f'determination. Cite items as "A.1 item N" in prose; the token is a row key and nothing else')
    return findings, numbered, unnumbered, pinned


# kb/Work R23 — the drift half: a SOURCE comment claiming "implementor item N" is a documentation claim, and
# a claim the register does not carry is the documentation equivalent of a dead lookup (the date functions cited item
# 171 for months while §7 had no such row). Each citation must name a REAL A.1 item AND a row §7 actually
# carries. The pattern deliberately catches both spellings used in the tree ("implementor item 171",
# "A.1 item 180", "Annex A.1 item 29" is E.3's numbering and is NOT matched — only A.1-anchored forms).
CITATION_RX = re.compile(r'(?:implementor item|A\.1 item)\s+(\d+)')


#: The inventory row of an A.1 item (`DOC-A.1-62`); the DOC rows of the other annexes are items of other lists.
A1_ROW = re.compile(r'DOC-A\.1-(\d+)')


def orphan_verdicts(inventory: list[dict], filed: set[int], withdrawn: set[int]) -> list[str]:
    """Every A.1 item the INVENTORY records a verdict for has a §7 row filed for it (the Unit test
    AnnexA1RegisterDriftTests.EveryVerdictedDocRow_HasItsRegisterDetermination runs this audit to read the register).
    The two artifacts are the same claim from opposite ends: a DOC row's whole evidence is its determination, so a verdict
    recorded against an item the register does not document would be a claim with nothing behind it.

    ⚠ EXCEPT an item a DECLINED module withdraws (`unreachable_items`, DERIVED from the `derived-verdicts` selectors, never
    listed here): A.1's preamble makes an item "not required if the optional or processor-dependent feature is not
    implemented", so such a row has no determination to file and must not be expected to have one.

    POPULATION BEFORE VERDICT: no kind-DOC row carrying a verdict would make this vacuous, and the A.1 back-fill is what changed.
    """
    verdicted = sorted(int(m[1]) for r in inventory if (r.get('verdict') or '') and (m := A1_ROW.fullmatch(r['rule-id'])))
    if not verdicted:
        return ['no kind-DOC inventory row carries a verdict, so the orphan check measured nothing: the A.1 back-fill is what changed']
    orphan = [n for n in verdicted if n not in filed and n not in withdrawn]
    return [f'{len(orphan)} A.1 item(s) carry an inventory verdict with no docs/CONFORMANCE.md §7 row: {orphan[:20]} (a DOC '
            "row's evidence IS its determination, so the verdict rests on nothing; an item a declined module withdraws is "
            'exempt and is reported as unreachable)'] if orphan else []


def tracked_files(root: pathlib.Path, top: str, pattern: str) -> list[pathlib.Path]:
    """The files under `root`/`top` whose name matches `pattern`: those of the repository, tracked or not yet added, and never the build
    output beside them (`bin`, `obj`), which a build running at the same time rewrites."""
    if not (root / top).is_dir():
        return []
    out = subprocess.run(['git', '-C', str(root / top), 'ls-files', '-z', '--cached', '--others', '--exclude-standard'],
                         check=True, capture_output=True).stdout.decode('utf-8')
    found = (root / top / p for p in out.split('\0') if p)
    return sorted(p for p in found if p.match(pattern) and p.is_file())


def sweep_source_citations(register: dict[int, dict], numbered: dict[int, str], src_root: pathlib.Path) -> list[str]:
    """Every `implementor item N` / `A.1 item N` citation in the greenfield source must correspond to a real
    A.1 item that §7 documents. Returns findings; separated from evaluate() so --self-test drives it too."""
    findings: list[str] = []
    for path in tracked_files(src_root, '.', '*.cs'):
        parts = path.parts
        if 'Generated' in parts:
            continue
        if not any(p.startswith('WiseOwl.Cobol.') for p in parts):
            continue
        text = path.read_text(encoding='utf-8', errors='replace')
        for m in CITATION_RX.finditer(text):
            n = int(m.group(1))
            line = text.count('\n', 0, m.start()) + 1
            where = f'{path.name}:{line}'
            if n not in register:
                findings.append(f'{where} cites "{m.group(0)}" but A.1 has no item {n}')
            elif n not in numbered:
                findings.append(f'{where} cites "{m.group(0)}" as documented, but CONFORMANCE.md §7 carries '
                                f'no item-{n} row — the claim is undischarged (A.1-{n}: '
                                f'"{register[n]["subject"][:60]}")')
    return findings


#: A citation of a LETTERED determination (`DOC-A.1-92b`) in code or a current doc. A bare `DOC-A.1-<n>` is also the
#: inventory rule-id of item n, which a comment, a test or a batch script legitimately cites with no §7 row behind
#: it; a letter exists ONLY as a §7 row key, so a lettered token that is no row names a determination not there.
LETTERED_CITATION_RX = re.compile(r'(?<!\d{4}-)\bDOC-A\.1-\d+[a-z]\b')
#: Where a lettered citation is checked: the compiler and runtime, the tests and the current-state docs. The DEVLOG
#: is history, and the register itself is checked by evaluate().
LETTERED_CITATION_ROOTS = (('src', '*.cs'), ('tests', '*.cs'), ('docs', '*.md'))


def sweep_lettered_citations(row_keys: set[str], root: pathlib.Path) -> list[str]:
    """Every `DOC-A.1-<n><letter>` citation under `root` must be the key of a §7 row."""
    findings: list[str] = []
    for top, pattern in LETTERED_CITATION_ROOTS:
        for path in tracked_files(root, top, pattern):
            if path.name == 'CONFORMANCE.md':
                continue
            text = path.read_text(encoding='utf-8', errors='replace')
            for m in LETTERED_CITATION_RX.finditer(text):
                if m.group(0) not in row_keys:
                    line = text.count('\n', 0, m.start()) + 1
                    findings.append(f'{path.name}:{line} cites "{m.group(0)}", which is no row key of '
                                    f'CONFORMANCE.md §7')
    return findings


def check_pins(pinned: dict[int, list[str]], inventory: list[dict], schema) -> list[str]:
    """Every SPEC-DERIVED `test-ref` on a DOC inventory row is named by that item's own §7 row(s).

    ⛔ WHY THIS IS THE HALF THE COMPUTED ANCHOR DOES NOT COVER. The anchor makes a mis-filed DETERMINATION
    unspellable; it does nothing about mis-filed EVIDENCE, and that is the half kb/Work A11 actually cost. The
    first back-fill closed item 87 (FORMATTED-CURRENT-DATE accuracy, §2023:15.38.4) on
    `SecondsPastMidnight_PinnedClock_ExactTicks` — item 171's test, which never calls the function — and both
    C# checks were structurally blind to it: `UnresolvedTestRefs` asks only that the method be declared, and
    `IsSpecDerived` only that the form and name qualify. Naming the pin in the DETERMINATION and requiring the
    two to agree is what makes an agent's free choice of "any method that compiles" impossible.

    Direction is deliberate: the inventory's spec-derived refs must be a SUBSET of what §7 names. §7 may name a
    pin the inventory has not recorded yet (the determination is ahead of the batch); the inventory may not
    close on evidence the determination does not claim.

    ⚠ A row the register does not carry at all is skipped, and that is not a hole. A DOC row an A.4 module
    WITHDREW declines the conditioning facility, so Annex A.1's preamble makes the item "not required if the
    optional or processor-dependent feature is not implemented" — §7 must carry no row for it, and demanding one
    would make the register claim a determination the standard does not ask for. Such a row still owes its
    WITNESS test; that obligation lives in `Schema.state_for`, not here. Asking `anchor_for` instead of
    `anchor_obliged` would report three withdrawn items
    as findings on a correct batch.

    ⛔ THE SKIP IS THE REGISTER'S CALL, NOT THE VERDICT'S (PB280 Q1). A DOCUMENTED-NON-SUPPORT row for an
    OPTIONAL element §7 records as "Not provided." HAS a determination, so its witness must be named in that
    row's `Pinned by` exactly as a CONFORMS row's is — and keying the skip on the verdict would have dropped
    precisely those rows from this check at the moment their goldens landed. `pinned` is the register as parsed
    by the caller, so it is also what decides here: the audit's fabricated §7 bodies stay hermetic and the live
    run reads the live document.
    """
    findings: list[str] = []
    determined = {f'DOC-A.1-{n}' for n in pinned}
    for row in inventory:
        rid = row.get('rule-id', '')
        if (m := ITEM_KEY_RX.match(rid)) is None:
            continue
        if not schema.anchor_obliged(row, determined):
            continue
        n = int(m.group(1))
        refs = [r for r in schema.split(row.get('test-ref', '') or '', schema.test_ref_sep)
                if schema.is_spec_derived(r)]
        # ⚙ KEYED ON "CLOSES", not "has a spec-derived test-ref". A row may
        # close on a signed DERIVATION instead of a test, and the claim this check exists to hold — that a
        # DOC row's evidence and its determination are ONE artifact — is about the closure, not about the form of
        # the evidence. Keyed on the test-ref alone, a derivation-closed item would drop out of the
        # check at the exact moment it starts moving the burn-down.
        derived = schema.derivation_stands(row)
        if not refs and not derived:
            continue
        if n not in pinned:
            findings.append(f'inventory {rid} closes on '
                            f'{refs or "a signed derivation"} but CONFORMANCE.md §7 carries no row for '
                            f'item {n}')
            continue
        for r in refs:
            if r not in pinned[n]:
                findings.append(
                    f'inventory {rid} cites the spec-derived test "{r}", which its own §7 row does not name in '
                    f'`Pinned by` ({pinned[n] or "empty"}) — the determination and its evidence disagree')
    return findings


def check_pin_resolution(pinned: dict[int, list[str]], schema, root: pathlib.Path) -> list[str]:
    """Every test-ref a §7 `Pinned by` cell names RESOLVES on disk, by the same rule the inventory's refs obey.

    ⛔ WHY THIS IS ITS OWN CHECK. `check_pins` holds the
    INVENTORY's refs to be a subset of what §7 names, and the C# `UnresolvedTestRefs` resolves the INVENTORY's
    refs; neither reads a ref that only §7 carries. A test renamed by a landing (such as
    `ToScaled_PastTheCarrier_RaisesChecked_SaturatesIntermediate_...`) would leave DOC-A.1-70's `Pinned by`
    naming a method that does not exist, and a reader following the determination to its evidence would find
    nothing; no other gate sees it. The determination's own evidence column is held to the inventory's standard: a
    path-template form must name an existing file, an xUnit form a `<Class>.cs` under its test directory that
    declares `<Method>(`.
    """
    findings: list[str] = []
    source: dict[pathlib.Path, str] = {}  # class file -> its text, read once
    class_files: dict[tuple[str, str], list[pathlib.Path]] = {}  # (test-dir, class) -> its files, searched once
    for n in sorted(pinned):
        for ref in pinned[n]:
            scheme, _, body = ref.partition(':')
            body = body.strip()
            form = schema.test_ref_forms.get(scheme)
            if form is None or not body:
                findings.append(f'§7 item {n} `Pinned by` names "{ref}", which is not a test-ref form '
                                f'({sorted(schema.test_ref_forms)}) with a body')
                continue
            if (template := form.get('path-template')) is not None:
                rel = template.replace('{0}', body)
                if not (root / rel).is_file():
                    findings.append(f'§7 item {n} `Pinned by` names "{ref}", but {rel} does not exist')
                continue
            # A bare <Class> pins the whole class (a determination whose evidence is a family of tests); it
            # resolves when the class file exists. <Class>.<Method> additionally needs the method declared.
            cls, dot, method = body.rpartition('.') if '.' in body else (body, '', '')
            if not cls or (dot and not method):
                findings.append(f'§7 item {n} `Pinned by` names "{ref}", which is not <Class> or <Class>.<Method>')
                continue
            key = (form['test-dir'], cls)
            if key not in class_files:
                class_files[key] = tracked_files(root, form['test-dir'], f'{cls}.cs')
            files = class_files[key]
            if not files:
                findings.append(f'§7 item {n} `Pinned by` names "{ref}", but there is no {cls}.cs under '
                                f'{form["test-dir"]}')
                continue
            if not method:
                continue
            rx = re.compile(r'\b' + re.escape(method) + r'\s*\(')
            for f in files:
                if f not in source:
                    source[f] = f.read_text(encoding='utf-8')
            if not any(rx.search(source[f]) for f in files):
                findings.append(f'§7 item {n} `Pinned by` names "{ref}", but {cls}.cs declares no method '
                                f'"{method}" (a renamed or removed test leaves the determination without its '
                                f'evidence)')
    return findings


#: A mention of clause 4.2.7 — not the tail of a longer clause number (`8.8.4.2.7`, `15.4.2.7`) and not a child of it.
CLAUSE_4_2_7_RX = re.compile(r'(?<![\d.])4\.2\.7(?!\.?\d)')
#: Annex A.1 named in a text: the list itself or one of its inventory rule-ids.
A1_NAMED_RX = re.compile(r'\bA\.1\b|\bDOC-A\.1-')
#: Annex A.4 named in a text: the optional-element list or one of its modules (`A.4.8`, `A.4.1`).
A4_NAMED_RX = re.compile(r'\bA\.4\b')
#: How far either side of a §2023:4.2.7 mention an `A.4` naming must sit to count as that mention's own.
GROUND_WINDOW = 200
#: How much of the text's opening also counts: a register row or a note that BEGINS with its module (`| A.4.8 |`,
#: `Annex A.4.8 (items 1 …`) names the annex of everything it then says, however long the row runs.
GROUND_HEAD = 80


def inherited_ground_findings(label: str, text: str, a1_item: bool = False) -> list[str]:
    """Every §2023:4.2.7 mention that is a ground for an Annex A.1 item is a finding.

    ⛔ WHY THIS IS A CHECK AND NOT A SWEEP. §2023:4.2.7's first sentence — "Language elements that an implementor may,
    but need not, implement are listed in A.4, Optional language element list" — scopes the clause to Annex **A.4**.
    The governing clause for an Annex **A.1** item is §2023:4.2.5, whose ¶1 applies it "to optional language elements for
    which an implementor claims support". The two clauses sit side by side and both carry a sentence about
    "optional" elements and user documentation, so a ground written for one gets quoted for the other, and the
    quoted sentence IS in the standard — `cite.py --check 4.2.7 "<the sentence>"` answers OK. The clause NUMBER is
    never re-derived once it is in a schema, a row's notes and the register (CLAUDE.md rule 1's inheritance
    failure mode): the inventory schema's DOCUMENTED-NON-SUPPORT `meaning` named it, DOC-A.1-127 / -206 copied it
    ("which this verdict's own `meaning` already names"), and it travelled into GR rows and the §7 preamble.

    The rule, as a predicate over a text: a §2023:4.2.7 mention must have Annex A.4 named within GROUND_WINDOW
    characters (or in the text's first GROUND_HEAD characters, where a row names its module). A text about an A.1
    item — `a1_item`, a DOC inventory row — must satisfy it for EVERY mention; any other text must satisfy it only
    where it ALSO names Annex A.1 beside the mention, since a mention far from A.1 is ordinary A.4 documentation
    (the §4 / §5 facility rows, the diagnostics' PostureClause). A row withdrawn through an A.4 module (items 84,
    85, 86, 173) names `Annex A.4.8` and passes; the A.1 optional-not-provided items name §2023:4.2.5 and carry no
    §2023:4.2.7 at all.

    ⚠ IT IS A PROXIMITY RULE, deliberately: it reads prose, and prose has no machine-readable "ground". An unrelated
    `A.4` naming inside the window would let a wrong ground through; the window is kept narrow (200 characters) so
    that takes a coincidence, and the self-test pins the boundary.
    """
    findings: list[str] = []
    head = text[:GROUND_HEAD]
    for m in CLAUSE_4_2_7_RX.finditer(text):
        window = text[max(0, m.start() - GROUND_WINDOW): m.end() + GROUND_WINDOW]
        if A4_NAMED_RX.search(window) or A4_NAMED_RX.search(head):
            continue
        if a1_item or A1_NAMED_RX.search(window):
            context = ' '.join(window.split())
            findings.append(f'{label} grounds an Annex A.1 element on §2023:4.2.7, which 4.2.7\'s own first sentence scopes '
                            f'to Annex A.4 — the governing clause for an A.1 item is §2023:4.2.5 (kb/Work PB593): '
                            f'"…{context[:160]}…"')
    return findings


def schema_texts(node, path: str = '') -> list[tuple[str, str]]:
    """Every string in the inventory schema, as (JSON path, text); a list of strings is one text of its lines."""
    if isinstance(node, str):
        return [(path, node)]
    if isinstance(node, list):
        if all(isinstance(x, str) for x in node):
            return [(path, ' '.join(node))]
        return [t for i, x in enumerate(node) for t in schema_texts(x, f'{path}[{i}]')]
    if isinstance(node, dict):
        return [t for k, v in node.items() for t in schema_texts(v, f'{path}.{k}')]
    return []


def register_units(markdown: str) -> list[tuple[int, str]]:
    """A markdown document as (first line number, text) units: a table row is one unit, and any other run of
    non-blank lines — a wrapped paragraph or blockquote — is one, so a sentence wrapped across lines is read whole."""
    units: list[tuple[int, str]] = []
    run: list[str] = []
    start = 0

    def flush() -> None:
        if run:
            units.append((start, ' '.join(run)))
            run.clear()

    for i, line in enumerate(markdown.splitlines(), 1):
        if not line.strip() or line.lstrip().startswith('|'):
            flush()
            if line.strip():
                units.append((i, line))
        else:
            if not run:
                start = i
            run.append(line)
    flush()
    return units


def sweep_inherited_grounds(conformance: str, inventory: list[dict], schema_json: dict) -> list[str]:
    """The three surfaces the inherited ground travelled through: the register (CONFORMANCE.md, a line at a time —
    a §7 row or a preamble paragraph is one line), the inventory's notes, and the schema's own prose."""
    findings: list[str] = []
    for first_line, unit in register_units(conformance):
        findings.extend(inherited_ground_findings(f'{conformance_source.PATH_REL}:{first_line}', unit))
    for row in inventory:
        findings.extend(inherited_ground_findings(row.get('rule-id', '?'), row.get('notes') or '',
                                                  a1_item=row.get('kind') == 'DOC'))
    for path, text in schema_texts(schema_json):
        findings.extend(inherited_ground_findings(f'inventory-schema.json{path}', text))
    return findings


def self_test_grounds() -> int:
    """Prove the §2023:4.2.7 ground check can fail, and for its own reason (feedback_green_gates_arent_evidence)."""
    far = 'x' * (GROUND_WINDOW + GROUND_HEAD + 20)
    cases = [
        ('control: an A.4 module row citing 4.2.7 passes',
         inherited_ground_findings('r', 'Annex A.4.8 (items 1 FORMAT clause) is an OPTIONAL element (§2023:4.2.7)', True), False),
        ('a DOC row grounded on 4.2.7 with no A.4 beside it is caught',
         inherited_ground_findings('r', 'A.1 item 150 is optional, and §2023:4.2.7 obliges the implementor to identify '
                                   'what is claimed.', True), True),
        ('a non-DOC text naming A.1 beside 4.2.7 with no A.4 is caught',
         inherited_ground_findings('r', 'GR4 by Annex A.1 item 150 and §2023:4.2.7)'), True),
        ('a non-DOC text that names no A.1 beside 4.2.7 is ordinary A.4 documentation and passes',
         inherited_ground_findings('r', 'the screen module is documented per §2023:4.2.7'), False),
        ('a row that BEGINS with its A.4 module passes however long it runs',
         inherited_ground_findings('r', '| A.4.8 | FORMAT |' + far + ' §2023:4.2.7 user documentation of A.1 item 84'), False),
        ('an A.4 naming far from the mention, outside the head, does not rescue it',
         inherited_ground_findings('r', far + ' A.4.8 ' + far + far + ' A.1 item 150 and §2023:4.2.7 ' + far), True),
        ('a longer clause number ending 4.2.7 is not a mention',
         inherited_ground_findings('r', 'A.1 item 99 per §2023:8.8.4.2.7 and 15.4.2.7', True), False),
        ('a sentence wrapped across two blockquote lines is read whole (A.1 on one line, 4.2.7 on the next)',
         sweep_inherited_grounds('> A.1 conditions the duty on provision, and\n> §2023:4.2.7 obliges us to identify it', [], {}), True),
        ('a table row beside a paragraph naming A.4 is its own unit',
         sweep_inherited_grounds('A.4.8 is declined.\n| x | A.1 item 9, §2023:4.2.7 |', [], {}), True),
        ('the schema walk joins a list of lines into one text',
         [f for p, t in schema_texts({'k': ['A.1 item 150', 'and §2023:4.2.7']}) for f in inherited_ground_findings(p, t)], True),
    ]
    rc = 0
    print('=== audit_annex_a1 --self-test (the §2023:4.2.7 ground check) ===')
    for name, findings, want in cases:
        if bool(findings) == want:
            print(f'  ok: {name}')
        else:
            print(f'  SELF-TEST FAILED: {name} -> {findings}')
            rc = 1
    return rc


def main(argv: list[str]) -> int:

    if '--self-test' in argv:
        return self_test()

    register = load_register()
    conformance = conformance_source.load(ROOT)
    text = conformance.text
    rows = conformance.a1_rows()
    findings: list[str] = []

    required = sum(1 for r in register.values() if r['requirement'] == 'required')
    optional = sum(1 for r in register.values() if r['requirement'] == 'optional')
    conditional = sum(1 for r in register.values() if r['requirement'] == 'conditionally required')
    unclassified = sum(1 for r in register.values() if r['requirement'] == 'unclassified')
    unreachable = unreachable_items()
    doc_all = sum(1 for r in register.values() if r['documented'])
    doc_unreachable = sorted(n for n in unreachable if n in register and register[n]['documented'])
    doc_required = doc_all - len(doc_unreachable)

    print('=== ANNEX A.1 REGISTER (from spec-rule-catalog.json, parsed out of the standard) ===')
    print(f'  items {len(register)}  =  required {required} · optional {optional} · '
          f'conditionally required {conditional} · unclassified {unclassified}')
    print(f'  identified as REQUIRING USER DOCUMENTATION: {doc_all}   (not required: {len(register) - doc_all})')
    if doc_unreachable:
        print(f'  ⊘ CANNOT ARISE — the feature is declined, so A.1\'s preamble makes the item not required: '
              f'{len(doc_unreachable)}')
        for n in doc_unreachable:
            print(f'      A.1-{n:<5d} {register[n]["subject"][:62]:<64s} ({unreachable[n]})')
        print(f'  → obligations in scope: {doc_required}')
    if required + optional + conditional + unclassified != len(register):
        findings.append('the requirement classes do not sum to the item count')

    # ⛔ THE CHECKS LIVE IN evaluate() AND NOWHERE ELSE. The reporting loop below only RENDERS; it must not
    # re-decide anything, or --self-test would be proving a different implementation than the one that runs.
    # (The first draft did exactly that — two copies of the same rules, which is the defect this repo keeps
    # re-learning: feedback_one_rule_one_place.)
    findings_from_rows, numbered, unnumbered, pinned = evaluate(register, text)
    findings.extend(findings_from_rows)
    # kb/Work R23 — source comments claiming "implementor item N" must be discharged by a real §7 row.
    src_findings = sweep_source_citations(register, numbered, ROOT / 'src')
    findings.extend(src_findings)
    # A lettered determination cited in code or a doc must be a real row.
    findings.extend(sweep_lettered_citations({r.key for r in rows}, ROOT))
    # The determination and its evidence are ONE artifact: §7's `Pinned by` cell and the inventory row's own
    # spec-derived test-ref must agree. Read from the one view, imported lazily so the register
    # audit's own checks above run before a refused store record stops it (a SystemExit naming the record).
    from inventory_schema import load_schema
    from inventory_view import inventory
    inventory_rows = inventory()
    findings.extend(check_pins(pinned, inventory_rows, load_schema()))
    findings.extend(check_pin_resolution(pinned, load_schema(), ROOT))
    # Population before verdict (the register loaded, §7 filed something), then the orphan check.
    if len(register) <= 200:
        findings.append(f'the A.1 catalog parsed {len(register)} items: the register did not load')
    if not numbered:
        findings.append('the audit filed ZERO §7 determinations, so "no findings" is a statement about nothing: the §7 table '
                        'or its parser is what changed')
    findings.extend(orphan_verdicts(inventory_rows, set(numbered), set(unreachable)))
    # No Annex A.1 element is grounded on §2023:4.2.7, which its own first sentence scopes to Annex A.4.
    findings.extend(sweep_inherited_grounds(text, inventory_rows, raw_schema()))

    print('\n=== docs/CONFORMANCE.md §7 ROWS ===')
    seen: set[int] = set()
    for key, element, _determination, _pins in rows:
        if (m := ITEM_KEY_RX.match(key)) is None:
            print(f'  ⚠ (unnumbered) {element[:74]}')
            continue
        n = int(m.group(1))
        if n not in register:
            print(f'  ⛔ {key:<5} NOT AN A.1 ITEM')
            continue
        # ⚠ MORE THAN ONE ROW PER ITEM IS LEGITIMATE, not a finding — but each carries its OWN key. One A.1
        # element can need several determinations (A.1-92 needs one for a function result's text image
        # (`DOC-A.1-92`) and one for evaluation under a floating-point argument (`DOC-A.1-92b`)). The first
        # draft failed on the second row and was simply wrong; the second draft let both share one key and
        # left every citing code comment unable to say which it meant.
        mark = 'ok' if corresponds(element, register[n], register) else '⛔'
        print(f'  {mark} {key:<5} {register[n]["subject"][:74]}'
              + ('   (further determination)' if n in seen else ''))
        seen.add(n)

    covered_doc = sorted(n for n in numbered if register[n]['documented'])
    covered_free = sorted(n for n in numbered if not register[n]['documented'])
    print('\n=== COVERAGE ===')
    print(f'  A.1 items with a §7 determination : {len(numbered)} of {len(register)}')
    print(f'    of which the standard REQUIRES documented : {len(covered_doc)} of {doc_required}'
          f'  ({100.0 * len(covered_doc) / doc_required:.1f}%)')
    if covered_free:
        print(f'    documented VOLUNTARILY (A.1 does not require it) : {covered_free}')
    print(f'  ⛔ REMAINING documentation obligations : {doc_required - len(covered_doc)}')

    print('\n=== FINDINGS ===')
    if not findings:
        print('  none — every §7 row names an A.1 item whose element it matches')
    for f in findings:
        print(f'  ⛔ {f}')

    if '--json' in argv:
        # ⛔ ONE LINE, PREFIXED, so a C# gate can find it without parsing the report — the idiom
        # scripts/corpus_sweep.py --json established and its --self-test reads. `filed` is
        # the POPULATION: a run that observed nothing must be distinguishable from a run that found nothing
        # wrong (feedback_verdict_evidence_invariant).
        print('JSON ' + json.dumps({
            'items': len(register),
            'filed': sorted(numbered),
            # The items a DECLINED module withdraws (derived from the `derived-verdicts` selectors, never listed
            # here). Emitted because the C# register gate needs the same set: such an item carries an inventory
            # verdict and must NOT be expected to have a §7 determination — A.1's preamble says so.
            'unreachable': sorted(unreachable),
            'pinned': {str(k): v for k, v in sorted(pinned.items())},
            'documented_required': doc_required,
            'discharged': len(covered_doc),
            'remaining': doc_required - len(covered_doc),
            'src_citations': len(src_findings),
            'findings': findings,
        }, ensure_ascii=False))

    if '--check' in argv:
        return 1 if findings else 0
    return 0


if __name__ == '__main__':
    ensure_utf8()
    sys.exit(main(sys.argv[1:]))
