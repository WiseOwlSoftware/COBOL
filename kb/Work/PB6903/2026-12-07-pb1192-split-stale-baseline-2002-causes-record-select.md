# PB6903 addendum 2026-12-07: pb1192 splits at the implementor's boundary, a stale baseline has its self-test, the eight 2002 failures have causes, `measurements.py record` selects its population

## 1. pb1192 and the sweep for an implementor's boundary (item 1)

**Decided as PB6900 decided pb5125.** `pb1192_relative_write_boundary_85` expected `K3E9=24 INVALID` for record number 3 000 000 000 and
`K600M=00 VALID` for 600 000 000. Both are the implementor's: "The implementor specifies the manner in which these boundaries are
defined" (§1985:VIII.1.3.4, I-O Status = 24; §2002:9.1.12.4 GR4, both `cite.py --check`ed OK), so a processor whose file reaches
3 000 000 000 answers `00` and one that does not reach 600 000 000 answers `24`, and neither departs from the text. (PB6903's
`spec_refs` and PB6900's addendum cited `§2002:14.8.47.3 GR29b` for the 2002 form of the sentence; `cite.py --check` finds the 2002
text of the boundary in `§2002:9.1.12.4 GR4`, and 14.8.47.3 GR25a is the rule for the relative key's own maximum. The note's
`spec_refs` are corrected.)

**The test is split, not dropped.** The other legs are portable rules (the relative key data item's own maximum, §2023:14.9.51.4
GR29a, §1985:VIII.1.3.4's "a sequential WRITE statement is attempted for a relative file and the number of significant digits in the
relative record number is larger than the size of the relative key data item described for the file", §2002:14.8.47.3 GR25a), so:

- `cases/14.9.51-WRITE/pb1192_relative_write_boundary_85` (moved from `9.1.13.5-...`: its rules are now GR-14.9.51.4-29 and -33 only,
  and the generator files a test under the clause of its rules) keeps K5, CLOSE1, READ1/2, SEQ9, SEQ10, READ4/5: the in-bounds key,
  the nine releases that fill a one-digit relative key and the tenth that must be refused with `24` and not released (GR15).
  Its `.out` is computed from those rules (10 lines); Wise Owl prints exactly it at `--std 85` and `--std 2002` (run_probe).
- `cases/9.1.13.5-.../pb1192_relative_write_implementor_boundary_85` (new, `portable: unverified`, rules GR-9.1.13.5-4, GR-14.9.51.4-29,
  GR-14.9.51.4-33, DOC-A.1-107) keeps K600M, K5, CLOSE1, K3E9, CLOSE2, READ1-3 (9 lines of the old `.out`), Wise Owl-only like the
  `pb5125_relative_write_key_range*` tests. The six inventory rows that named pb1192 as a witness name it (DOC-A.1-107, GR-9.1.13.5-4
  by the new test alone; GR-14.9.51.4-29/-33 and 2002-GR-14.8.47.3-25/-29 by both), and `docs/conformance/7/DOC-A.1-107.md` lists the
  new test. `suite_status --edition 85` before and after: `rows 791 · points 1006 · NIST 6651 · second compiler 0 · transcription 0`
  both times (the boundary rows keep their other witnesses).
- The generator's and Wise Owl's own checks agree: `generate.py --check` GREEN (11 754 tests, 2 373 in the suites, the same 2 373: the
  new test is not portable); `Conformance.trx` of `dotnet test --filter DisplayName~pb1192`: 4 of 4 Passed (the portable test at 85 and
  2002, the new one at 85 and 2002).

**Second compiler.** The portable half still FAILs under GnuCOBOL 3.2.0 at 85 and at 2002, now for a reason the rule fixes:
`SEQ10=00 VALID` where §1985:VIII.1.3.4 and §2002:14.8.47.3 GR25a require `24` and the invalid key condition (the tenth sequential
WRITE of a one-digit relative key). It is a GnuCOBOL departure from both texts, not a portable-test defect; the test is in the
suites but in no catalog population (its rules name no `1985-` row), so the baseline records the FAIL (unchanged) and no measurement
cause exists to re-adjudicate; no earlier cause depended on K3E9 (the measurement holds no pb1192 entry).

**The sweep (one reproducible query).** `python conformance-suite/harness/generate.py` writes the suites, then the script below reads
every held edition's `suites/<edition>/manifest.json` (a test once if it runs at several editions), removes comments, quoted text
and the NIST sequence area, and prints every hit:

- Q1 over a program that declares a file (SELECT): a numeric literal of 6 or more digits outside a PICTURE/OCCURS/size line (L);
  `PERFORM n TIMES` with n >= 1000 (T); RECORD CONTAINS, BLOCK CONTAINS or a PICTURE size of 256 or more, or OCCURS of 100 000 or
  more (S).
- Q2 over a program with ORGANIZATION RELATIVE or INDEXED: a numeric literal of 5 or more digits (K).

Before the split it printed 14 hits in 2 284 tests: pb1192's two literals and 12 others; after it, 12 hits and none is a boundary
(`-- 12 hit(s) in 2284 distinct tests`):

| test | hit | decision |
|---|---|---|
| start-length-standard-sdidi-amount | `WITH LENGTH ONE + ONE / 100000000000000000000` | an arithmetic-expression the standard intermediate holds (§2002:14.8.37.3 GR14); no file size |
| 1985-GR-VII_3_8_4-14 | `MOVE 1234567 TO R-B` | a value in a PIC 9(7) item |
| pb5924-page-counter-range-85 | 999998 / 999999 to PAGE-COUNTER | the range the text fixes (§1985:XIII.1.2.2: "must be capable of representing a range of values from 1 through 999999") |
| 1985-GR-XIV_2_2_4-8/-9/-14/-26/-27, XIV_3_1_4-1/-2 | 111111, 11111111, 999999 moved to date, time and count items of COMMUNICATION | values of items, no size an implementor sets |

No other test names a relative record number, key size, file size or record count above its text's own range. The siblings already
withdrawn (`pb5125_relative_write_key_range`, `_declarative`, `_file_status_2002`, `_pre2014`) are `portable: unverified` and so
absent from the manifests, which is the same decision.

```python
"""PB6903 item 1: every portable test of every edition's suite that names a size an implementor sets.
Run at a worktree root after `python conformance-suite/harness/generate.py` (it writes suites/<edition>/manifest.json).
Per test of a manifest (comments, quoted text and the NIST sequence area removed), two queries:
  Q1, for a program that declares a file (SELECT):
    L  a numeric literal of 6 or more digits (100 000 and up) outside a PICTURE/OCCURS/size clause
    T  PERFORM <n> TIMES with n >= 1000
    S  a size clause: RECORD CONTAINS / PIC X(n) / PIC 9(n) with n >= 256, or OCCURS n with n >= 100000
  Q2, for a program with ORGANIZATION RELATIVE or INDEXED:
    K  a numeric literal of 5 or more digits outside a PICTURE clause
Output: one line per hit: edition test line kind text."""
import json, re, sys, pathlib
root = pathlib.Path('conformance-suite')
seen = {}
for ed in ('85', '2002', '2014', '2023'):
    m = json.load(open(root / 'suites' / ed / 'manifest.json'))
    for t in m['tests']:
        seen.setdefault(t['source'], (t, []))[1].append(ed)


def code_lines(text):
    out = []
    for n, raw in enumerate(text.splitlines(), 1):
        if len(raw) > 6 and raw[6] in '*/':
            continue
        if re.fullmatch(r'[0-9 ]{6}', raw[:6]):
            raw = '      ' + raw[6:]
        line = raw.split('*>')[0]
        line = re.sub(r'"[^"]*"|\'[^\']*\'', '""', line)
        out.append((n, line))
    return out


hits = 0
for src, (t, eds) in sorted(seen.items()):
    text = (root / src).read_text(encoding='utf-8', errors='replace')
    lines = code_lines(text)
    tag = '/'.join(eds)
    keyed = re.search(r'ORGANI[SZ]ATION\s+(IS\s+)?(RELATIVE|INDEXED)', text, re.I)
    has_file = any(re.search(r'\bSELECT\b', l, re.I) for _, l in lines)
    for n, l in lines:
        u = l.upper()
        in_pic = re.search(r'\bPIC(TURE)?\b', u) or 'OCCURS' in u or 'RECORD CONTAINS' in u or 'BLOCK CONTAINS' in u
        if has_file and in_pic:
            limit = 100000 if 'OCCURS' in u else 256
            ks = [int(k) for k in re.findall(r'\(\s*(\d+)\s*\)', u)]
            m2 = re.search(r'(?:CONTAINS|OCCURS)\s+(\d+)', u)
            if m2:
                ks.append(int(m2.group(1)))
            if any(k >= limit for k in ks):
                print(f"{tag} {t['id']} {n} S {l.strip()}")
                hits += 1
            continue
        if in_pic:
            continue
        m3 = re.search(r'PERFORM\s+(\d+)\s+TIMES', u)
        if has_file and m3 and int(m3.group(1)) >= 1000:
            print(f"{tag} {t['id']} {n} T {l.strip()}")
            hits += 1
        if has_file and re.search(r'(?<![\w.-])\d{6,}(?![\w-])', u):
            print(f"{tag} {t['id']} {n} L {l.strip()}")
            hits += 1
        elif keyed and re.search(r'(?<![\w.-])\d{5}(?![\w-])', u):
            print(f"{tag} {t['id']} {n} K {l.strip()}")
            hits += 1
print(f"-- {hits} hit(s) in {len(seen)} distinct tests", file=sys.stderr)
```

## 2. A planted stale BASELINE (item 2)

`generate.py --self-test` gains `arm: a baseline entry of a test no suite holds is a stale record: reported against the baseline, the
tree RED, no refusal` and `arm: ... and the suites are written all the same`. It plants a profile, an adapter and a baseline
`{"85": {"nobody": "PASS"}}` for a compiler `stub` (so `config.check_tree` has nothing to refuse), runs `generate()` and requires
return 1, no refusal, exactly one stale record in `baselines/stub.json` naming `85 nobody`, and `suites/85/manifest.json` written.
**Mutation:** the loop `for rel, message in config.stale_records(root, held_suites): reader.stale.append(...)` deleted from `generate()`
(a backup copy restored after): `SELF-TEST FAILED: arm: a baseline entry of a test no suite holds is a stale record ... — got []`,
`generate.py --self-test: FAILED`; restored: `ALL GREEN`. (The stale-measurement arm of PB6900 stayed green under that mutation, as the
review found.)

## 3. The eight unclassified 2002 failures (item 3)

Re-run on cobc 3.2.0 under WSL (`run.py --compiler gnucobol --editions 2002 --test <id> ...`, all 8 FAIL as recorded). Each is a
program the 2002 text makes legal, and which GnuCOBOL does not translate or runs to a different result. None is a Wise Owl defect
(Wise Owl passes each: it is in the 2002 suite) and none is non-portable (each pins only what the cited rule says). All 8 are
`gnucobol-nonconformance`; the citations are `cite.py --check`ed OK against the 2002 text.

| test | GnuCOBOL says | citation and its text |
|---|---|---|
| g2002-pic-float-edited-bounds-accepted | `A=34 B=08 C=06` where the text gives 35, 9, 7 | §2002:13.16.38.3 GR13: "The symbol 'E' is counted in the size of the item" |
| g2sum07_sum_repository_intrinsic_unprefixed | `syntax error, unexpected +` at `SUM OF WA + WB` (a reduced program of two WORKING-STORAGE items fails the same) | §2002:13.16.52.2 SR1: "Each data-name-1, identifier-1 or arithmetic-expression-1 is an addend" |
| pb5575-std-arith-argument-rules, pb5718_numval_family_31_digits_standard, set-index-by-standard-sdidi-amount, set-pointer-by-standard-sdidi-amount | `STANDARD ARITHMETIC is not implemented [-Wpending]` | §2002:11.8.4.2 GR2: "If the STANDARD phrase is specified, the techniques used in handling arithmetic expressions ... shall be those specified for standard arithmetic" |
| pb5719_numval_f_three_exponent_digits, set-index-outside-table-checked | `USE AFTER EXCEPTION CONDITION is not implemented [-Wpending]` | §2002:14.8.45 Format 3 (USE ... EXCEPTION CONDITION exception-name-1) |

The root this needed: `measurements.py` accepted a `gnucobol-nonconformance` only with a `§1985:` or `§1989:` citation (the 85
edition's text), so no 2002 failure could carry one. `CITATIONS` now maps each edition to its own text's prefix (85: 1985 or 1989;
2002: `§2002:`), the refusal says which, and the self-test refuses a 2002 failure citing 1985 and an 85 failure citing 2002.
`DESIGN-conformance-suite.md` §5 says so.

The recorded 2002 measurement is 11 of 646 tests, all 8 failures bucketed and caused (`PASS 3 · FAIL 8`): `run.py` runs the 270 tests
of the 2002 suite and 11 of those name a catalog row of the 2002 text; the other 635 population tests are not cleared yet, so the
second compiler's 2002 term stays the measure-first plan's (PB6900 recorded the same 11).

## 4. `measurements.py record` selects its population (item 4)

`record` refused any result outside the edition's population, which a whole run holds (85: 354 suite tests that name no 1985 row, 2002:
258), so PB6900 cut the run with a scratch filter. `select(results_files, edition, population_ids)` now takes the population's results
out of the files and returns how many it set aside; `record` uses it and returns the count; `main` prints it. The population
itself was already one mechanism (`measurements.populations(reader.cases, inputs.schema)`: `main` and `suite_status` both call it), so
no second reading was written. Self-test (`test_measurements.py`, case 04): a result outside the population is set aside, counted and
not recorded; mutation (`chosen = dict(merged)`): the case is RED, restored GREEN.

Recording, from the one whole run `run.py --compiler gnucobol --record-baseline --jobs 24` (WSL, cobc 3.2.0; `2846 test(s) at 4
edition(s): PASS 1977 · FAIL 663 · NOT APPLICABLE 185 · NO VERDICT 21`, `CHANGES against baselines/gnucobol.json: none`, so the
committed baseline is exactly the tool's output, pb5125 absent): `measurements.py record --edition 85` over that `results.json`:
`RECORDED - gnucobol at 85: 2086 of 2086 tests (PASS 1539 · FAIL 526 · NOT APPLICABLE 7 · NO VERDICT 14), 540 bucketed ... 354
result(s) of tests outside the population set aside` (no change to the 85 record); `--edition 2002`: `11 of 646 ... 258 result(s) ... set
aside`. No scratch filter, no `res-pop.json`.
