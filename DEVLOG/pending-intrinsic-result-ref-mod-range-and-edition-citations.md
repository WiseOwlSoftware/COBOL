## An intrinsic function result meets the reference-modification range screen, and more refusals cite their own edition's rule

**kb/Work PB6351** (under-rejects, binding). `MOVE FUNCTION UPPER-CASE (A) (20:5) TO B`, with A a PIC X(10) item, compiled with no
diagnostic. The re-probe also showed `(8:5)`, `FUNCTION CURRENT-DATE (22:1)` and `(1:22)` compiling. The one compile-time range
screen, `RefModBinder.LiteralRefModRangeViolation`, took a `DataItem`, so the intrinsic arm of `IntrinsicBinder.ResultRefMod` had
nothing to pass it. Its comment said the size "is screened where it is known", and that was false.

The fix makes the screen judge a size rather than an item. `RefModBinder.FixedPositionCount` gives the size of a data item (null for
a dynamic-length, ANY LENGTH or occurs-depending item). `IntrinsicBinder.WholeResultWidth` gives the size of an intrinsic result:
the catalog's `IntrinsicResultLength`, which is a fixed count or argument-1's static width. A user function's RETURNING item gives
the size of its result, as before. The CONTROL clause path of `ReportSectionBinder` asks `FixedPositionCount` too.

The four probes now draw COBOL2670 (§2023:8.4.3.3.4 GR5b/GR5c). The screen's citations were a two-arm `CiteRule`, and its 2023
locator `5) b)` was not a rule designator. They now name §2002:8.4.2.3.3 and §2014:8.4.2.3.3 GR5b/GR5c and §1985:IV.4.3.8.4.4
GR4a/GR4b. The goldens are in `cases/8.4.3.3-Reference-modification/`: two `pb6351-*` refusals and an accepted boundary test,
`pb6351_intrinsic_result_ref_mod_bounds`, each at all four editions. `DOC-A.1-69` names the function-result arm.

**kb/Work PB6220**, retired. The re-probe at `--std 2002` refuses `USAGE OBJECT REFERENCE` of an unexpanded parameterized class
with COBOL0813. That refusal is the recorded determination D-PARAMETERIZED-UNEXPANDED (kb/Work PB5625, 2026-11-15), and
`ParameterizedGround` already cites the 2002 text for it. The 2023 rule is not being applied at 2002. The same probe turned up the
rest of the note's sites, which cited 2023 rules at 2002 and 2014: COBOL2240 and every `OoExpansion.Expand` message, COBOL1761 and
COBOL0813's USAGE clause. Each now cites its edition's own rule.

**kb/Work PB6118 and PB5922** (the 2002 and 2014 direction of PB4950). The remaining literal 2023 rules in `IntrinsicBinder.cs`
now cite their edition's rule:
- COBOL2234, the function-pointer parentheses rule (a 2014 rule);
- COBOL1544, OMITTED as an intrinsic argument;
- COBOL1501's REPOSITORY hint;
- the bracket rule of the NUMVAL-C LOCALE alternatives;
- the report SUM rule.

The locale-name family follows the same shape: COBOL1664 for PICTURE LOCALE, ALPHABET IS LOCALE and CHARACTER CLASSIFICATION, and
COBOL1666, COBOL1667 and COBOL1668 for the SET LOCALE rules and formats.

Every locator went through `cite.py --check`, except the SET Format headings, which are syntax diagrams cite.py cannot quote and
were read on the page. Measured with `WISEOWL_COBOL_RECORD_CITATION_SWEEP`:
- 2002: the ratchet `edition-citation-sweep.json` went from 485 codes to 475 (2976 lines).
- 2014: it went from 498 codes to 487 (2746 lines).

COBOL1630 and COBOL2049 had already stopped offending on main. One refusal (`pb64t1-alphabet-locale-name-undeclared`) pinned the
2023 citation in its expected text at all three editions, so it now expects the edition-neutral part of the message. PB6118 and
PB5922 stay open on the rest of the sweep.

**Self-review.**
- One screen: there is no second range rule. The DataItem test moved into `FixedPositionCount`, and the four callers ask it.
- No edition conditional: the analyzer WOCA0001 refused a `Has(2002)` ternary, and the hint went back to the `Cite("", hint)` shape.
- No allocation on a hot path.
- The comment of `ResultRefMod` now states the rule it implements.

The gate's verdict is recorded in the wave report (E:/COBOL-coord/scratch/reports/w20262186c-PB5922-report.md).
