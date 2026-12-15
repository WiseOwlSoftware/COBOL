## Entry 4789 — 2026-12-15 08:01 PST — Five 1985 tests credit 16 of the 39 owed format points of the III-IV, VI.6, VII and XIII slices; The 1985 coverage-point measure read figures and parse nodes wrongly: 214 owed points fall to 6; The 1985 suite's last six coverage points; The 85|2002 content variants: a register, a refuter and a placement that refuses across them

### Five 1985 tests credit 16 of the 39 owed format points of the III-IV, VI.6, VII and XIII slices

kb/Work PB7198, under PB7194. Account 2, 1985 content, tests only: no compiler file changed.

The points owed in PB7028, PB7030, PB7031 and PB7034 were 39 (III-IV 21, VI.6 8, VII 3, XIII 7). Five tests, each
derived from the general format and the rules that decide its output, now credit 16 of them:

- `pb7198_comment_entry_repeated_85` (IV.6.1.3.1): DATE-WRITTEN and SECURITY with comment-entries on several lines, 2 points.
- `pb7198_empty_communication_and_report_sections_85` (IV.6.3.2.2.1): COMMUNICATION SECTION and REPORT SECTION written with no
  entry, 2 points.
- `pb7198_inspect_replacing_before_and_after_85` (VI.6.18.2 format 3): AFTER and BEFORE after one BY, in both orders, and the
  repeated `literal BY literal` pair, 1 point; the expected text and the tally come from §1985:VI.6.18.4 GR8b, GR8c, GR14, GR17.
- `pb7198_search_all_conditions_85` (VI.6.22.2 format 2): three conditions joined by two ANDs with IS and TO each written and left
  out, 4 points; found elements and AT END from §1985:VI.6.22.4 GR3, GR4, GR6.
- `pb7198_report_file_value_of_85` (XIII.3.2.2): report-file FDs with VALUE OF in four forms and CODE-SET with and without IS,
  7 points; the I-O status 00 from §1985:VII.1.3.5 GRL2.1a.

Points by slice, before and after: PB7028 21 to 17, PB7030 8 to 3, PB7031 3 to 3, PB7034 7 to 0; the suite's points term 324
to 308. GnuCOBOL 3.2.0 gives each test PASS (recorded). WiseOwl's in-process runner passes all five.

The 23 points left each fail for a reason in the catalog or the standard, argued in kb/Work PB7198: the format tree of
IV.4.3.8.2.2 reads its braces as words (11); the FUNCTION arm of IV.4.3.8.4.2 sits in a `dataReference` frame (4) and the
`reference-modifier` operand of IV.4.3.8.3.2 and IV.4.3.8.5.2 is one token where the parse gives five (2); ENTER's language is the
implementor's (3); the RECORD DELIMITER tree has literal parentheses and its operands are a reel-device element and an
implementor-name (3).

### The 1985 coverage-point measure read figures and parse nodes wrongly: 214 owed points fall to 6

kb/Work PB7204, under PB7194. Account 2, 1985 content, harness and catalog only: no compiler file changed.

The four points branches (PB7196 to PB7199) wrote tests for the points they could and argued the rest unwritable: of the 326 owed,
208 could be credited by no legal program. Each argument was a fault of the measure. Merged, the four branches stood at 214
owed; this change leaves 6.

What was wrong, and what each fix is (each swept over all 253 formats of the catalog, comparing the catalog before and after so that
only the intended rows moved):

- **Alternatives stacked in one bracket read as a sequence.** `formats._alternatives` took rows that begin in different columns for
  one wrapped phrase, so the OCCURS bracket of the data description entry (§1985:VI.5.3.2, X.4.3.2), whose two OCCURS clauses each
  begin at the margin with their KEY and INDEXED phrases set in under them, read as a sequence: a tree no entry derives. A row at
  the leftmost row's margin now starts an alternative and a row set in from it continues the one above. The nine figures whose stack
  the old rule demoted were each looked at; the other seven read the same.
- **Two formats in one drawn box.** VI.5.3.2's 66 RENAMES and 88 VALUE formats were one tree. `points.split_formats` cuts a figure at
  its `Format n:` labels, closing the part before and opening the part after as boxes; it is the only figure of the catalog with two.
- **Figures whose drawing the reading cannot take**, read from the printed page (PDF pages 245, 661, 662, 684, 167, 387) into
  `formats.DECIDED_READINGS`, each held to its drawing's words by `agrees`: the communication description entry's three formats (the
  clauses or the series of data-names that replaces them, §1985:XIV.2.2.4 GR2; INDEXED BY under TABLE OCCURS), SEND format 2 (WITH
  identifier-2 and WITH ESI one brace), SPECIAL-NAMES (implementor-name-1 before each row of its brace; the ALPHABET brace),
  subscripting (the brace fused with its parentheses, so ALL and an offset had to follow the closing parenthesis) and RECORD
  DELIMITER (the brace's point drawn a column off, read as two literal parentheses). The catalog was searched for every tree that
  holds a literal parenthesis: the others are the intrinsic functions' `FUNCTION name (arguments)` and the function, reference-modification and
  qualification rows IV.4.3.8.3.2 to IV.4.3.8.5.2, which print their parentheses.
- **`coverage.py` read the wrong node.** `nestedProgram` was no operand of `source-program` (a contained program credited nothing);
  VI.5.10.2 and VI.5.5.2 print the head of a data description entry, which no clause node holds, so they are frames of the entry
  matched on its head (`ENTRY_PREFIX`); IV.4.3.8.4.2's FUNCTION arm arrives as a `functionCall`; a reference modifier is five parse
  tokens and one catalog operand (the parenthesized run that holds a colon); a communication description entry drops the record
  entries after its period.
- **`reachable.py` accepted text that is not COBOL.** Its witness is built from the tree, so a tree that read two OCCURS clauses as a
  sequence still had a "reachable" point. The matcher's check stays as `unearnable`, necessary and not enough; a point no test credits
  now needs a witness program (the witness text as source, in the shell its row's frame needs) that the built `cobol` parses and the
  matcher credits at that point, run by `coverage.py --record` and `--verify`, naming each point that fails. Rows whose points no
  portable program can earn are listed in `reachable.ARGUED` with their rule and stay owed. Run over the whole catalog
  (`reachable.py --prove`), the witnesses show 2104 points still in frames with no shell and 54 whose shortest text is not legal.
- **`measurements.py verify` (PB7195) had no caller.** The nightly now runs `generate.py`, `run.py --compiler wiseowl --editions 85` and
  `verify`, beside `coverage.py --verify`.

The points term by slice, 214 after the four branches merged to 6 after: PB7028 17 to 0, PB7029 71 to 0, PB7030 3 to 3, PB7031 3 to 0,
PB7033 42 to 3, PB7035 78 to 0. The 6 are ENTER (3, §1985:VI.6.12.3 SR1) and COPY ... OF/IN library-name (3, §1985:XII.2.3 SR1),
argued in `reachable.ARGUED`. The catalog's digest moved, so all 2,899 points records were rewritten (`coverage.py --edition 85 --record`).
Self-tests added: formats 13 to 17, points 11 and 12, coverage 15 and 30 to 34.

### The 1985 suite's last six coverage points

The refuter ruled on the six points the 1985 suite still owed. COPY ... OF/IN library-name was ruled portable: §1985:XII.2.3 SR1 says when a
text-name is qualified, not what a library-name means, the Implementor-Defined Language Element List has no COPY item, and supplying a
library is an external specification (§1985:I.1.5.2.4) on the footing of the default library. A test header now declares named libraries,
`libraries: {ALTLIB: [MSGTXT.cpy]}`; each text lies in a folder of the library's name beside the test and is also a `files` entry, so the manifest,
`run.py` and the in-process runner stage it as before, and both WiseOwl (`COPY t OF lib` resolves in the folder `lib`) and GnuCOBOL 3.2.0
(`cobc -I .`, measured under WSL) map a library to that folder. The generator refuses a COPY whose OF or IN names a library the test does not
declare, whose text the library does not hold, and an unqualified COPY of a text only a library holds. The portable test
`1985-FMT-XII_2_2-named-libraries` holds two libraries each with a text named ALTMSG, each copied with OF and with IN; it passes on WiseOwl
(run.py and the in-process runner) and GnuCOBOL, and credits the three points. XII.2.2 left `reachable.ARGUED`, and the README and design rule that
confined library folders to `wiseowl/` is corrected.

The ENTER points were ruled UPHELD on §1985:I.1.5.2.5.5 (an implementation may omit ENTER), with SR3 the weak leg. An argued point used to stay
owed for ever, so the line could never reach COMPLETE. The refuter's three records are now stored in `conformance-suite/argued-refutations/`;
`reachable.upheld` excludes a point from the owed count only when its record is UPHELD and cites the rule `ARGUED` names, and fails loudly on a
record that no longer applies. The status line prints `points 0 owed (3 argued, upheld)`. Points went from 6 to 0.

Validation: `suite_status.py --edition 85`, `generate.py --check` and `--self-test`, `coverage.py --edition 85 --record` then `--check`,
`crosswalk.py --check`, the harness self-tests (generate, cobol_source, coverage, suite_status, suite_slices, points), the new test through the
in-process runner and on GnuCOBOL. Re-recorded: the new test's points record, GnuCOBOL baseline and measurement; no other file.

### The 85|2002 content variants: a register, a refuter and a placement that refuses across them

A band says a rule exists; it does not say the rule means the same on both sides of an edition edge. Before a 1985 test is placed at
2002 the suite needs to know which 1985 rules 2002 changed. This entry records the register that says so, for the 85|2002 edge, and the
placement that reads it. No test's placement changed.

**The register.** `tests/version-matrix/variants/85-2002.json` judges every entry of the lists the held 2002 text prints and of
`docs/VERSION_CHANGE_REFERENCE.md` Table 7: Annex F.1 (40 items), Annex F.2 (149 items), the FLAG-85 directive's options
(§2002:7.2.11.3 GR4: ten and ALL) and Table 7's rows 7.1 to 7.145. 167 items: 142 variants carrying 371 distinct 1985 rule ids, 25 not-variants
each with its class (new-facility, undefined-in-85, implementor-defined, same-rule, flag-only, facility-window, later-edge,
not-an-edition-delta). A variant names its 1985 rows, its 2002 rows where it has them, and a quotation of each edition; every quotation
passes `cite.py --check` and carries at least three real words, except a printed format (no sentence to quote), cited with a null quotation
and the format row it names. Of the variants, by the change their text makes: 65 rules `alters` (the same legal source has another effect), 212
`restricts` (1985 made legal what 2002 refuses or leaves undefined: the 18 removed elements, segmentation, the debug module), 107 `relaxes` (a 1985
restriction 2002 lifts). `restricts` makes a test of the 1985 form a flagged twin (accepted at 85, flagged at 2002); `alters` asks a
per-edition expected output; `relaxes` only adds legality, so a test accepted at 85 stands at 2002 unchanged and the twin it asks is a
test of the newly legal form, accepted at 2002 and flagged at 85 (`newer-form-twin`).
`variants` is not an inventory row field (a row field is one string, held by the newest edition's row), so the vocabulary is the
`variants` block of `inventory-schema.json` and the reader `scripts/spec/variants.py` and its audit `scripts/spec/audit_variants.py`, whose `--check` is the gate audit `VARIANTS 85-2002`
(CI group `tree`): every F.1 and F.2 number the text prints and every Table 7 row is judged by exactly one item, every id exists in its
catalog, every FLAG-85 option resolves, and each item has exactly one refutation record.

**The refuter.** One `cobol-refuter` read the whole register (not an item at a time) against the 1985 and 2002 texts. 137 items were UPHELD, 9 AMENDED
and 4 OVERTURNED; the amendments and overturns are applied and its 167 verdicts (one per item, the 17 items it split out included) are
`85-2002-refutations.jsonl`. What it found: F.1 items 18, 19 and 39 were filed as undefined in 1985 and are restrictions (1985 made USE on a sort
file, a FROM operand a MOVE would refuse, and a random-access SORT USING file legal); 15 of the F.2 items filed as a new facility lift a stated 1985
restriction (CALL BY CONTENT descriptions, the INVALID KEY phrase, SIGN in a report entry, and so on); VCR-7.65 was a 2023 edge, not an 85|2002 one;
VCR-7.63 alters the effect rather than refusing the source (2002 reports status 44 where 1985 writes); rows missing from the debug module, NUMVAL-C,
SORT USING and the READ item.

**Placement.** `placement.standing` classes a test by its rules: each 1985 rule stands for itself, a 2023 rule for the 1985 rules that carry into it
(`next.to`). `flagged-twin` (a restricts variant), `per-edition-out` (alters), `unresolved` (a rule whose change record is CHANGED or REMOVED
with no variant, or with no 1985 source: nothing shows it unchanged), `unchanged` (every source KEPT or relaxed, none a restricts or alters variant).
Of the 2962 tests accepted at 85: 260 flagged-twin, 201 per-edition-out, 1322 unresolved, 1179 unchanged (the counts by clause family are `placement.py --report`; the unresolved are
for the 2002 writing wave to adjudicate, not to place). `generate.py` refuses a test accepted at both 85 and 2002 across a variant that is not a flagged
twin or holds no `<id>.2002.out`. 75 tests already stood across a variant; they are `conformance-suite/harness/variant-baseline.json`, a ratchet
the wave empties (a test off the list is refused; one on it that no longer stands across a variant is refused until it leaves).

Validation: `audit_variants.py --check` GREEN, `generate.py --check` GREEN (12285 tests), the self-tests `scripts/selftests/spec/audit_variants` and
`conformance-suite/harness/selftests/placement`, `coverage.py --edition 85 --check`, the inventory drift tests that read `inventory-schema.json`,
`work.py check`, `preflight.py` and `gate.py --audits-only`.

