# The per-edition conformance suites — design (kb/Work PB3160)

**Status: Revision 4 (kb/Work PB6046)**, on the owner's "replan the test suite. Lots has changed". It keeps revision 3's tool contracts (§3-§5, the case file, the site judgment, the adapters and the
verdicts) and the owner's decisions 1-17 (§1.1) except decision 15, whose order §8 replaces, and replaces its order of work (§8) and its slices (§13) for COBOL-85:
the 85 suite's unit is the 1985 catalog's row; four denominators are measured first; one pilot runs end to end; tests clear
mechanically where two compilers agree. Revision 3's figures, measured on
main at 33f2c1ecc by the scripts in `E:/COBOL-coord/scratch/pb4614/`, stand in §2-§7 as that revision's measurement, and
revision 4's own are in §2's first paragraph and PB6046.

## 1. The direction and the decisions

The owner decision: "Separately, I think we should evolve all test cases to separate suites for each COBOL
specification version, more or less positioning them as conformance tests equivalent to the NIST tests. However, we
need not use the NIST structure as that is a 40+ year old designs. We can modernize". The owner then decided that "Any
COBOL compiler" can run the suites (expected results are outputs and diagnosis sites, never WiseOwl codes, and the suite
can be licensed on its own); that they are "A: one tree, generated" (§4); that revision 1's case format, tree, harness
and migration "Looks right"; and "Pilot now, rest after GAP": the move and the pilot now, the clause-by-clause
completion after zero GAP (kb/Work PB2911; the owner has released its "zero known defects" half).

**Success** is one suite per edition (85, 2002, 2014, 2023, and 2027 once published), each witnessing every rule of its
edition that a program can observe, inherited rules included, and every coverage point of those rules (§3.4), by tests
whose expected results come from the ISO text. The COBOL-85 suite measurably subsumes NIST CCVS85 (§6.3). Any conforming
compiler can run a suite and get a per-test verdict that FAILs only for a non-conformance. A rule WiseOwl declines
(documented non-support) counts as witnessed only once some compiler has passed a test written from the standard.

**"Every rule" means every row of the rule catalog.** Some normative prose has no row (8.3.2.1's "not more than 63
characters" sentence, 6.4.2's continuation rules); a lexical scan finds at most about 129 of the 2,189 "shall"
sentences of clauses 6-16 in no row (`review-fidelity/uncatalogued_shall.py`). §9's text-to-rows check closes that gap
(S19).

**What "85" is.** ISO 1989:1985 with its two amendments: FLAG-85 flags incompatibilities "between the specifications in
ISO 1989, including ISO 1989/Amd 1 and ISO 1989/Amd 2, and this International Standard" (§2002:7.2.11.3 GR1), and
§2002:F.2 item 77 says "Previously, the intrinsic function facility was a separate module and its
implementation was optional". So NIST-85's IF module (45 programs, 732 units) is in scope. An 85 fact is proved from
the 1985 text (decision 10, §3.5).

### 1.1 The owner's decisions

The owner decision: "we should run a deep architectural design for the test suite at some point to decide
how they should be structured. E.g. For each ISO section reference? Each alternative statement? How do we test for
proper error reporting? It's a hard problem.": "Our test suites must be comprehensive enough to subsume and
replace the NIST-85 tests for Cobol-85, plus provide equivalent best in brand test suites for each subsequent Cobol
version." And: "Fuzz generation is random and we want a comprehensive ISO spec test suite".

| # | Decision | Lands in |
|---|---|---|
| 1 | Every inventory rule row has a test, AND every alternative of every general format (each choice, optional phrase, repetition) appears in at least one accepted test. No pairwise combinations | §3.4 |
| 2 | The portable suite judges a violation at the ISO minimum: a compiler that flags it at the marked line passes whether it warns or refuses. WiseOwl's exact codes and refusals are recorded in a separate WiseOwl layer | §3.2 |
| 3 | NIST-85 subsumption is a measured feature map: every NIST-85 test mapped to the ISO rules it exercises, each with an 85 suite test, and a report showing 100% of NIST's tested behavior covered, plus what NIST missed. NIST programs are not copied | §6.3 |
| 4 | The COBOL-85 suite comes first, until it measurably subsumes NIST-85; then 2002, 2014, 2023, each reusing the tests that stay valid | §8 |
| 5 | A 2014 placement rests on the 2014 text (`specs/ISO_COBOL_2014.md`): the rule is a row of the 2014 catalog, cited `§2014:` and checked by `cite.py`. No 2014 placement rests on inference, so none carries a marker and the report lists none apart | §3.5, §4.1 |
| 6 | A test depending on an Annex A.1 choice reads the expected value from each compiler's profile (WiseOwl's from `docs/CONFORMANCE.md`); an undocumented choice is reported, not failed | §3.3, §5 |
| 7 | A row is suite-witnessed at an edition only when EVERY applicable coverage point inside it is (format alternatives, table cells, lettered sub-items); otherwise it is partial, and points witnessed is a second axis | §3.4, §4.1 |
| 8 | The coverage measure may read WiseOwl's parse tree to credit format points; cases stay compiler-neutral and no verdict depends on it | §3.4 |
| 9 | A diagnostic away from the marked site is UNLOCATED; one that also fires on the control is NOT DISCRIMINATING; neither is a FAIL | §3.2, §5 |
| 10 | The 1985 text is held (`specs/ANSI_COBOL_1985.md`): a COBOL-85 fact is proved from it through the rule lineage (owner decision, kb/Work PB4991; DESIGN-spec-conformance-review.md §10.2) | §3.2, §3.5 |
| 11 | NIST-85's 17 FIPS subset-flagging programs (177 "NON-CONFORMING STANDARD" flags; FIPS PUB 21-1, a US federal layer with no ISO text) are outside the suite: the NIST map lists them as excluded with that reason, and "subsumes NIST-85" means all of NIST's ISO-language tests | §6.3 |
| 12 | WiseOwl implements the Communication facility at 85 and 2002 (NIST's CM module), so the suites can witness it; its current refusal gets a kb/Work note | §3.5, §6.3 |
| 13 | Intake programs (fuzz, vetting and report repros) are committed as source material holding provenance only; their target rows and status live in their kb/Work notes | §6.2 |
| 14 | The portable 2014 suite places the four 2014 edges the 2014 text decides: the PICTURE character-string of 63 characters (§2014:13.18.40.2 SR4; §2014:E.3 item 19), the endianness-phrase and encoding-phrase of the USAGE clause (§2014:13.18.60.1), the FLOAT-BINARY clause (§2014:11.9.7) and the FLOAT-DECIMAL clause (§2014:11.9.8) of the OPTIONS paragraph. The last three are processor-dependent at 2014 (§2014:A.3 items 6, 7, 12, 14 and 15), so a test of one names it in `requires` by its 2023 name: `A.3-12` for the FLOAT-BINARY clause (§3.1) | §3.5 |
| 15 | The pilot (S3) runs after S5-S8 and before the coverage-point catalog, and sets its scope. **Superseded by revision 4** (kb/Work PB6046): the pilot runs after Stage 0's measurements, which include the 1985 point catalog | §8 |
| 16 | The tool slices (generator, point extractor, NIST crosswalk) may start now as pilot work; the GAP rise they cause is reported as newly measured scope, not regression | §4.1, §8 |
| 17 | Fewer files: "We should reduce the number of files in the test suites by colocating closely related COBOL features in the same source file." The unit of the tree is a case file holding the tests of closely related features | §3-§6, §9, §13 |

Decision 17's sub-decisions, approved by the owner decision ("approve 17a-17j"):
- 17a. **Grouping** (§3): one clause folder's tests in rule order, about 12 a file, at most 25.
- 17b. **Identity** (§3.1): a file block for the source form, then one block per test.
- 17c. **One run per file** (§3, §4): a generated driver labels and CALLs each test; a test's output is its section.
- 17d. **Per-test verdicts** (§5): a closed, equal section PASSes; any other test reruns solo, and that verdict stands.
- 17e. **Editions** (§3): bands stay per test; each edition's and profile's group holds only the tests that apply.
- 17f. **Flagged tests** (§3.2): one `.flagged.jsonl` per file; the test holding a site is its control.
- 17g. **A file that does not compile** (§5): each of its tests compiles solo.
- 17h. **What runs alone** (§3): a test whose text or state reaches past its own units, or that needs its own compile.
- 17i. **Migration** (§6): one slice, S5b, neutral by WiseOwl's verdicts.
- 17j. **The WiseOwl layer** (§3.2, §4): a file per case file, keyed by test id.

## 2. What exists (main at 33f2c1ecc)

**Revision 4's measurement (main 608ccf507c, kb/Work PB6046).** 11,098 tests (against 6,323 below) and 5,329
WiseOwl diagnosis files (3,370). The 1985 catalog holds 3,109 rows (GR 1,861, SR 874, FMT 213, RV 91, AR 70), all closed;
2,624 tests in 293 `cases/<clause>@1985-<Name>/` folders name one, 43 of them cleared. By row: 46 have a suite test,
1,973 only an uncleared accepted test, 325 only a refusal test, 647 no test header naming them, 113 a derivation, 5
documented non-support. The generator's completeness report counts the 2023 rows banded at 85 (33 of 1,870 observable)
and not the 1985 catalog, which revision 4's status line corrects (§13). The figures that follow are revision 3's.

Revision 1's adapter passed 5 of 40 positive 2002 programs on GnuCOBOL 3.2, mostly not for GnuCOBOL non-conformances,
which shaped revision 2's portable model. GnuCOBOL's `-std` (no 2023) selects "warnings/features for a specific
dialect", not a conformance mode.

- **The tree.** 6,323 tests: 6,104 in `cases/` (1,186 in `_unassigned/`), the rest in `wiseowl/cases/`; the suites
  carry the 37 cleared portable, one flagged. 3,370 `wiseowl/diagnostics/<id>.json` files hold `{refuse-at,
  expect}` (2,349 a bare code, 430 code and text, 591 text only); every recorded code is an error, matched as a substring
  anywhere, never at a line.
- **The inventory.** 4,214 rows: GR 1,852, SR 1,375, FMT 322, RV 224, DOC 222, AR 219; one GAP. Bands start at 85
  (2,017), 2002 (1,573), 2014 (295) and 2023 (329), all running through 2023.
- **What the suites witness.** 13 of 1,808 observable rows at 85, 30 of 3,199 at 2002, 34 of 3,462 at 2014, 34 of
  3,758 at 2023 (FMT 0 of 322). Yet 7,447 of the 12,366 row-and-edition pairs outside documented non-support have an
  unverified `cases/` test, and 3,396 of those 3,800 rows are named by some header: from 2002 most work is converting
  tests, at 85 mostly writing them. Of 60 random accepted tests citing only rules in band at 85, 5 compile at `--std
  85`; the rest use post-85 constructs in passing (`review-feasibility/probe85/results.json`).
- **Editions.** Rows recording no evidence for their start: 169 of 295 at 2014, 183 of 329 at 2023, 1,183 of 1,573 at
  2002, 1,535 of 2,017 at 85 (`review-feasibility/edges_85_2002.py`). A 2014 edge is read from the 2014 text, whose
  catalog holds 5,450 rules. Nothing checks a band against the construct registry: the 7 ENTRY-CONVENTION rows
  are dated 2014 though the 2002 text holds the clause (§2002:11.8.5).
- **NIST CCVS85.** 459 programs (364 with goldens); 6,929 paragraph-name test units.
  31 flagging programs annotate 217 expected flags, none asserted: 40 OBSOLETE in 14 programs and 177 NON-CONFORMING
  STANDARD in 17, which hold no paragraph unit (`rev3c/fips_units.py`). The modules 2002 and 2014 removed hold 605 units
  (Segmentation 340 in 13 programs, Debug 214 in 15, Communication 51 in 9), whose 37 programs set ANSI-REFERENCE
  nowhere (`rev3b/sgdb_refs.py`).
- **Cost.** The golden lanes closed 606 rows at 0.75 to 1.1 rows per program and about $0.81 a row, each a
  one-edition WiseOwl golden; refuters overturned 67 of 158 first-round decisions. Of one fuzz night's 1,028 AGREE
  programs, 99 passed the portability lint.

## 3. The case file and its tests

**A case file holds the tests of one clause** (decision 17). A test, also called a case, is one program or the few
source units it needs (callees, functions, classes), witnessing one rule or a few tightly related ones, with its own
placement and verdict. At 022838e99 each of 6,333 tests (6,114 in `cases/`) is a file; with 2,959 outputs, 3,376
WiseOwl diagnosis files, 7 options files and 83 library and data texts, the suite holds 12,758 tracked files
(`rev3e/group_files2.py`). CCVS85's 389 programs with paragraph-name units hold a median of 9 (`check17/ccvs_units.py`,
counting 6,958 units case-insensitively against §2's 6,929). A test keeps its own program, not a paragraph of a shared
one, so one test's SPECIAL-NAMES (453 of today's tests write one) cannot change another's meaning.

**The form.** A comment block opens the file and each test, which runs to the next test's block. A block holds one
field per line, `*> <field>: <value>` (a scalar, `[a, b]` or `{k: v}`); in fixed form `*>` sits in columns 7-8, which
every edition reads as commentary, in free form in column 1; a long list continues on lines indented four spaces.

```cobol
      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: compute-multi-receiver-size-error
      *> rules: [GR-14.9.8.4-2]
      *> accept: {from: 85}
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CMPMR.
      *> ... the test, ending with EXIT PROGRAM at 85 ...
       END PROGRAM CMPMR.
      *>--- test
      *> id: compute-rounded-receiver
```

**Grouping** (17a). A file's tests lie in one clause folder (§4), ordered by first rule and cut at rule boundaries into
files of about 12, at most 25 (a refusal). Today's 4,928 assigned tests make 617 files, median 10: 86 of one, 346 of
eight or more holding 4,134 tests (`rev3d/group_files.py`). A file is named for what it holds
(`compute-size-error.cob`), uniquely across both trees. Sibling clauses are not merged: a folder is a clause.

**One run per file** (17c, 17e). For each edition and profile the generator writes the file's grouped program (§4): a
generated driver, then every test that applies there, meaning accepted at that edition, cleared for a portable suite,
its `requires` claimed and none of its `words` reserved by the profile
(§5), and not run alone. For each test the driver DISPLAYs `*TEST <id>` and CALLs its first program definition that is
not a prototype (132 accepted assigned tests open with a prototype, function, class or interface,
`check17/first_unit.py`); it ends by DISPLAYing `*DONE`. "The compilation units in a compilation group may be all or
part of a run unit or may be unrelated compilation units" (§2023:10.2); 50 NIST-85 programs, 41 green in WiseOwl's NIST
lane, hold a caller and its callees (`check17/nist_multi.py`; `inferred`). Each adapter states how the driver becomes
the entry (§5): "The implementor shall document how a main program is identified" (§2023:15.65.4 RV5, MODULE-NAME; A.1
item 136; the standard says nowhere else). A test's solo program, the driver and that test alone, defines what the test
means; a grouped PASS stands for the solo verdict (§5). Bands stay per test: 216 of the 378 folders holding accepted
tests mix `accept` sets, and splitting by band would make 1,215 files.

**A test returns to the driver** and writes no STOP statement unless marked `main`. From 2002 it ends with GOBACK or at
the end of its procedure division: "In these cases, an implicit GOBACK statement without any optional phrases is
executed" (§2023:14.6.3; §2002:14.5.3 likewise). At 85 it ends with EXIT PROGRAM as the last statement of its
sentence, which meets the 85 rule that §2002:F.2 item 50 relaxes: "EXIT PROGRAM is allowed to appear as other than
the last statement in a consecutive sequence of imperative statements". EXIT
PROGRAM is archaic in 2023 (F.1 item 1), and an archaic test's flagged program may hold no other archaic element
(§3.2), so its control is accepted from 2002 and ends with GOBACK.

**What runs alone** (17h). A test marked `main` runs as the main program, with no driver: its subject is the run unit's
end or the main program, where EXIT PROGRAM "is treated as if it were a CONTINUE statement" (§2023:14.9.14.4 GR 2). The
generator derives the rest. A test whose text reaches past its units runs solo: a REPLACE statement "remains active
until it is placed in the inactive state, it is canceled, or the end of the compilation group is reached" (§2023:7.2.4.4 GR
5), and TURN enables checking "for the procedure division statements and procedure division headers that follow in the
compilation group" (§2023:7.3.25.4 GR 6). So does a test touching run-unit state, one that sets the runtime locale, which "remains
in effect for the run unit until another runtime locale is established" (§2023:8.2.1); references RANDOM, whose
"subsequent references without specifying argument-1 return the next number in the current sequence" (§2023:15.75.3 AR5);
or reads the last exception status, which "exists for the entire run unit" (§2023:14.6.13.1.1). Of 2,329 accepted assigned
tests, 382 hold a directive or REPLACE statement (283 a TURN), 21 sit in the EXIT, GOBACK and STOP clauses, and 26
more touch that state: 426 (`check17/solo_union.py`, `check17/run_unit_state.py`). A refused test, a flagged program,
a control's leg (§3.2), a `build` test, a test that starts `servers` and a test with its own WiseOwl compile options (§4) run solo too.

**Labelled output** (17c). A test's output is its section, the lines after its header up to the next header or `*DONE`.
`<file>.out` holds the expected sections, headers included, so where every test applies it equals the grouped program's
stdout. A narrower file, `<file>.<edition>.out` or `<file>.<item>=<value>.out` (§3.3) or both, holds only the sections
that differ; a test's expected section comes from the narrowest file holding it. Every accepted test DISPLAYs a line,
so a test that never ran cannot pass by printing nothing; no test writes a literal beginning `*TEST `.

**Independence.** In one file the generator refuses two accepted tests defining one outermost source-unit name or the
driver's (a contained program's name need be unique only within its outermost program, §2023:11.10.3 SR 3), naming one
external file, or declaring one EXTERNAL name: the run unit would share them. Today's accepted assigned tests reuse 5
outermost names in 10 tests and 2 external file names in 4 (`rev3e/outer_names.py`, `rev3e/assign_names_accepted.py`;
19 file names in 41 counting refused tests, which run solo, `check17/assign_names.py`); S5b renames them.

### 3.1 Fields

The file block holds one field, `source-format` (`fixed`, `free` or `default`, required; fixed form in any file with a test accepted at
85). `default` is a text in fixed form that is compiled without telling the compiler its reference format, for the rule "The default
reference format of a compilation group is fixed form" (§2023:7.3.24.3 GR2): each adapter then passes no option, or, where its compiler's own default is another
one, the option that gives the standard's default (`source-formats`, §5). The manifest entry says `source-format: fixed` and `format-option: false`. A test's block holds the rest (17b):

| Field | Meaning |
|---|---|
| `id` | Unique across both trees; letters, digits, `-`, `_`; stable from the first release. Naming neither clause nor file, so a test can move |
| `rules` | The inventory rows witnessed. A rule of an older HELD edition is its own catalog's id (`1985-GR-VI.6.18.4-3`), its band that edition alone, filed in its own clause (§3.5); a rule 2023 lacks of an edition not yet held has a qualified id (`GR-A.2.5.3-4@2002`); a facility no held text describes is `construct:<id>` (§3.5). `[]` only in `_unassigned/`. Format points are read from the parse, never written here (§3.4) |
| `accept` | Editions at which the test compiles and runs with its section equal to its expected section. `{from: <edition>}` means that edition and every later one, so a new edition inherits the test |
| `constructs` | The `constructs/` rows the test uses incidentally whose window is not every edition; each accepted edition lies inside each window. The constructs of its rules come from their facilities (§3.5) |
| `requires` | Every optional or processor-dependent element the program uses, also one it uses only incidentally, and the form it assumes of a file it reads back (`A.1-159`, `A.3-37-line`, `A.1-84`, `A.1-129`, below the table). An element has one name in every header: its 2023 annex name, `A.4.<n>` for an optional module or `A.3-<n>` for a processor-dependent element (`generate.annex_names`), or, for an element the 2023 annexes do not name, the id of its `tests/version-matrix/constructs/` row, whose `optionalIn` lists the editions where it is optional or hardware-dependent (`communication-facility-removed-2014`, `optionalIn` [85, 2002]). `requires.ANNEX` maps each 2023 name to the item of each older edition that makes the element optional or processor-dependent, `requires.OLDER_ONLY` gives the row of each 2002 and 2014 item 2023 does not have, and a name applies at those editions only: RESUME (A.4.12) is optional from 2014 and required at 2002, so a test accepted at both needs the claim at 2014 and none at 2002, and the manifest entry of an edition lists only the names that apply there. A profile not claiming such a name (its `modules`, `elements` or `constructs`) gets NOT APPLICABLE. `harness/requires.py` reads each element from the program's tokens, and `requires.py --apply` writes the missing names into the headers. The generator refuses a test that uses an element it does not state, a name that applies at none of the test's editions, and any other name. An element no syntax shows (A.3-5, -7, -11, -24, -38, -42, -45) is the author's to state, A.3-44 is what a `termination` needs, which `requires.py` reads from the header, and A.3-46 follows the rule below the table |
| `implementor-defined` | A.1 items whose enumerated value the output depends on (§3.3) |
| `files` | Copybooks, data files and other units the test needs, beside the case file |
| `libraries` | `{<library-name>: [<text>, ...], ...}`: the named COBOL libraries a COPY statement's OF or IN phrase names (§1985:XII.2.2), each with the library texts it holds. Which libraries are available during a compilation is a specification outside the source program (§1985:I.1.5.2.4), the way the default library is the harness's, so a portable test declares them: the standard gives a library-name no implementor-defined meaning (§1985:XII.2.3 SR1 says when a text-name is qualified; the Implementor-Defined Language Element List, §1985:p.XVII-87, holds no COPY item). Each text lies in a folder of the library's name beside the test (`<library-name>/<text>`) and is a `files` entry of the test; every adapter maps a library to that folder of its working directory (the WiseOwl `COPY ... OF library` finds the library in the folder, and `cobc -I .` does likewise, measured on 3.2.0). A library-name is a word of letters, digits and hyphens, at most 30 characters; a text is a file name; a COPY whose OF or IN names a library the test does not declare, or whose text the named library does not hold, is refused, as is an unqualified COPY of a text only a named library holds |
| `stdin` | A file beside the test, LF line ends only, that is the program's standard input. For a program that executes an ACCEPT screen the file holds the operator's keys: its characters are keyed in order and a line end is the enter key (§2002:9.2.1 gives a terminal a keyboard, §2002:9.2.3 names the enter key). No other key has a portable form, so a rule of the function keys, or of the keys that move the cursor, has no such test. The keys are typed ahead: those one ACCEPT does not take are kept for the next, in order, so an adapter feeds the whole file to the run unit, and it may do so through a pseudo-terminal, since some systems read a keyboard from a terminal alone. The text does not say whether a key replaces the character at the cursor or moves it to the right (§2002:9.2.6 assigns the keyed data to the current screen item and no more), so no expected output depends on it: the keys go to positions that hold spaces, or give the same content either way, and a test that keys into an item full of digits rests on a convention the standard does not have. Without it the input is closed (end of file), and what an ACCEPT then stores is the implementor's (DOC-A.1-5), which no rule states. The generator refuses a test that names a rule of the transfer of data from the input device (an ACCEPT statement's general rule whose catalog text speaks of its device and not of a screen: §1985:VI.6.5.4 GR1-GR5, §2023:14.9.1.4 GR1-GR5), executes an ACCEPT reading standard input (no FROM, or FROM CONSOLE, SYSIN or a mnemonic-name SPECIAL-NAMES binds to one) and declares none. The test runs solo |
| `output-file` | `{name: <file the program leaves in its run directory>, expected: <file beside the test holding its content>}`: the file may be one of `files`, which is there before the run; compared once the process has ended, on the normalization of the standard output, in addition to it, so a rule whose effect shows only after the run unit ends (STOP RUN's implicit CLOSE, §1985:VI.6.24.4 GR2) has an observable. A missing file, a file that differs and an absent expected file are three distinct FAILs, each naming the file. `expected` never ends in `.out`; the files of one test (`files`, `stdin`, `expected`) are distinct. Only an accepted test declares it; it runs solo |
| `termination` | `normal` or `error`: how the run unit tells the operating system it ended (§3.2), judged on the exit status after the output. The test names `A.3-44`, and an adapter says which statuses mean which. Only an accepted test declares it, at 2002 or later; the exit status of a test that declares none is not judged |
| `main` | `yes`: the test runs as the run unit's main program, alone; the only test that may write a STOP statement |
| `build` | WiseOwl tests only: ordered compile steps of a multi-unit test, `"<file>"` or `"<file> > <output>"`, `"{self}"` for the test; it runs solo. Refused in `cases/`, whose tests state `compilations` |
| `compilations` | The compilations of a test that is several, in order, for a rule of the external repository (§2023:8.13): each `<declared file> [update] [check]`, `"{self}"` for the test's own source, the last one. A word asks for its mechanism, and a compilation without the word is made with the mechanism declined; the implementor provides both and documents them (§2023:8.13 p3, p4; §2023:A.1 item 66), so the adapter says how its compiler does each (`repository`, §5), and a test of several compilations is NOT APPLICABLE to a compiler whose adapter names none. They run in the test's one working directory, whose repository holds nothing at the start; a control makes its own, from its own list. A unit has the name of its program as its file name and the extension `.cbl` (a `.cob` file is a test). Not at 85, and not with `build` |
| `servers` | WiseOwl tests only (DESIGN-message-control.md §0 Q9): a map from a message server name to a declared file, `{BALANCE: balsrv.cbl}`. The in-process runner compiles each file as a `build` unit is (its options `wiseowl/options/<id>.<file>.json`) and starts its main program, before the test, as a concurrent run unit serving the name in the test's own MCS directory; it ends them with the test. A name is compared as a server name is (trailing spaces removed, without regard to case); a file's assembly is neither the test's nor a build step's nor another server's. It runs solo. Refused in `cases/`: how a second run unit is started and found is implementor-defined |
| `environment` | WiseOwl tests only: a map from a runtime variable to its value, `{WISEOWL_COBOL_MCS_SCHEDULED: T1}`, set in the program's process before its run, in that test's process alone (a compile, another test and the harness never see it). A name is `WISEOWL_COBOL_` then upper-case letters, digits and `_`, so no test sets a variable that is not the runtime's; the variables the runner sets for every program (`WISEOWL_COBOL_MCS`, the two default locales) are refused, so each test keeps the pinned locales and its own MCS directory; a value is not empty (the empty string removes a variable on Windows and keeps it on Linux); a name is not blank or repeated. Both runners apply it to the run: the in-process runner through `CutRunner.ProgramPins` (the pins first, then the test's), `run.py` in its operation for a run. A test of `wiseowl/` reaches only the in-process runner (§4), so `generate.py`'s `RUNNER_ENVIRONMENT` names the variables of `ProgramPins`. Refused in `cases/`: which variable configures a run unit is the implementor's. Only an accepted test declares it |
| `default-locales` | `{user: <placeholder>, system: <placeholder>}`: the locales that are to be the user default and the system default of the run (§2023:8.2.1), for a rule that tells the two apart (SET LOCALE to USER-DEFAULT and to SYSTEM-DEFAULT; the current locale when a run unit begins). A run otherwise has one locale as both, so no other test can show which is used. Each value is a placeholder of a locale (`implementor_names.DEFAULT_LOCALES`), one of them `SUITE-LOCALE` and the other not: an adapter promises how the others differ from that one, and nothing of two others. So the promise is the smallest one: the two locales exist, the adapter can make each a default, and they differ in the category the placeholder names. The test shows the locale by the same operation under the named locale (LOCALE-DATE with its locale-name argument), never by a text of its own. An adapter says how it sets each default (its own `default-locales`, §5), and the test is NOT APPLICABLE to one that does not. Only an accepted test asks |
| `portable` | `unverified` on every migrated test until its clause pass clears it; the suites carry only cleared tests. The field stands in the metadata block: `portable: unverified` in a comment below it marks nothing and is refused (`generate.STRAY_MARK`). A test a decision withdrew from the portable suites carries a comment line `*> NOT PORTABLE: <reason>` (or `*> kb/Work PB<n>: NOT PORTABLE.` when a decision note names it), and the generator refuses it without `portable: unverified`, so no clearing (`harness/clear.py`, an edit) puts it back while the note stands. A cleared test whose expectation one edition's text leaves to the implementor, where the other editions' texts fix it, carries `*> NOT PORTABLE AT <edition>[, <edition>]...: <reason>` instead: it stays cleared, and those editions' suites omit it (`Case.withdrawn_at`, as a WiseOwl failure record withdraws a test at its edition); the generator refuses the line on an unverified test and an edition the test is not accepted at |

A flagged test has no block of its own: it is one line of its file's `<file>.flagged.jsonl` (§3.2).

**The detection of exception conditions** (`A.3-46`; kb/Work PB9158). "The ability to detect any specific level-3
exception condition is dependent on the ability of the processor to detect that level-3 exception condition" (§2023:A.3 item 46,
§2014:A.3 item 40), and no clause names a condition that every implementation detects. A portable test that runs at 2014 or 2023
and whose expected result needs a condition to be detected through checking names the element. Checking is enabled by `>>TURN ...
CHECKING ON` or by a WHEN phrase of an exception-checking PERFORM; what then shows the detection is a USE procedure of the
condition, the WHEN phrase, an EXCEPTION-STATUS, EXCEPTION-LOCATION or EXCEPTION-STATEMENT function, or the end of the run unit.
The 2002 list has no such item, so a test names nothing for 2002.

These need no detection and are not named for:

- a condition a RAISE statement or the RAISING phrase of an EXIT, GOBACK or STOP statement raises by name; EC-USER, which "may be
  raised only by" those (§2023:14.6.13.1.1); and EC-OO-EXCEPTION, because an exception object that the activating element does not
  handle is raised "as if EXCEPTION EC-OO-EXCEPTION were specified in the RAISING phrase" (§2023:14.6.13.1.5);
- the EC-I-O conditions, which "are raised based on the resulting I-O status value" (§2023:14.6.13.1.1): every implementation sets
  the I-O status. EC-I-O-EOP, EC-I-O-EOP-OVERFLOW and EC-I-O-LINAGE come from no I-O status and are detected;
- a SIZE ERROR, OVERFLOW, EXCEPTION, AT END, INVALID KEY or END-OF-PAGE phrase, and a USE procedure of a file: they act with
  checking off. A test that enables checking and reads in such a phrase which condition was raised names the element;
- checking that is enabled where no condition exists.

`requires.py` reads from the program text the conditions it enables checking for, without those of the first two items
(`checked`). The text does not show whether a condition then exists, so `generate.py` refuses a cleared test that enables such
checking, runs at 2014 or 2023, and neither names the element nor stands in `conformance-suite/harness/conditions-not-detected.json`, which lists tests under
the reason why their result needs no detection. It refuses an entry of a test that names the element, enables no such checking,
or does not exist.

**A report file read back** (`A.1-159`, `A.1-159-page`; kb/Work PB9013). "The report writer logical record structure of the file
associated with file-name-1 is defined by the implementor" (§2023:13.4.5.4 GR4, §2014:13.4.4.3 GR4, §2002:13.3.4.3 GR4, §1985:XIII.3.2.4
GR2). The printed page is what Report Writer is for, and no other output shows a line's position and its content together, so tests
read the file back, and each states in `requires` the form it assumes, under the name of the Annex A.1 item. `requires.ASSUMED` says what
a claim of each name means:

| Name | The claim | Who states it |
|---|---|---|
| `A.1-159` | the file is the print lines as text, each line's characters from column 1 and a line end at each line advance, and a program reads it as a sequential file | `requires.py` finds it in the program: the physical file of a file description entry with a REPORT clause is opened INPUT or I-O, or named in the USING phrase of SORT or MERGE, under a file description entry without one, or is the test's `output-file`. `generate.py` refuses a test that omits it |
| `A.1-159-page` | a page ends at a form feed | the author, where the expected result depends on it (the test counts pages, or numbers lines within a page, by the form feed). No syntax shows this: most programs that name the form feed skip it or end a line at it, and give the same result without one. A run of WiseOwl COBOL with line ends written in place of the form feed shows which tests depend on it |

**The usage FLOAT-BINARY-128** (`A.3-17-quad`). One item makes FLOAT-BINARY-32, FLOAT-BINARY-64 and FLOAT-BINARY-128 depend "on the
capabilities of the processor" (§2023:A.3 item 17, §2014:A.3 item 11), and a compiler can provide the first two alone, as WiseOwl COBOL does.
So the third has a name of its own, which `requires.py` finds by the word; `A.3-17` is the claim of the other two.

**A printed file read back** (`A.3-37-line`, `A.3-37-page`). The WRITE statement with the ADVANCING phrase and the LINAGE clause position
lines "on a representation of a printed page", and "If the physical file does not support vertical positioning, the ADVANCING and
END-OF-PAGE phrases are ignored" (§2023:14.9.51.4 GR25, §2014:14.9.47.3 GR22, §2002:14.8.47.3 GR21); the phrases are "dependent upon a device
capable of vertical positioning" (§2023:A.3 item 37). No edition says what an advance leaves in a file on a disk. A test that reads
the file back shows the order and the count of the advances, and the margins of a logical page, and states the form it assumes:

| Name | The claim | Who states it |
|---|---|---|
| `A.3-37-line` | the file is its records as text with n line ends for an advance of n lines, the margins of a logical page included; CLOSE writes one line end where the line of the last record is not ended (after AFTER ADVANCING), none where it is (after BEFORE ADVANCING), and nothing for the rest of the page: no unused line, no bottom margin; and a program reads it as a sequential file | `requires.py` finds it in the program as it finds a report file's (one function, `_reads_back`): the file has a LINAGE clause, or a record of it is written with the ADVANCING phrase, and it is read under another file description entry or is the test's `output-file`. `generate.py` refuses a test that omits it |
| `A.3-37-page` | ADVANCING PAGE leaves one form feed in the file, where it has no LINAGE clause (with one, the next logical page is a number of lines away): directly before the record for AFTER, directly after it for BEFORE. There is no other form feed: CLOSE writes none | `requires.py`, for a WRITE statement with ADVANCING PAGE of such a file |

A line end is LF or CR LF, and a form feed is FF. The tests name these characters by their ordinal positions in the native alphanumeric
coded character set (SYMBOLIC CHARACTERS without the IN phrase), where the promise puts them as ISO/IEC 646 (ASCII) does: LF 11, FF 13,
CR 14. A compiler whose native set is another one (EBCDIC) promises neither name. A test counts the LF and passes over a CR. What the
file holds between two records that no advance separates (AFTER ADVANCING and then BEFORE ADVANCING) is not promised.

A report file's name does not cover these files: GnuCOBOL 4.0 writes a report file as lines (`A.1-159`) and a record sequential file of
WRITE ADVANCING with nothing between the records. LINAGE-COUNTER and the END-OF-PAGE phrase are not read from the file, so a test
that shows a rule by them alone assumes nothing.

**A file with a FORMAT clause read without it** (`A.1-84`). "The implementor shall specify the representation produced as a result of
processing the FORMAT clause" (§2023:13.18.24.4 GR10), but "Signs are presented as SIGN IS LEADING SEPARATE" (GR8): a sign is all a test
can ask of the medium, and the only thing there that shows a data item was selected. The claim is that a selected signed item is
characters, its sign and then its digits, which a program reads under an entry with no FORMAT clause. `requires.py` finds the reading as
it finds a report file's. The classes without a sign show nothing.

**A file read under another code set** (`A.1-129`). The code set is a fixed file attribute (§2023:9.1.6), and "The implementor defines
which of the fixed-file attributes are validated during the execution of the OPEN statement" (§2023:14.9.27.4 GR10). A test that reads the
medium of a CODE-SET clause under an entry without one shows the conversion, and assumes that OPEN does not validate the code set; a
compiler that does gives I-O status 39 and conforms. The author states the name.

The names go through the one mechanism of `requires`: a profile claims them in `elements` from a measurement, `Profile.declines` gives
NOT APPLICABLE where it does not, and they apply at every edition. An A.1 item whose values the standard enumerates is no such name
(§3.3, `implementor-defined`). A rule that LINE-COUNTER, PAGE-COUNTER, a USE BEFORE REPORTING procedure or an exception condition shows
is tested that way and assumes nothing.

**A test names each element its program text uses**, because "An implementation shall accept the syntax and provide the
functionality for an optional element only when support for that language element is claimed by the implementor" (§2023:A.4.1).
`requires.py` finds an element by its syntax (`needs`), and `generate.py` refuses a test of `cases/` that uses one it does not
name. A flagged test names them too: "Any associated syntax rules, general rules, other rules, exception conditions, and I-O status
values are also optional" (§2023:A.4.1), and a compiler without the element does not accept the test's control. A word the program
defines is a name wherever it stands, never an element's word.

### 3.2 Tests a compiler must diagnose

The standard never requires a compiler to refuse a program. ISO §2023:4.2.2 requires "a warning mechanism that optionally
may be invoked by the user at compile time to indicate violations of the general formats and the explicit syntax
rules", and of general rules that "could have been classified as syntax rules" it says "An implementation may, but is
not required to, flag violations of such rules". Archaic and obsolete elements (§2023:4.2.12, §2023:4.2.13), nonstandard
extensions (§2023:4.2.10) and unsupported processor-dependent elements (§2023:4.2.6) follow the same pattern.

**The portable judgment is a site, never the message** (decision 2). The standard does not specify "The form or content
of error, flagging, or warning messages" (§1), so no portable test tells a warning from an error: a flagged test
PASSes when the compiler reports a diagnostic at its site, the suite's discriminator, not an ISO requirement. A
diagnostic elsewhere is UNLOCATED, one that also fires on the control NOT DISCRIMINATING, and neither is a FAIL
(decision 9). A test's `kind` names the mechanism the standard requires, and so its compiles and runs (legs):

| `kind` | Mechanism | Rows it may witness | Legs where flagged |
|---|---|---|---|
| `syntax` | §2023:4.2.2; at 85 §1985:I.1.5.2.5.2, below | `FMT-` rows; `SR-` rows `identified-as` syntax rules | flag-mode compile, a diagnostic at the site; not accepted there |
| `nonstandard` | §2023:4.2.10: "This warning mechanism shall flag only extensions that are syntactically distinguishable" | a construct outside the edition's window, named in `constructs`; or the mechanism's own row (GR-4.2.10-3 and its older rows), by a word in no edition's format: a compiler that accepts it owes this flag, one that does not owes the §2023:4.2.2 one | as `syntax` |
| `obsolete` | §2023:4.2.13, F.2; at 85 §1985:I.1.5.2.3 | the element's rows and construct | accepted (compile, run) AND, under the adapter's `elements` command, a diagnostic at the site |
| `archaic` | §2023:4.2.12, F.1 | as `obsolete` | as `obsolete` |
| `processor-dependent` | §2023:4.2.6 | an element named in `requires` | flagged where the profile does not claim it; accepted where it does |
| `conformance` | §2023:4.2.2's suboption for 14.8.2, 14.8.3, 9.3.8.2.3 | those subclauses' rows, general rules included | the adapter's `conformance` command |
| `repository` | §2023:8.13 p4: "to flag differences in prototypes and definitions in the compilation group from the information in the external repository" | the rows of 8.13 | as `directive`, the mechanism enabled by the test's own compilation (`compilations`, §3.1), not by its text |
| `directive` | FLAG-02 (7.3.14.4), FLAG-14 (7.3.15.4); at 2002 and 2014 FLAG-85, FLAG-NATIVE-ARITHMETIC; POP (7.3.20.4 GR 2) | the directive's rows | the FLAG directives: the ordinary compile, accepted, with a diagnostic at the site, since "the warning mechanism is enabled for that option" (FLAG-NATIVE-ARITHMETIC: "flagging is enabled", §2002:7.2.12.3 GR2). POP: either compile; its warning that "the POP directive was unsuccessful" enables nothing |

**The mechanisms differ by edition**, held as data (S6). The 2014 text's 3.2 (§2014:3.2.1 to 3.2.16) and the 2002 text's 3.1 (§2002:3.1.1 to 3.1.15)
match 2023's (the 2002 `conformance` suboption names 14.7 and 9.3.7.1.2, §2002:3.1.1;
archaic elements in §2014:F.1 and §2002:G.1). The directives are FLAG-02 and FLAG-14 at 2023, FLAG-02 and the obsolete FLAG-85 and
FLAG-NATIVE-ARITHMETIC at 2014, FLAG-85 and FLAG-NATIVE-ARITHMETIC at 2002. At 85 the generator refuses
`conformance`, `archaic` and `directive`. The 1985 text has two mechanisms, for obsolete elements (§1985:I.1.5.2.3) and for
nonstandard extensions (§1985:I.1.5.2.5.2): the `elements` command of an adapter invokes the first and its `flag` command the second.

**At 85 a violation is flagged as an extension.** The 1985 suite is portable like the others (owner decision); how its text carries that is the suite's reading. The 1985 text names no mechanism for violations. It requires one "to
indicate, if appropriate, that a program contains nonstandard extensions that are included in the implementation", and calls a nonstandard
extension "language elements or functions not defined in Standard COBOL" (§1985:I.1.5.2.5.2). "The results of violating the formats
or rules of Standard COBOL are undefined unless otherwise specified in this standard" (§1985:I.1.6), so a compiler that translates a text the
rules forbid gives it a function Standard COBOL does not define. That such a function is an extension the compiler includes is this suite's
reading, not the clause's words. So a compiler refuses the text or flags it, and a violation at 85 is a flagged test of kind `syntax`,
portable and judged as at every other edition. Outside that duty, and so in no flagged test at 85, stand:

- a violation the source text does not show, because the mechanism "is required to flag only extensions that are syntactically
  distinguishable": one of a value at execution, of a file's content, or of a program compiled apart;
- a text whose legality the implementor decides: a name he forms, a limit he sets (§1985:C.2), an element of hardware he does not support (§1985:C.3);
- a text the standard gives a meaning although a rule forbids it ("unless otherwise specified");
- a statement whose execution is undefined: a program that allows it "may nevertheless be a conforming program" (§1985:I.1.6);
- an element of a level or module a compiler does not claim, a standard extension ("defined elsewhere in Standard COBOL"), and an obsolete
  element, which has its own mechanism.

**Accepted and flagged.** A `syntax` or `nonstandard` test is never accepted and flagged at one edition. An `obsolete`,
`archaic`, `directive` or `repository` test is accepted wherever it is flagged: "An implementation shall support obsolete language
elements of the facilities for which support is claimed" (§2023:4.2.13; §2023:4.2.12 likewise for archaic ones), and "A
conforming implementation shall support obsolete language elements except for elements that are also optional or
processor-dependent" (F.2; such a test names the element in `requires`). Because "The interaction between obsolete
language elements and other language elements is undefined unless otherwise specified" (F.2), an accepted obsolete or
archaic test's output may depend only on the element's own behaviour (§6.1's refuter). A flag's editions come from the
construct's `obsoleteIn` and `archaicIn`. The 85 obsolete elements are the 18 features §2002:F.1
item 1 calls "classified as obsolete in the previous COBOL standard", corroborated by NIST's
40 OBSOLETE annotations.

*As built, kinds `obsolete` and `archaic`:* the test names the editions in `accept` and in `flag: {kind: obsolete, at: ...}`, marks the line that holds
the element, and names its `control`, an accepted test with the element replaced or taken away, which marks the place where it stood. The runners judge
the control first, then the test's ordinary compile, then its compile by the adapter's `elements` command, which must report at the marked line a
diagnostic of a severity or code the control does not draw at its own, then the output. The generator refuses such a test unless the marked place holds
exactly one element, of the flag's kind, on the list of each edition of the flag, and the place of the control none (`marked_elements.py`). Every row
that says of the element that it is archaic or obsolete is in the test's `rules`. An element whose status an edition gives in one place and whose
rows stand in several modules (the RERUN clause of 1985) has one test for all of them.

**The site.** A mark is a label on a line: in free form the floating comment `*> <<a` ends the line; in fixed form the
sequence number area holds `<<a`, because 85 has no floating comment and margin R "is a fixed position defined by the
implementor" (§2023:6.3.1), while the sequence number area "may consist of any character in the computer's coded character
set" (§2023:6.3.2; §2014:6.3.1 and §2002:6.2.1 likewise; inferred for 85). A label has at most four
characters, so `<<` and it fit the six columns, and is unique in its case file. The lines carrying one label form one
site: the whole statement or entry, both places for a rule that relates two, the entry a required clause is missing
from. Every flagged test has one site holding one violation. An obsolete or archaic flagged program holds its element
once and no other of that kind, because §2023:4.2.13 asks for a mechanism "to indicate use of an obsolete element in a
compilation group" (§2023:4.2.12: "to indicate use of an archaic language element in a compilation group"), and a compiler
reporting such use once per group would give control and test the same diagnostic. So the generator refuses such a
line at an edition where its control holds another element of that kind; a diagnostic per use is a WiseOwl pin. A site
in a declared library text is found at that file's line or at the COPY statement's: the mark stands in the library text, spelled for the
reference format in effect at the COPY statement, the manifest entry gives its lines as `library-lines` (the text's place beside the test, then
its lines) and adds the line of each COPY statement on the way to it, and a runner reads the file of a diagnostic as the declared file, or the test's source, whose place the
reported path ends in.
*As built:* a test marks its line with `<<` alone, spelled for the reference format in effect at the line, as SOURCE FORMAT, PUSH and POP directives
leave it. No runner takes a mark out of the program, so in free form `<<` in columns 1-6 would be program text that every compiler refuses, and the
test would pass without its rule: the generator refuses it. A free-form line that ends with a floating literal continuation indicator holds no comment
("An inline comment may be written on any line of a compilation group except on a line that contains a floating literal continuation indicator",
§2023:6.4.4.3), so in free form a comment line that holds the mark and nothing else marks the line after it, which holds program text. **A site of several lines** is for a rule about entries that disagree, such as a prototype
and its definition: the text says that they shall agree and not which of them is wrong, so a compiler reports at the one it reads last, or at
the other. The test marks one line of each entry in conflict, and no other line, and its `flag` says in `conflict` which entries they are and
why each is one. A diagnostic at any one of the marked lines is the flag. The generator refuses several marks without `conflict`, a
`conflict` on a test of another kind than `syntax`, and two marks in one entry or statement; that each marked entry is in the conflict is the
reader's to judge (§6.1.1).

**A construct that is never closed.** A pseudo-text, a literal, a directive or a source unit without its end is a violation at no one line: a compiler
can report it where it opens, or at any later line, up to the end of the text, where it finds that the end is missing. The flag says so in `unclosed`,
a sentence that names what is never closed: `flag: {kind: syntax, at: {from: 2002}, unclosed: "the literal of Q has no closing quotation symbol"}`. The
site is then the marked line, where the construct opens, and every later line of the same text (the manifest entry's `unclosed`). A compiler could
report something else there, so the control marks the same place, and what it draws from there to its end is no flag of the test. The generator refuses
`unclosed` on another kind than `syntax`, with several marked lines, with less than a sentence, and where the control marks no line; that the construct is never closed
is the reader's to judge. WiseOwl's own diagnosis stays held to the marked line.

**A site that holds an archaic or obsolete element.** Where a flagged test of kind `syntax` marks a clause of the VALIDATE facility, a compiler that
indicates the use of an obsolete element (§2023:4.2.13) reports at the marked line whether or not it sees the violation. So the control marks
the same place, which holds the same elements, and **what the compiler reports there of the control is no flag of the test**. Both are compiled
with the warning mechanism invoked, because it can be what the report of the element needs. The judge reads no message (decision 2). It tells
two diagnostics apart by their severity and code, where the adapter's `diagnostic` pattern reads them (its groups `severity` and `code`), and
by nothing else:

- It decides that a violation was reported when a marked line draws a diagnostic of a severity or code that the control's place does not: an
  error where the control draws a warning, or a warning of another code.
- It cannot decide when every diagnostic at the marked lines has a severity and code that the control draws too: a second report of the
  element, or a report of the violation that a compiler without codes gives as one more warning. The number does not settle it, since a test
  that writes two obsolete clauses where its control writes one draws two reports of the element. The verdict is then FAIL: such a test never
  passes on the report of the element alone, and an adapter whose compiler prints a code reads it.

`harness/marked_elements.py` holds what each entry of the four editions' lists is written with (§1985:C.1; §2002:G.1, G.2; §2014:F.1, F.2; §2023:F.1,
F.2), its self-test holds the table to those lists, and it reads the whole entry or statement of a marked line. The generator refuses a control that
marks another number of lines than its test, or a place that holds other elements at an edition of the flag. Where the place of a
flagged test holds such an element and its control marks no line, `generate.py --check` names the test in a NOTE: until its control marks the
place, or the flag leaves out the edition, a report of the element alone passes it.

**An argument rule may be one too, with its `why`.** The number, class, category and type of an intrinsic function's argument are conditions
of a syntax rule: "Specific rules governing the number, class, category, and type of argument-1 are given for intrinsic functions in the
definition of that intrinsic function" (§2023:8.4.3.2.3 SR8, §2014:8.4.2.2.2 SR8, §2002:8.4.2.2.2 SR6; §1985:IV.4.3.8.3.3 SR1 names "number,
class, and category"). An argument rule on the value, content, length or usage of an argument is no such condition and takes no flag.
**So may a returned-value rule, with its `why`**, where it states the class or category of the value: the syntax rules of the statement that
takes the value read it, and some rules show nowhere else (§2023:15.18.4 RV3, CONCAT of alphabetic arguments is alphabetic, shows only in a
refused MOVE to a boolean item).

**Which rows may be `syntax` flags.** FMT rows, and SR rows `identified-as` syntax rules by the heading they sit under:
1,310 SR rows sit under "Syntax rules" and 65 under other headings (`review-fidelity/sr_headings.py`). For those 65, as
for general rules, "it is left to the implementor's discretion to determine what is syntactically distinguishable"
(§2023:4.2.2), so WiseOwl's diagnosis of them is recorded only in the WiseOwl layer.

**A flagged test is derived from its control** (17f). The control is an accepted test of the case file written without
the violation (for an obsolete or archaic element, with its replacement: GOBACK for EXIT PROGRAM), its site's lines
marked. The test whose text holds a site is its control, so a flagged line names none, and the generator refuses a
label in no test or in two. `<file>.flagged.jsonl` holds one line per flagged test:
`{"id": "pic-x-before-s", "rules": ["SR-13.18.40.3-2"], "kind": "syntax", "at": {"from": 85}, "site": "a", "with": ["       01 V PIC XS9."]}`.
The flagged program is the control's solo program with the site's lines replaced by `with`, so no other test of the
file can stop it compiling or add a diagnostic to it. The twin is exact by construction, one control serves any number
of violations, and PICTURE's 413 forbidden Table 10 cells are 413 lines of one file. An obsolete or archaic line is
also accepted, with its control's section unless it names its own (`"out"`). The control is accepted at every edition
its lines flag.

**The verdict of a flagged test**, judged in order:
1. the control's solo program did not compile: NOT APPLICABLE (a compiler lacking the feature gets no vacuous PASS);
2. the control's solo program, under the same mechanism (flag-mode, the `conformance` command, or the directive's option
   off or the POP successful), reports a diagnostic at its site, and the test reports there none of another severity or code: NOT DISCRIMINATING. Not a FAIL, because §2023:4.2.2, unlike §2023:4.2.10, has no "shall flag only",
   and the harness cannot tell an informational message from a flag;
3. the test's legs report a diagnostic at a line of its site: PASS;
4. its flag compile reports a diagnostic the control's does not, elsewhere or unlocated: UNLOCATED;
5. otherwise: FAIL.

*As built*, step 2 is judged where the control marks its site, and `run.py` has no verdict NOT DISCRIMINATING: the outcome of step 2 is
FAIL, whose reason names the lines of the diagnostics reported. Step 4 is the verdict UNLOCATED, of a flagged test alone: a test flagged where
it is accepted by a mechanism of its own (kinds `directive` and `repository`, below) FAILs, since a compiler that ignores the directive must
fail whatever else it reports. A test of an obsolete or archaic element is UNLOCATED too, once its program has run as declared: the user invokes
its mechanism, and the text requires "to indicate use of" the element (§2023:4.2.13), not a place. "A diagnostic the control's does not" is counted by severity and code away from the
marked lines, a diagnostic of another file (a copybook) among them: the test draws more of some kind than the control draws away from its own
mark. A compile that refuses the program, its control translated, in words that name no line is a diagnosis too. The judge reads no message, so an
UNLOCATED says nothing of what the diagnostic is about: its exact lines are kept, in the results (`diagnostics`) and in the measurement, for a
reader to see whether the compiler spoke of something else.
The in-process runner judges WiseOwl alone and says FAIL where `run.py` says UNLOCATED.

*As built, what a compiler says of itself.* A compiler that has not implemented or not finished a facility may say so wherever the source uses
it, legal or not (`TYPEDEF STRONG is not implemented`). Such a line reports no violation. The adapter names them (`compiler-remark`), and one is
no diagnostic of the source: it flags nothing, at the marked line or away from it, so a program accepted with nothing but such remarks is a
FAIL at step 5, not a PASS and not UNLOCATED. Every other warning is a diagnostic wherever it stands, because a compiler that warns has flagged
(decision 2): one away from the mark is UNLOCATED whether the program was accepted or refused, unless the control draws as many of its severity
and code (step 4's count). Warnings alone do not make a FAIL: a report of the violation made elsewhere as a warning (a prototype that does not
match its definition) is a diagnostic away from the marked site.

*As built, kinds `directive` and `repository`:* the test names the editions in `accept` and in `flag: {kind: directive, at: ...}`, marks one line, and names its
`control`, an accepted test that marks the same place and in which the flagged text or the enabled option is missing: the directive is
not there, or it says OFF. The manifest entry is that of an accepted test with `flag`, `control` and `lines` beside its output, and the entry of
the control carries its own `lines`. Both runners judge the control first (steps 1 and 2 above), then the test's ordinary compile, then the marked line,
then the output. The compile must report at the marked line a diagnostic of a severity or code that the control does not draw at its own, and a test that does
not is a FAIL (`no diagnostic at the marked line`, bucket `accepted-must-reject`). So a compiler that ignores the directive fails whatever else it
says of the line, one that has a remark of its own there passes when a flag of another severity or code comes beside it, and a pair whose control says OFF, or has
no directive, shows the rules of OFF and of the default too: "If OFF is specified, flagging for the selected option or options is disabled"
(§2023:7.3.14.4 GR3, §2023:7.3.15.4 GR3). A test has one marked line, so a rule that flags two statements has two tests. A test of this kind also has its
file in `wiseowl/diagnostics/`, with `warn-at`. The tests of FLAG-85 and FLAG-NATIVE-ARITHMETIC (2002 and 2014) are still plain accepted tests
whose warning WiseOwl's layer alone holds.

**Run-time violations** are judged only from 2002: common exception processing (§2002:F.2 item 28)
"is enabled by the TURN compiler directive and changes to the USE statement". The test
turns checking on, traps the condition and prints its `EC-` name, an ordinary `accept` test that runs solo (§3). The
generator refuses a run-time expectation at 85.

**How a run unit ends** is an expectation of its own, the header's `termination`. The text has the operating system indicate "an error
termination of the run unit" for the ERROR phrase of a STOP or GOBACK statement (§2023:14.9.42.4 GR2), a normal one for the NORMAL phrase
and for neither (GR3, GR4), and "an abnormal termination of the run unit" after a fatal exception condition (§2023:14.6.12), each "if such a
capability exists within the operating system". One element says so, "The capability of indicating abnormal termination of the run unit
is dependent on the capabilities of the processor" (§2023:A.3 item 44, `A.3-44`; §2014:A.3 item 38, §2002:B.3 item 31), so a test that
declares a termination names it, a profile that does not claim it gets NOT APPLICABLE, and 1985, whose text asks for no indication, has no
such test. The values are two, `normal` and `error`: the text states no difference between the indication of an error termination and that of
an abnormal one, so a compiler that gives both the same exit status conforms, and no test asks for more.

The indication is an exit status, and which one is the operating system's and the implementor's (§2023:A.1 item 192), so no test names a
number. An adapter's `termination`, `{"normal": [<exit statuses>], "error": [<exit statuses>]}`, says which mean which for its compiler, from
that compiler's documentation or source and never from what makes a test pass. It is stated where the profile claims `A.3-44` and nowhere
else; no status stands in both lists or is a crash's. The runner judges the output first, then the termination: a status in the other list,
or in neither, is a FAIL. A STATUS phrase passes a value whose constraints are the implementor's (§2023:14.9.42.4 GR5), so a test that
declares a termination writes none.

**The WiseOwl layer** (17j). `wiseowl/diagnostics/<file>.jsonl` holds one line per test of its case file, sorted by id:
`{"test": "<id>", "lines": [<n>, ...], "at": [{"editions": [2002] | {"from": 2002}, "code": "COBOLnnnn", "severity": "error" | "warning"}]}`.
`lines` counts from the test's block, so an edit to one test never moves another's lines, and is needed only on a test
with no mark (a refusal not yet made a flagged test) or one marking each use of an obsolete element; otherwise the
site's first line is the line. The in-process runner requires the code, with that severity, at each line and edition,
and where the test is also accepted, compares output. Message text lives once, in `DiagnosticCatalog`.
*As built:* the layer is one file per test, `wiseowl/diagnostics/<id>.json`, `{"refuse-at": [...], "warn-at": [...],
"expect": "..."}`: `refuse-at` is the refusal of a test WiseOwl does not accept, and `warn-at` the editions at which WiseOwl compiles
the test (accepted or flagged there) and reports `expect` as a warning, which `warns` on the test's own manifest entry carries to the
in-process runner. A flagged test needs the file for one of the two lists. The `lines` and `severity` fields above are not built: a
flagged test's site is its marked line, and the severity is the key.

### 3.3 Expected output that is portable

The device form of DISPLAYed data is the implementor's: §2023:14.9.11.4 GR 1 "Any conversion of data required between
literal-1 or the data item referenced by identifier-1 and the device is defined by the implementor" (A.1 item 56). Two
conforming compilers print one signed numeric item as `01E` and `+01.5`.

- **One comparison, with the test's own value.** `run.py`'s `difference` and `ConformanceSuiteRunner.Difference` judge every
  output, a declared output file's too, on normalized text. Their input `comparison` is the manifest entry's, which
  `requires.comparison` reads from the program: `result-lines` where a statement that a run can execute
  (`cobol_source.executed`) is the screen format of ACCEPT or DISPLAY (its operand is a name of the SCREEN SECTION), `exact` for every other test. `exact`: the two texts are equal.
  `result-lines` (kb/Work PB9019): a result is written by a DISPLAY without UPON, to "the implementor's standard display
  device" (§2002:14.8.10.3 GR7), which can be the terminal the screen is drawn on, so the output holds the
  terminal's control sequences, the screen's text and any prompt of the implementation beside the results. Each control
  sequence (ISO/IEC 6429) and each control character ends a run of printed characters, and each line of the `.out` that is
  not blank is a whole run, the spaces at its ends apart, found after the run of the line before it. So a missing line, a
  line out of order, a line cut in two and a line that is only a part of a printed one fail (`EXCEPTION` is not found in
  `NO EXCEPTION`). A line more in the output is not seen: a result line begins with a word that no screen item of the test
  shows, and a line that must not appear has a counterpart that must.
- **A result line after a screen is one operand, after a gap.** A test compared by `result-lines` fails for its own rule, not
  for the way it reports (kb/Work PB9019). So each result line is ONE operand: a line of a text and a value is built in the
  alphanumeric item RESULT-LINE (`MOVE SPACES TO RESULT-LINE`, `STRING ... DELIMITED BY SIZE INTO RESULT-LINE`) and that item is
  displayed, since a compiler that writes each operand at the start of the line leaves no whole line of several. And the
  statement before each result line is `DISPLAY RESULT-GAP`, an item of 60 asterisks, a character no result line holds: a
  terminal's driver sends only the characters that change, so where a line replaces another one its text comes out whole only when
  every character of it differs (`LINE 99999 EXC` after `LINE 1 COLUMN 1 OK` came out as `99999 EXC`). `generate.py` refuses an
  accepted test that shows a screen and has a DISPLAY of a line with more than one operand, or one with no `DISPLAY RESULT-GAP`
  directly before it (`cobol_source.result_line_issues`, called by `program_reading.read`).
- **The portability lint.** A portable test DISPLAYs only alphanumeric literals, alphanumeric items and numeric-edited
  items (a numeric item with a BLANK WHEN ZERO clause among them: "the category of the item is considered to be numeric
  edited", §1985:VI.5.4.4 GR2; in 2023 the clause "defines the item as numeric-edited", §2023:13.18.8.4 GR2) and alphanumeric function results; never an un-edited numeric item, a numeric function result, an arithmetic expression or a
  national operand (WiseOwl prints `N"ABC"` as `ABC`, GnuCOBOL 3.2 as UTF-16BE, both conforming). A function's type
  is the Type column of its edition's table of functions (§1989:A.2.4 Table 1, §2002:15.5 Table 22, §2014:15.6 Table
  22, §2023:15.6 Table 21), held in one table, `cobol_source.INTRINSIC_FUNCTIONS`, that a self-test holds to the four
  transcriptions: every function of every edition is typed, and one of more than one type is settled by argument-1
  (UPPER-CASE, TRIM, FORMATTED-DATE, CONCAT, ...), by all its arguments (MAX, MIN) or by its destination format
  (CONVERT). An alphanumeric function whose characters the standard leaves to the implementor is refused with the rule
  that does so: EXCEPTION-LOCATION (§2002:15.25.2 RV2b.3), DISPLAY-OF (§2002:15.21.3 RV1), the LOCALE- functions (a
  locale, §2002:8.2 p5) and CONVERT (a coded character set, §2023:3.10). A user-defined function's result is refused:
  its type is its RETURNING item's (kb/Work PB7273).
- **A read of a locale's sequence is judged by LOCALE-COMPARE.** The sequence of an alphabet that IS LOCALE is no native
  one: it is category LC_COLLATE of the locale (§2002:14.5.6 GR4 and GR5), and FUNCTION LOCALE-COMPARE uses the same
  category (GR7). So a relation, a SORT or MERGE or a SEARCH ALL that reads it is settled when the program compares the
  same operands (for SEARCH ALL the key; for SORT and MERGE an item that holds the key's values, the key itself or one that
  the copies of its record reach) by LOCALE-COMPARE in the same locale, the current one or the one both name; the two agree whatever the order is. Without that function the read is refused with a reason that names the
  locale (`_judged_by_the_locale`, applied once to all reads of `ordering_issues`).
- **One rule judges every read of an order** (`cobol_source.ordering_issues`). A read names a sequence and what it compares, and it
  is settled when the places the sequence fixes order every two values it compares (`_Places`). The sequence is the one of the
  operands' class: the alphanumeric or the national one of the program, of the SORT or MERGE statement (its phrase first, for
  the class it names, §2002:14.8.36.3 GR5b), or of the indexed file. Without a clause that names an alphabet it is native, and
  the program fixes no place in it: a national sequence is the implementor's as the alphanumeric one is (§2002:12.2.5.3 GR9).
  Two sequences fix nothing by themselves. That of an indexed file with no clause fixes what ASCII and EBCDIC share. That of
  index data items is the implementor's: "The actual values are compared without conversion" (§2002:8.8.4.1.1.10 GR3), while two
  index-names compare by occurrence number (GR1). A read of the order of index data items is settled only when an ordering
  relation and a function read it of the same operands, so that one judges the other, and the relation's IF displays nothing
  (`_judged_by_a_relation`), as LOCALE-COMPARE judges a locale's. The order of `A` and `0` by a `SUITE-CODE-NAME` alphabet is settled
  when the program sorts the two by it and by NATIVE, which differ by the adapter's promise, and shows neither order itself
  (`_judged_by_the_code_name`). A START with EQUAL reads an order when several keys of the file
  are alike in the length it compares, for it selects "the first logical record whose key satisfies the comparison"
  (§2002:14.8.37.3 GR17e.1). The values come from one reading of every statement that stores (`_writes`): the
  literals, VALUE clauses and copies that reach an item (`_RecordContents`), the records of a USING file among them.
  A relation of two strongly-typed groups reads an order for each pair of their elementary items, "in accordance with the rules for
  comparison of elementary items" (§2023:8.8.4.2.12 p2): none for numeric items, that of their class for the others
  (`_Tree.compared_classes`). A type declaration has no storage and describes the items that name it, those of a contained program too
  where the declaration is GLOBAL (`SourceUnit.types`).
- **The reader follows the reference format through the compilation group** (`cobol_text.ReferenceFormat`). SOURCE FORMAT, PUSH and
  POP directives act in library text as in the program (§2023:7.3.22.1), and the handlers of an exception-checking PERFORM keep the
  format at their first WHEN phrase and give it back at END-PERFORM (§2023:14.9.28.4 GR14). A sequence number read as an operand
  would refuse a portable test.
- **The screen format of DISPLAY is not judged by its items' classes**, since its text is not compared (`result-lines`,
  above).
- **A test that runs nowhere is judged by its text alone** (`program_reading._portability`). A flagged test accepted at no edition has no
  output and no result, so what a run would show (`display_issues`, `UPON` included) and what a result depends on (`storage_issues`,
  `collating_issues`, `initialization_issues`, `occurrence_issues`, and the reads of an order in `ordering_issues`) are without object in it: the DISPLAY of an
  item of class pointer can be its violation. The rules about the source text stay: margin R, the names the implementor supplies, the extended
  letters, an undeclared library text. So does the THRU range of nonnumeric literals, because its order is a syntax rule "when literal-2 is of class
  alphanumeric or national, and the runtime collating sequence is known" (§2023:13.18.63.3 SR26b): where the program does not fix the
  sequence, one implementation sees a violation and another a legal range. The rules that read the editions a test is accepted at (its usages, its
  system-names, a relation of literals only) have none to read. The control is accepted, so it has the whole lint, and a test accepted at one
  edition and flagged at another runs and has it too.
- **The lint judges only what a run can execute** (`cobol_source.reachable_procedure`, used by `display_issues`,
  `collating_issues` and `ordering_issues`). A paragraph or section is not judged when no other token of the procedure
  division names it and control cannot fall into it: the procedure before it is itself unjudged, or its last sentence
  ends in STOP RUN or a GO TO of one procedure-name and holds no conditional word (IF, EVALUATE, SEARCH, GO TO
  DEPENDING, a scope terminator, or any word of a conditional phrase, its optional leading words omitted included). EXIT
  PROGRAM does not end the fall-through: in a program no CALL entered it continues "with the next executable statement"
  (§1985:X.5.4.4 GR1). The DECLARATIVES and the statements before the first header are always judged. Such a paragraph
  is still compiled, so a test shows that a legal form is accepted (what a syntax rule owes) by placing it there, while no
  output depends on its implementor-defined effect: `DISPLAY 12` (§1985:VI.6.10.3 SR2), whose display form §1985:VI.6.10.4
  GR1 leaves to the implementor.
- **The lint judges a place in the collating sequence wherever it is read** (`cobol_source.collating_issues`).
  ORD returns "the ordinal position of argument-1 in the collating sequence for the program"
  (§1989:A.2.31.4 RV1), CHAR the character at a place, and ORD-MAX, ORD-MIN, MAX and MIN of arguments that are not all
  numeric compare them "according to the rules for simple conditions" (§1989:A.2.23.4 RV1). Without a PROGRAM COLLATING
  SEQUENCE clause "the program collating sequence is the native collating sequence" (§1985:VI.4.4.4 GR6), and "If the
  current program collating sequence was not specified by the ALPHABET clause, the implementor determines the value"
  (§1985:C.2 item 83). So the lint refuses every such reference, wherever its result goes (a DISPLAY, a MOVE, a
  comparison), unless the unit's sequence fixes the place it reads: an alphabet that is STANDARD-1 or STANDARD-2 fixes
  every place; an alphabet of literals fixes the characters it lists before its first THRU phrase or numeric literal,
  since the characters it does not list follow in native order (§1985:VI.4.5.4 GR4d), so ORD and the comparing functions
  pass only literals of listed characters and CHAR only a literal place among them. ORD of a national literal reads the national program collating sequence (§2002:15.57.3 RV2), and passes when that is an alphabet of literals listing its characters. Under any sequence a result no sequence can change passes: ORD of CHAR (n) for a literal n from 1 to the places the program fixes, at least one (§1989:A.2.9.3 AR2), and CHAR of ORD under an alphabet of literals with no ALSO phrase (§1989:A.2.9.4 RV1; under the native sequence CHAR's value is the implementor's, RV2), the inner the outer's whole argument; a comparing function of one argument, or of arguments equal once the shorter is extended with spaces (§1985:VI.6.3.1.1.2 GRL2.2; a tie returns the leftmost, §1989:A.2.32.4 RV3), each a literal or an item only its VALUE clause sets (named in no statement but as a function argument); and one whose arguments are all numeric, a numeric function's result among them (§1989:A.2.3 GR2, GR3). The lint reads no other identifier's value. CHAR also passes in a program that writes a placeholder whose promise is about the characters CHAR gives (`implementor_names.PROMISES_OF_CHAR`: `SUITE-PARTIAL-LC-COLLATE`): what the test expects of them is the promise, whichever place each one has. ORD passes no more for it. The marked line of a test accepted at no edition is not judged for an order: a refused reference returns no result (`program_reading._portability`). **The standard: 1985 fixes no order and no contiguity in the native character set or the native collating sequence**, not even for the digits or the letters: the native character set is "The implementor-defined character set" (§1985:III.2 p179) and the native collating sequence "The implementor-defined collating sequence associated with the computer" (§1985:III.2 p180); no rule of the character set (§1985:IV.4.1), the comparison of nonnumeric operands (§1985:VI.6.3.1.1.2), the class condition or the CLASS and ALPHABET clauses (§1985:VI.4.5.4) orders them. **The convention**: where the program can fix the sequence a test reads, the portable test fixes it (below), and reads a place in the native order nowhere. Two reads no program sequence reaches: a CLASS clause's THRU range, "the contiguous characters in the native character set" between its literals (§1985:VI.4.5.4 GR10), and a START, whose comparison is "according to the collating sequence of the file" (§1985:IX.4.7.4 GR4). For those two a portable test relies only on what the two native character sets implementors use, ASCII and EBCDIC, share: the digits ascend side by side; the capitals ascend, side by side in three runs (A to I, J to R, S to Z), and the small letters likewise; the space sorts below all of them. A digit against a letter, or a letter of one case against the other, is where the two sets part, and a test reads no such place. A THRU range of numeric literals names ordinal positions, which no character set moves, and a test that a character is outside a class uses a class whose literal lists its characters. A nonnumeric relation condition, a SORT or MERGE key, a SEARCH ALL of a nonnumeric table key and a THRU range between two different alphanumeric literals (a condition-name VALUE, an EVALUATE WHEN) read the native order too (§1985:VI.4.4.4 GR7, GR8), and `cobol_source.ordering_issues` refuses each unless the program fixes the sequence: a STANDARD-1 or STANDARD-2 alphabet as the program collating sequence (or, for a SORT or MERGE, as its COLLATING SEQUENCE phrase), the relation against HIGH-VALUE or LOW-VALUE (the highest and lowest place of any sequence), or an order the program's own text settles under an alphabet of literals (`_Places`, `_literal_values`): the alphabet gives each listed character a place in the order its literals appear, characters of an ALSO phrase one place between them, and every unlisted character a place above every listed one (§1985:VI.4.5.4 GR4d.2, GR4d.3, GR4d.6); the characters of a THROUGH phrase between its bounds are the native set's (GR4d.5), so the phrase's end and the characters listed after it keep no order against an unlisted character, and a character the clause lists twice has no place. A value is a literal, or the content of an unqualified elementary alphanumeric item that has a VALUE clause (or is the one record of a sort file) and that no statement can write but a MOVE of a literal (`_literal_values`: the item's VALUE and every literal moved to it, each as the item holds it, aligned on the left with space fill or truncation on the right (§1985:IV.4.3.6 GR3) or, for a MOVE to a JUSTIFIED item, on the right with its leftmost characters truncated (§1985:VI.5.6.4 GR1; its VALUE is not affected, §1985:VI.5.15.4 GR1c); a MOVE from an item, ACCEPT, CALL, STRING, READ INTO, SET, a REDEFINES, a GLOBAL or EXTERNAL clause, a FILE STATUS or RELATIVE KEY clause or a USING or MERGE of its sort file ends it). The read passes when every pair of values the operands can hold has a definite order (`_Places.compare_values`: the shorter extended with spaces, §1985:VI.6.3.1.1.2 GR2, the first unequal pair deciding), so a relation passes between two listed characters, a listed and an unlisted one, and (equal at one place) the characters of an ALSO phrase, and is refused between two different unlisted characters. A condition-name or EVALUATE THRU range passes when its subject's every value is definitely in or out of it (`_range_settled`, §1985:VI.6.3.1.3 p2, §1985:VI.6.13.4 GR1g); a SORT key passes when every two values it can hold have a definite order and, with no DUPLICATES phrase, none stand at one place (§1985:XI.4.4.4 GR4), which is at most one unlisted value among the listed ones. A START of an indexed file by an ordering relation on a nonnumeric key compares "according to the collating sequence of the file" (§1985:IX.4.7.4 GR4), which no program collating sequence changes, so `ordering_issues` refuses it unless the values the program puts in the key's storage order alike in ASCII and in EBCDIC (digits against digits, capitals against capitals, a space against anything): the literals, figurative constants and VALUE clauses that reach the key through a MOVE, a WRITE FROM or a READ INTO, a group or REDEFINES over it, or the record of another file ASSIGNed to the same name, each cut to the key's positions; a character that reaches the key at a position the lint does not follow (a STRING, a reference-modified receiver) holds every value it gets to one class, and a key the program puts nothing in is refused; an EQUAL START that one key matches and a numeric or relative key are by value. A test that reads such an order and has no alphabet of its own declares `ALPHABET ISO-SEQ IS STANDARD-1` as its program collating sequence; a CLASS clause's THRU range between two different alphanumeric literals is refused by `ordering_issues` (the range is the native character set's, whatever the program collating sequence) unless both bounds lie in one run ASCII and EBCDIC keep side by side: the digits or one of the three runs of letters of a case. A symbolic-character reaches DISPLAY through a MOVE, STRING, INSPECT or INITIALIZE as the item it fills (`_symbolic_holders`); one defined IN an alphabet of literals that lists its place, or in STANDARD-1 or STANDARD-2, names a character the program fixes (§1985:VI.4.5.4 GR8). A WORKING-STORAGE item with no VALUE clause that the program only reads (a DISPLAY operand, a MOVE sender) and never writes holds the implementor's initial content (§1985:VI.5.2.4 p1), which `initialization_issues` refuses. An occurrence above the value of the DEPENDING ON item has an undefined content (§2023:13.18.38.4 GR7, §1985:VI.5.8.4 GR2), also after that item grows again, so a test stores the elements again or does not read them; `occurrence_issues` refuses the DISPLAY of such an element, or of its group, where one paragraph's statements show it: a MOVE of a literal to the item, a later one of a higher literal, and no store in the table between that one and the DISPLAY. A number is MOVEd to a numeric-edited item
  first; a national test compares inside the program and DISPLAYs a literal naming the outcome. DISPLAY shows "the
  alphanumeric representation of that figurative constant" (GR 3), but only SPACE, ZERO, QUOTE and ALL literals of
  allowed characters are portable, since "The character that has the highest ordinal position in the program collating
  sequence is associated with the figurative constant HIGH-VALUE" (§2023:12.3.7.4 GR 8; GR 9 likewise for LOW-VALUE). A
  reference-modified display numeric item is alphanumeric (§2023:8.4.3.3.4 GR6c and allowed unless signed without SIGN
  SEPARATE: "Neither the representation nor the position of that operational sign is specified" (§2023:13.18.52.4 GR 4).
- **A THRU range of nonnumeric literals needs its IN phrase from 2002.** "When there is no IN alphabet-name phrase
  specified for the range, the collating sequence is defined by the implementor" (§2002:14.6.7 GR2, §2014:14.7.7 GR2,
  §2023:14.7.8 GR2), so the program collating sequence settles a range of a condition-name or an EVALUATE only in a test
  accepted at 1985 alone (`cobol_source.ordering_issues`, its `editions`). A test accepted at 1985 and later, where the
  phrase has no form common to both, lists the values.
- **The lint reads the text the compiler reads.** Text manipulation comes first: a `COPY ... REPLACING` phrase is applied to the
  library text it copies and each `REPLACE` statement to the text after it, by the comparison cycle of §1985:XII.2.4 GR5 (a REPLACE statement's: §1985:XII.3.4 GR6)
  (`cobol_text.replace_text`, `apply_replace_statements`), so pseudo-text holding the word DISPLAY is no DISPLAY statement
  and an operand a replacement introduces is judged (nine REPLACE tests and two COPY tests were refused
  for text no compiler reads).
  A parenthesis is always a text word (§1985:III.2 GRL4.1), so a REPLACING operand matches a word inside the parentheses of a
  PICTURE (`X(LEN)`), and a symbol the CURRENCY SIGN clause names is a currency symbol, never the national `N` (§1985:VI.4.5.4 GR11,
  `picture_class`). A word in a name slot of a data description clause (REDEFINES, RENAMES ... THRU, OCCURS
  DEPENDING ON, ASCENDING/DESCENDING KEY IS, INDEXED BY, the report and later clauses `_NAME_SLOTS` lists) is a user word
  wherever it sits, so `INDEXED BY NATIONAL` or `DEPENDING ON OBJECT` declares no USAGE; OBJECT alone is a user word at 85.
  A contained unit reads its containers' Configuration Section (§1985:VI.4.2, §1985:VI.4.5.4 GR1;
  `configuration_environment`): their CURRENCY SIGN, symbolic characters, collating sequence and mnemonic-names apply to it.
- **The lint judges the storage an operand shows.** A group is allowed only when every item it holds is alphanumeric,
  numeric-edited, or unsigned or separately signed display numeric, and none is SYNCHRONIZED ("The effect of this clause
  is defined by the implementor", §2023:13.18.55.4 GR 9). An item whose storage another entry describes (REDEFINES, the
  records of one FD, SAME RECORD AREA) is judged by that entry too. The lint reads declarations, not data flow, and
  refuses `UPON` any device but SUITE-DISPLAY-DEVICE's, fixed-form text past column 72 and any name it cannot classify. As first measured, 1,084 of 2,869
  accepted tests pass it.
- **A floating-point item whose order is stated has the standard's bytes.** From 2014 FLOAT-BINARY-32, FLOAT-BINARY-64 and FLOAT-BINARY-128 are the basic
  binary interchange formats of ISO/IEC 60559 (§2023:13.18.60.4 GR14 to GR16), and HIGH-ORDER-LEFT or HIGH-ORDER-RIGHT orders their bytes, stated in the USAGE clause of
  the item or of a group it belongs to, or by the FLOAT-BINARY clause of the OPTIONS paragraph (§2023:11.9.8). Such an item, not SYNCHRONIZED, is
  portable storage in both directions. FLOAT-DECIMAL-16 and FLOAT-DECIMAL-34 need the encoding stated too (BINARY-ENCODING or DECIMAL-ENCODING), and are let through
  only where a value is read from bytes the program wrote: one decimal value has several representations, so the bytes of a stored value are not
  fixed. A usage whose order or encoding is not stated, FLOAT-SHORT, FLOAT-LONG and FLOAT-EXTENDED (§2023:13.18.60.4 GR21) and every other
  computational usage stay the implementor's. No earlier edition has the interchange usages. A test shows the bytes only of a value the format holds
  exactly.
- **The lint judges where a value's bytes came from** (`cobol_source.storage_issues`). An
  item whose representation is the implementor's (computational, binary, packed, a sign that is not separate:
  §1985:VI.5.14.4 GR3, GR4; §2023:13.18.60.4 GR4, GR6) has a portable value only while its own description writes it, so
  an edited item can show it portably only then. The lint refuses ANY reference to such an item (a MOVE to an edited
  item, a comparison, a subscript) when its bytes may be written another way: another entry describes its storage
  the program writes (a VALUE clause, a name it holds that a procedure division names, a READ of its file), or a
  statement copies bytes into it with no conversion. An ALLOCATE stores into a BASED item only with its INITIALIZED phrase
  (§2002:14.8.3.3 GR7, GR9). The flow runs both ways: an item of ANY description
  that receives the bytes of such an item, or of one already foreign, holds the implementor's representation too, and a
  reference reading it is refused. The copies it follows: a MOVE with a group sender or receiver (a 66-level span is a
  group) or a reference-modified operand, "treated exactly as if it were an alphanumeric to alphanumeric elementary move,
  except that there is no conversion of data" (§1985:VI.6.19.4 GR5); READ or RETURN INTO; WRITE, REWRITE or RELEASE
  FROM; a MOVE CORRESPONDING pair with a group in it; an UNSTRING into a group and a STRING of one; ACCEPT; INSPECT
  REPLACING or CONVERTING; a CALL whose callee in the compilation group describes the argument another way
  (§1985:X.5.2.4 GR13), both ways BY REFERENCE. The storage of the sender and of the receiver, or of two descriptions of one area, are compared as runs of characters of one
  kind, alphanumeric or national, and of single items of every other representation (`_Layout`): an item whose place in the runs
  is the same on both sides receives its own representation and passes only a foreign value over, and what lies past the end of
  the shorter side is untouched, or filled with spaces of a kind (national ones for a national record of a USING file,
  §2002:14.8.23.3 GR2). A reference-modified national item is national (§2002:8.4.2.3.3 GR3), so a move or an INSPECT of one keeps
  its representation. So the
  witness of §1985:VI.5.14.4 GR8 ("no conversion of the index data item takes place") stays portable; an
  elementary sender to a reference-modified receiver is a conversion and passes no bytes. INITIALIZE and a MOVE
  CORRESPONDING pair of elementary items write each item by its own description (§1985:VI.6.17.4 GR2). The receiver of
  a MOVE or of a copy is written there, not read. The flow is read from the text, not one execution, and carried to a
  fixed point. It also refuses a MOVE whose sender and receiver may share storage and are not one entry, whose result
  is undefined (§1985:VI.6.4.5; §2023:14.6.10 GR1). `rewrite.py` reads the same analysis (`data_items`) and offers no
  such item for routing.
- **The lint refuses a usage outside the accepted editions' USAGE format** (`cobol_source.usage_issues`).
  Each held edition's USAGE format names its usages and no others (`USAGE_FORMATS`, the one table, read once per
  edition: §1985:VI.5.14.2 BINARY, COMPUTATIONAL, COMP, DISPLAY, INDEX, PACKED-DECIMAL; §2002:13.16.58.1 adds the sized
  binaries, BIT, FLOAT-SHORT, FLOAT-LONG, FLOAT-EXTENDED, NATIONAL, OBJECT REFERENCE, POINTER and PROGRAM-POINTER;
  §2014:13.18.60.1 adds FLOAT-BINARY-n, FLOAT-DECIMAL-n and FUNCTION-POINTER; §2023:13.18.60.2 adds MESSAGE-TAG), and no
  format names COMP-1 to COMP-5, COMP-X or COMPUTATIONAL-n. A test is held to the format of every edition it is accepted at;
  a usage word its format lacks makes it no program of that edition and a second compiler at the edition's own dialect
  refuses it, so the generator refuses the test as portable. The message cites the format and names the oldest accepted
  edition that lacks the word (pb3538, accepted from 2002, is never said to be wrong "in 1985"). `_entry` reads the usage
  words once (`_Entry.usage_words`; a name-slot word and the word a GROUP-USAGE clause names excluded). The sweeps restored
  `portable: unverified` on 3 tests and none for the later editions' usages (no accepted test wrote one
  below its edition).
- **A relation or sign condition of literals only is no portable program** (`cobol_source.relation_of_literals_issues`, read over
  the token stream, every statement, the unexecuted ones too). "The relation condition must contain at least one reference to a
  variable." (§1985:VI.6.3.1.1) and, for a sign condition, "Arithmetic-expression-1 must contain at least one reference to a
  variable" (§1985:VI.6.3.1.5); from 2002 "A relation condition shall contain at least one reference to an operand that is not a
  literal" (§2002:8.8.4.1.1, §2014:8.8.4.1.1, §2023:8.8.4.2.1; the later editions have no sign-condition sentence, and an
  arithmetic expression of literals is an operand that is not a literal). A figurative constant and a symbolic-character are
  literals; a function-identifier is the data item its function represents (§1985:III.2, Function-Identifier). The lint cites the
  oldest edition the test is accepted at and applies at 2002, 2014 and 2023 as well. WiseOwl accepts such a relation as its own
  extension (docs/conformance/3/D-RELLITERAL.md), so a test of the extension lives in `wiseowl/cases/`, and every portable
  test holds the value in a data item.
- **A name the implementor supplies is written as a placeholder, and the adapter supplies the compiler's own**
  (`harness/implementor_names.py`, the one table; kb/Work PB9168). "Computer-name is a system-name; thus the
  formation of a computer-name is defined by the implementor" (§1985:C.2 item 8; item 9 for OBJECT-COMPUTER), and "Rules
  for the formation of a system-name are defined by the implementor" (§1985:IV.4.2.2.1.2 p1); the later editions keep it
  ("The implementor may define rules for the formation of a system-name that add restrictions", §2023:8.3.2.3.1 p1;
  §2002:8.3.1.1.2 p1, §2014:8.3.1.1.2). "The implementor shall specify the names that are available for switch-name-1,
  feature-name-1, and device-name-1" (§2023:12.3.7.3 SR8), "The implementor specifies the allowable external-locale-names
  and the allowable content of literal-4", the LOCALE clause's (§2023:12.3.7.4 GR5), and the content of the ORDER TABLE
  clause's literal (GR17). So a conforming compiler may refuse any one of these names, and none is one every compiler
  accepts. A portable test writes a word no edition reserves and no WiseOwl registry names:

  | Placeholder | What an adapter promises of the name it supplies |
  |---|---|
  | `SUITE-COMPUTER` | a computer-name the compiler accepts in SOURCE-COMPUTER and OBJECT-COMPUTER |
  | `SUITE-SWITCH` | a switch-name of an external switch that a SET statement may reference |
  | `SUITE-SWITCH-2` | the same for another external switch: the status of one is not that of the other |
  | `SUITE-FEATURE` | a feature-name whose mnemonic-name WRITE ADVANCING accepts for a sequential file |
  | `SUITE-DISPLAY-DEVICE` | a device-name of the standard display device: DISPLAY UPON its mnemonic-name writes where DISPLAY without UPON does |
  | `SUITE-ACCEPT-DEVICE` | a device-name of the standard input device: ACCEPT FROM its mnemonic-name reads where ACCEPT without FROM does |
  | `SUITE-LOCALE` | a literal the LOCALE clause accepts, of a locale available when the program runs, whose text of a date (LOCALE-DATE) shows the year, the month and the day, whose text of a time (LOCALE-TIME) shows the hour, the minute and the second, and which gives each basic letter but i and I its own counterpart in UPPER-CASE and in LOWER-CASE; that it has a currency string, a separator or a sign is not promised, for the `C` locale has none |
  | `SUITE-LOCALE-2` | the same for another locale; that a result differs between the two is not promised |
  | `SUITE-OTHER-LC-TIME` | the same for a locale that writes the date 2002-12-31 (LOCALE-DATE) and the time 13:45:07 (LOCALE-TIME, LOCALE-TIME-FROM-SECONDS) in another way than `SUITE-LOCALE`'s |
  | `SUITE-OTHER-LC-COLLATE` | the same for a locale that puts the letters i and I in the other order than `SUITE-LOCALE`'s, and gives a single space another place than no character (LOCALE-COMPARE) |
  | `SUITE-OTHER-LC-CTYPE` | the same for a locale that maps the letters i and I in another way than `SUITE-LOCALE`'s, both in UPPER-CASE and in LOWER-CASE, and the other basic letters in the same way; each of the two gives an uppercase and a lowercase letter, and one of them, in either function, a letter that is none of A to Z, a to z |
  | `SUITE-OTHER-LC-MONETARY` | the same for a locale that edits the amount 12 by the picture `$Z9` in another way than `SUITE-LOCALE`'s, and gives TEST-NUMVAL-C another result for `1,234.50`, for the two have other separators, and neither takes the other's text of 1234567.89 edited by `Z(6)9.99`; each has a currency string, a decimal separator, two decimals and a sign of a negative amount; the currency code of the locale is three capital letters, none of them I, and is not its currency_symbol, whatever the case of the letters |
  | `SUITE-OTHER-LC-MONETARY-SIGN` | the same for a locale that edits a negative amount by a picture with the symbol `+` in another way than `SUITE-LOCALE`'s, and each of the two has a sign of a negative amount; the locale has a currency string and writes it after a positive and after a negative amount (p_cs_precedes, n_cs_precedes), as the locale of Sweden does; whether a locale has a sign for a positive amount, and where it stands, is not promised, a test asks TEST-NUMVAL-C |
  | `SUITE-OTHER-LC-MONETARY-GROUP` | the same for a locale that edits the amount 1234567 with more than one digit before the first separator, and with another number of them than `SUITE-LOCALE`'s, which has a separator there too |
  | `SUITE-LOCALE-CURRENCY` | three letters, the first three characters of int_curr_symbol of `SUITE-LOCALE` and not its currency_symbol: TEST-NUMVAL-C accepts them, a space and an amount with `SUITE-LOCALE`, which has the currency string before the amount (p_cs_precedes, n_cs_precedes), so NUMVAL-C does not take an amount, a space and them with it, and TEST-NUMVAL-C does not accept the first form with `SUITE-OTHER-LC-MONETARY`, which has another int_curr_symbol and currency_symbol; it stands as the literal of a VALUE clause |
  | `SUITE-WIDER-LC-CTYPE` | a literal of a locale whose LC_CTYPE identifies as alphabetic at least one character that CHAR gives under the native alphanumeric collating sequence and that is none of A to Z, a to z and the space |
  | `SUITE-DISTINCT-LC-NUMERIC` | a literal of a locale whose LC_NUMERIC has another decimal_point than the period and another thousands_sep than the comma. No statement reads the category (§2023:8.2.1), so the promise rests on the locale's data |
  | `SUITE-LOCALE-NAME` | an external-locale-name (a word) of the locale `SUITE-LOCALE` gives; its characters are the content of that literal |
  | `SUITE-LOCALE-MISSING` | a literal the LOCALE clause accepts though no locale of it is available when the program runs |
  | `SUITE-LOCALE-INCOMPLETE` | a literal of a locale that is available when the program runs and has no complete LC_TIME content (§2023:8.2.1 "invalid or incomplete"): an operation that needs its dates or times sets EC-LOCALE-INVALID. WiseOwl's is `sgs`, which has CLDR collation data and no .NET culture |
  | `SUITE-ORDER-TABLE` | a literal the ORDER TABLE clause accepts, of an ordering table available when the program runs, in which the letters o and U+00F8 are equal at level 1, as in the default table of STANDARD-COMPARE at 2014 |
  | `SUITE-ORDER-TABLE-MISSING` | a literal the ORDER TABLE clause accepts though no ordering table of it is available when the program runs |
  | `SUITE-OTHER-ORDER-TABLE` | a literal the ORDER TABLE clause accepts, of an ordering table that is available when the program runs and, at its highest level, puts a^b before a-b, which the default table of STANDARD-COMPARE at 2023 puts after it, and at level 1 puts the letter o before U+00F8, as the default table at 2002 does |
  | `SUITE-RECORD-DELIMITER` | a feature-name the RECORD DELIMITER clause accepts for a sequential file of variable-length records, whose program may write and read the file; its method of determining a record's length is not the one of a file control entry without the clause, so an entry without it does not get the records written under the name |
  | `SUITE-ENTRY-CONVENTION` | an entry-convention-name under which a COBOL program activates a program or a function as it does without the ENTRY-CONVENTION clause |
  | `SUITE-SEND-FEATURE` | a feature-name whose mnemonic-name the ADVANCING phrase of SEND accepts; the implementor may restrict which feature-names a statement takes (§2002:12.2.6.2 SR6), so `SUITE-FEATURE` promises WRITE alone |
  | `SUITE-LONGER-LC-TIME` | a literal of a locale whose text of the date 2002-12-31 and whose text of the time 13:45:07 each have more characters than `SUITE-LOCALE`'s |
  | `SUITE-PARTIAL-LC-COLLATE` | a literal of a locale whose LC_COLLATE orders A and B and does not order at least one character CHAR gives and at least one CHAR-NATIONAL gives |
  | `SUITE-LOCALE-NATIONAL` | a national literal the LOCALE clause accepts, of the locale `SUITE-LOCALE` gives |
  | `SUITE-ORDER-TABLE-NATIONAL` | a national literal the ORDER TABLE clause accepts, of the table `SUITE-ORDER-TABLE` names |
  | `SUITE-CODE-NAME` | a code-name the ALPHABET clause accepts for an alphanumeric alphabet, whose collating sequence puts the letter A and the digit 0 in the other order than NATIVE does, and whose coded character set represents each of A, B, 1 to 4, + and - by another character code than the native set (§2023:12.3.7.3 SR15); the sets the standard names may all be the native one (§2023:12.3.7.4 GR7), so only such a name shows that a CODE-SET clause converts |
  | `SUITE-LABEL-ITEM` | an implementor-name the VALUE OF clause of a sequential file accepts with an alphanumeric literal |
  | `SUITE-LABEL-ITEM-2` | another implementor-name than `SUITE-LABEL-ITEM`'s that the same clause accepts, with an alphanumeric literal or a data-name |

  Each adapter's `implementor-names` (§5) holds the names its compiler has. Every one is optional: a test whose program writes
  a placeholder the adapter gives no name is NOT APPLICABLE for that compiler, the reason naming the placeholder (the
  generator lists the placeholders a test writes in its entry's `implementor-names`). **A test relies on the promise and on
  what the text says of any such name, never on what the implementation's own name stands for**: a date, an amount or a
  letter in a locale is compared with the same operation under the same locale reached another way (a locale-name argument
  against the current locale), never written into the expected output, and an ordering table is asked only what holds in
  every table. The default locales promise nothing: a test that needs a decimal separator, a sign or a part of a date there makes a
  locale that promises it the current one. Such a comparison alone also passes on a compiler that ignores the locale altogether, so the test writes a
  `SUITE-OTHER-LC-` placeholder and shows first that the two results differ, which is what the adapter promises of it. No edition
  requires two locales that differ in a category, so a compiler that has none leaves that name out (GnuCOBOL's `C` and `C.UTF-8`). Before a compile, both runners stage the test's source with every whole word of
  its program text that is a placeholder (case ignored; never part of a longer word, a literal, a comment line or a floating
  comment) replaced by the adapter's name: `run.py`'s `stage` through `implementor_names.staged`, on the bytes read as
  Latin-1 so no other byte changes, and `ConformanceSuiteRunner`'s `Stage` through `SuiteSource` (`tests/_shared`), which substitutes the same way (`SuiteImplementorNames`).
  Whatever else compiles or parses a test's program reads it through one of the two: a C# test through `SuiteSource`, a script (`run_probe.py`, `lineage_reads.py`) through `staged`. The fixed form's
  sequence number area, indicator area and the columns past 72 are kept, and a name that would carry program text past
  column 72 is the harness's refusal (NO VERDICT), never a moved margin; a declared name that is the placeholder stages the
  bytes unchanged, as WiseOwl's and GnuCOBOL's adapters do for `SUITE-COMPUTER`. The rule exists in the two languages by nature, both reading one fixture (`harness/implementor-names-fixture.json`). The files a test declares are staged the same way: a library text in the
  reference format in effect at the COPY statement, a separately compiled unit in the test's, and any other file (a data file, the standard input) as data, where every
  whole word that is a placeholder is replaced, quotes and `*>` being ordinary characters. The manifest entry names each file that holds one and how it is read
  (`placeholders-in`), and no other file is touched; a placeholder in a text of UTF-16 or UTF-32 is refused, and an expected output is not substituted. In a program or a library text a
  placeholder is refused anywhere outside the place of its own kind of name. The portability lint refuses a name written out: a
  LOCALE or ORDER TABLE operand (`cobol_source.written_out_names`, except the operand a syntax rule refuses everywhere: a
  literal of another class, of no characters, a figurative constant), with the tests that still hold one listed in
  `harness/implementor-names-baseline.json`, a list that only shrinks; and (`cobol_source.system_name_issues`) the
  other system-names a test can write: a computer-name, a SPECIAL-NAMES implementor-name entry, `implementor-name IS mnemonic-name` or its
  ON STATUS and OFF STATUS phrases ("Implementor-name is a system-name; thus the formation of an implementor-name is
  defined by the implementor", §1985:C.2 item 12: a switch, a device or a feature reaches the program only through one);
  an ALPHABET clause naming an implementor's code set (§1985:C.2 item 14) other than by `SUITE-CODE-NAME`; a VALUE OF clause of an implementor-name (§1985:C.2 item 59) other than `SUITE-LABEL-ITEM` and `SUITE-LABEL-ITEM-2`; an ENTRY-CONVENTION clause of a name written
  out (§2002:B.1 item 44; from 2014 COBOL is a word of the format); and `RECORD DELIMITER IS` an implementor-name
  (§1985:C.2 item 53) or STANDARD-1, which names a magnetic tape file's method (§1985:VII.2.8.3 SR2; §2023:12.4.5.11.4
  GR2), an element of a hardware component an implementation need not support (§1985:I.1.5.2.5.1). From 2002 that element
  is on the list of processor-dependent elements (§2023:A.3 item 26), so a test whose `requires` names it writes STANDARD-1, a
  word of the format and no implementor's name: `requires` makes it NOT APPLICABLE where the element is not claimed. **The lint applies
  at every edition the test is accepted at**, judged at the oldest one and citing its clauses (Annex C at 85, the
  system-name formation rule of each later edition): every edition leaves the formation of a system-name to the
  implementor, and from 2002 a portable test can omit the computer-name altogether. A test that writes another
  computer-name, switch-name, feature-name, device-name or entry-convention-name is rewritten to the placeholder; a test whose subject needs an
  implementor-name no placeholder stands for (a RERUN implementor-name, a spelling of a computer-name, the content of one
  locale) is withdrawn (`portable: unverified` and its `NOT PORTABLE` line, §3.1); one whose implementor-name is incidental
  is repaired by removing it.
- **An implementor's file boundary is no portable expectation**. I-O status 24 for "an attempt ... to write
  beyond the externally defined boundaries of a relative file" comes with "The implementor specifies the manner in which these
  boundaries are defined" (§1985:VIII.1.3.4; §2002:9.1.12.4 GR4), so which record number, key size, file size or record count lies
  beyond them is the implementor's, and a test that expects a refusal (or an acceptance) at a size it names is `portable:
  unverified`: WiseOwl runs it, no second compiler does, and the numbers that stay portable are the ones the text itself fixes (the
  relative key data item's own maximum, GR29 a) of §2023:14.9.51.4). `pb5125_relative_write_key_range*` and
  `pb1192_relative_write_implementor_boundary_85` are such tests. The sweep that found the last one is one query over every held
  edition's suite manifests (a numeric literal of five or more digits in a program with a relative or indexed file, one of six or
  more in any program that declares a file, a `PERFORM n TIMES` of a thousand or more, a RECORD CONTAINS or PICTURE size of 256
  or more, an OCCURS of a hundred thousand or more): 14 hits in 2,284 tests, one of them a boundary (pb1192), the rest a record
  count the text fixes (PAGE-COUNTER's range of 1 through 999999, §1985:XIII.1.2.2) or a value moved to an item.
- **An implementor's action after a critical status is no portable expectation, and the run says whether a test depends on it**
  (`critical_status.py` and `status_reads.py`). "Certain classes of I-O status values indicate critical error conditions. These are:
  any that begin with the digit 3 or 4, and any that begin with the digit 9 that the implementor defines as critical. If the value
  of the I-O status for an input-output operation indicates such an error condition, the implementor determines what action is
  taken after the execution of any applicable USE AFTER STANDARD EXCEPTION procedure" (§1985:IX.1.3.4; §1985:C.2 item 43). The
  later editions say it of the fatal exception conditions: "The implementor may either continue or terminate the execution of the
  run unit" (§2002:9.1.12, §2014:9.1.12, §2023:9.1.13.1). Whether the run unit goes on, ends, or does anything else is not an
  enumerated A.1 value, so no `implementor-defined` section can name it, and a test whose expected output was produced by the run
  unit going on past a critical status is `portable: unverified` (WiseOwl's determination, DOC-A.1-103). A status that is not
  critical (a `1x` AT END, `2x` invalid key; `21` is not critical) leaves nothing to the implementor, and neither does `9B`,
  WiseOwl's status for a statement that an operand's exception condition ended (D-IO-EVALUATED-CONDITION): that condition's rules
  say what the run unit does next.
  **The reading is one mechanism, an execution.** WiseOwl runs each portable test that declares a file with the implementor's I-O
  STATUS TRACE on (`WISEOWL_COBOL_IO_TRACE`, `IoStatusTrace.cs`, registered in `RuntimeConfig`): one line per I-O status a connector
  is told (the status the program is told, whether the runtime calls it critical or fatal, how many USE procedures are executing), per
  write to the standard output, per
  declarative's start (`enter`, naming the file whose I-O status selected it: the generated hook invokes the procedure inside
  `CobolFile.UseSelected`'s scope, written in every case `UseTierEmitter` renders and around the EC-I-O tier, so a procedure the
  invoker declines, already active by §2023:14.9.49.4 GR2, names nothing) and end, per RESUME, per STOP RUN (or a main program's
  GOBACK) and the run unit's end. The USE procedure's activation
  record that the EC model opens (`ExceptionState.EnterDeclarative`) is opened by an EC-free `__RunUse` too, so the depth is the
  same at every edition (the EC-free program names it in full, `global::WiseOwl.Cobol.Runtime.Exceptions.ExceptionState`, and
  still imports no exception namespace). `critical_status.classify` reads the lines: a critical status arises at a depth d and is
  taken only by a USE procedure that applies to IT, so the next event must be the `enter` at d + 1 of a declarative its own file's
  status selected (a later, unrelated declarative, an EC-SIZE one or another file's, does not take it). Then
  the run unit may do exactly one of two things, inside that procedure or one it chains into, at a depth above d, and stay
  portable: `use-ends-run` (it executes STOP RUN or GOBACK, so the implementor's action has nothing left to decide) or `resume`
  (RESUME transfers control by §2023:14.9.33.4 GR2, GR3); anything else is `continues` (no USE procedure applies; the one selected
  is not executed; it returned, by falling off its end or EXIT PROGRAM; another input-output statement ran at d or less; STOP RUN or
  the end of the run unit came outside it). A critical status inside a USE procedure is judged the same way at its own depth, so a
  nested one whose procedure returns into the outer procedure is a continuation too, and a status the USE procedure merely counts
  and returns from is as much a continuation as one the program displays. One continuation shows nothing (`stops_next`): STOP RUN is
  the event that follows the critical status, so nothing is displayed and no input-output statement is executed after it, and the
  output is the same whether the implementor ends the run unit or goes on. Its verdict `stop-next` keeps the test portable unless it
  expects a `termination` or an `output-file`. The reading's output is a RECORD of one file per test
  (§4), `wiseowl/status-reads/<edition>/<test id>.json`, for each portable test the edition accepts whose program declares a file:
  the digest of its source, declared files and standard input, the reading that made it (a digest of the text that gave the verdict), its verdict
  and why. It is recorded with `status_reads.py --edition E --record` on a built tree (it runs the tests without a current
  entry; `--all` runs every one, for a change of the runtime's I-O) and read by
  `generate.py --check` (`critical_status.check_tree`, as the coverage record is read): a portable test with no current entry, a
  stale one, an entry another reading made, or a verdict of `continues` is refused, so a new test cannot enter a portable suite
  in this shape. `--survey OUT.json`
  runs every test an edition accepts and records nothing, the sweep that finds what to withdraw. An output-matching sweep (what the
  program DISPLAYs of a FILE STATUS item against the expected text) is no reading of this rule: it missed a status that is only
  counted and a USE procedure that leaves by EXIT PROGRAM, so the run replaced it.
- **Alphanumeric output is portable only by a profile statement.** GR 1 covers alphanumeric operands too, so a profile
  states its alphanumeric DISPLAY conversion as the encoding the adapter decodes stdout with (`identity` for WiseOwl
  and GnuCOBOL); a profile stating none gets UNDOCUMENTED on every accepted test.
- **Enumerated A.1 values.** Item 148: §2023:13.18.43.4 GR 17 "It is implementor defined whether format 3 of the RECORD
  clause produces fixed-length records or variable-length records". Such a test names the item in `implementor-defined`
  and has a section per value, in `<file>.148=fixed.out`. Every DOC row carries a decided `enumerates` field (the values
  and the words that name them, or `[]`); the generator reads the values from it and refuses an item that enumerates
  nothing. Such an item's tests, the sign convention's among them (§2023:13.18.52.4 GR 4, GR 5 b), are WiseOwl-only.
- **A missing value is reported, not failed** (decision 6). §2023:4.2.5 requires "the implementor shall specify, at a
  minimum, the implementor-defined language elements that are identified as required", so a profile lacking a value has
  a documentation gap: UNDOCUMENTED, counted apart. WiseOwl's values are `docs/CONFORMANCE.md` §7's (§5).

### 3.4 What a test covers: rule rows and coverage points

**The rule row stays the unit of a verdict**, and the inventory gains no rows for alternatives; a numbered list inside a
rule is addressed by citation path (owner decision).

**A row's coverage points** are its format points (accept and must-diagnose), its table cells and its lettered
sub-items. A row is suite-witnessed at an edition only when every point applicable there is; otherwise it is PARTIAL,
and points witnessed of points applicable is the second axis (decision 7).

**Format points come from the notation of §2023:5.2:**
- a bracket, whose portion "may be explicitly specified or that portion of the general format may be omitted"
  (§2023:5.2.6.2): each alternative written, and the bracket omitted;
- a brace (§2023:5.2.6.3): each alternative written; and "If one of the alternatives contains only optional words, that
  alternative is the default and is selected unless another alternative is explicitly specified", so a default is both
  written and omitted;
- choice indicators (§2023:5.2.6.4): each alternative alone, and two or more out of printed order ("The alternatives may be
  specified in any order");
- an ellipsis, where "the ellipsis represents the position at which the user elects repetition of a portion of a format"
  (§2023:5.2.7): the portion written at least twice;
- an optional word, which "may be written to add clarity when the clause or phrase in which they are defined is written
  in the source unit" (§2023:5.2.3): written, and omitted;
- every format: "When more than one arrangement exists for a specific language construct, the general format is
  separated into multiple formats that are numbered and named" (§2023:5.2.1), a single format included, since 95 of the 322
  FMT sections hold no delimiter (`derivation/format-choice-points.json`).

The 322 FMT rows' 499 printed diagrams hold 765 brackets, 607 braces and 66 pairs of choice indicators (25 delimiters
unpaired). Untracked, alternatives go unwitnessed: a lexical scan of 6,324 programs finds MOVE CORR in 2 and PERFORM
... TEST BEFORE in 1.

**Must-diagnose format points.** Elements "shall be written in the compilation group in the sequence given in the
general format" (§2023:5.2.1), keywords are required (§2023:5.2.2), one alternative of a brace "shall be explicitly specified or is
implicitly selected" (§2023:5.2.6.3), and of choice indicators §2023:5.2.6.4 says "any single alternative shall be specified
only once". So each FMT row owes, once each: per brace with no default, no alternative written; per choice-indicator
set, one alternative written twice; per required keyword, the keyword left out. Each is one line of a control's
`.flagged.jsonl`; S14 counts them.

**Each outcome once, every edition, no combinations** (decision 1). A combination the standard constrains is a rule row
of its own (READ's AT END with NOT AT END, INSPECT's BEFORE with AFTER). Modeled from the rendered pages, MOVE, PERFORM,
READ, INSPECT, OCCURS and PICTURE need 147 statements to show each of their 457 outcomes once; scaled by their ratio of
statements to delimiters (147 to 116), all 322 formats need about 1,950, and since a test covers many points of its
rows, they fill a few hundred tests.

**Points inside a rule.** A Yes or 'x' table cell is an accept point; a No cell under a syntax rule is a must-diagnose
point, a `syntax` flagged line. "The rules of the PICTURE clause specified in 13.18.40.6, Precedence rules, are syntax
rules" (§2023:5.3.2), and in Table 10 "An 'x' at an intersection indicates that the symbol(s) at the top of the column may
precede (but not necessarily immediately) in character-string-1 the symbol(s) at the left of the row" (§2023:13.18.40.6):
576 cells, 163 'x', so SR-13.18.40.3-2 owes 163 accept and 413 must-diagnose points. MOVE's Table 16 (§2023:14.9.25.3 SR
10) holds 31 Yes and 29 No cells in one row. Neither row is witnessed until all its cells are.

**The point catalog is generated from the printed page.** `scripts/spec/data/format-points.json` holds every FMT row's
points (id, kind, words, edition window), written from the licensed PDF by a script built on
`scripts/spec/figure_options.py` and committed, so CI checks its shape and digest without the PDF. Never from the
markdown: the
transcription of PERFORM Format 3 put imperative-statement-1 inside the repeated WHEN brace, where the printed page
(folio 682) prints it outside. The 25 unpaired delimiters are adjudicated on rendered pages first.
- **Ids are words**: the row, the format number and the point's words where unique (`FMT-14.9.28/f<n>/TEST/BEFORE`);
  only an operand-kind alternative, which prints no word, is keyed by position.
- **Windows are derived**: a point printing a word first reserved after V (`reserved-words.json`) does not exist at V
  unless a governing `constructs/` row says otherwise. 35 of the 176 FMT rows banded from 85 print words first
  reserved later (`review-feasibility/point_windows.py`).
- **Each edition's figures**: CALL ... ON OVERFLOW is archaic in the 2002 text (G.1 item 4) and 2023 §2023:14.9.4 prints no
  OVERFLOW, so the catalog also holds the points of the 2002 and 2014 figures, matched to 2023 points by their words and
  carrying their text's evidence class; a 2002-figure point also belongs to 85, `inferred`. An 85 alternative 2002
  removed is reached only through NIST's units (§6.3).

**Which points a test exercises is read, never declared** (decision 8). A WiseOwl-side step reads WiseOwl's parse of
each test at each accepted edition and writes `wiseowl/points/<file>.json`, `{"<test id>": {"<edition>": [<point id>, ...]}}`. A keyword
point matches the token stream of the statement's parse node, hidden channel included, so an optional word is seen
either way; the PICTURE clause's optional IS is the IS token the parse holds (`CobolLexer.OnPictureIs`). Only an operand-kind point needs a hand-kept map to its grammar element.
Table cells and lettered sub-items are credited there too; how, since no parse node shows one, S14 settles. Only the
coverage measure uses WiseOwl's parser; a grammar defect that credits a wrong point is bounded by
the grammar-versus-printed-figure audit (`spec-grammar-conformance`), and a second compiler's run of the test.

**The catalog at 85 (Stage 0)** is S14 and S15 cut to the 1985 figures, built before the pilot so the
denominator is fixed first.
- **The catalog**, `scripts/spec/data/format-points-1985.json` (digest in the file; the 2002 catalog is `format-points-2002.json`,
  built the same way, and the 2023 catalog is its own file when S14 reaches it), holds for each of the 213 FMT rows each format's tree and points. The figures are the transcription's decided
  blocks (`figures-1985/` verdicts, written into `specs/ANSI_COBOL_1985.md`), not the PDF, which the 1985 scan has no text layer to
  measure; `harness/formats.py` reads one drawing into a tree of five nodes (required word, optional word, operand, sequence,
  alternation, bracket, repetition) from the drawing's own delimiters (`figure_reading`), and `harness/points.py` derives the
  points and writes the file. `points.py --edition 85 --check` regenerates it; a figure whose notation the
  reading cannot resolve fails the build, and the two typed-delimiter figures it cannot take (EVALUATE, the report group SIGN
  clause, and the figures the reading misreads: SELECT's ACCESS MODE brace, the report group SUM format 3, and the RECORD clause of the
  three Inter-Program Communication FD formats and the SD format, whose DEPENDING row is printed indented under its VARYING row) are hand-read from the
  page in `formats.DECIDED_READINGS` and held to the words of their drawing; a word the scan prints wrongly (`1S` for `IS`, page
  VI-122) is read as the word the standard means, by `formats.PRINTED_MISPRINTS`. The figures read by hand also include the
  communication description entry's three formats (a bracket of two stacked rows, the clauses or the series of data-names that
  replaces them, §1985:XIV.2.2.4 GR2), SEND format 2's brace, the SPECIAL-NAMES paragraph (each `implementor-name-1` is followed by one
  row of its brace), subscripting's `( {ALL | integer | ...} ... )` and RECORD DELIMITER's brace, whose drawing the reading takes for
  parentheses or places out of order. Two rules of the reading are general: in a bracket or between choice indicators a row that begins
  at the margin of the leftmost row starts an alternative and a row set in from it continues the alternative above (the OCCURS bracket's
  two clauses, §1985:VI.5.3.2, each with its KEY and INDEXED phrases set in under it), and a figure that holds several formats in one
  box (`Format 2:` and `Format 3:` of the data description entry, page VI-21) is cut at its labels (`points.split_formats`), one
  format each.
- **A point** is one thing a format lets a program do: each alternative of a brace or of a bracket of stacked rows written, a
  bracket and an optional word written and omitted, a repeated portion written twice, one choice-indicator alternative alone and
  two out of order, and the format itself. Ids are the row, the format and the point's words (`1985-FMT-VI.6.19.2/f2/written:CORR`),
  an operand-only alternative named by its operand, a name a format gives twice told apart by `#n`. Must-diagnose points are the
  refusal side's (Stage 3's obligations, §6.1) and are not in this catalog.
- **The credit** is `harness/coverage.py`. `cobol points-batch` (WiseOwl's parse, `ParseNodeReader`) prints, per test and per parse
  node of the rules a row names (`coverage.frames_of`: the grammar rule that carries the row's format, held by a self-test), the
  node's tokens; a nested statement is one token and so is a longer operand context, a one-token operand is the token whose
  lexer type is its kind. `coverage.Matcher` chart-parses each node whole against each format of the rows that name its rule and
  credits the points on a derivation, so a keyword point is credited only where the keyword is in the text. Every row has a frame:
  `frames_of` raises for one it cannot place, so a row is never silently owed. The marking rules, one mechanism for every row:
  a bracket the derivation leaves out is `omit` and so is every optional inside it that could also have been empty (an
  `opt(alt(opt ..))`), an alternative of a brace written empty is `omit` (one the text did not take credits nothing: `BLOCK CONTAINS 3
  RECORDS` does not omit CHARACTERS), and a repetition written twice is
  `rep`. A row whose format prints its context before a clause (`level-number data-name-1 REDEFINES`) is also matched without it, and a
  file or report description entry is also matched without the entries after its period; the rows named in `WITHIN_ENTRY` (the
  `RELATIVE KEY` phrase of ACCESS MODE inside the SELECT entry) are matched on each window of the node that starts at the format's
  first word and runs as far as it derives, so the clause the grammar parses beside the format is credited; the rows named in
  `ENTRY_PREFIX` (`{data-name-1 | FILLER}`, `level-number {data-name-1 | FILLER} REDEFINES data-name-2`) print the first words of a
  data description entry, which the grammar holds in the entry and not in a clause node, so they are matched against the entry's
  head after the level number they leave out. A reference modifier is one operand whatever its expressions (the parenthesized run
  that holds a colon), a contained program is a `nestedProgram` and a `source-program` operand, and the FUNCTION arm of reference
  modification arrives as a `functionCall` node (`FRAME_OVERRIDES`). A frame that needs
  operands the others collapse is read a second time with its own operand set (`OWN_OPERANDS`: the divisions, whose
  file and report entries stand as their headers and clauses; SEARCH ALL, whose WHEN condition the format prints word by word).
  Alternatives whose operands have one token class (`identifier-1` against `index-name-1`) are credited
  together until the operand-kind map names their grammar elements.
- **What no parse node holds is read from the test's own text** (`harness/text_frames.py`, `coverage.TEXT_FRAMES`), the way the
  compiler reads it before the parse: COPY and REPLACE statements (§1985:XII.2.2, §1985:XII.3.2, classified as the formats print
  their operands), the Identification Division's paragraphs with one `comment-entry` token per entry line and the DATE-COMPILED
  paragraph (§1985:IV.6.1.3.1, §1985:VI.3.2.1.1; the reference-format conversion discards that text, `SourceLine.entry`
  counts it). A nonnumeric literal is one lexer token; the frame `nonNumericLiteral` spells it as the format prints it, a quotation
  mark, each character, a quotation mark (§1985:IV.4.2.2.2.1). The four division rows and the section header are the nodes of
  their grammar rules (`environmentDivision`, `dataDivision`, `sectionDefinition`).
- **Every point is earnable by a legal program** (`harness/reachable.py`). Two checks. `coverage.py --check` builds, from each
  format's tree alone, a text on which each point's event happens and runs the matcher on it: a point the matcher cannot credit is a
  catalog error. That text is a string of tokens and not COBOL (a tree that read two OCCURS clauses as a sequence passed it), so it is
  necessary and not enough. The sufficient check has the build: `coverage.py --record` and `--verify` take each point no test
  credits, write its witness text as a program (`reachable.render`, set in the shell its row's frame needs, `reachable.SHELLS`),
  parse it with the built `cobol` and credit it with the matcher; a point whose program does not parse, or parses and does not credit
  it, or whose frame has no shell, is a catalog error naming the point (exit 1). A point a test credits is earned by that test's
  program. `reachable.ARGUED` lists the rows, or single points (a key is a row id or a point id), that no portable program can earn, each with the rule
  that says so (a `§1985:` or `§2002:` locator). A point so argued stays owed until a refuter has ruled UPHELD on it and the ruling is stored in
  `argued-refutations/*.jsonl` (one record per point: `{row, point-id, verdict, citations, reason}`, as `implementor-only-refutations/` holds the
  rulings on implementor-only rows): `reachable.upheld` leaves the owed count only a point whose record is UPHELD and whose citations open with
  the rule `ARGUED` names for it, and it raises on a record that names a point `ARGUED` does not argue, a point its row lacks or a line that is no
  record. The status line prints the excluded points beside the owed ones (`points 0 owed (3 argued, upheld)`), so an argument alone never lowers
  the count and an upheld one is never silent. `reachable.UNSHOWN` lists the points a legal program earns that the measure cannot show yet
  (WiseOwl refuses the source, or the parse cannot tell the two readings apart), each with why: such a point stays owed, is no catalog error
  while its witness stays unshown, and is named for deletion once a witness shows it. An OVERTURNED ruling removes the row from `ARGUED` and the points are written: the named libraries of
  §3.1 made `COPY ... OF library-name` portable. `reachable.py --prove` runs the second check over the whole catalog to find the frames
  that need a shell.
- **The record** is `wiseowl/points/<test id>.json`, `{"85": {"points": "3-17,21", "text": …, "catalog": …, "reading": …}}`:
  the catalog's point numbers as ranges (a test credits hundreds of points; ids would weigh megabytes) and what they were
  measured from, each a digest: the test's text, the catalog, and the reading (the catalog's frames and the source of every
  harness module the measure is built from: `coverage.measure_sources` follows the module-level imports from `coverage.py`
  within the harness, so the row-to-frame mapping, the matcher, the formats, the text frames and the source reader
  `cobol_text.py` are all in it, and a harness helper added later is in it once imported; the lint in `cobol_source.py`,
  the transcription readers in `scripts/spec` that build the catalog (its digest is keyed beside this one) and the
  console helper decide no credit and are not, and a harness module shadowed on the import path is refused). One file per test, as `wiseowl/diagnostics/` is, holding its
  own inputs: two changes that record different tests write different files, and a test recorded under an older catalog
  or reading is stale by its own record however the two branches merged. `coverage.unmet` raises, never counts, when a
  test accepted at the edition has no record, changed since, or names another catalog or reading, naming every such test.
  `coverage.py --edition 85 --record` rewrites the records (about 30 s on a built tree); `suite_status.py` prints `points N owed`. `coverage.py --check`
 is `unmet` and needs no build, so it cannot see a compiler change (grammar, preprocessor, reserved words)
  that moves an unchanged test's credit. No digest of the compiler's source is recorded for it: the grammar and the diagnostic
  catalog are edited by most compiler changes, so such a digest would re-record on nearly every one and conflict whenever
  two of them merge. Instead `coverage.py --verify` re-parses every test with the built `cobol` and names each test
  whose credit differs from the record, writing nothing, and then proves each owed point a witness program (`reachable.prove`).
- **A test WiseOwl cannot parse credits no points**. The credit is WiseOwl's parse, so a test whose
  source WiseOwl refuses or crashes on has none to credit. `coverage.measure` raises on an accepted test that did not parse
  UNLESS WiseOwl's own failure record (§5) holds that test with a failure in translation (a bucket `refused-legal:`, `abend:` or
  `hang:`, `measurements.UNPARSED_BUCKETS`); then the test credits nothing, `--record` writes no points file for it, and
  `coverage.unmet` accepts its missing file. Any other unparsed test, and any unparsed test whose record says its failure is in
  the output or a must-reject the compiler accepted, still raises naming it. A test that parses has its points whatever its
  failure record says, so a fixed parser needs no edit here: the test is re-recorded and the failure file removed (§5).

### 3.5 Placing a test at each edition

A test's editions are checked against the inventory's bands (does the rule exist at V?) and the windows of constructs,
functions and reserved words (does the facility exist at V?). An edge is the edition where a band or window starts or
ends.

**Every edge records evidence that can prove it.** **Bands are a view of the rule lineage** (owner decision, kb/Work PB4991; DESIGN-spec-conformance-review.md §10.2): one rule list per edition and a change record between each adjacent pair, so a band is a KEPT chain's span and an 85 edge's evidence is the 1985 text (`iso-1985`, `cite.py --check`ed), as decision 10 states. A newest-edition rule is at 85 exactly when a KEPT record of 1985 carries into it (a bridged one through 2002 and 2014 as well; a CHANGED record proves no band); The band rule has one definition, `lineage.chain_bands`, and S5's band reader takes the positions below 2023 from it. Until the stored `85` token agrees with it the token stays stored, since it is the only 85 position the rules no KEPT chain reaches yet have, and the view measures the distance (`lineage.band_drift`, `inventory_view.py --band-drift`, DESIGN-spec-conformance-review.md §10.2); the lineage's fleet adjudication and the refutation of the upheld records close it, and the token then leaves the bands. The facilities' windows are held to the same lineage by the EDITION GATES audit (`edition_gates.py`): a window's edge rests on a rule its citation names that changes between the editions (NEW, CHANGED or REMOVED), and a citation proves it only when every rule it names changes. A 2014 edge rests on the 2014 text alone (`specs/ISO_COBOL_2014.md`, the class `iso-2014`): the rule in its clause and the text's own change lists, §2014:E.2 (29 items) and §2014:E.3 (39 items). A 2002 edge rests on the 2002 text (`specs/ISO_COBOL_2002.md`,
the class `iso-2002`) the same way: the rule in its clause, §2002:F.1 (40 items) and §2002:F.2 (149 items). Each edge carries `evidence: {class, source, locator}`, and the validator refuses a locator offered for
an edge its source does not speak about:

| Class (strongest first) | What it is | Edges it can prove |
|---|---|---|
| `iso-2023` | the 2023 text, `cite.py --check`ed | E.1-E.3 and FLAG-14's options: the 2023 side of 2014\|2023. No 85\|2002 edge |
| `iso-2014` | the 2014 text, `cite.py --check`ed (`§2014:`) | every 2014 edge: the 2014 side of 2014\|2023 and of 2002\|2014, from the rule in its clause, §2014:E.2, §2014:E.3 and FLAG-02's options (§2014:7.3.11.3 GR4) |
| `iso-2002` | the 2002 text, `cite.py --check`ed (`§2002:`) | every 2002 edge: the 2002 side of 2002\|2014 and of 85\|2002, from the rule in its clause, §2002:F.1, §2002:F.2 and FLAG-85's options (§2002:7.2.11.3 GR4) |
| `iso-1985` | the 1985 text with its amendments, `cite.py --check`ed (`§1985:`, `§1989:`) | the 85 side of 85\|2002 |
| `inferred` | a change list's silence; the compiler's record (`constructs/`, `IntrinsicCatalog`, `reserved-words.json`, a decided sibling row); NIST-85; a vendor document | any edge, marked, its source naming what it rests on |

For example, 2023 E.2 item 22 ("The prior standard had a note that
conflicted with a rule") proves only READ PREVIOUS's 2014|2023 change; its 2014 side is `iso-2014`, from the READ statement's rules
in the 2014 text (§2014:14.9.29.3).

**A test is written once and placed at every edition where it holds unchanged** (owner decision, kb/Work PB7194), through the
mechanisms above, never copied: its `accept` names the editions that accept it (`{from: <edition>}` for a facility an edition
adds); syntax a later edition adds is accepted from that edition and is a FLAGGED TWIN at the earlier ones (`flag: {kind: syntax,
at: [...]}` beside its control, §3.2: the diagnostic is the correct result there), and a facility a later edition removes is the
mirror, flagged from the edition that removes it; the same source whose EFFECT changes between editions is one test with a
per-edition expected output (`<file>.<edition>.out`, §3.3), the `variants` entry below where the source itself differs. Every
difference is cited from each edition's own text (`cite.py --edition`), so no edition's expectation rests on another's. A feature
identical across editions has one test, never one per edition. A WiseOwl failure is judged against the expectation at THAT
edition (§5): a flagged twin fails only when WiseOwl accepts the source at an edition that must diagnose it.

**A 2002 row is credited by the 1985 test of the rule it continues.** The rows term of an edition whose rules are unlinked reads
the lineage (`lineage.continued_by`): a 2002 row continues the 1985 rules whose chained (KEPT) record carries into the same
rule of the next linked edition that the 2002 row's own chained record names (the records bridge over 2002). A test of such a
1985 rule that accepts at 2002 names the row too (`obligations.classify` `continues`), unless the 85|2002 register records a
variant of that rule (`obligations.continuation`): the register is what says the rule is not the same at 2002. A 2002 row's upheld SAME read (`tests/version-matrix/lineage-reads-2002/`, kb/Work PB7218) pairs it with 1985 rules too: the chained rules whose record reaches a rule the read points at and the counterpart the reader names (`lineage.read_continued_by`). One function computes what an edge credits, `lineage.edge_credit`, and the generator holds its result for every edge (`Inputs.edge_credits`): it gives a row its witness (`obligations.continuation`) and puts the paired 1985 rule's band at 2002 (`Inputs.band`), so placement and the rows term never read it twice. A 2002 row
with no chained record continues nothing; its witness is a 2002 test. A test is placed at 2002 (`placement.py --place`:
`accept` becomes `[85, 2002]`, spelled by `inventory_schema.spell_placement`) only as the class `unchanged` and only when every rule the test names has 2002 in its band (a 1985 rule whose change record is not chained KEPT has none, and the generator refuses the test at 2002; `--place` holds such a test back and prints how many); the harness
run at 2002 then judges it, and a test the 2002 text refuses (a removed clause its program uses, a restriction the 2002
rules add) is withdrawn from the placement, never recorded as a compiler failure.

**A rule of an older held edition is witnessed in its own text's clause**. The 1985 rules are a
catalog of their own (DESIGN-spec-conformance-review.md §10.2), so a test of one names its catalog id in `rules`: its
band is 1985 and, where its change record is chained (KEPT), every edition that record bridges (the generator's `Inputs.band`
reads `lineage.spanned`, the band rule of DESIGN-spec-conformance-review.md section 10.2: 85 and 2002 and 2014), and it is filed in the folder of the clause that holds its rule
block, qualified by the year, `cases/<clause>@1985-<Name>/` (`VI.6.18@1985-INSPECT-STATEMENT`), so the 1985 numbering
is never read as 2023's. An older rule speaks for its own band only: a test whose requirement several editions print in the same words
is one program that names each edition's rule (`rules: [2002-SR-14.8.35.2-19, 2014-SR-14.9.35.2-19]`, `accept: [2002, 2014]`). Every
edition it is judged at has one of its rules, and every rule has one of its editions (`Inputs.absent_at`): an edition at which the program is judged, or one whose text refuses it (its `wiseowl/diagnostics/` entry), where the refusal is
what witnesses that edition's rule. A 2023 rule may be absent at an edition only where that edition's own rule is named beside it. The completeness report counts the newest edition's rows; an older edition's rules and GAP are
its own view's (`inventory_view.py --summary`). The 1985 audit's checked drafts are placed by one script,
`scripts/spec/place_witnesses.py`, from the confirmation pass's records: each judged again on the build through the
harness, an output draft an accepted test at 85 and a refused draft a WiseOwl refusal recording the code the compiler
reports at the draft's violating line (its control has no expected output of its own, so the flagged form of §3.2 waits
for the clause pass), each `portable: unverified` until that pass clears it. A draft's library texts (its `files`) are
placed beside its test and declared in its header (`files`, §3.1), the same texts the harness staged when it judged the
draft; a clause folder holds one file of a name, so a draft needing a name another test of the folder holds with other
text refuses the placement until the draft is given its own text-name, and a draft whose text lies in a library folder
is placed as a WiseOwl test of the same clause folder under `wiseowl/cases/` (only a WiseOwl test names a library folder
in `files`; a portable test declares its named libraries in `libraries`, §3.1, which the placement script does not write). A draft whose expected outcome rests on
an implementor's determination (a native ordinal, where margin R stands) carries it (`determination`), and the placed
test's comment names it, so the header never says the rule alone requires that outcome (kb/Work PB5453). Its witness is recorded on the rule's store
row as a witness-only `test-ref` where the rule's verdict is its own (CHANGED or REMOVED); a KEPT rule's test is its
chain's and stays unrecorded there, and a rule with no change record yet is placed and listed as unclassified, its
witness recorded once a change record classifies it. A rule is placed once, whichever pass's records place it: a run
that would write a different case for a rule the suite already holds is refused, naming the source of the placed test
and the records file that places it again, unless `--replace` removes the old case's files first or `--beside` places
the new one beside it as `<id>-<n>`. A witness of another arm of a rule, or of the arm the held case does not reach, goes
beside: the held case is still a test of what it shows (often the accepted control of a refusal), and a cleared test
replaced leaves the suite until the new case clears.

**A placement carries the weakest evidence it rests on** (decisions 5, 10). The generator derives, per test and
edition, the weakest class among the edges the placement relies on (its rules' bands and its facilities' windows) and
writes it into the manifest, the results and the report, which lists every placement weaker than `iso-2023` apart, at
85 grouped by source. No edge is withheld: decision 14's four 2014 edges are placed from the 2014 text.

**The evidence lives on the facility's window.** A row's `facility` is `construct:<id>` (`constructs/`),
`function:<NAME>` (`intrinsic-introductions.json`) or `word:<WORD>` (`reserved-words.json`), resolved by one script,
`scripts/spec/facility.py`. No window is copied, and each window's edges carry their evidence once, so moving a
window re-dates every row it bounds, the 7 ENTRY-CONVENTION rows a hand list misses included.
The rule is `band ⊆ window`, not equality: 80 clause-15 rows start later than their function
(`review-feasibility/fn_band_vs_window.py`). A row that starts later than its facility, or has none, records its own
edge, the only edge that lives on a row. 1,873 rows need a facility, 381 of them clause-15 rows
(`review-feasibility/facility_size.py`).

**As built (S10).** `scripts/spec/facility.py` is the one resolver: `Registry.window(facility)` reads the three
registers (`constructs/`, `intrinsic-introductions.json`, `reserved-words.json`) and answers the SET of editions the facility
exists at (a reserved word can be released and reserved again), with the year it was introduced. `facility` is a row field of
the 2023 store (schema `row-fields`, `optional`: every kind may carry one, the pattern is the three forms, and the name must
resolve), held to its window by `facility.problems` (the ROW FIELDS audit, `row_fields.py --check`).
The seed (`facility_seed.Seeder`, written to the store through `row_fields.py --batch`) answers in order: the reviewers' decision
(`tests/version-matrix/facility-decisions.json`, keyed by rule id or clause, each with its `why`, `none` for a rule that names no
facility), the function of a clause 15 rule's subject, the one construct whose name is the rule's subject (`ALIGNED clause`). A
proposal whose window lacks an edition of the row's band is not stored: it is a finding (`facility_seed.py --review`), RED when a
decision or the function step gave it, listed when only a construct's name did. `placement.py` (harness) derives a test's
facilities from its rules and its declared `constructs` and refuses an accepted edition outside any window; `generate.py`
reads windows through it, so `constructs/` has one reader. Measured when it was built: 1,114 rows name a facility (597 a
construct, 517 a function; 152 distinct; 939 of them start after 85), 61 start later than their facility's window (each
records its own edge, S11); 1,362 of the 2,301 rows that start after 85 name none yet (132 DOC, 688 GR, 493 SR, 44 FMT, 4 AR,
1 RV): no register holds a facility for them (the screen section, object orientation's rules, the SET and READ formats, the
A.1 items), and each is either a construct row S13 adds or a row that records its own edge (S11), so a row that owes one is
counted, not refused. 17 rows are findings (stored band 85, construct from 2002: SR/GR-13.18.57 TYPE, GR-7.3.17.4-3,
GR-8.4.3.4.4-2, GR-13.18.29.4-3, FMT-13.18.57.2, FMT-14.9.33.2) and 3 are `none` decisions (FMT-8.4.3.11.2, FMT-8.8.4.8.2,
GR-11.9.10.4-3): the band or the window is wrong, and the stored 85 token the lineage has not yet reached is the cause
(the lineage's band drift).

**Default evidence is derived from the change items.** Each of the 2002 text's 189 Annex F items (§2002:F.1, §2002:F.2) and the
2014 text's E.2 and E.3 items (§2014:E.2, §2014:E.3) is mapped once, with a refuter, to the facilities and rows it touches. A script then classes the rows:
an 85 start no 2002 item touches is `inferred` from the text's silence; an 85 start an F.2 item names as new is refused
for adjudication; one an F.1 item names is an 85|2002 variant; a 2002 start whose facility an F.2 item names is
`iso-2002`, one no item names is refused for adjudication; a 2014 start is `iso-2014` when an item of §2014:E.2 or §2014:E.3 or the rule's own clause names its facility, and is refused for adjudication otherwise.

**A rule whose content changed says so.** A band models existence only. A row whose content changed (SEARCH's
identifier-1 subscripted by an enclosing table from 2023; READ PREVIOUS after OPEN) carries `variants`: the
editions on each side, each with evidence. A test of it accepted on both sides needs a per-edition expected section
or a flag on one side. The seeds are every change list the held texts print:
- 85|2002: §2002:F.1, 40 "Substantive changes potentially affecting existing programs";
  the §2002:F.2 items that change a rule (item 18, COBOL words from 30 to 31 characters); FLAG-85's 10 options
  (§2002:7.2.11.3 GR4);
- 2002|2014: the 2014 text's E.2 (29 items, §2014:E.2) and E.3 (39 items), FLAG-02's 5 options (§2014:7.3.11.3 GR4), and the Table 7 rows the
  85|2002 register leaves to a later edge;
- 2014|2023: 2023 E.2's 37 VCR rows and FLAG-14's 12 options;
- `docs/VERSION_CHANGE_REFERENCE.md` Table 7's pre-2023 rows, re-cited.

An 85 test placed by a 2023-worded row whose 85 content differs would encode 2023 semantics, so S12 blocks the 85
clause passes.

**The 85|2002 variants, as built (S12).** `variants` is not a field of an inventory row (a row field is one string held by the
newest edition's row), so an edge's variants are one register, `tests/version-matrix/variants/<older>-<newer>.json`, whose
vocabulary the `variants` block of `inventory-schema.json` owns and `scripts/spec/variants.py` reads (`audit_variants.py --check` audits it).
The register has one ITEM for each entry of every change list the held 2002 text prints (F.1's 40 items, F.2's items, the
FLAG-85 options) and of Table 7's rows, each a variant or a not-variant with its class. A variant names the 1985 rule ids it
changes, the 2002 ids it has, and a checked quotation of each edition (a printed format, which has no sentence, is cited with
a null quotation and names the format row). Its `change` says what a test across the edge needs: `alters` (the same legal
source has another effect) a per-edition expected output `<id>.2002.out`; `restricts` (2002 refuses, or leaves undefined,
what 1985 made legal) a flagged twin, accepted at 85 and flagged at 2002; `relaxes` (2002 accepts what 1985 refused) only adds
legality, so a test accepted at 85 obeys the lifted restriction and stands at 2002 unchanged, and it reaches only a test 85
refuses, the test of the newly legal form, accepted at 2002 and flagged at 85. One independent refuter attacks the whole register once; its verdicts are
`<older>-<newer>-refutations.jsonl` beside it, one record per item.
`placement.py` classes every test accepted at 85 across the edge from what its PROGRAM writes and observes, never from the rules it
cites: `not-placed`, `flagged-twin`, `per-edition-out`, `unresolved` (a
candidate no judgment has decided) and `unchanged`; a test the older edition refuses (a flag at 85) is `relaxation` when its violation is a
form 2002 makes legal. Each variant item says what reaches it in a program, in `<older>-<newer>-reach.json` (`reach.py`): `points`, the
format points a test credits (`coverage.py`); `tokens`, patterns over the program's words after its REPLACE statements act, with COPY text
expanded (`Case.stream`); `written`, patterns over the same words before them (`Case.written`, where the REPLACE statement is still a word);
`reserved`, the words 2002 reserves that 1985 does not; `judged`, a question a reading of the program answers, each answer one record of
`<older>-<newer>-judgments.json` with its reason, attacked once by a refuter (`<older>-<newer>-judgment-refutations.jsonl`). A judgment gets its record in the round that writes it:
`audit_variants.py --owed` lists what has none, a `cobol-refuter` agent that did not judge it attacks the list, and
`audit_variants.py --record FILE --edge E` adds its records.
Every candidate a trigger finds is judged: no rule narrows a trigger, because a program that cites a neighbouring rule can still write the
changed form; an item with `judged` and no trigger has as candidates the tests whose rules name it. A token is matched a whole word at a time
and a literal is one word (`<A:n:text>`), so a token that reads into one closes it (`<A:3:[^>]*>`); `audit_variants.py` refuses a token no
program of the suite matches. `generate.py` refuses a test classed `unchanged` whose own twin (`<id>_2002`, `<id>-2002`, the id without
its `-85`) is flagged at 2002 or expects another output, a variant its class missed. A `relaxes` item is reached by no test 1985 accepts and has no entry. The class is
the strongest expression of the items reached (`not-placed`, `flagged-twin`, `per-edition-out`). `audit_variants.py --check` holds every
other variant to an entry, every point id to the catalog and every judgment to one refuter record; `doc_audits.py --check` runs it. `generate.py` refuses a test
accepted at both 85 and 2002 across a variant that is not a flagged twin or does not hold its 2002 output, across a removal, or across a
candidate no judgment decides. The tests that
already stood across a variant when the register arrived are listed in `conformance-suite/harness/variant-baseline.json`;
`generate.py` refuses a test across a variant that is not on it, and one on it that stands across no variant. `python conformance-suite/harness/placement.py --report` prints the counts by class and by clause
family and `--list <file>` writes every test with its hits.

**A 2014 row is credited by the test of the rule it continues, through one edge after another** (kb/Work PB9150). The 2002 and
2014 texts print most rules in the same words, so the edge 2002|2014 has a third way to pair rules beside the chain and the read:
`scripts/spec/lineage_edge.py` computes its pairs and keeps them in `docs/rearchitecture/spec-lineage-edge-2002-2014.json`.
- *A pair* is a 2014 rule and the one 2002 rule of its kind and construct whose words are the same once clause numbers are set
  aside.
- *The same words are not enough.* The lineage screen's mechanisms (DESIGN-spec-conformance-review.md §10.5), with the edge's own
  trigger table, look at what the words refer to: a cited clause, rule or table whose words differ (a range, "9.1.12.1 through 9.1.12.9",
  cites every clause between its ends), a defined term whose definition differs or whose meaning moved, an alphanumeric operand (2002
  lets an alphabetic item stand for one and 2014 does not), an operand or a format of the general format, an exception condition's table
  row, standard arithmetic, a deferral to "the rules for", and a rule a variant of the register names.
- *A set the rule does not list is compared where it is listed* (`named-set`). A rule names a set by what holds it, "the clauses in the
  OPTIONS paragraph", and says nothing of its members, so its words stay the same when the set grows. The clauses, phrases and options of
  a construct, the rule's own included, are compared in its general format; what a construct settles as a whole (its rules, its formats by
  number, its operands, "a SET statement shall be valid") in the words of its clause; and a set known by a general name (the reserved
  words, the names of the intrinsic functions, the statements) in the clause the trigger table gives for it. A container no text titles is
  asked about.
- *A pair no trigger flags continues.* A flagged pair, and a 2014 rule with no pair, is OWED a read, as every rule of 85|2002 is: a
  case of `tests/version-matrix/lineage-reads-2014/` that names the 2002 rule in `counterpart-2002`. A SAME the refuter upheld
  continues the rule. `lineage_edge.py --side-by-side` writes the owed reads with both texts beside each other.
- *A variant ends the credit.* An older rule a variant of the edge's register names is continued by nothing.
- *The edges compose* (`lineage.continued_through`): a 2014 rule that continues a 2002 rule continues the 1985 rule that one
  continues. A read of 85|2002 alone says nothing of 2014, so it puts no 1985 rule at 2014.
- *Only a pass at the edition credits.* `obligations.classify` counts a test of a continued rule when the test accepts the edition
  AND is cleared there (`Case.cleared_at`: in the suite, with no recorded WiseOwl failure at that edition). The pair says that the
  test may be placed; the run at 2014 decides whether it stays. A test with no failure record counts as cleared before it has run, so
  `obligations.py --edition 2014 --results DIR` takes the results of `run.py` and fails while a row rests on no test they pass.
The committed pairs name the digest of everything they were computed from, and the generator refuses them when a text, a catalog,
the trigger table or the register has another content; `lineage_edge.py --check`, which `doc_audits.py --check` runs, recomputes them.

**The 2002|2014 register, as built.** It has the form of the 85|2002 register. The edge's entry in `inventory-schema.json` names its
seed lists, its flag directive and the edge whose `later-edge` Table 7 rows it judges (`vcr-from`). It records no `reach` and no judgments
(kb/Work PB9151): `placement.py --edge '2002|2014'` classes a test by the rules it names alone (`standing_by_rule`), so a test it places
may still write another rule's changed form. Such a test fails its run at 2014 and is withdrawn from the placement, as at 2002.
`--tests FILE` places the listed tests and no other.

**Rules judged one by one (`RULE-` items).** A 1985 rule a change list does not name has its own item, `R:<rule id>`, whose one source
is `RULE-<rule id>`; the register holds one for every rule a test accepted at 85 cites whose change record is CHANGED, REMOVED or
absent, so no rule is left unjudged. The item is a not-variant of class `same-rule` (the two texts require the same, only the
wording or the structure differs; or another class of the schema) that names the rule it clears (`Register.cleared`), or a variant
of its change: `alters`, `restricts`, `relaxes`, or `removed` (the 2002 text does not describe the facility and requires no
diagnostic of its use: expression `not-placed`, the test is accepted at 85 only; a 2002 text that requires the use diagnosed is a
`restricts`). A 2023 rule a 1985 test cites that no 1985 rule carries into (`rows-latest`) is judged the same way against the 1985
and 2002 texts it is read with. Each item quotes its 1985 rule and the 2002 text it was compared with (cite.py-checked) and passed
the independent refuter's one attack on the whole register.

**The rules of facilities 2023 removed become rows** (§10), catalogued from a held text that prints them, with digest
and line locators:
- **Ids that cannot collide**: `<kind>-<clause>-<n>@<edition>`, numbered in the latest held text that prints the rule,
  filed in `cases/<clause>@<edition>-<Name>/`, so CD 1.3's JSON PARSE (`GR-14.9.25.4-1@2027`) is never 2023's MOVE. An
  `@2023` id or an unresolved locator is refused.
- **The Communication facility**, from §2002:A (7 general formats, 33 syntax rule rows and
  88 general rule rows of the 2002 catalog), band 85 to 2002, removed by §2014:E.2 item 19; at
  2002 "it is an obsolete element" and optional (§2002:A p2). WiseOwl implements it at 85 and 2002 (decision
  12).
- **Debugging lines, WITH DEBUGGING MODE and PADDING CHARACTER**, from the 2002 text, band 85 to 2002 (obsolete in 2002:
  §2002:6.2.7, §2002:12.2.4.3 GR4, §2002:12.3.4.10; removed by §2014:E.2 item 19).
- **FLAG-85 and FLAG-NATIVE-ARITHMETIC**, from the 2014 text (§2014:7.3.12, §2014:7.3.13; rows of the 2014 catalog, `2014-GR-7.3.12.3-1`), band 2002 to 2014, removed by 2023
  E.2 item 21 as "classified as obsolete in the previous COBOL standard"; the other whole rules 2023 removed likewise.
  An alternative 2023 removed from a format it keeps is a point of the older figure (§3.4).
- **A facility no held text describes** (Segmentation, USE FOR DEBUGGING, and the other elements of §2002:F.1 item 1,
  such as ALTER and ENTER) has no rule to catalogue: its obligations are NIST-85's units (§6.3), and its test names
  `construct:<id>`, allowed only for a construct marked `ruleText: none`.

**The edition schema** (S5, built): ids, rule ids and folders keep their 2023 numbers, a rule 2023 lacks taking a
qualified id; a row adds a per-edition clause locator where its number differs; a band is a start and an optional end;
`accept`, a flagged line's `at` and the WiseOwl layer take `{from: <edition>}`. Each is one definition:
- **The band** (`inventory-schema.json` `editions.band`, `Schema.editions_error`): a run of editions with no gap that starts where the rule was introduced and ends
  at the newest edition, or, for a rule the newest text lacks, at the edition its id is qualified with.
- **The qualified id** (`editions.qualifier`): `<kind>-<clause>-<n>@<edition>` with the edition one of 2002 or 2014, the
  held older texts that print a rule 2023 lacks (`Schema.rule_id_error`, asked by the validator of the band and by
  the generator for every id a test names). An `@2023` id is the unqualified id spelled twice and an `@85` id is a 1985
  catalog rule's own `1985-` id spelled wrongly, so both are refused. Its test sits in `cases/<clause>@<edition>-<Name>/`,
  like a 1985 rule's (`Inputs.folder_year`).
- **The per-edition clause** (the row field `clause-at`, optional, every kind): `<edition>=<clause>` entries joined by `;`
  where the clause number at an older edition differs from the row's `section` (`85=VI.6.18;2002=14.9.3`). Each edition is
  in the row's band and not the newest, in ascending order, and each clause differs from the section
  (`Schema.clause_at_error`, asked by the view as every row field is).
- **The open-ended placement** (`Schema.expand_editions`, the one reader; `inventory_schema.spell_placement`, the one
  writer): `{from: <edition>}` is that edition and every later one, so an edition added later inherits what it places.
  A test header's `accept` and a flagged line's `at` take it, and so do a WiseOwl diagnosis's `refuse-at` and `warn-at`
  (`{"from": "2014"}`, read into the editions it names when `generate.py` loads `wiseowl/diagnostics/`, so no later reader
  sees the map). The generator refuses an `accept` or flag `at` list that is a run through the newest edition: it is
  written `{from: <edition>}`.
S7 respells the 3,370 diagnoses once, after S5b has moved them unchanged.

**2027 enters from its text, not from the tests' reds**, since a 2027 change WiseOwl has not implemented leaves the old
section passing. CD 1.3 renumbers 167 of 588 clauses (`review-feasibility/cd13_new.py`). Once the text is transcribed,
each 2023 row is matched to its 2027 rule: a changed `rule-digest` is a `variants` candidate, a new rule an `@2027`
row, an unmatched one a band ending at 2023 (S20).

### 3.6 Source format before 2002, and the converter (kb/Work PB5754)

**What a free-form case may be before 2002.** Free form is a 2002 feature (§2023:6.4; `generate.FIRST_FREE_FORM`, and
`generate.format_defined_at` is the one statement of the fact). A free-form test of `cases/` is refused where it is
ACCEPTED or FLAGGED before 2002 (`check_editions`, §4). A free-form REFUSAL test may still be refused at 85 (its
`wiseowl/diagnostics/` `refuse-at`), and a free-form test of `wiseowl/cases/` may run at 85: both exercise WiseOwl's
`--source-format free` extension (docs/CONFORMANCE.md DOC-A.1-158) and the edition gates, and main keeps about 1,250
such refusal tests as regression tests. What none of them is, is a WITNESS of a row of an edition before 2002: a case
witnesses a row at an edition only when its text is in a reference format that edition defines (kb/Work PB5754;
`lineage_reads.format_problem`, which the inventory's audit, its writer and its planner ask: DESIGN-spec-conformance-
review.md section 10.6). So a free-form case a 1985 row needs as its witness is converted to fixed form, and a
free-form test no 1985 row names is left as it is. A test whose subject is free form itself or the `--source-format`
option stays free form and witnesses no 1985 row.

**A witness cites its row.** The inventory's `test-ref` and a case's `rules` are two statements of one
fact, and `generate.py` refuses them differing (`_check_store_witnesses`): a case a row names as its own witness holds the
row in `rules`, or, for an older edition's row KEPT into a later rule (`next.to`), that rule, because a case accepted at
2002 or later cannot cite a 1985 row (`check_cases`: the older row's band is its own edition). A case that no cite of the
row can hold, because it is accepted at an edition outside the band of every candidate (an introduction gate, or a rule
whose row is not yet widened down to the case's edition), is exempt. A witness that does not state the row it is listed
under is retired from the row (`record_verdicts.py` `retire-witnesses`), never left to be read as one.

**The converter.** `python conformance-suite/harness/reformat.py [--dry-run] <case.cob>...` (S8's tool, §13) rewrites a
free-form case and each library text it declares and copies, IN PLACE, in the 1985 layout (§1985:IV.7): division,
section and paragraph headers, paragraph-names, FD/SD/CD/RD, level-numbers 01 and 77, DECLARATIVES and end markers in
area A (columns 8-11); every sentence, entry and continued line in area B (column 12 on); any other data description
entry where it was, right of margin A; a comment line `      *> text` (the asterisk in column 7), an inline floating
comment moved to a comment line of its own before its line; a free-form mark `*> <<` becomes `<<` in the sequence
number area (§3.2); margin R at column 72 (cobol_text.FIXED_TEXT_END), a longer line re-wrapped between separators.
The header's `source-format:` becomes `fixed` and its lines move to column 7; nothing else in it changes; line endings
stay LF. It decides each line from the harness's own reader (`cobol_text`: the tokens, `floating_comment`), never a
second tokenizer, and a refusal test's expected position (`(line,col)`, `at line N`) moves with its text. It does not
guess: a `>>` directive, a tab, a literal that would need the continuation rule, a line whose kind it cannot decide (a
one-word sentence whose word is reserved at only some of the editions the free-form text is written for), a
comment-entry, a line no separator lets end by column 72, a shared or twice-placed library text and a marked line whose
comment holds more than its mark are each a refusal naming the file and line, and the converted text must have the
original's tokens in the same order (comments aside) or it is refused and nothing is written. The tests prove each
conversion: the case runs at every edition it is placed at with its expectation unchanged. A fixed-form text the
compiler handles differently from its free-form original is a compiler defect, filed with the pair as its repro.

## 4. The tree, the generator and where it lives

```
conformance-suite/
  LICENSE, README.md            the suite's license (kb/Work PB3159); how to run it, ISO's acknowledgment (§7)
  cases/<clause>/<file>.cob     case files, by ISO clause (cases/14.9.8-COMPUTE/), beside their tests' declared files (§3)
  cases/<clause>/<file>[.<ed>][.<item>=<v>].out  expected sections; a narrower file holds only those that differ
  cases/<clause>/<file>.flagged.jsonl         flagged tests derived from the file's controls (§3.2)
  cases/<clause>@<edition>-<Name>/            case files of rules 2023 does not hold (§3.5)
  cases/_unassigned/            one-test case files not yet given a rule; in no suite
  intake/<source>/              supplementary programs with provenance only (§6.2); no harness reader
  suites/                       build output, git-ignored: per edition the solo programs and manifest, and per profile
                                <edition>/<compiler>/ its grouped programs; suites/wiseowl/; completeness.json
  profiles/<compiler>.json      per edition: claims with evidence, A.1 values, DISPLAY conversion, extra reserved words
  adapters/<compiler>.json      compile, run, flag and conformance commands, the driver as entry, edition map (§5)
  baselines/<compiler>/<edition>/<test id>.json     the compiler's recorded verdict of one test at one edition (§5)
  measurements/<compiler>/<edition>/<test id>.json  the compiler's verdict of one test an edition's catalog rows name, and a
                                failure's bucket, cause and GnuCOBOL records, for every version measured (§5)
  readings/<rule-digest>.json   what readers found the cleared tests to show of one rule text (§6.1.1)
  measurements/<compiler>/record.json  the version line of the compiler measured, the editions whose record is complete, and
                                per version and edition the most failures with no cause or no link (§5)
  harness/                      the generator, its sibling modules, the runner
  wiseowl/diagnostics/<file>.jsonl  WiseOwl's diagnoses, one line per test (§3.2)
  wiseowl/points/<test id>.json points WiseOwl's parse credits, per test and accepted edition, as catalog point numbers, with
                                what they were measured from: the test's text, the catalog, the reading of the parse (§3.4); generated
  wiseowl/options/<file>.json   WiseOwl compile options keyed by test id (and build step); such a test runs solo
  wiseowl/status-reads/<edition>/<test id>.json  whether a portable test goes on past a critical I-O status (§3.3); recorded
  wiseowl/cases/<clause>/       WiseOwl-only case files: documented non-support, no normative rule, not portable
scripts/spec/data/format-points-1985.json   every 1985 FMT row's formats and points (§3.4; the other editions' catalogs are S14's)
scripts/spec/facility.py               the one facility resolver (§3.5)
scripts/spec/facility_seed.py          the proposal of a row's facility, and its review (§3.5)
tests/version-matrix/facility-decisions.json   the reviewers' facility decisions, by rule id or clause, each with its why (§3.5)
tests/nist/crosswalk/<program>.json    each NIST-85 program's units and dispositions (§6.3)
```

- **In this repository**, so a compiler fix and its test land together; the folder's LICENSE lets it be licensed apart.
- **Filed by clause**, because edition is metadata: an inherited rule's test is written once.
- **WiseOwl's facts follow the case file** (17j). A single registry of refusals would let the merge queue admit
  one refusal-adding pull request at a time; a WiseOwl file per case file is shared only
  by branches editing that case file. No merge driver is needed: git's line merge conflicts only when two branches
  edit neighbouring lines of one case file, its `.out` or its `.jsonl`, which every branch adding a test to the clause
  shares. Of 778 landings measured at main 04b40a165, 200
  touched a clause folder, and 9 times two consecutive ones touched one folder within an hour
  (`check17/merge_contention.py`).
- **ONE FILE PER TEST.** Every record a change writes for the tests it adds holds each test's entry in a file of its own,
  `<test id>.json`, one line of JSON: the refusals and options (`wiseowl/diagnostics/`, `wiseowl/options/`), the points
  (`wiseowl/points/`), and, under a directory per edition, the baselines, the measurements and the status reads. Two
  branches that record neighbouring tests add two files, which plain git merges, locally and in the merge queue; only two
  branches that change one test's entry at one edition conflict, on that file alone, which is a real conflict. The rule
  that names a file, its one reader and its one writer are `config.py`'s (`sidecar_name`, `load_sidecars`,
  `write_sidecars`, and `load_editions` and `write_editions` for a record per edition); the writer rewrites a file only
  when its entry changes. What is not a test's entry is derived or kept apart: each status read names the reading that
  made it (a merge cannot mix two readings unseen), and the measurement's version line, its complete editions and its
  falling counts (§5) are `measurements/<compiler>/record.json`, which is rewritten only when one of them changes. A summary every slice rewrites
  (a count, a digest of the whole) is no part of a record. Each record's
  directory is one object per file, and no JSON file under `conformance-suite/` but the generated suites holds the
  entries of two tests, with one exception: a reading (§6.1.1) is filed by the text it is of, each test's pair on a line of its own. A branch that still writes a record's single file meets its directory at its merge of main; §8
  states what it does.
- **The generator and its siblings.** `harness/generate.py` (with `harness/cobol_source.py` for facts read from program
  text, on the lines and tokens of `harness/cobol_text.py`) is the ONE reader of blocks and `.flagged.jsonl` lines, the one writer of manifests and the one place
  refusals are raised. At 1,936 lines it is already large, so revision 3's derivations go to sibling modules that take
  the parsed tests and return facts or refusals, each with a `--self-test` and one owning slice: `casefile.py` (S5b),
  `derive.py` (S6), `completeness.py` (landed at S9, §4.1), `obligations.py` (landed at Stage 0, cut to the held editions' catalogs: §6.1),
  `measurements.py` (§5) and `suite_status.py` (§8; both landed at Stage 0), `placement.py` (landed at S10, §3.5; S11 and S12 extend it), `formats.py`, `points.py` and
  `coverage.py` (the format-point catalog and its credit, S14 and S15; landed at Stage 0 for the 1985 catalog, §3.4),
  `crosswalk.py` (landed at Stage 0 as the mechanical map, §6.3; S17 adjudicates its residue), and two tools, `reformat.py` (S8) and `group.py` (S5b's one-time migration).
  A sibling's cases are a case file under `harness/selftests/` (scripts/selftest_layout.py); `generate.py --self-test`
  runs its own cases and then every case file, and the Unit assembly's `HarnessSelfTestDriftTests` runs it, so CI and
  build-local hold every sibling to its cases (kb/Work PB7497).
- **A program is read once.** What the text of one test states (its words, its word stream, its marked lines with the archaic and obsolete elements they hold, the lint's
  refusals) is `harness/program_reading.py`'s `read`, a function of one value, `Program`, and of the readers' code: it opens no
  file and reads no inventory. `Store` keeps each reading in one file of the user's cache directory, under the digest of that value
  and of the readers' source, so an unchanged test costs a lookup in every worktree and test process of the host, and a changed test,
  library text, header fact or reader has another key: nothing is invalidated, and no stale reading can be found. The generator reads
  the repository's own suite through the store and a planted tree without it; an unusable store is reported and costs time only.
  A fact that is not of the text alone (the inventory, the registries, a relation between tests) is `generate.py`'s and is computed
  on every run. A variant's token trigger states the words its matches begin with (`reach.first_words`), so a program is searched
  only for the triggers whose first word it writes.
- **The refusals.** Every "refuses" in §3 and §6.3 is a generator refusal. Besides them it refuses: a syntax flag on a
  row neither FMT- nor identified-as a syntax rule; a conformance flag outside 14.8.2, 14.8.3 and 9.3.8.2.3; a test
  accepted and flagged at one edition whose kind does not allow it; an `id` shared or equal to a file's name; a file of
  more than 25 tests, or of none; a folder not named `<clause>-<Name>` or `<clause>@<edition>-<Name>`; a test filed
  under a clause none of its rules belongs to, or with no rules outside `_unassigned/`; editions outside a band or
  window; a rule whose band begins after every construct its test is written in, unless the row's `notes` name
  it; a flagged line whose control is unaccepted at its editions, an obsolete or archaic flagged line at an edition where
  its control holds another element of that kind, and a mark no line names; free form ACCEPTED or FLAGGED at 85 in
  `cases/` (a free-form REFUSAL test may refuse there, §3.6); a test the inventory names as a row's witness whose `rules`
  do not cite the row (§3.6); a STOP
  statement in a test that is not marked `main` and enters a grouped program; a test not marked `main` holding no program
  definition that is not a prototype (none today, `rev3e/noprog.py`); a test with no `accept`, no flagged line and no
  WiseOwl diagnosis; an accepted test that displays nothing; a literal beginning `*TEST `; an undeclared COPY (a COPY
  in an 85 comment-entry is part of the comment-entry, §1985:XII.2.3 SR10, and is none) or file,
  an output section naming no test of the file or equal to the section it narrows, an unknown field, a block in the
  other form; an optional or processor-dependent element the program uses and `requires` does not state (`requires.omitted`),
  a `requires` name that is no annex name or optional construct row, or one that applies at no edition of the test; a lint violation in a suite test or a
  driver; a `wiseowl/` line naming no test of its file, a code `DiagnosticCatalog` lacks, an accepted edition recorded
  without a warning severity, or a points entry naming an unknown point or edition; a file under the removed
  `tests/conformance/`.
- **The manifests.** `suites/<edition>/manifest.json` lists every cleared test with its solo program, its expectation
  (sections per A.1 value, or the flag kind, legs, site lines and control), its placement class, `words` and `clause`
  (§5), and per case file its tests in run order. `generate.py --profile <file>` writes `suites/<edition>/<compiler>/`,
  that profile's grouped programs (§3). A release archive carries those of the shipped profiles, WiseOwl's and
  GnuCOBOL's, with the case files and the generator, so another compiler's profile gets its own; with none, a runner
  runs every test solo. `suites/wiseowl/manifest.json` holds every test of both trees at each edition it names, grouped
  by WiseOwl's profile, with the WiseOwl diagnoses, options and `build` steps; only the in-process runner reads it.

### 4.1 The completeness report

For each edition, each row in band is counted once, under the first witness kind that holds: documented non-support,
suite test, determination (a DOC row `docs/CONFORMANCE.md` carries: §7 for a 2023 Annex A.1 item, §2 for an A.3 item,
§5 for an A.4 module, §10 to §14 for an item of an older edition's annex), derivation, WiseOwl-only, none. The old count
read "none 0" at 85, so the report adds these axes.

**An edition whose own text is held** (1985 and 2002 today: `inputs.older`) is counted on that edition's catalog, never on
the newest edition's rows banded at it (revision 4): `harness/obligations.py` counts each row once under the
first witness kind that holds, non-support, suite (a cleared test that accepts the edition names it), determination,
derivation, implementor-only (every effect a program can show of the row is the implementor's choice: ruled so in
`implementor-only.json`, §6.1, beside a test of either tree, accepted or refused at the edition, that witnesses WiseOwl's choice), accepted-uncleared
(only `cases/` tests not yet cleared), wiseowl-tree-only (only `wiseowl/` tests, a tree that joins no suite, so authoring), refusal-only (only a test WiseOwl refuses or the suite flags),
other-edition-only, then, for a row no header names, header-omits (its inventory `test-ref` names a test that accepts the
edition ALONE and sits in `cases/`, whose header only lacks the row: `obligations.py --repair-headers` writes it, no agent), shared-test (the
`test-ref` tests accept another edition too, and the generator refuses a test accepted outside the band of a rule it names,
so the row needs an edition-only test: authoring, Stage 3) and no-test (authoring). Measured at the 1985 catalog (after the
header repair): 3,109 rows, of which 9 are documented non-support and 115 derivations; of the 2,985 observable rows 24 have a
cleared test, 2,258 only an uncleared `cases/` test, 18 only a `wiseowl/` test, 340 only a refusal test, and 345 are named
by no header (219 shared-test, 126 no-test; the 302 header-omits rows were repaired, 178 headers). The 85 figures in the axes below were
measured on the 2023 rows banded at 85 and are the 2023 suite's cut, not the 85 suite's.

- **WiseOwl-only, split** into a `cases/` test at this edition not yet cleared, one at another edition only, and an xUnit
  test only. At 85 the 2,017 rows divide as 427 positive case only, 305 positive and negative, 350 negative only, 457
  other editions only, 265 xUnit only, 2 NIST only, 20 no reference, 191 documented non-support.
- **Polarity.** An FMT row, and an SR row with `restricts: yes` `identified-as` a syntax rule, needs an accepted AND a
  flagged case; GR, RV and AR rows an accepted case. Of the 691 SR rows in band at 85, 240 have only negative witnesses,
  all WiseOwl refusals.
- **Coverage points** (decision 7): PARTIAL rows, and points witnessed of points applicable per row, format and edition.
- **Removed facilities**: by their `@<edition>` rows, and by NIST-85 units where no text describes them, the second as
  unit-level coverage, never rule coverage.
- **Placement evidence** (decisions 5, 10): per edition below 2014, placements by class, those weaker than
  the edition's own text listed (§3.5).
- **NIST-85** (§6.3), at 85: the dispositions, the percentage of ISO-language units subsumed (rule-level and unit-level
  apart), the excluded units with reasons, and the 85 rows no unit exercises: what NIST missed.
- **Newly measured scope** (decision 16): the GAP that rows and points added by a measuring slice (S13, S14, S19, S20)
  cause, apart from regression.
- **The catalog's own completeness** (§9): normative sentences no row holds; until zero, every figure is relative to
  the catalog.

`harness/completeness.py` (S9) is the one home of the figures and adds three axes to each edition counted on the newest
rows: the WiseOwl-only split (a `cases/` or `wiseowl/` test that accepts, one that refuses, both, one of another edition,
an xUnit test, a NIST program, no reference); polarity (each observable row against what `obligations.owed` says it owes: an
accepted test, or an accepted and a flagged one); and newly measured scope (the unmet rows each slice of
`conformance-suite/measured-scope.json` added, apart from regression; the list is empty until S13, S14, S19 or S20 lands).
Measured on 2023: the 3,429 WiseOwl-only rows are 1,010 positive only, 483 positive and negative, 922 negative
only, 762 of another edition only, 251 xUnit only and 1 with no reference; of the rows owing both an accepted and a flagged test
331 have both, 122 only the accepted, 735 only the flagged and 185 neither, and of those owing an accepted test alone 1,378 have
one and 1,100 none.

The generator writes the report to `suites/completeness.json`; `gen_conformance_notes.py` carries its figures into the
kb/Conformance burn-down, whose ledger page is the owner's, so a new section there is raised as a lead.

## 5. The harness, the adapters and the results

- **`harness/run.py`, Python 3 standard library only**, runs on Windows, Linux and z/OS, and executes manifests.
- **An adapter is configuration**: command templates for compile, run, flag-mode, `elements` (the compile that indicates the use of obsolete and
  archaic elements, §3.2; the ordinary one where the compiler always does) and `conformance` (absent, the
  `conformance` tests are NOT APPLICABLE); how a diagnostic's file and line are read; ASSIGN mapping; file-name limits;
  crash exit codes, and the report by which a compiler that catches its own fault says so (`crash-report`: cobc exits with 1 on its own
  SIGSEGV, as for a refused program), either of which makes the compile NO VERDICT; the lines in which it speaks of itself
  (`compiler-remark`, §3.2); the arguments that state a test's reference format (`source-formats`, a list for each of `fixed`, `free` and `default`, §3.1, which replaces the
  `{source-format}` argument of the compile commands); how the user default and the system default locale of a run are set (`default-locales`: for each, the environment variables, whose
  value holds `{locale}`, the adapter's name for the placeholder the test gives; absent, the tests with `default-locales` are NOT APPLICABLE); the exit statuses that indicate a normal and an error termination (`termination`, §3.2); the way a compiler makes the compilations of a test that is several (`repository`: the
  command that compiles a unit that is not the test's program, and the arguments that ask for the update of the external repository and
  for the flagging of differences, on and off, which replace the `{repository-options}` argument of the compile commands; absent,
  the tests with `compilations` are NOT APPLICABLE); the edition map; the names the implementor supplies (`implementor-names`, required, each entry optional:
  the name the harness writes over a test's placeholder, §3.3); how
  its compile command makes a group's driver the entry (§3; S3 verifies it on both compilers). GnuCOBOL: `cobc -std={std} {source-format} {edition-options} -x -I . -o {program} {source}`, `{85: cobol85,
  2002: cobol2002, 2014: cobol2014, 2023: cobol2014}` (cobc 3.2 has no 2023 dialect, so 2023 runs at the standard dialect
  nearest the 2023 text, and a 2023 facility cobc lacks is a measured FAIL whose cause cites the 2023 text), base names of at
  most 31 characters. Its flag command enables the
  mechanism its tests need: `-Wall` without the archaic and obsolete warnings and without `-Wextra`, since every flagged test is
  of a violation and a warning about legal source at the same line would pass for its report. Its `elements` command turns on
  `-Warchaic -Wobsolete` alone, without which cobc is silent on ALTER at `-std=cobol85`. **A compiler gets the options the standard needs.** Where a facility an edition requires stays off until the
  user asks for it, the adapter asks: with an environment variable (`environment`: cobc's object time switch of 1985,
  `COB_SET_DEBUG`) or with arguments of that edition (`edition-options`, which replace the `{edition-options}` argument of the
  compile and flag commands). It never sets one that relaxes a check, and its comment names each option, the clause that needs it
  and that it is the user's choice, not part of `-std`. A compiler needing more (IBM's batch jobs) supplies a Python hook with the same operations; a hook operation that
  returns None declines that one operation, which the adapter's own command then performs. Shipped: WiseOwl and
  GnuCOBOL; IBM Enterprise COBOL and Rocket Visual COBOL documented. `harness/config.py` is the one loader and validator
  of adapters, profiles and baselines, and `generate.py --check` checks each against what only the repository knows.
- **A profile is evidence, not assertion.** Each claimed A.4 module, A.3 element and assumed form of an A.1 item (§3.1) carries its evidence, under the name §3.1 gives it: the 2023 name, or the construct row (`constructs`) of an element 2023 does not list. WiseOwl's are
  the rows `docs/CONFORMANCE.md` §5 and §2 dispose Claimed or Partial, held there and its A.1 values to §7 by DOC AUDITS
  (`scripts/docchecks/register.py`); GnuCOBOL's were measured on cobc 3.2.0 and S3 verifies them. What only another version
  of the compiler provides stands under its release line in `versions` (cobc 3.3 and 4.0 order an indexed file by a key's
  COLLATING SEQUENCE, 3.2.0 does not), and `run.py --version` and `measurements.misapplied` read it for that version. A claim that another version does not meet stands
under its release line in `versions-without`, with the evidence (cobc 4.0 and `A.3-37-line`). A profile's
  `constructs` claims the optional construct rows (§3.1 `requires`) with the same evidence: WiseOwl claims the
  communication facility (kb/Work PB4677) and every other row; GnuCOBOL claims the rows cobc 3.2.0 translates and runs (the
  Segmentation, Debug and Intrinsic Function modules, MULTIPLE FILE TAPE, PADDING CHARACTER) and not the communication
  facility, OPEN REVERSED or ARITHMETIC IS STANDARD, which it does not implement, so their tests are NOT APPLICABLE to it. A profile states
  each enumerating A.1 item's value and its extra reserved words per edition (GnuCOBOL's: what `cobc --list-reserved`
  lists beyond `reserved-words.json`).
- **Each program runs in its own fresh directory** with its tests' declared files and stdin closed, or fed the file the
  test's `stdin` declares: both runners feed it to the program's run alone, never to a compile, and the manifest
  entry carries it as `stdin`, a suite-relative path (`run.py`'s `execute` and an adapter hook's `StepContext.stdin`; the
  in-process runner's `CutRunner.RunExit`). A test that declares an `output-file` is also judged on that file once
  the process has ended (`run.py`'s `output_file`, the in-process runner's `OutputFileVerdict`), the manifest entry carrying
  `{name, expected}`, and one that declares a `termination` on the run's exit status (`run.py`'s `termination_differs`, the in-process
  runner's `ConformanceSuite.Terminated`); each key is present only for a test that declares it. If a runner forgot a key, the planted tests of
  `run.py --self-test` and of `ConformanceSuiteDeclaredFilesTests` fail. Case files run in parallel. A declared file lies there at its place beside the test's source, so a library text in a library folder
  (`<library>/<file>`) keeps its library; `run.py` (`Run.staged`) and the in-process runner (`ConformanceSuiteRunner.Stage`)
  stage it the same way.
- **A compiler that is slow to start may name a warm compile worker** (DESIGN-test-build-ci.md §3.20): the adapter's
  optional `compile-server` is `{"command": [argv template], "operations": [compile and/or flag]}`, a process that reads one JSON
  request per line on standard input (`{"args": [...], "cwd": "...", "env": {...}}`: what a cold start of the operation would get after
  its program name, the directory it would run in and its whole environment) and answers one per line (`{"exit": N, "stdout":
  "<base64>", "stderr": "<base64>"}`: what that cold process would have exited with and written). `run.py` starts at most
  `--compile-workers` of them (default a quarter of `--jobs`, at least one; 0 starts none and every compile is its own process), sends
  each served operation to an idle worker, and never sends a `run`: a program is its own process, so its crash or hang cannot touch
  another test. A worker that ends before it answers, or does not answer within the hang guard, ends that one request, which is
  NO VERDICT (`its compile worker ended (exit N)`, or the hang guard's reason), and the next request starts a fresh worker. A flagged
  test's control is compiled once per edition and run, however many flagged tests name it: only whether it translated is read of it.
  The WiseOwl adapter's worker is `cobol serve`.
- **No process of a test can fill a disk or take the machine's memory.** Each compile, run or worker request gets a temporary
  directory (`TMPDIR`, `TMP`, `TEMP`) inside the test's working directory, so its temporary files are the test's files. While it
  runs, `run.py` keeps each output stream to `OUTPUT_LIMIT` (64 MiB), the files under the working directory to `FILE_LIMIT`
  (1 GiB), and the memory the process and its children hold to `MEMORY_LIMIT` (4 GiB; `harness/process_memory.py`: measured,
  never set as a limit of the process, which would keep a .NET runtime from starting). A process past any of them is ended (on
  POSIX with every process it started, since it leads its own session) and the test is NO VERDICT, the reason naming the limit
  (`wrote more than 1024 MiB of files (a runaway)`, `held more than 4096 MiB of memory (a runaway)`), as a crash is, and the
  hang guard is the limit of its time. The working directory goes with the test. The cases are a GnuCOBOL preprocessor loop on a
  REPLACE test, which wrote about 100 GB of temporary file in the 600 s of the hang guard, and two compiles of a partial-word
  REPLACING test (kb/GnuCOBOL PB8658), which came to hold 46 GiB.
- **A case file runs in three steps** (17d, 17g), so one failing test never hides another or fails the file. (1) Compile
  the profile's grouped program (§4), which holds only tests the profile can apply; if it does not translate, compile
  each of them solo, since "Translation may be unsuccessful due to factors other than lack of conformance of a
  compilation group" (§2023:4.5) and limits "may prevent the successful translation by a conforming implementation of some
  compilation groups that meet the requirements of standard COBOL" (§2023:4.2.15). A construct the compiler lacks without
  its profile saying so then costs only its own test, so no file is split by construct. (2) Run it and split stdout at
  the driver's headers wherever they fall (a test ending WITH NO ADVANCING leaves the next header mid-line); a test whose
  section closes and equals its expected section PASSes. (3) Run every other test solo (a section that differs, or one
  never closed: an abnormal end, a crash, the hang guard); the solo run gives its verdict. A test that FAILs grouped and
  PASSes solo is recorded as INTERFERENCE beside its PASS, a suite defect counted apart. A grouped PASS stands for the
  solo verdict; the reverse, a grouped PASS whose solo run would FAIL, is checked only by a solo run of the whole suite on WiseOwl.
  A file of n tests costs one compile when all pass, at most n + 1 when the group does not translate.
- **Verdicts**, per test and edition: PASS; FAIL (an output difference; an accepted test whose solo program did not
  translate or run; a flagged test whose control was clean and whose compiles reported nothing the control did not);
  NOT APPLICABLE (the edition, or a needed optional or processor-dependent element, unclaimed; the control did not
  compile; an extra reserved word used; the adapter lacks the mechanism); UNDOCUMENTED (§3.3); NOT DISCRIMINATING and
  UNLOCATED (§3.2, no pass and no FAIL); NO VERDICT (a crash or the hang guard on the solo run). The last four are counted apart. Exit
  status is not judged.
- **An extra reserved word counts only as a user-defined word.** "An implementation that introduces additional reserved
  words as nonstandard extensions conforms" (§2023:4.2.10), and a word "reserved in the specified language construct or
  context" (§2023:8.10) used in that context is a keyword use. So each test's `words` are its words that are none of the
  standard's, plus the names it defines that its edition does not reserve; the generator intersects them with a
  profile to build its group, and a runner does so for a solo test, reading no program.
- **A second compiler's measurement** is not its baseline. A baseline names only tests the edition's suite
  holds (a record naming any other is STALE, `config.stale_records`: reported and the tree RED, but the generator still writes the suites, because `run.py --record-baseline` needs them to bring the record up to date), and Stage 2 has yet to clear most tests, so
  `measurements/<compiler>/<edition>/<test id>.json` records, one file per test (§4), the verdict of every test of `cases/`
  that accepts the edition and whose header names a row of that edition's own text (at 2002 and 2023, every test of `cases/` accepted or flagged there, `measurements.WHOLE_POPULATION`: GnuCOBOL at 2002 is 3,205 tests; GnuCOBOL at 85: 2,150 tests, cobc 3.2.0, PASS 1,592, FAIL 535,
  NOT APPLICABLE 9, NO VERDICT 14) and, for each FAIL and NO VERDICT, a bucket and a cause. The bucket is mechanical (a
  compile failure's first diagnostic, an output difference's clause folder, a hang, a crash); the cause is the adjudication,
  one of `gnucobol-nonconformance` (with its citation of the edition's own text: `§1985:` or `§1989:` at 85, `§2002:` at 2002, `§2023:` at 2023), `gnucobol-edition-unclaimed` (cited alike: a facility new in 2023, which no mode of the compiler claims: a feature request and no defect), `non-portable-test`, `wiseowl-expectation-defect`, or
  `unclassified` until it is decided. An UNLOCATED is recorded as `{"verdict": "UNLOCATED", "diagnostics": [...]}`: it is no failure, so it
  has no bucket, cause, citation or link and owes none, and it holds no test out of the suites (no cause could ever lift the hold). In
  WiseOwl's own record it is a FAIL, whose diagnostic belongs at the marked line. A cause is set per test from that test's own diff, re-run on the compiler and read
  against the rule the test names; a `gnucobol-nonconformance` cites the rule the compiler's output breaks, checked with
  `cite.py --check`.
  **The link to the GnuCOBOL register.** A failure of either of the first two causes names the records of `kb/GnuCOBOL/records/`
  it shows, `"defects": ["PB<number>", ...]`: one record is one defect or missing feature of the compiler, and many
  tests show it. A failure that shows a defect and a 2023 request is a nonconformance.
  Failures of the second cause are counted apart from the nonconformances (`gnucobol_register.py --list`). The link is part of the test's adjudication,
  so a renamed test carries it and `record` keeps it while the bucket is the same. The generator reads no `kb/` file: it checks the
  link's shape, and `scripts/spec/gnucobol_register.py --check` refuses a link to a record that does not exist, is not of this compiler or does
  not have the defect in a version that shows the failure. The registers `kb/GnuCOBOL/<edition>.md` are written from the records
  (`--write`), each with every known defect that breaks a rule of its edition. A failure with no cause,
  or the compiler's with no link, is OWED. `record.json` holds for each edition the most that may be owed: `generate.py --check`
  refuses more, so a new failure arrives categorized and linked, and only `measurements.py owed --lower` changes the count, down.
  A recorded verdict that disagrees with the test's header and the profile on whether the test applies is out of date
  (`measurements.misapplied`): the tree is RED until the test is run again.
  `gnucobol_register.py --list` gives for each record the tests that show it, and in one line how many defects are known and how many
  are not reported.
  **Several versions of one compiler.** The record's own version is the release every change is measured on. Another version
  (`3.3-dev r5751`, `4.0-dev r<revision>`) is measured with `measure_version.py --version V --install DIR`, whole or in parts,
  and stands in the same files: `"versions": {V: {"verdict", "bucket"}}`. A judgement belongs to a test and a bucket, so versions
  that fail alike share it and it is made once; `"judged"` holds that of a bucket the record's own version does not show. The
  header holds for each version its counts and the editions it is completely measured at (`complete`): until its first
  measurement of an edition is complete, a part that measures more tests adds what they owe, and from then on the count only
  falls. `gnucobol_register.py --list` says which versions are not complete. A test with no entry was not measured on that version; `bring_current.py` drops the entries of a test whose program changed. Each
  version has its own counts, and `gnucobol_register.py --list` answers for each how many defects are still there and unreported. An
  record names the versions with and without its defect (`upstream_in`, `upstream_not_in`).
  **Judging in bulk.** `python scripts/spec/upstream_verdicts.py DIR` applies the verdict files of several judges together: it
  sets causes and links and writes one record for each new defect, or refuses the whole set and names every gap.
  A population is wider than the edition's suite: a test clears into the suite only once its verdict is recorded (§8
  Stage 2). `run.py --population` runs every `cases/` test the wiseowl manifest holds at each chosen edition, cleared or
  not, and `record` keeps the population of what that run gives.
  **A test lands before it is measured:** the first `record` that covers an edition's whole population names the edition in the
  record's `complete` list (`measurements/<compiler>/record.json`, beside the compiler's version line; `record` keeps it and
  nothing writes it by hand), and from then on
  `generate.py --check` counts what the measurement owes, and `--owed` names it with its command: a test of the population with no recorded verdict (`measurements.unrecorded_verdicts`), a
  verdict that no longer fits the test's applicability (`misapplied`), a failure with no cause or link beyond the stored count (`over_ceiling`) and a cleared test
  the baseline lacks (`unbaselined_verdicts`). Another compiler's result says nothing about WiseOwl, so none of these is a fault of the tree and no test
  waits for them: they are measured together, in a change of their own (the Windows host runs `cobc` under WSL; CI only reads the record). Two
  branches that record different tests merge with plain git; two that record one test differently conflict on its file,
  which the later one resolves by re-running that test (§8). `harness/measurements.py record` writes the tests' files
  from `run.py`'s `results.json` (a whole run is fine: `select` takes the edition's population out of it and counts the rest as set aside; keeping a cause already adjudicated for the same bucket) and the cleared tests' verdicts
  into the baseline; `generate.py --check` reports a measurement naming a test of no population as stale (`measurements.stale_records`, as a baseline's), and a suite test whose recorded verdict its baseline does not carry (no entry, or another verdict: `measurements.unbaselined_verdicts`) as owed, and refuses a failure with no bucket
  or cause, a cause outside the list above and a citation off its own edition's text. An edition's records may join runs over
  an unchanged tree: the 85 records hold one whole run's 1,624 tests and a run of the 138 tests the header repair added
  to the population; a changed test's record is owed until `record` is run again. A run of some
  tests re-measures those and keeps every other recorded verdict (a test that left the population goes), so a clearing that
  rewrote a test re-measures it with a run of that test alone.
- **WiseOwl's own failures are recorded the same way, failures only** (kb/Work PB7194): `measurements/wiseowl/<edition>/<test id>.json`
  holds `{"verdict": FAIL | NO VERDICT, "bucket", "cause"[, "note"]}` for each test of `cases/` accepted or flagged at the edition that
  WiseOwl fails, and no file for a test it passes; there is no `record.json`. Its editions are every held edition, the newest included
  (`measurements.failure_editions`), as the second compiler's measured populations are (`measurements.populations`). WiseOwl is judged against EACH TEST'S OWN
  expectation, so a compile failure is a failure only of a positive test: the bucket says which. A positive test (accepted at the
  edition) fails as `refused-legal: <first diagnostic>` (WiseOwl refused or could not parse legal source), `output-differs: <clause
  folder>` (it printed other output), `abend:` or `hang:` (it crashed or hung, also a `NO VERDICT`) or `runaway:`; a negative test
  (flagged at the edition, §3.2; its correct result is the diagnostic) fails only as `accepted-must-reject: <clause folder>`, when WiseOwl
  reports no diagnostic at the marked line that its control did not. The cause is `unclassified` (what `record` writes), `test-defect`
  (the test is wrong: it is corrected until it passes, or withdrawn) or `wiseowl-defect` (a compiler fault; its `note` is the kb/Work
  defect that holds it, `PB<number>`). `measurements.py record --compiler wiseowl --edition 85 results.json`
  writes a failing test's file from a real run (a whole run is fine, as for GnuCOBOL; it keeps a cause already adjudicated for the same
  bucket), removes the file of a test the run shows passing, and leaves the files of tests the run did not cover; no file is written by hand.
  **A test WiseOwl fails is not cleared where it fails**: a record is keyed by the pair test and edition, and a file WITHDRAWS its test at
  its edition (`measurements.withdraw` sets `Case.withdrawn_at`; `Case.cleared_at(edition)` is what the manifests, the suite baselines,
  the completeness report and the obligations' suite witness read), so a test accepted at 85 and 2002 that WiseOwl fails at 2002 stays cleared at 85
  with no `portable: unverified` that would withdraw it at both. `measurements.failure_records` reports a file on a test no `cases/` test of the
  edition has as stale. What no file of the tree can show is a failing test with no file (nothing
  but a run knows a test fails): `measurements.py verify --compiler wiseowl --edition 85 results.json` compares a run with the files and
  names each test they disagree on, a failure with no file, a file on a passing test and a bucket that moved; it is exit 1, and the
  nightly's step "WiseOwl's 85 failures against their record" (`run.py --compiler wiseowl --editions 85`, then `verify`) is its caller. A test accepted at 85 that WiseOwl cannot parse credits no coverage points (§3.4). The
  status line's `wiseowl failures N (unclassified M)` term counts the files and the unclassified among them: all N are owed, so the line
  is INCOMPLETE while any exists. A run of every test of `cases/` accepted or flagged at 85 (2,894 of them) is how the record starts;
  refusal-only tests (`wiseowl/diagnostics/`, no `accept`) are judged by the WiseOwlRefusal test, not by `run.py`, and have no
  file here.
  **The C# runner holds a recorded test to its recorded failure.** `measurements.py` is the ONE reader of the files: `generate.py`
  folds each record into the wiseowl manifest as `recorded-failure` (`{verdict, bucket, cause[, note]}`) on the entry of the test it names at
  that edition, and no other entry carries the key, so the Conformance target's key (the digest of the manifest entry) moves when a record is
  written or removed. The tests read it from there, `SuiteTest.Failure` (`RecordedFailure`, `tests/_shared`), and nowhere else. A test with
  a record is an EXPECTED FAILURE of its kind (`RecordedFailureJudgement`): `refused-legal` still refuses (a failure of the translation, a
  refusal, a crash or a hang, so the test has no program a test that binds every accepted program could bind: `SuiteTest.Translates` is
  false, and the round-trip corpus leaves it out), `output-differs` still prints
  other output, `accepted-must-reject` still accepts, `abend` and `hang` still do; `runaway` (output past the harness's limit) is observed in
  process as a program that does not finish or as other output. A test that now passes FAILS the judgement as a stale record, naming the file
  to delete, so a compiler fix forces the record's removal; one that fails differently names the kind it now fails as. Nothing is skipped.
- **Results** are JUnit XML and JSON, one result per test naming its file, totalled per edition, clause and placement
  class, INTERFERENCE apart, with CHANGES against the compiler's baseline, so a second compiler is a regression net, not
  a permanently red leg. A run is RED when a verdict differs from its record and is FAIL, UNLOCATED or NO VERDICT or was a recorded
  PASS; with no baseline, on any FAIL, UNLOCATED or NO VERDICT; on WiseOwl, also on any INTERFERENCE. `--record-baseline`
  replaces the baseline (with `--editions`, those editions' records), and is its one writer besides `measurements.py record`
  (which adds the cleared tests' verdicts of the population it measures): no verdict of it is edited by hand.
- **In WiseOwl's pipeline** the xUnit runner in `WiseOwl.Cobol.Tests.Conformance` executes the same manifests
  in-process by the same three steps, one xUnit result per test; it checks `wiseowl/diagnostics/`; `wiseowl/points/` is a measurement
  `coverage.py --record` writes and `coverage.unmet` checks against its inputs (§3.4). An accepted test compiles alone only when it must (at least 426 of 2,329, §3). Both output normalizations and both comparisons (§3.3) read `harness/normalization-fixture.json` and both placeholder
  substitutions `harness/implementor-names-fixture.json` (§3.3). The GnuCOBOL
  adapter does not replace `scripts/gnucobol_differential.py`, which runs the other direction.

## 6. Migration

1. **Done (S0a-S2):** the `editions` field in one spelling, every empty row decided, and every program moved,
   behaviour-neutrally, into `cases/<clause>/`, `_unassigned/` or `wiseowl/cases/`, each negative's expectation in
   `wiseowl/diagnostics/`.
2. **Case files, once (S5b, 17i).** `harness/group.py` concatenates each clause folder's tests in rule order into case
   files (§3), and the 219 `wiseowl/cases/` tests into 76 likewise. The 1,186 `_unassigned/` tests take the same
   blocks as one-test case files, since one block parser serves every tree (§10). Test ids do not change, so the
   inventory's 8,579 `conformance:` refs stand; the 259 references to 211 moved `.cob` paths on 226 lines of `kb/`,
   `docs/`, `tests/`, `scripts/` and `src/` (`rev3e/path_refs.py`) are rewritten in the same
   change. The tool:
   - converts free form to fixed with `reformat.py` (S8), since 217 folders hold both forms and keeping them apart
     would make 781 files; a test it refuses, or whose rules concern the reference format, stays free in its folder's
     free-form file;
   - makes every test that enters a group return to the driver (§3), in every source unit of both trees. Of the 2,329
     accepted assigned tests, 2,292 outside the EXIT, GOBACK and STOP clauses write a STOP statement, 127 in a later
     unit (a callee, or a program after a prototype or class), as do 216 of the 219 `wiseowl/cases/` tests
     (`rev3e/d17_fix_measures.py`, `check17/stop_other_units.py`). STOP RUN becomes EXIT PROGRAM in a test accepted at
     85, otherwise GOBACK. In a callee that changes where control goes, so a test whose section then differs is marked
     `main`, as are the three clauses' tests. Refused and `_unassigned/` tests (2,487 and 1,154 write a STOP) enter no
     group and keep it;
   - renames the reused outermost names and external file names (§3) with their CALLs and ASSIGNs, and writes each
     `.out` as its test's section;
   - adds a DISPLAY to the 13 accepted tests with an empty `.out` (8 assigned), their one recorded output change, since
     a test that displays nothing is refused (§4);
   - moves each diagnosis file, unchanged, into a line of its case file's `.jsonl` (S7 respells each once), and each of
     the 7 options files into its case file's, keyed by test id.
   Apart from those DISPLAYs, every test's WiseOwl verdict and output at every edition, solo and grouped, must equal
   its verdict before (S2's neutrality rows); a test that differs runs solo or `main`, with a kb/Work note. 12,758 files
   become 4,306, of which 2,372 are `_unassigned/`'s (`rev3e/group_files2.py`).
3. **Clause by clause, COBOL-85 first** (decision 4). For each test: run it on WiseOwl at every later edition; write a
   control for each negative and derive its flagged line; apply the lint; read its points. Each difference is decided
   by the ISO text as a real edition difference (a narrower expected section, a flag, or a `variants` entry), a
   compiler defect (a kb/Work note), or a non-portable test (rewritten, or kept WiseOwl-only). A test that clears is
   marked portable. The 85 pass starts from the 1,074 tests that
   cite only rules in band at 85 and name no later construct (703 accepted, 371 refused), which reach at most 539 more
   85 rows; S3 replaces that bound. The 166 `_unassigned/` tests that run only at 85 get their construct key. Uncited
   programs get rule ids in their clause's pass and join one of its case files, or stay WiseOwl-only.
4. **Unmet obligations** get tests written from the standard into their clause's case files (§6.1).
5. **NIST CCVS85 stays in `tests/nist/` until the 85 suite subsumes it** (§6.3), then is retired as a test run; its
   source stays as the crosswalk's input.

### 6.1 Obligations: every case derived from the text

`harness/obligations.py` derives each row's obligations at each edition in its band from the inventory's fields and the
point catalog (for the held editions' catalogs: the kind's obligation and the row's witness, §4.1; an FMT row's points are
`coverage.py`'s, so `obligations.py` reports the accepted-test half and the status line reads the points from `coverage.py`):
- GR or RV: an accepted test whose output shows the rule's effect;
- AR: an accepted test, and from 2002 one observing the exception condition where the rule sets one;
- SR: an accepted test of the legal form, plus a flagged test where `restricts` is `yes` and it is `identified-as` a
  syntax rule (otherwise its flagged test is WiseOwl's);
- FMT: an accepted test and every coverage point; any row: its table cells and lettered sub-items;
- DOC: a test per value where `enumerates` names values, otherwise `docs/CONFORMANCE.md`'s determination;
- `@<edition>` rows the same; a `construct:` facility its NIST units (§6.3); a standing derivation, or documented
  non-support until implemented: none.
- a row of a held edition whose every effect a program can show is the implementor's choice (the message control
  system's queues, the object-time debugging switch, an ordinal position in the native character set, where margin R lies):
  no suite test, because any expected line would pin one implementor's choice as the standard's answer (§3.3). Such a row
  is **implementor-only**, ruled per row (never per cause) in `conformance-suite/implementor-only.json`: the citation of the row's
  own document that leaves the effect to the implementor, its quotation (which the cited clause, or the rule when the citation names one, must hold: the
  PAIRS arm of `scripts/spec/audit_doc_citations.py`, `cite.py`'s ruling), the argument that every program showing the effect depends on that choice, and the repository file of an
  independent refuter pass that tried to write the portable witness and failed, whose record of the row attacked this
  question (`"ruling": "implementor-only"`) and is UPHELD (a record of another question, such as a derivation's refutation,
  does not count). The generator refuses an entry that lacks any of these, names a row of no held edition, or names a
  refuter file outside `conformance-suite/` (`generate.load_implementor_only`), and `obligations.py` refuses a ruled row that no test names at the edition,
  accepted there or refused by WiseOwl, since that test is what witnesses WiseOwl's own choice. The witness may be a test of
  either tree: a choice of the implementor's is WiseOwl's alone, so a `wiseowl/` test witnesses it as well as a `cases/` one,
  and declining a form the implementor may decline (ENTER, §1985:I.1.5.2.5.5) is a choice a refusal test witnesses. The row then owes no suite test
  (`obligations.UNOBSERVABLE`), and a NIST unit mapped to it is met (`crosswalk.MET`): what the unit checks is the
  implementor's choice, and WiseOwl's own test checks WiseOwl's. A row with ANY consequence no implementor choice changes
  (under every collating sequence `FUNCTION ORD (FUNCTION CHAR (n))` is n) is not implementor-only: it owes the portable
  test of that consequence. Where the only such consequence is a refusal (a condition-name no SPECIAL-NAMES entry declares, two names that
  differ in the case of one extended letter), no accepted test can show it, and the row takes a ruling beside its refusal tests: the
  entry lists them in `refusal`, the refuter record answers `"ruling": "implementor-only-beside-refusal"` (the accepted form is wholly
  the implementor's, and the named programs are illegal under every choice and show the rest of the rule), and `obligations.py` refuses
  the entry unless each test names the row and is refused at the edition (kb/Work PB9010). The ruling is a suite datum, not an inventory field: the row's verdict and its WiseOwl witness
  are unchanged, only the portable suite's obligation is (decision: kb/Work PB7141).
- a row whose every witness writes a name the implementor supplies (an external switch is "defined and named by the
  implementor", §1985:C.2 item 5) is no implementor-only row for that reason: its portable test writes the placeholder
  (§3.3). Where no placeholder stands for the name, the row is a candidate for the implementor-only ruling above, made per
  row with its refuter like any other; until then it is an unmet obligation, never met by a withdrawn test.

**Three row fields are decided once, with a refuter, and the validator requires each**, since a row holds a
`rule-digest`, not its text:
- `restricts` on every SR row, `yes` or `no` with the restricting words cited, seeded by a lexical pass (`shall`,
  `may ... only`, `cannot` and the like). At least 99 SR rows restrict without "shall", such as
  SR-14.9.14.3-7 "An EXIT PROGRAM statement may be specified only in a program procedure division"
  (`review-fidelity/restrict_count.py`). FMT rows restrict by the notation.
- `identified-as` on every SR and FMT row, derived from the headings; only the 65 SR rows outside "Syntax rules" need a
  decision.
- `enumerates` on every DOC row (§3.3).

They sit on the inventory row, because the catalog is regenerated from the text and adjudications live in the
inventory.

**As built (S9; the refuter and the AR field).** The 2023 store holds six fields beside the (a seventh, `facility`, is §3.5's)
verdict: `restricts` (`yes` or `no`), `restricts-by` (the restricting words cited from the rule's text, empty when
`restricts` is `no`), `identified-as` (`syntax-rule`, `general-format` or `other`), `enumerates` (`none`, or the lower-case
values the standard enumerates, `,`-separated), `sets-exception` (`yes` or `no`) and `sets-exception-by` (the words of the
constraint, empty when `sets-exception` is `no`). The schema's `row-fields` object is their one rule: which kinds carry each
(`restricts`, `restricts-by` and `identified-as` on SR and FMT, `enumerates` on DOC, `sets-exception` and
`sets-exception-by` on AR), the legal values and each cited-words field present exactly when its flag is `yes`. The inventory
view refuses a rule of such a kind whose field is not decided or is illegal (`Schema.row_field_errors`), so a regenerated
catalog's new row is refused until a `record_verdicts` batch decides it (`row_fields.py --batch`): a record that names only
row fields is taken on a row with no verdict, which stays a GAP with them decided, and on an adjudicated row keeps the row's
verdict, notes and witnesses (`ROW_FIELDS` are neither witnesses nor statements, so a cited-words field may go empty when its
flag turns to `no`; `inventory_schema.statement_losses` watches statements only).

`scripts/spec/row_fields.py` seeds the decisions: `restricts` from the first restricting form the rule's text carries
(`shall`, `may ... only`, `cannot`, `only ... may`, an `except`, `neither`/`none of`/`no ... may`, `mutually exclusive`, a
maximum), `identified-as` from the heading the rule stands under, `enumerates` from `implementor-defined.json` (whose entries
the generator refuses when they disagree with their row; S16 deletes the file), and `sets-exception` from the first
constraint a run-time value can violate (a value bound, a positive or ranged integer, a date or time form, the content of an
argument, a digit count, a run-time length, or an exception condition the rule names): such a value sets
EC-ARGUMENT-FUNCTION (§2023:15.3), while a constraint on class, category, usage or kind of operand, a keyword, a SPECIAL-NAMES
association or a literal is checked at compile time. The reviewers' word over the seed is
`tests/version-matrix/row-field-decisions.json`, one entry per rule with its `why`, and `row_fields.py --check`
holds the store to the seed with those decisions over it and every cited word to its rule's text.
An SR outside a Syntax rules heading has no seed: the 65 are decided there one by one (37 restrict and are rules of syntax,
28 define, permit or list a condition of another rule and are `other`), and a new one is refused until a decision places it.

The independent refuter read the rows by a second extraction, a clause-level reading of the SR texts that
shares no pattern with the seed, and by reading every disagreement, every `no` row and every row the seed's weaker forms
decided (an `except`, a bare `only`, a maximum): it overturned 19 SR decisions (14 conditional or enumerated permissions,
"may be omitted if", "may be specified in ...", and one requirement, "is still required", that the store held `no`; one
permission it held `yes`; and three `restricts-by` that cited a definition, a NOTE or a permission in place of the
restriction). Of the nine decisions an earlier reviewer had made over the seed it upheld six and overturned three (conditional
permissions among the 14). It read each of the 219 AR rows: 78 set an exception condition, and nine
correct the seed (seven FORMATTED- and INTEGER-OF- rules whose format argument is a literal, fixed at compile time; the
returned value's length of 15.12; TEST-NUMVAL-C's argument-2 rules). Measured on the 2023 catalog: of the 1,375 SR rows 1,165
restrict, all of them rules of syntax, so 1,165 SR rows and all 322 FMT rows owe a flagged test; 2 of the 222 DOC rows
enumerate values; 78 of the 219 AR rows owe a test observing the exception condition at 2002, 2014 and 2023
(`obligations.owed(row, edition)`; EC-ARGUMENT-FUNCTION exists from §2002:15.2, so the 85 row owes its accepted test
alone), and `completeness.py` counts them on its `exception` axis by whether an accepted test observes an exception
condition (`Case.observes_at`): 17 of the 78 at 2023, 11 of the 69 at 2014. The 1985 and 2002 catalogs carry no row fields,
so their SR rows owe the accepted test alone and their AR rows no exception test; the 2002 catalog's own count (`inputs.older`)
gains the obligation when its rows carry the field.

**Size.** 1,165 of 1,375 SR rows restrict (the decided fields above); all 322 FMT rows owe flagged tests at every edition
in band, plus the must-diagnose points; about 2,300 format alternatives are owed before optional words and ellipses; 78 AR
rows owe an exception-condition test from 2002. New authoring is the 404 rows no test names, the
flagged tests and the points no converted test covers.

**The authoring lane** writes a test for an unmet obligation into its clause's case file from a dossier (the rule's
text, the row's fields, points, band, evidence, facility window and `variants`, the change rows that touch it, the
existing tests) and derives the expected result from the ISO text before running anything. The refuter keeps the
seven overturn kinds and adds `not-portable`, `point-not-exercised` and `obsolete-interaction`. The validator runs
`generate.py --check`, WiseOwl at every accepted and flagged edition with the control, and GnuCOBOL as a second
signal, never the authority. The new shape adds editions, flagged tests and lint rewrites to the old lanes' cost (§2),
so S3 measures it.

### 6.1.1 Strength: a cleared test that is read to show its rule

A cleared test names the rows it claims, and a row with a cleared test is witnessed (§4.1). That says nothing of whether the test would
print something else under a compiler that breaks the rule. Whether it would is a **reading**: a reader says which parts of a rule's
text one test shows. `harness/readings.py` stores and refuses the readings, `harness/strength.py` counts them, and
`harness/reading_digests.py` computes the two digests they stand on.

**The unit is the pair (rule text, test)**, never the row. `conformance-suite/readings/<rule-digest>.json` holds the readings of one text:

```
{"rule-digest": "<16 hex digits>",
 "parts": [
  {"id": "rule", "text": "the whole rule", "observable": "yes", "restricts": "no"}],
 "pairs": [
  {"test": "<test id>", "test-digest": "<16 hex digits>", "shows": ["rule"], "how": "read", "reader": "opus"}]}
```

- **The rule digest** is of the catalog's text, normalised, with the row's kind. Markup, Markdown escapes, the box the 1985 text draws
  beside an element of a higher level, quotation marks, dashes and line breaks are typography; words, letters' case, signs and
  punctuation are the rule. A general format keeps its markup and its lines, which are its notation. Rows of several editions printed
  in the same words share one file; a changed word is another digest and another reading.
- **The test digest** is of the program, every expected output and every file the header declares. `rules`, `accept`, `portable` and the
  editions of `flag` are left out: they say where the test is judged, not what it does, so clearing a test, naming another rule in it or
  placing it at another edition leaves its readings standing. A control is a test of its own, judged at each run.
- **A part** is what a reader finds the rule to say: a rule nobody divided has the one part `rule`. `observable` is `yes`, `implementor` or
  `no`; the last two carry the `clause` that leaves the part open and its `quote`, held by the PAIRS arm of
  `scripts/spec/audit_doc_citations.py`, and may carry a `reason`, a sentence for a person that says why they leave it open. `restricts` is `yes` when the part forbids or requires a form of the source text.
  `open-at` lists the editions that leave an observable part open though a program of another edition with the same text shows it (one SPACE,
  not many, is seen in a record of dynamic length, which 2002 has not); it takes the `clause` and `quote` of such an edition and the
  `reason`, and the part is owed at the other editions alone. An entry may also be one row, where the text of an edition stands at
  several places and one of them leaves the part open (the medium of a file shows at the ASSIGN clause of a sequential file and not at
  that of a sort file, which has no OPEN, no FILE STATUS and no second connector); the other rows owe the part. A test that
  shows some of an undivided rule does not show its one part: divide the rule, or record `shows: []`.
- **A pair** says which parts the test shows (`[]`: read, and it shows nothing), how (`read`, `mutation`, or `screen:<name>@<version>`, a
  script's verdict, which may only say that nothing is shown) and who read it. One test can claim several rows of one text at an edition
  (two functions whose argument rules are printed alike); `places` is then the number of them read, and the pair counts only where the
  test claims no more.
- **Nothing derived is stored**: no row id, edition or date but those an `open-at` names. An edited test, expected output or declared file makes its pair stale, an edited
  rule text leaves its file without a row, and nobody touches the file. `readings.py prune` deletes both kinds.

**A row is strong** at an edition when a current pair of a test in that edition's suite shows each observable part it does not leave open. What can show a
part depends on it: a part that restricts needs a test the edition refuses, any other part of an SR or FMT row a test it accepts,
and a part of another kind either. Otherwise the row is `not-shown` (`no-refusal`, `all-read`), `unread` (`no-reading`, `stale`) or, when its reading
finds no observable part, `not-observable`: `implementor`, what a program shows of a part is the implementor's choice, or `no-program`. Such a row
stands in the count, owes no test and takes a ruling as in §6.1.

**A restriction owes a refused program** at every edition. §2002:3.1.1, §2014:3.2.1 and §2023:4.2.2 require a warning mechanism "to indicate
violations of the general formats and the explicit syntax rules of standard COBOL", and at 85 a violation is flagged as an extension (§3.2), so
the test of a violation is portable. A violation that §3.2 leaves outside the 1985 duty owes no refusal there: its part says
`distinguishable: no`, with the `clause` and `quote` that show it, and at 85 alone the accepted test of the legal form shows it, as far as a
program can. A rule restricts when it is of the kind SR, stands under a Syntax rules heading and carries restricting words: the
decided fields of a 2023 row say so, and they decide the same text of an older edition; the words of `row_fields.py` decide the
rest. A rule of another kind restricts where its reading marks a part `restricts: yes` (an argument rule on the class of its argument), and owes
the refusal of that part. A reader who finds that such a rule only permits or defines records its parts with `restricts: no`, and the row owes no refusal.

`strength.py` prints the four states per edition and kind, and `--list <state>` the rows as JSON lines, the work list of a
reader; the line of a `not-observable` row gives the clauses of its reading. It counts the rows `obligations.py` calls `suite` and changes none of its counts: an obligation of strength is not an open row,
`suite_status.py` prints the strength beside its terms and not among them, and no gate reads it.

**`generate.py --check` refuses** a malformed file; a name that is not the file's digest; a part defined twice; a part no program shows
or a violation the source text does not show without its clause and quote; an `open-at` without them or its reason; a pair whose test does not exist, or the second pair of a test; a shown part that the file does not define or
that is not observable; a screen that says a part is shown; and a restricting part shown by a test that no edition refuses, unless
the part is `distinguishable: no` and the test is accepted at 85. A stale pair is counted and never refused, so an edit never waits for a reader.

**Recording.** `readings.py record FILE...` takes JSON lines, one reading of one row at one edition (`edition`, `row`, `test`, `shows` as part
ids or `"all"`, `how`, `reader`, `parts` where the reader divides the rule, and `note`, a remark for a person that is dropped), and writes all of them or none.
It names every line it refuses, by file and line. It refuses a test that is not
cleared for the row at the edition and, where the line states the `test-digest` the reader saw, a test changed since. Readings of one text and
test at several rows make one pair, which shows what all of them say.

### 6.2 Supplementary programs: fuzz, vetting and report repros

A fuzz program, vetting probe or report repro is a draft for an unmet obligation, never a test. It is committed
under `conformance-suite/intake/<source>/` holding its provenance only (the fuzz night and seed, the probe, the note
it reproduced); its target rows and status live in its kb/Work note (decision 13). The generator neither reads nor
reports the folder, so it is no second work list. A program enters the suite only through §6.1: mapped to rows, its
expected result re-derived from the ISO text, rewritten to pass the lint, and run at every edition its rows allow. One
whose obligation a test already meets is dropped, unless it reproduced a defect, when it stays a WiseOwl-only
regression test.

### 6.3 Subsuming and replacing NIST-85

**Revision 4 (kb/Work PB6046) changes this section's premises:** the 1985 text is held, so NIST's ANSI-REFERENCE settings
resolve through `cite.py --edition 1985` and the map starts mechanically; the 1985 catalog holds Segmentation,
Debug and ALTER, so no unit takes the `unit` disposition; the suite need not follow NIST's model (NIST-85 is a coverage
floor, never a template); and the exit is an invariant: a compiler that passes the WiseOwl 85 suite passes every NIST-85
unit not excluded, so a NIST failure beside a WiseOwl pass is a suite defect closed by a WiseOwl test. The text below is
revision 3's where it says otherwise.

**A feature map, not a copy** (decision 3). Subsumption is a property of the suite: a rule is covered when the suite
holds a validated 85 test of it that some compiler has passed.

**The unit is NIST's own test**: each paragraph-name test unit (6,929) and each of the 40 OBSOLETE flags of 14 programs,
6,969 units. The 17 FIPS programs' 177 NON-CONFORMING STANDARD flags are excluded (decision 11); those programs hold no
paragraph unit. NIST's references seed the map but do not decide it: 2,245 of the 6,967 test lines of its golden
reports name a paragraph keyed by format (`MPY-TEST-F1-n`), and its 1,928 ANSI-REFERENCE settings point into the
unheld 1985 text.

**The crosswalk**, `tests/nist/crosswalk/<program>.json`, gives each unit one disposition:
- `rows`: the rows it exercises and their points. A flag unit's rows must be of the right polarity. The unit is subsumed
  when an 85 suite case of each row is credited with each of those points (accepted, or flagged for a flag unit).
  Communication's units map to its `@2002` rows.
- `unit`: a unit of a facility no held text describes (Segmentation, the Debug units 2002 removed, ALTER and the other
  F.1 item 1 elements). The unit is the obligation; its entry names the 85 test reproducing it, which names
  `construct:<id>` and derives its output from the unit's own expectation. Reported as unit-level coverage.
- `excluded`, with a reason: `fips-pub-21-1` (decision 11), `ccvs-scaffolding` (CCVS's own machinery, such as the
  X-card parameters, and a test number the program reserves and never writes: the map itself excludes a unit every one of
  whose `PAR-NAME` moves is a NOT USED line, `MOVE "NOT USED" TO RE-MARK`, the move and `PERFORM PRINT-DETAIL` with nothing
  between, whatever its reference says, and `--check` refuses an entry disposing of one otherwise) or `nist-deleted` (a test NIST ships deleted: its golden reports it TEST DELETED, or control never
  reaches it, so it checks no statement; the rules it was written for stay owed through their own rows). A CCVS check a later edition's text contradicts is not excluded: RL118A's REL-TEST-2 holds at
  85 (a key of 0 is the invalid key condition '24', §1985:VIII.1.3.4) and fails from 2014 (§2014:14.9.47.3 GR26b
  answers '34', a permanent error), so it maps as `rows`, its 2014 report a per-edition golden.
- `open`: not yet mapped.

No unit is `not-claimed`: WiseOwl implements Communication (decision 12), the one candidate the study found.

**NIST corroborates; a disagreement is recorded.** An 85 case mapped from a unit agrees with NIST's golden on the
behavior they share, or its entry carries `differs: {cite, cause}`, `cause` a `variants` entry or `nist-defect`. A unit
whose golden is a divergent row of `tests/nist/corpus.tsv` (its note cites the justifying ISO §) needs a `differs`, and
its test cites that §'s row and derives its expected section from it.

**The seed.** A lexical map of the NIST programs reaches 116 subclauses, 56 with no test accepted at 85
(`nist85_clause_map.json`), and confuses facilities sharing a keyword; compiling them at `--std 2023 --permissive`
shows what 2023 removed, such as ALTER at 92 sites (`nist85_probe_2023.json`).

**The mechanical map** (`harness/crosswalk.py`, landed at Stage 0; `tests/nist/crosswalk/<program>.json`,
`--build` writes it, `--check` audits it). The program is the file's own: a NIST file may be a sequence of separately
compiled programs, each but the last ended by the end program header naming it (§1985:VI.2.3.3 GR2), and in 38 files (a
chain, ST101A.cob holding ST101A, ST102A and ST103A; a caller, IC101A.cob holding the IC102A it calls) every later program
is also a corpus file of its own, so `crosswalk.own_program` reads a file's first program with only the later programs the
corpus holds no file of (IC222A's IC222A-1, in 7 files), and a program one contains is part of it (IC228A's IC228A-1).
Reading a chain file whole listed each follower's units twice and joined a name both programs use into one unit. The unit is a distinct literal a program
moves to its test-name field, blanks trimmed, and each expected flag of the 31 flagging programs (40 OBSOLETE, 177
NON-CONFORMING STANDARD). CCVS85 names a test three ways, and the enumeration reads each (kb/Work PB7189): a move to
`PAR-NAME` (every other program with tests); a move to `PARAGRAPH-NAME`, its feature moved to `FEATURE-TESTED` (OBIC1A and
OBIC2A, which hand both to the printing subprogram OBIC3A, whose `MOVE PARAGRAPH-NAME TO PAR-NAME` from its LINKAGE
SECTION relays the caller's unit and is no site); and, in a program that declares no test-name field, a paragraph named
`<name>-TEST` whose DISPLAY shows the feature in the report's FEATURE column (NC110M, which has no data division). That is
6,683 units in 389 programs (fewer than §2's 6,929, which counted spacing variants of one name apart) and 217 flags. The
audit refuses a program that reports a test's result (a PERFORM of CCVS's PASS or FAIL, or a PASS or FAIL literal handed to
a printing program) yet holds no unit, flag, site or relayed name: a fourth convention would read as zero units, met by
nothing (`crosswalk.unread_problems`). A test-name move that
names no literal (a table-driven name: 5 sites in DB105A, NC107A, NC210A) is listed `unenumerated` and counted
owed until a decision gives it the rows its table-driven units carry: the site then holds `basis: "adjudicated: <reason>"` and
`rows`, the build keeps it verbatim, the audit checks its line, text and rows, and the NIST term counts it as a unit of those rows
(NC107A line 1808 carries §1985:VI.5.15.6 GR6, NC210A lines 664 and 726 carry §1985:VI.6.16.4 GR1 and GR3). The `ANSI-REFERENCE` in effect at a unit is the last one its program moved before the unit, read as page and section
tokens (`VI-106 6.19.4 GR1`; `V1`, `1V` are typing for `VI`, `IV`; `GR1-5`, `GR1,2`, `GR 5 & 5B`, `SR5&6`, `(5)`, `(3,4)`,
`6.15.3/4`) and resolved by the cited
section's locator to the catalog's rows. **NIST's numbering is not the held text's after the ENTER statement** (NC's
MULTIPLY units cite 6.19.4, which the held text gives to MOVE; its MULTIPLY is 6.20.4): CCVS85 numbers chapter VI's
Nucleus statements without ENTER, which the held text prints as VI.6.12, so the renumbering table (`crosswalk.RENUMBERED`,
applied by `held` before a section is resolved) carries NIST's VI 6.n, for n of 12 or more, to the held 6.(n+1). It is
measured, not assumed: of the units citing VI 6.n from 12, 696 have words naming the held 6.(n+1) and none the held 6.n
(four INSPECT units citing 6.17 seem to, since their phrase INITIAL begins INITIALIZE); below 6.12, and in every other
chapter, a unit's words name the section it cites. A literal resolution, in the held numbering, is believed only when it also names every rule it cites and the cited section's subject begins or continues a word
of the unit's FEATURE or paragraph name. A unit that passes is `rows` (350 at landing; a format-keyed name adds the
statement's FMT row); any other is `open`, `ambiguous` when the literal reference or the one section of the cited chapter
whose subject names the unit (`by-name`: NIST's rule numbers applied to it) offers candidate rows (4,126), `unmapped`
otherwise (2,448, 2,385 of them units whose program sets no reference at all: Segmentation, Debug, Communication and the
file-I/O programs). A flag unit maps through Appendix C.1: the catalog marks each obsolete row `obsolete: C.1(n)` and the
flagged statement names the element n; an element with one row maps to it, one with several is `ambiguous`; the 177 FIPS
flags are `excluded` (`fips-pub-21-1`). An entry's `basis: "mechanical"` marks what the tool reproduces and `--check`
enforces; Stage 4's adjudicated entries carry `basis: "adjudicated: <reason>"` (any other basis is a broken record that
`--build` keeps and reports and `--check` refuses), and the audit holds them only to the program's facts and the
catalog's rows. **A rebuild keeps an adjudication**: `--build` merges each program's file by unit name, writes
every adjudicated entry back verbatim, and reports (verdict `BUILD RED`) each kept one whose recorded facts (lines, FEATURE,
ANSI-REFERENCE, flag) the program now contradicts or whose unit the program does not hold, so a decision is never silently
overwritten nor silently kept stale; a unit adjudicated twice stops the build before any file is written. `--check` runs the
same merge and refuses a file in which a rebuild would change an adjudicated entry. It refuses a `rows` unit whose PAR-NAME move sits in the conditional phrase (INVALID KEY, AT END, END-OF-PAGE) of a file statement (READ, WRITE, REWRITE, DELETE, START, RETURN) when no row of the unit names that statement: the test exists for the statement its failure branch is written in (`statement_problems`). The files are written as UTF-8 bytes
with LF line ends. `unmet(edition)`, the status line's NIST term, counts the units still owed at row level: every `open` unit,
every `unenumerated` site and every `rows` unit with an observable row that no cleared test, determination or derivation witnesses (the units whose only unmet rows are documented non-support are `awaiting` an implementation and apart, below; 6,931 of 6,931 as first measured). A section cited alone resolves to its lead row and every row beneath it (`Catalog.under`: the clause's format, syntax rules and general rules ride with the lead row). A `rows` unit is subsumed at row level only: its coverage points are the points term's.

**The steps' figures** are not kept here. `python conformance-suite/harness/crosswalk.py` prints the map's counts at the tree (`=== CROSSWALK 85: <owed> of <units> ISO-language units owed (<units> units in <programs> programs: mapped, ambiguous, unmapped, excluded; ...) ===`), `python conformance-suite/harness/suite_status.py --edition 85` the NIST term, and each step's DEVLOG entry the counts before and after it. A count written beside a step is the count on the branch that wrote it, and two steps adjudicated beside each other both started from one base, so each would misstate the merged map; a step is named by what it adjudicated, never by its place among the steps, for the same reason.

**Stage 4: the IF module**. The 732 open units of IF101A to IF142A, the Intrinsic Function programs, are adjudicated to
`rows`: a unit's own test applies one or two functions (`FUNCTION ACOS(1.0)`, `FUNCTION CHAR(FUNCTION ORD(x))`), each function is the one section of the
1989 amendment headed `THE <NAME> FUNCTION` (A.2.5 to A.2.46), and the unit maps to every row of those sections (the function's general rule, format,
argument rules and returned-value rules): the overclaim side, since a unit is subsumed only when each of its rows is credited. NIST's own reference
was wrong in 3 programs (COS cites ATAN's 2.8, SUM cites SQRT's 2.40, RANGE cites 2.65), so the function the source applies
decides, never the reference. The refuter is a second reading by a different extraction (the block from the previous unit's `PAR-NAME` move to its own,
the headings read line by line, the rows from the catalog's locators): 732 checked, 0 refuted. IF units owed fell from 732 to 0 open.

**Stage 4: the renumbering table**. The table above is a mechanical fact about NIST's references, so
it is the map's and not an adjudication: with it the map resolves 511 more units, and 665 units that stay `ambiguous` now carry the held section's rows as `literal` (a GO TO unit,
whose words are too short to agree; a COMPARE unit, whose IF the subject does not name). Most of NC's remaining ambiguous units
cite a section whose subject is a chapter heading (VI.6.4's common rules for statements, IV.4.3's language concepts, VI.5.3's data
description entry), which no unit's words can name: they are adjudicated, not mapped.

**Stage 4: a rule is read with its kind**. The reader knew only `GR n` and `(n)`, so NIST's syntax
rules (`5.10.3 SR6`, `2.3 (SR8)`) and the later members of a list (`GR1,2`, `GR9, 10`, `(SR5&6)`, `(3,4)`) went unread, and a
general rule NIST typed on the format subsection (`6.16.2 GR2`, `6.20.2 GR10`, `4.7.2 (GR7)`) was looked for among the format's
rows. A rule token now carries its kind and every number of its list; a kinded rule on a subsection holding none of its kind is
the same statement's rule of that kind (`.3` for SR, `.4` for GR), and a parenthesised number keeps the subsection's kind. It is
a fact about NIST's references, checked on the page NIST names: INITIALIZE's GR2 is on VI-92 (NIST: VI-91/2), its GR5 on VI-93
(NIST: VI-92), PERFORM's GR10 on VI-112 (NIST: VI-112), START's GR7 on VIII-34 (NIST: VIII-33). With it the map resolves 102
more units; 6 SUBTRACT units gain the GR2 NIST
named beside GR1, and 200 open units carry the narrower literal and by-name rows their reference names.

**Stage 4: the units whose words name what NIST cites**. 334 open units had a reference whose held
section the unit's words name but which named no single rule (`VI-133 6.25`, the SUBTRACT section; `IV-21 4.3.8.2`,
subscripting) or only a page (`VII-44`, where READ begins). They are adjudicated to `rows`: a cite with a section gives every row
it names; a page that holds rows of the section the words name gives every row of that section (a page is no rule boundary: a
READ ... AT END unit cites the page READ begins on, its AT END rule is two pages on); a page whose subject the words do not name
(the I-O status page VII-3) gives the page's rows. The unit is adjudicated only when its own test applies each statement the
words name, read in the unit's window (from the other units' last `PAR-NAME` move before its own to their first after it,
since CCVS moves `PAR-NAME` before a check in some programs and after it in others) or, for a sub-unit checking a further
result of one statement (`SUB-TEST-F3-10-2`), in its test group's windows; for a clause, when the program declares it. The
refuter is a second extraction sharing no code with the first (its own reading of the moves and the windows, a statement's
verb outside literals, a clause carried by the data description of a data-name the window names or of a group holding it, and
every row's page or section named by the reference): 332 checked, 0 refuted; given every proposal's rows swapped for another
subject's, it refuted 332 of 332. Two units (NC108M, `5.3`, the data description entry) stay open.

**Stage 4: the Sort-Merge module**. The 313 open units of ST101A to ST147A, 266 of them in programs
that set no ANSI-REFERENCE, are adjudicated. A unit's test examines the records one SORT or MERGE statement made available: its
PAR-NAME move lies in that statement's output procedure, or its window READs the statement's GIVING file or RETURNs its sort file
(directly or through a paragraph it PERFORMs), or the program sorts once; a program of a chain that sorts nothing (ST103A, ST107A,
ST111A, ST114M, ST117A, ST121A, ST124A) checks the GIVING file of the chain's program before it, read from the file that
concatenates the chain (ST101A.cob holds ST101A, ST102A and ST103A, so its unit `SORT-TEST-1` names both programs' tests). The unit
maps to the rows that statement, as written, invokes: SORT's format, GR2 (the keys), GR5 (the collating sequence) and GR6 (the three
phases), with GR3 for DUPLICATES, GR7 and GR8 for an input procedure, GR9 for USING, GR10 and GR11 for an output procedure and GR12
for GIVING (§1985:XI.4.4.4); MERGE's format, GR1, GR3, GR4, GR5 and GR7, with GR8 and GR9 for an output procedure and GR11 for
GIVING (§1985:XI.4.1.4); the RELEASE statements of the input procedure (format, GR1; GR3 and GR4 with FROM; GR2 under a SAME
RECORD AREA naming the sort file) and the RETURN statements of the output procedure (format, GR2; GR3 with NOT AT END, GR4 with
END-RETURN, GR6 with INTO); the SAME RECORD/SORT/SORT-MERGE AREA clause naming the sort file (§1985:XI.2.5.4 GR1 or GR2); and every
chapter XI row the unit's own reference names (ST119A's procedure-range units, ST127A's DUPLICATES, ST147A's MERGE GIVING). A rule a
statement's phrases do not invoke (SORT GR1 and GR13, the padding of a shorter record; GR14, Segmentation) and the syntax rules are
not the unit's. 22 units are `excluded`, `ccvs-scaffolding`: the file-building step whose one check is the program's own count of
the records it wrote or released (`WRITE-COUNTER`, `XRECORD-NUMBER`, `UTIL-CTR`), or that checks nothing (ST115A's FILE-CREATE),
and the USE AFTER STANDARD ERROR or EXCEPTION declarative that reports any I-O error of an open mode and stops the run; neither
checks a statement's result, and the SORT units of the same program read the file the build wrote. The refuter is a second
extraction sharing no code with the first (its own fixed-form reading, PAR-NAME moves, procedure ranges, phrase reading, SAME
clauses and rule table read from the catalog by locator), and it refutes a proposal whose statement is not tied to every move of
the unit as well as one whose rows differ: 313 checked, 0 refuted; given every proposal's rows swapped for another statement's, it
refuted 313 of 313, and given another program's statement with its own rows, 313 of 313.

**Stage 4: the Communication and Report Writer modules**. The 84 open units of CM101M to CM303M and
RW101A to RW302M, none in a program that sets an ANSI-REFERENCE, are adjudicated to `rows`. A CM unit's test executes Communication
statements and reads back data items of a communication description entry; its statements are those between the previous unit's
`PAR-NAME` move and its own (CCVS names the test after running it) or, when there are none, between its own move and the next
(CM202M's RECEIVE tests name the test first), with each paragraph that region PERFORMs. It maps to the rules each statement, as
written, invokes (ACCEPT MESSAGE COUNT GR1-2; ENABLE and DISABLE by their INPUT, INPUT TERMINAL, I-O TERMINAL or OUTPUT phrase and
WITH KEY, §1985:XIV.3.3.4 GR6, §1985:XIV.3.2.4 GR7; RECEIVE by its CD's kind and its MESSAGE or SEGMENT phrase, §1985:XIV.3.5.4 GR8;
SEND by its indicator, identifier-2, ADVANCING and REPLACING phrases, §1985:XIV.3.6.4 GR9), the rules of each CD item the test sets
for the statement to interpret (the queue names, §1985:XIV.2.2.4 GR4; an output CD's destination count, text length and symbolic
destination, §1985:XIV.2.2.4 GR17), and the rules of each CD item it reads back: a status key adds its CD kind's rule
(§1985:XIV.2.2.4 GR13, GR21 or GR34) with §1985:XIV.2.2.5 and its table, an error key §1985:XIV.2.2.4 GR22 with §1985:XIV.2.2.6 and
its table. A CD item is read by its clause or, for a record described under the CD, by its character positions in the CD's area.
An RW unit's test reads LINE-COUNTER or PAGE-COUNTER after INITIATE or GENERATE statements, or inspects the report a TERMINATE ends;
its region also covers the unit's CCVS sub-tests (`MOVE 2 TO REC-CT`), and a test with no statement of its own reads the state the
previous unit's statements left. INITIATE maps to its format and §1985:XIII.4.4.4 GR1; GENERATE to its format, GR2 (GR1 for a
report-name), GR4 (§1985:XIII.4.3.4 GR4: page heading and footing on a page advance), GR5 and GR6, the TYPE clause's processing of
each group it may present (§1985:XIII.3.20.4 GR11 and GR12 for the detail group), each group's presentation rules table with the
rules of its table row (§1985:XIII.3.10.8 GR6, §1985:XIII.3.10.7 GR4, §1985:XIII.3.10.9 GR5 among them), the LINE NUMBER rules its
groups use (§1985:XIII.3.15.4 GR4 for a relative line) and the PAGE clause rules (§1985:XIII.3.8.4 GR2 when a phrase is omitted);
TERMINATE to its format, GR1 and §1985:XIII.4.7.4 GR3 with the same presentation and the COLUMN NUMBER, SOURCE and VALUE rules of the
printed items. A LINE-COUNTER read adds §1985:XIII.3.5.6 GR1, GR4 and GR6, a PAGE-COUNTER read §1985:XIII.3.5.5 GR1, GR4 and GR5.
A run test's rows hold no syntax rule. The five OBSOLETE flags are `rows` too: CM303M's two WITH KEY flags take every row of their element,
all of it the flagged statement's; RW302M's three flags describe TFIL, a sequential file, so each takes its element's chapter VII
candidates (the relative and indexed chapters' rows describe their own modules' files; §1985:IX.2.8.3 GR1 shows how such a row
points back at chapter VII). Each tranche's refuter is a second extraction sharing no code with its adjudicator (its own line reader,
CD layout, report-section reading and rule table looked up in the catalog by locator): CM 53 checked, 0 refuted; RW 31 checked, 0
refuted; given every proposal's rows swapped for another's, or with one row dropped, each refuted every proposal.

**Stage 4: the Source Text Manipulation module**. The 109 open units of SM101A to SM208A are
adjudicated: 103 to `rows`, 6 `excluded` (`nist-deleted`). A unit's test checks text a COPY or REPLACE statement placed: a data
item a copied entry describes, a value copied procedure text stores, a record of a file a copied entry describes. Its region is
the CCVS paragraphs of its test number (COPY-TEST-3, COPY-DELETE-3, COPY-FAIL-3, COPY-WRITE-3; REP-INIT-2, REP-TEST-2-0) in the
program holding its `PAR-NAME` move, with the paragraphs they PERFORM; a COPY whose library text opens with a numbered CCVS
paragraph (SM206A's KP004 begins PST-INIT-004) starts that paragraph where it stands. Its statements are a COPY or REPLACE in
the region; a COPY before the Procedure Division whose resulting text (library text after REPLACING, with the entry it completes,
`77 RCD-1 COPY K1W01`) holds a name the region uses (`DATA RECORD IS TST-TEST`, `SAME AREA FOR TEST-FILE`), or whose text is
DECIMAL-POINT IS COMMA when the region uses an item described with the comma; copied procedure text no test's region holds (the
paragraphs of SM101A's `COPY K1SEA`, which the program falls through) when it stores into a name the region uses; and, for a test
of a file the chain's earlier program wrote (SM102A reads SM101A's output, SM104A SM103A's, SM202A SM201A's, SM204A SM203A's),
the statements of the writer's tests that WRITE it. Each COPY maps to its format and §1985:XII.2.4 GR1, GR2, GR3, GR8 and GR9;
REPLACING adds GR5, GR6, GR10 and GR11, and GR4 when an operand to the left of BY is an identifier, word or literal
(§1985:XII.2.4 GR4); comment or blank lines in the library text add GR6 (its last sentence holds without REPLACING); a debugging
line in the library text or the pseudo-text adds GR7; OF or IN library-name adds §1985:XII.2.3 SR1, the one syntax rule that
says what the phrase does. Each format 1 REPLACE maps to its format and §1985:XII.3.4 GR1, GR3, GR6, GR9 and GR10, with GR2 when
the region's text after its REPLACE OFF holds a pseudo-text-1, GR4 a COPY in its scope (§1985:XII.3.4 GR4), GR7 comment or
blank lines in its scope or pseudo-text, GR8 debugging lines there, and GR11 a pseudo-text-2 that introduces lines
(§1985:XII.3.4 GR11); the rows the unit's own reference names join them (SM208A's SR4, SR5 and SR6, SM206A's SR8). A test
whose region holds COPY only on comment lines (CCVS's COPY WITHIN NOTE, SM104A's COPY-TEST-1 and 2) checks that the line is not
processed: §1985:IV.7.2.4. A unit of a chain file names both programs' tests (SM103A's COPY-TEST-1 is SM103A's DECIMAL-POINT
test and SM104A's comment-line test) and maps to both, the overclaim side. Six units are `excluded`, `nist-deleted`: SM206A's
PST-TEST-008 and PST-TEST-11 and SM208A's REP-TEST-7, which their goldens report TEST DELETED, and PST-TEST-11-1 to 11-3, which
follow PST-DELETE-11's GO TO CCVS-EXIT and which no statement names. The refuter is a second extraction sharing no code with the
adjudicator (its own column reader, statement reader, operand pairs, numbered-paragraph regions, writer chains and phrase
table), and it refutes a proposal that omits a statement its own reading ties to the unit as well as one whose rows differ: 109
checked, 0 refuted; given every proposal's rows swapped for another's, one row dropped, one claimed statement dropped or swapped
for another program's, or the unit called deleted, it refuted 103 of 103 each time. The same reason swept over
every golden: ten more whole units NIST ships deleted, their source reaching the DE-LETE paragraph unconditionally (IX216A's
WRITE-TEST-GF-04, NC105A's MOVE-TEST-176 to 178, NC247A's MOV-TEST-F1-5, RL117A's REL-TEST-1 and 2, RL118A's REL-TEST-1 and 4,
RL205A's REL-8X-TEST-1; the four NC units had mapped mechanically by their reference), are `nist-deleted`, the refuter's
golden and reachability reading agreeing on all ten. NC174A's SWH-TEST-7 is not: its checks are NIST optional-code lines (`A`
in the indicator area), so an X-card selection, not the shipped source, decides whether it runs; nor are a deleted sub-test
of a unit that otherwise runs (SQ106A, IC227A).

**Stage 4: each file's own program**. The reader read a chain file whole, so the 38 files
whose later programs are corpus files of their own listed those programs' units a second time and joined a paragraph name
both programs use (ST101A's SORT-TEST-1 with ST103A's) into one unit with both programs' lines; the Sort-Merge and Source
Text Manipulation tranches had adjudicated such units to both programs' statements. `crosswalk.own_program` now reads each
file's own program (the mechanical map above). Of the 89 adjudicated entries this moved, 74 were the follower's units in its
leader's file and are gone: 72 repeat the follower's own adjudicated entry with the same rows, and two (RL109A REL-TEST-003,
RL208A REL-TEST-014) were held to the leader's ANSI-REFERENCE, which the follower's text never moves, so their own files'
units stay open. The 15 joined units keep the leader's line and lose the clauses naming the follower's statements, with
the rows only those clauses gave: ST101A's ten and ST119A's BAD-FILE lose the follower's USING and GIVING rules
(§1985:XI.4.4.4 GR9, GR12), SM103A's COPY-TEST-1 and 2 the COPY-on-comment-lines row of SM104A's tests, SM201A's
COPY-TEST-11 the REPLACING GR4 of SM202A's, and SM101A's COPY-TEST-8 only the clauses. A follower's basis that named its
predecessor's GIVING sort by a line of the leader's file (48 entries of six followers: `at line 646 of ST101A`) names the
statement's own program and line (`at line 70 of ST102A`).

**Stage 4: the Relative I-O module**. The 165 open units of RL101A to RL302M, 92 of them under no
ANSI-REFERENCE, are adjudicated: 163 to `rows`, 2 `excluded` (`ccvs-scaffolding`). A unit's test executes
input-output statements on a relative file (its file control entry says ORGANIZATION IS RELATIVE) and checks their effect: the
records read back, the I-O status, the invalid key or at end branch taken, the count a USE procedure kept. Its region is the
CCVS paragraphs of its test number in the file's own program (REL-INIT-009, REL-TEST-009-R and REL-TEST-009-2; RL107A's
TEST-13-INIT, TEST-13 and TEST-13-EXIT for REL-TEST-013), with each paragraph the region PERFORMs, or PERFORMs THRU, outside the
CCVS scaffolding; when no relative-file statement of those paragraphs runs before the region's first check (its first IF, or
PERFORM of PASS, FAIL, PRINT-DETAIL or DE-LETE; a statement in a paragraph a PERFORM ahead of that check executes counts), the
region reaches back to the nearest paragraph before it that holds one, since the check reads what an earlier statement did: RL211A's
REL-TEST-2 to 6 hold no statement and check the record their loop's REL-INIT-1 read, and its REL-TEST-002-2 checks the number of
the last record REL-INIT-1 read before the at end condition, the CLOSE of its REL-WRITE-002 running only after the check (a
region that counted that CLOSE would drop the READ and at end rows the unit witnesses); a unit whose `PAR-NAME` move lies in
a declarative procedure (RL113A's RL-FD2-01-01, a USE procedure that must not run) is that procedure's section. It maps to each
relative-file statement's format and every general rule of its section (OPEN, CLOSE, READ, WRITE, REWRITE, DELETE, START:
§1985:VIII.4, the overclaim side, as the IF tranche), the invalid key condition for an INVALID KEY phrase (§1985:VIII.1.3.5),
the at end condition for an AT END phrase (§1985:VIII.1.3.6), the RECORD clause's format and general rules for a file whose
RECORD clause is variable (§1985:VIII.3.2.4 GR5 takes it from §1985:VII.3.8.4), the I-O status for a FILE STATUS item the region
reads (§1985:VIII.1.3.4), and the USE statement's format and general rules (§1985:VIII.4.8.4) for a USE procedure applying to a
file or open mode of the region whose data items the region reads or which reports the test's result itself (RL119A's checks
the status the failed OPEN set). The rows of the unit's own reference join them when it is chapter VIII's or a chapter VII
record-description clause the relative file description entry takes from chapter VII (§1985:VIII.3.2.4 GR2 to GR6): NIST's
`VIII-31 3.8.4` (chapter VIII has no 3.8) is the RECORD clause, and a chapter VII reference to another section (`VII-3 1.3.4`,
the sequential module's file position indicator; `VII-26 4.5.4`) is not the unit's, its relative counterpart read from the
statements. RL116A's and RL118A's REL-TEST-009 are `excluded`, `ccvs-scaffolding`: CCVS names the test while it builds a file
and the next unit renames it before any check, so the golden never reports it and its paragraph holds no IF and performs no
PASS, FAIL or PRINT-DETAIL. RL302M's four OBSOLETE flags describe TFIL, a relative file, so each takes its element's chapter VIII
candidates and the chapter VII rows of the clause the chapter VIII rule defers to (§1985:VIII.2.6.3 GR1 for RERUN, §1985:VIII.3.2.4
GR3, GR4 and GR6 for DATA RECORDS, LABEL RECORDS and VALUE OF), not the sequential module's own I-O-CONTROL paragraph or file
description entry rows nor the indexed or sort modules'. RL109A's REL-TEST-003 and RL208A's REL-TEST-014, open again since each file's own program was read, map by their own statements. The refuter is a second extraction sharing no code with the adjudicator (its own
fixed-form reader and end program cut, tokenizer, paragraph table, test-number reading, statement and phrase scan, USE reading
and reference reading, its rows looked up in the catalog by locator): 165 checked, 0 refuted; given every proposal's rows
swapped for another's, one row dropped, or each disposition flipped between `rows` and `excluded`, it refuted 165 of 165 each
time. With the first-check reach-back both re-derive the 161 statement units (the 4 flags have no region): 0 refuted, the three
controls 161 of 161 each, and the entries the earlier rule wrote refuted for exactly the 9 it changed (RL107A's REL-TEST-003, 009,
011, 013, 017 and 026, RL116A's REL-TEST-2, RL211A's REL-TEST-002 and 002-2), each gaining rows and losing none.

**Stage 4: the Sequential I-O module**. The 484 open units of SQ101M to SQ303M, 407 of them under
no ANSI-REFERENCE and 6 OBSOLETE flags, are adjudicated: 468 to `rows`, 16 `excluded` (`ccvs-scaffolding`). The reading is the
Relative I-O module's with the sequential module's chapter (§1985:VII.4): a unit's test executes OPEN, CLOSE, READ, WRITE or REWRITE
statements on a sequential file (an FD whose file control entry says no ORGANIZATION or ORGANIZATION IS SEQUENTIAL) and checks
their effect. Its region is narrower than the Relative I-O module's because SQ programs number several tests alike (SQ114A's
OPEN-TEST-GF-01, WRITE-TEST-GF-01 and READ-TEST-GF-01): the run of paragraphs whose names begin with the unit's first word and
carry its test number (a sub-unit's own numbers first), with the unnumbered paragraphs between two of them (SQ114A's
RECORD-CHECK), the run nearest the unit's `PAR-NAME` move; a unit whose first word no paragraph shares (SQ132A's CLOS-TEST-01,
whose paragraph is CLOSE-TEST-01) takes the paragraphs of its number. The first-check reach-back, the PERFORMed paragraphs and the
declarative reading are the Relative I-O module's, except that a declarative region's statements on CCVS's report file (the
declarative's copy of the report routines, DECL-PRINT-DETAIL and DECL-WRITE-LINE, writes it) are CCVS's, not the test's; a
test's own WRITE of the report file (SQ101M's and SQ201M's ADVANCING and LINAGE tests) is its statement. It maps to each
statement's format and every general rule of its section, the RECORD clause's format and general rules (§1985:VII.3.8.4) for a file whose
records vary (RECORD VARYING, RECORD CONTAINS integer-2 TO integer-3, or a record holding an OCCURS DEPENDING ON table:
§1985:VII.3.8.4 GR10), the PADDING CHARACTER, RECORD DELIMITER, CODE-SET or LINAGE clause of a file of the region
(§1985:VII.2.7.1, §1985:VII.2.8.1, §1985:VII.3.4.1, §1985:VII.3.7.1), LINAGE-COUNTER when the region reads it (§1985:VII.1.3.7),
the file control entry for an OPEN of a file SELECTed OPTIONAL (§1985:VII.2.3.4 GR2), the I-O status for a FILE STATUS item
the region reads (§1985:VII.1.3.5), the USE statement as the Relative I-O module's (§1985:VII.4.6.1), and the rows NIST's own reference
names in chapter VII (SQ125A's and SQ131A's `1.5.3(1)A` names no held section and adds none). A region with no check of its
own whose sequential-file statement a USE procedure follows (it applies to the statement's file or open mode), where that
procedure reads the file's FILE STATUS item and performs a PASS or FAIL itself, is checked by that procedure, and the
procedure's reads are the region's: SQ129A's OPEN-TEST-01 (an OPEN INPUT of an absent file, status 35 checked by the INPUT
procedure), SQ212A's REWRITE-44-1 and 44-2 (status 44 checked by the procedure on SQ-VS7; their golden never reports them
because the conforming run stops after the first status-44 WRITE), and the reported SQ125A SEQ-TEST-OP-02,
SQ147A READ-TEST-01, SQ151A WRITE-TEST-01 and SQ229A READ-TEST-01, which so gain the I-O status rows. A procedure that reads
no status and only fails an entry it did not expect (SQ139A's and SQ140A's NOT-DECL-9) checks no statement. The 16 exclusions
are setup steps that never report and that nothing checks (SQ144A's SEQ-TEST-OP-01 to RD-06, SQ228A's SEQ-TEST-OP-01 to RD-05,
SQ136A to SQ140A's SEQ-TEST-OP-01). SQ302M's and SQ303M's six OBSOLETE flags describe sequential files, so
each takes its element's chapter VII candidates and none of the relative, indexed or report writer modules'. The refuter is a
second extraction sharing no code with the adjudicator (its own reader, end program cut, file table, test-run reading,
statement scan, USE and reference reading, rows by locator): 484 checked, 0 refuted; given every proposal's rows swapped for
another's, one row dropped, or each disposition flipped, it refuted 484 of 484 each time.

**Stage 4: the Indexed I-O module**. The 517 open units of IX101A to IX302M (512 under no ANSI-REFERENCE, one under `IX-2, FILE STATUS`, which names a page and no section, and 4 OBSOLETE flags of IX302M) are adjudicated, all 517 to `rows`; none is excluded (no open unit's golden reports it TEST DELETED, and the 9 whose golden never reports them (IX105A READ-TEST-F2-10, IX106A READ-INIT-RL, READ-INIT-IX., REWRITE-TEST-005-01-1 and REWRITE-TEST-GF-02I, IX202A RWRT-TEST-GF-01, IX204A WRITE-TEST-001, IX208A START-TEST-GF-07, IX211A READ-TEST-F1-004) each hold an IF or a PASS, FAIL or PRINT-DETAIL in their region). The indexed module is chapter IX of the held text, not chapter VIII (the relative module). The reading is the tenth step's, with the chapter taken from the file's own organization: an indexed file (ORGANIZATION IS INDEXED, or the word INDEXED alone as IX103A's SELECT has it) takes §1985:IX.4.2 to IX.4.9 (CLOSE, DELETE, OPEN, READ, REWRITE, START, USE, WRITE), a relative file §1985:VIII.4 and a sequential file §1985:VII.4, so IX106A, which runs one file of each, maps each statement to its own file's module, and its bases name the modules its rows are in. IX106A's REWRITE-TEST-GF-01 names the REWRITE of the relative file whose INVALID KEY branch moves it (line 1130): its region is test REWRITE 1 from the paragraph REWRITE-TEST-GF-01 on, with the relative and indexed READs that feed it, not the paragraphs after the statement alone. The region is the tenth step's run of paragraphs of the unit's first word and test key, the key now being the file token (F1, F2) and the test numbers (READ-TEST-F1-01 and READ-TEST-F2-01 are different tests). It maps to each statement's format and every general rule of its section; the invalid key condition (§1985:IX.1.3.5) for a statement with an INVALID KEY phrase and the at end condition (§1985:IX.1.3.6) for a READ with AT END; the RECORD clause (§1985:VII.3.8.4, through §1985:IX.3.2.4 GR5) for a file whose records vary; the ALTERNATE RECORD KEY clause (§1985:IX.2.5) for a statement on a file that has one; the I-O status (§1985:IX.1.3.4) for a FILE STATUS item the region reads; the USE statement (§1985:IX.4.8) as the ninth step, and the rows NIST's reference names in chapter IX. The files CCVS owns are not the test's: the report file (the FD of PRINT-REC and DUMMY-RECORD) and RAW-DATA, the X-card file the terminating routines read and rewrite, including the declarative's copy of them. IX302M's four OBSOLETE flags describe TFIL, an indexed file: each takes its element's chapter IX candidates and the chapter VII rows of the clause chapter IX defers to (§1985:IX.2.8.3 GR1, the RERUN clause; §1985:IX.3.2.4 GR3, GR4, GR6). The refuter is a second extraction sharing no code with the adjudicator: 517 checked, 0 refuted; given every proposal's rows swapped for another's, one row dropped, or each disposition flipped, it refuted 517 of 517 each time.

**Stage 4: the Nucleus module, part 1**. The 1,484 open units of NC101A to NC177A (40 of the 46 NC1* programs; the
other six were adjudicated earlier) are adjudicated: 1,411 to `rows`, 73 `excluded` (68 `ccvs-scaffolding`, 5 `nist-deleted`).
A unit's test is read as the earlier steps read it, with the Nucleus chapters (§1985:VI.6 for the statements, §1985:VI.5 for the data
clauses, §1985:VI.6.3 for conditions): the paragraphs of its test family (a prefix word and the first two id tokens of the paragraph
holding its `PAR-NAME` move; an INIT paragraph numbered by its last token belongs to the test of that number; a one-token id does not
absorb a longer id that holds another unit's `PAR-NAME` move, NC136A's TEST-2 and TEST-2-2), narrowed for a family of more than ten tests
to its own paragraphs, the family's INIT paragraph and its `-0` paragraphs (NC126A's level-number tests, NC106A's 21 SUBTRACT results);
where no family exists, the lines from the previous unit's move to its own (the test before its write paragraph) or to the PERFORM
PRINT-DETAIL after it (the test after the move). CCVS scaffolding is not the test: the moves to report items (the breakdown items of
NC126A included), PASS, FAIL, PRINT-DETAIL, DE-LETE, INSPT, BREAKDOWN-PARA and END-ROUTINE performs, the GO TOs among a test's own paragraphs
and to the section end, and the readback in a `-FAIL-` paragraph. The statements left are the subject, picked from the feature words
(`ADD`, `SET ... UP BY`) else the statements that are not setup; a test of nothing but IFs checks the statement of its INIT or `-0`
paragraph, and one with no statement of its own reaches back as in the Relative I-O module. The rows are the subject's section (format and
general rules, §1985:VI.6), the phrases and clauses it writes (ROUNDED §1985:VI.6.4.1, ON SIZE ERROR §1985:VI.6.4.2 with the conditional
statement §1985:IV.6.4.2.1, the arithmetic statements §1985:VI.6.4.4, overlapping operands §1985:VI.6.4.5 when a sending item is a
receiver, multiple results §1985:VI.6.4.6), the kinds of condition an IF applies (§1985:VI.6.3 and its subclauses: relation, class,
condition-name, sign, switch-status, abbreviated, complex, and the arithmetic expression §1985:VI.6.2 when a binary operator is
written; a sign before a literal is not an operator), subscripting §1985:IV.4.3.8.2 with the OCCURS clause §1985:VI.5.8 of each table item
referenced, and the data clauses the region's items carry (PICTURE §1985:VI.5.9, VALUE §1985:VI.5.15, USAGE, SIGN, SYNCHRONIZED, JUSTIFIED,
BLANK WHEN ZERO, REDEFINES). The 311 units whose ANSI-REFERENCE names one of the held lexical, subscripting or SIGN sections also take that
section's own rows (at most 20) with the rows their statement earns, and a unit with no statement of its own (a figurative or comment line read on
the report) takes those alone; NC127A's two tests of a program written in lowercase also take §1985:III.2 p331 (NOTE 2: "each lowercase
letter is equivalent to the corresponding uppercase letter" except in nonnumeric literals), the rule both compare under; NC113M's margin tests are a visual check and take the reference format
(§1985:IV.7.1), every syntax rule of §1985:IV.7.2 and §1985:IV.7.3.3. 68 units that the golden never reports and whose region
holds no IF and no PERFORM of PASS, FAIL, PRINT-DETAIL or DE-LETE (the INIT paragraphs of tests nothing follows, NC107A's NOTE-TEST-1 whose test
body is commented out, which the golden prints without a verdict) are `ccvs-scaffolding`; 5 units whose test control never reaches or whose golden says TEST DELETED are
`nist-deleted` (NC106A's SUB-TEST-F1-25 - 26, NC138A's SEP-TEST-008, NC139A's IND-TEST-006, NC176A's ADD-TEST-F1-24 TO F1-45, NC174A's SWH-TEST-7).
A unit the golden prints under another unit's name because its PAR-NAME move sits in the failing branch (NC173A's DIV-TEST-F3-20-7 to
24-7, NC177A's ADD-TEST-F2-3-2) still checks its region and stays `rows`. The refuter is a second extraction sharing no code with the
adjudicator (its own reader, data division, windowing, statement scan, exact row set): 1,484 checked, 0 refuted, after the first
comparison refuted 360 and each disagreement was settled by reading the source and fixing the side that was wrong (the adjudicator lost a
PICTURE after a continued VALUE literal, counted a unary sign as an operator and merged TEST-2 with TEST-2-2; the refuter stopped
reading at a commented IDENTIFICATION DIVISION, bled one test's window into the next and read a typo'd paragraph name as the family).
NC139A's IND-TEST-001 is the one unit settled by hand on the refuter's reading (its tests are subscripted MOVEs checked by a shared
routine, so MOVE, subscripting and OCCURS are its rows); given every proposal's rows swapped for another's, one row dropped, or each
disposition flipped, the refuter refuted 1,484 of 1,484 each time.

**Stage 4: the Nucleus module, part 2**. The 916 open units of the Nucleus programs NC2xx, NC3xx and NC4xx (906
paragraph units and the 10 OBSOLETE flags of NC302M and NC303M, in 39 of their 49 programs) are dispositioned: 903 to `rows`, 13
`excluded` (`ccvs-scaffolding`), 11 of the exclusions by the map's NOT USED rule. A unit's region is the words-agree window (from the last other unit's `PAR-NAME` move before the
unit's first to the first after its last, cut at CCVS-EXIT), widened to the test group for a sub-unit named `STEM-n-m` and to the
run of units sharing a name prefix and the first eight characters of FEATURE, since one statement a run's first unit executes
is checked by the units after it (NC202A's ADD CORRESPONDING); literals are blanked per physical line. Its rows are: for a
statement the unit's words or program prefix name and the region applies, the rules NIST's reference names when it names rules,
the statement's format when the unit is format-keyed, else every row of the statement's section (a page-only cite takes the whole
section, as NC240A's TH1-TEST-GF-2); for a concept or clause the unit's feature or reference names (qualification
§1985:IV.4.3.8.1, subscripting §1985:IV.4.3.8.2, reference modification, continuation §1985:IV.7.2.2, the relation, class,
condition-name, switch-status, sign, complex and abbreviated conditions of §1985:VI.6.3, CORRESPONDING §1985:VI.6.4.3, OCCURS,
REDEFINES, RENAMES, SEARCH's and SET's sections), the rows of the reference else of the concept's section, each gated on the
concept's application in the region, and a unit whose gate fails is held, never guessed. A reference naming a section whose concept
the test does not apply (NC238A SCH-TEST-F2-10's §1985:VI.6.2) is dropped only beside a statement claim. Two numbering facts
were found and handled in the adjudicator, not in `crosswalk.py`: NIST's 4.3.8.3 (reference modification) is the held text's
§1985:IV.4.3.8.4, the 1989 amendment having inserted 4.3.8.3 Function-Identifier (§1985:IV.4.3.8.3.1), as chapter VI's ENTER
shift, and the references `VI-16 4.5.4 GR5/7` (GR5 and GR7), `IV-21 & II-15 4.4.2` (chapter II is not in the catalog; its page
IV-21 is subscripting), `VI-121 6.21.6` (no such held SEARCH subsection) and `VI-943` (an unresolvable page, read as INSPECT)
are read by hand. A reported unit is a test even when its golden omits it, if the program checks it. The 13 exclusions are NC235A
INIT-TBL-TH309 and NC246A INIT-TABLE (they only print the table the program built, a remark with no PASS, FAIL or INSPT, adjudicated)
and the 11 reserved test numbers NC250A and NC252A write as NOT USED (NC250A IF--TEST-44, 45, 57, 58, 62, 70 and 119, NC252A
COMP-TEST-39 to 42), which the map excludes itself. The words-agree region is the wrong reading for a reserved number: the window of
the last number of a NOT USED run runs on into the next test's code and finds its statement there, so the adjudication first
mapped six of them to that statement's rows; the map's rule (above) decides them from the NOT USED line alone, and `--check`
refuses any other disposition of one. The refuter is a second extraction sharing no code with the adjudicator (its own reader,
windows, statement scan, hand-written reference table, rows from the inventory): 916 checked, 0 refuted; given every proposal's
rows swapped for another's (916), one row dropped (909) or each disposition flipped (916), it refuted all of them; it shared the
window reading, and so passed the six.

**Stage 4: the Segmentation module**. The 345 open units of SG101A to SG303M, 5 of them OBSOLETE flags (SG302M's
and SG303M's), are adjudicated: 339 to `rows`, 6 `excluded` (`ccvs-scaffolding`). The reading is the Sequential I-O module's with chapter
XVI. A unit's region is the paragraphs from the one named for it (the nearest at or before its `PAR-NAME` move; where a test's move
sits inside CCVS's report routines, the SG104A to SG106A shape, the routine names mark the scaffolding) through the first paragraph
at or after the move that PERFORMs PRINT-DETAIL, and its reach is the region plus, transitively, every paragraph or section a PERFORM,
GO TO or ALTER in it names (a PERFORM THRU whose last name comes first in the source, SG202A's `P4501 THRU P0003`, names only its two
ends), less CCVS's routines and the other units' own paragraphs and report paragraphs. The rows are those the reach could invoke
(the overclaim side: a row is cleared only when a cleared test witnesses it). Always the section header format (§1985:XVI.3.2.2), the
segment-number range (§1985:XVI.3.2.3 SR1), the rule that sections of one segment constitute it (§1985:XVI.3.2.4 GR1) and the
segmentation-module level rule (§1985:XVI.1.4.1); a section reached with no segment-number adds §1985:XVI.3.2.3 SR2; a section of the
reach other than the unnumbered section the tests run in adds the fixed classes (§1985:XVI.3.2.4 GR2, §1985:XVI.1.4.2, and
§1985:XVI.2.3.4 GR3 when the program has no SEGMENT-LIMIT clause) or the independent class (§1985:XVI.3.2.4 GR3, §1985:XVI.1.4.3); with a
SEGMENT-LIMIT clause, its format and rules (§1985:XVI.2.3.2) and the permanent or overlayable fixed rules for the numbers below or from
the limit up to 49; a transfer, explicit or by falling into the next section, between sections of different effective segment-numbers
(an omitted number is 0) adds the segment-change rule and, into an independent segment, the initial-state rows of §1985:XVI.1.4.3; an
ALTER adds the ALTER restriction (§1985:XVI.3.3.1), a PERFORM the range restriction for its performer's class (§1985:XVI.3.3.2: p1, -1
and -2 for a non-independent performer, p2 and L2.1 and L2.2 for an independent one), and a SORT whose input or output procedure
contains the reach the SORT restriction (§1985:XVI.3.3.4) with the sort step's rows (§1985:XI.4.4.2 and the SORT general rules, the
RELEASE and RETURN formats). The 6 exclusions are error exits that hold no IF and no PERFORM of PASS and that the golden never lists: the
RETURN-ERROR paragraphs of SG104A, SG105A and SG106A, and SG204A's TERMINAL-1 to TERMINAL-3 (premature end of file). The five flags take
their element's chapter XVI candidates for the entry they describe (a section header with a segment-number, or SEGMENT-LIMIT) and none of
the other modules'. The refuter is a second extraction sharing no code with the adjudicator (its own fixed-form reader, token stream,
paragraph table, statement scan and reach, rows by locator): 345 checked, 0 refuted; given every proposal's rows swapped for another's,
one row dropped, or each disposition flipped, it refuted 345 of 345 each time.

**Stage 4: the Debug module**. The 219 open units of DB101A to DB305M, 5 of them OBSOLETE flags (DB302M to DB305M), are
adjudicated: 211 to `rows`, 8 `excluded` (4 `ccvs-scaffolding`, 4 `nist-deleted`). The region is the paragraphs after the previous unit's
report paragraph through the unit's own report (DB105A, whose tests are numbered by procedure, uses this reading throughout; the other
programs name a paragraph per test). The debugging sections that matter to a unit are those whose operand the region's text (including
the literals it moves and the REDEFINES aliases of its items) names, or ALL PROCEDURES; when the program has no WITH DEBUGGING MODE clause
(DB103M) or says its object time switch is off (DB102A) every section matters, as the test is that none runs; and a region that names no
operand matters to the sections that store an item it reads. Rows: the WITH DEBUGGING MODE clause (§1985:XV.2.1.2, and
§1985:XV.2.1.3 GR1 or, with no clause, GR2), the object time switch (§1985:XV.1.3.4), the USE FOR DEBUGGING statement
(§1985:XV.3.2.2, §1985:XV.3.2.3 SR1 and SR6), the rule of each operand kind that section names (§1985:XV.3.2.4 GR2 file, GR3 procedure,
GR4 ALL PROCEDURES with SR7 and SR8, GR5 ALL REFERENCES, GR6 identifier, GR8 cd-name; SR9 and SR10 for an identifier, the latter for a
table), the loop rule (§1985:XV.3.2.4 GR7) for a PERFORM that iterates, and, for the DEBUG-ITEM fields the region consumes (read directly,
copied by a declarative's MOVE, or supplied by an ALL PROCEDURES section), SR11, §1985:XV.1.3.2 and §1985:XV.3.2.4 GR10 to GR15
(by field); and the statement GRs, GR16 to GR22, by the statement the monitored operand meets in the program (an ALTER or GO TO naming it, a PERFORM,
a SORT or MERGE procedure, a USE procedure, fall-through into it), with GR23 and GR24 for a file, cd or identifier whose fields are consumed;
a debugging line (a D in column 7) adds §1985:VI.7.3. The 4 `nist-deleted` units (DB201A's SUBSC-TEST-1E and 1F, QUAL-TEST-5D and 5E)
are paragraphs that PERFORM DE-LETE and that the paragraph before falls into, so NIST ships them deleted; the 4 `ccvs-scaffolding`
(DB104A's SORT-IN and SORT-OUT, DB202A's CLOSE-TEST-1C, DB205A's ACCEPT-TEST-1-1A) are the delete paragraphs the paragraph before ends in
a GO TO past, which nothing reaches and which report nothing. The five flags take the USE FOR DEBUGGING rows for the operand their
section names. The refuter (its own reader, token stream, section parse and reach): 219 checked, 0 refuted; swapped 219 of 219, dropped
219 of 219, flipped 219 of 219.

**Stage 4: the Inter-Program Communication module**. The 92 open units of IC101A to IC401M are adjudicated to `rows`.
The reading is the Sequential I-O module's with chapter X (§1985:X.5): a unit's test CALLs, CANCELs or EXITs a program or touches a sequential
file from a called or containing program. A CALL's target (a literal, a data-name's moved values, a program of the file or of the
corpus) runs its statements as the caller's unit; the callee's USING header adds §1985:X.5.1, its Linkage Section §1985:X.4.1, a
CANCEL or a callee with Working-Storage or the INITIAL attribute §1985:X.2.4, COMMON or INITIAL §1985:X.3.1, nesting §1985:X.2.1 to
X.2.3 and X.2.5, EXTERNAL §1985:X.4.5 and X.1.3.4, GLOBAL §1985:X.4.6 and X.1.3.3 (with X.4.2 for a file and X.4.3 for an item), a
GLOBAL USE procedure §1985:X.5.5. A contained program sees its ancestors' GLOBAL files; a paragraph numbered 0 is setup and does not
break a run; a locator's rows are the union of its own and those filed beneath it (`under(X.2.3)` alone drops the FMT and GR rows).
The refuter shares only the reference grammar: 92 checked, 0 refuted; swapped, dropped and flipped controls 92 of 92 each.

**Stage 4: the obsolete elements**. The 51 open units of OBNC1M, OBNC2M, OBSQ1A, OBSQ3A, OBSQ4A and OBSQ5A are
adjudicated to `rows`. OBSQ is the Sequential I-O module's with the Appendix C.1 rows of each unit's element (LABEL RECORDS §1985:VII.3.6, DATA
RECORDS §1985:VII.3.5, VALUE OF §1985:VII.3.9, MULTIPLE FILE TAPE §1985:VII.2.11). OBNC's statements are ALTER (§1985:VI.6.7), a
GO TO in a paragraph an ALTER names (it adds the ALTER rows) or with no procedure-name (§1985:VI.6.15), STOP (§1985:VI.6.24), and
PERFORM of a test paragraph (§1985:VI.6.21), each with its C.1 candidates; a qualified procedure-name adds qualification's rule 6
(§1985:IV.4.3.8.1), a numeric paragraph-name §1985:IV.4.2.2.1.1.3; comment-only units take §1985:IV.7.2.4 and DATE-COMPILED
§1985:VI.3.4. The refuter is independent: 51 checked, 0 refuted; swapped, dropped and flipped controls 100% each.

**One NIST map**: the 16 `nist:` test-refs of 15 inventory rows (the IF, NC and SQ programs their rows exercised)
are removed from their `test-ref` fields, and `inventory-schema.json` has no `nist` form, so the ref grammar of every reader (the
generator-side `inventory_schema.py`, `audit_annex_a1.py`) refuses `nist:<program>` as an unknown
form, and `completeness.py` has no `nist-only` kind. The crosswalk (`tests/nist/crosswalk/<program>.json`) is the one map from a NIST
program to the rows it exercises: an inventory row never names a NIST program, and a NIST program's rows are read from its file.

**The NIST axis** is `crosswalk.py` `unmet(edition)`, the NIST term of `suite_status.py`: every `open` unit, every `unenumerated` site
and every `rows` unit with an observable row no cleared test, determination or derivation witnesses (`unsubsumed`). The verdict line
reads `=== CROSSWALK 85: <owed> of <ISO-language units> units owed (...; <n> unenumerated sites; <n> more awaiting an implementation) ===`.

**Units on documented-non-support rows**: a row whose verdict is DOCUMENTED-NON-SUPPORT has witness
`non-support` (`obligations.py`): no program can observe it until WiseOwl implements it, so no test can be authored and it is never in
`crosswalk.MET` (a unit is never SUBSUMED by it). The rows term leaves such a row out of its `unmet` (`UNOBSERVABLE`); the NIST term
treats the unit alike. A unit whose every unmet row is of this kind is `awaiting` an implementation: it is not in `unmet` (nothing
is owed to the authoring lane, the implementation of the row is the obligation and the row's own GAP carries it) and it is reported
apart on the verdict line and as the status line's own term `awaiting`, so the suite is not COMPLETE while one remains. A unit with any observable row still unmet stays `unsubsumed`. The exit of this section (no unit
`open`, every `rows` unit subsumed) also needs `awaiting` to be zero: NIST's unit of a feature WiseOwl documents as unsupported fails on
WiseOwl, so `tests/nist/` cannot be retired while one remains. A unit maps to a non-support row only when its test can observe what the
row requires, and `crosswalk.py` `UNREACHABLE_ROWS` is the mechanism: a table of the non-support rows no unit can observe, each with its
reason. It holds `1985-GR-VII.4.4.4-9` (READ) and `1985-GR-VII.4.7.4-15` (WRITE): each acts on the end of a reel/unit (§1985:VII.4.4.4 GR9,
§1985:VII.4.7.4 GR15), which never arises because every file is one host path (`docs/conformance/9.1/`). `map_unit` drops a row of the table
from a `rows` unit however wide a clause its reference cites (a unit whose cited rows are all in the table is `open`, not a `rows` unit of
none), and `--check` refuses any `rows` unit or adjudicated site that names one, so a later adjudication cannot reintroduce it; the
crosswalk self-test replays the defect (a unit citing the rules of WRITE maps without GR15). The other seven non-support rows are not in the
table: the ENTER rows (`1985-SR-VI.6.12.3-1`, `-3`, `1985-GR-VI.6.12.4-1` to `-3`) are observable by a unit that uses ENTER, which fails on
WiseOwl (the corpus holds none), `1985-GR-IV.4.3.7-p5` (special alignment) no unit's reference reaches, and IF107A F-WHENCOMP-02 never maps
to `1989-RV-A.2.11.3-1` (it reads no position of the offset) while F-WHENCOMP-01 does: a row joins the table only by a reading of its text
against the units that would name it. IF107A F-WHENCOMP-01 maps to `1989-RV-A.2.11.3-1`, whose departure the owner closed (kb/Work PB191, documented in
`docs/conformance/3/D-UTC-OFFSET.md`): the row's range for the offset hours is 00 through 13 ahead of GMT and 00 through 12 behind
(§1989:A.2.11.3 RV1), the true offset is reported beyond those bounds (+14:00 on a Line Islands host, and -13:00 or -14:00 only through
the `WISEOWL_COBOL_CLOCK` pin, since no host zone is below -12:00), and the unit's CON-OFFSET condition accepts 00 through 13 for either
sign, so it fails only at +14:00. No implementation will ever make it pass, so it does not wait: a non-support row that a landed
owner decision closes is a **closed departure** (kb/Work PB7229). `conformance-suite/closed-departures.json` names each one with its
deciding `kind: decision` note and the conformance document that states the departure; `generate.py` (`load_closed_departures`)
refuses an entry whose row is not DOCUMENTED-NON-SUPPORT, whose decision is no note id or whose document is absent, and the
register's `work.py check` (`closed_departure_problems`) refuses one whose note is not a landed decision (no generated target
reads kb/); `obligations.py` gives the row the witness
`closed-departure` (unobservable, like `non-support`); and the crosswalk's MET admits it as it admits a `determination`. A non-support
row with no entry (the ENTER rows) stays `awaiting`: `awaiting` counts only the units that wait on work. Measured: 0 units are
`awaiting` (IF107A F-WHENCOMP-01 was the one, and is met by the determination).

**What remains after S17 is Stage 3 authoring work, not S17:** witnessing each owed `rows` unit's rows (a cleared 85 test per row, the
authoring lane of section 6.1 and 6.2). The crosswalk's per-program adjudication is complete (every unit `rows` or `excluded`, 6 sites
unenumerated), the one NIST map and the axis are in place, and the count above falls as the suite's tests are cleared.
**The audit** (`harness/crosswalk.py --check`) refuses an unknown row, point, construct or case; a row whose band
excludes 85; a case not accepted (or not flagged) at 85; a `unit` case not naming its construct; a divergent golden
without `differs`; an exclusion without a known reason; a test number written NOT USED that is not excluded; a unit with no disposition.

**"Subsumes and replaces NIST-85"** holds when no unit is `open`, every `rows` and `unit` unit is subsumed, every
divergent unit has its `differs`, and the report reads 100% of the units not excluded, rule-level and unit-level apart,
with the excluded units listed. Only then does §6 step 5 retire `tests/nist/`. The crosswalk's cost
(6,969 units in 442 programs, adjudicated per program with a refuter) is unmeasured, so S3 maps a sample first.

## 7. Releases, versioning and the license

- CI builds per-edition release archives (case files, generated programs, harness, adapters, profiles, README,
  LICENSE) from a tag. Nothing is published until the owner chooses the license (kb/Work PB3159); until then the folder is
  under the repository's Business Source License.
- The README carries the ISO standard's acknowledgment paragraphs verbatim: its Introduction permits reproducing the
  specifications wholly or partly on that condition (`specs/ISO_COBOL_2023.md:1146`, an unnumbered clause that `cite.py`
  cannot check).
- The suite has its own version (`2026.1`); each archive names its edition, suite version and the WiseOwl commit it was
  verified on.

## 8. Order of work

Revision 4 (kb/Work PB6046) orders the work in stages, COBOL-85 first (decision 4), each with a measured exit:
0. **Measure.** `harness/suite_status.py --edition 85` (landed) and the four denominators: rows (each observable 1985 row has a
   cleared accepted test WiseOwl passes at 85), points (every alternative of every 1985 general format, decisions 1 and
   7), NIST (every unit dispositioned and subsumed, §6.3), awaiting (the NIST units whose only unmet rows are documented non-support, §6.3), second compiler (every cleared test has a recorded GnuCOBOL
   verdict, each FAIL classified with a citation). The line prints `=== SUITE 85: COMPLETE ===` only when all are zero, `awaiting` included,
   and the 1985 transcription's text-layer diff leaves nothing for a reader (owner decision; the measure that replaced
   a second full pass, kb/Work PB6135).
   The line names each term, read from its own tool: rows from `obligations.py` (the observable rows no cleared test
   witnesses), second compiler from `measurements.py` (tests with no recorded verdict plus failures with no cause),
   points from `coverage.py` `unmet(edition)`, NIST from `crosswalk.py` `unmet(edition)`, awaiting from its `awaiting(edition)` and the
   transcription from the committed `TEXT-LAYER-DIFF-1985.json`, through `text_layer_diff.left_for_a_reader` (the rows of
   an open class plus the Amendment entries not located: the one count `text_layer_diff.py --check --require-zero` closes
   on); and the tests WiseOwl fails, `wiseowl failures N (unclassified M)`, from `measurements.py` (§5). A term whose tool does not exist yet, or does not yet measure the edition (its `measures(edition)` says so: `coverage.py` for an edition with no general-format catalog, such as 2023), prints `UNMEASURED`, never 0, and keeps the line `INCOMPLETE`; a
   tool that exists and cannot answer fails the line loudly (exit 2), and so does a text-layer result STALE against its
   inputs. The line's figures at a tree are what `python conformance-suite/harness/suite_status.py --edition 85` prints there; this document keeps none.
   THE LINE IS EDITION-GENERAL: `--edition 2002` measures every term at 2002 from the 2002 text and 2002 catalog.
   `obligations.py --edition` takes the edition as a parameter (the witness kinds and §6.1's cuts are one mechanism; a 2002 row's
   header names `2002-<kind>-<clause>` and its test accepts at 2002 alone). `points.py --edition 2002` reads the general formats
   of `specs/ISO_COBOL_2002.md`, which the text-layer backend draws in the one house style (`FIGURE-STYLE.md`) under the heading
   `<clause> General format` the FMT row names (the 1985 rows name their clause without the part numeral: `points.PART_NUMERAL`),
   into `scripts/spec/data/format-points-2002.json`, and `coverage.py --edition 2002 --record` credits the tests accepted at 2002
   into the same per-test files `wiseowl/points/<test id>.json`, which hold one record per edition (a test accepted at two
   editions keeps both). `coverage.FRAME_OVERRIDES` names the grammar rule of each 2002 row its subject does not (`<NAME> statement`
   is `<name>Statement`; `15.<n>.1` is a function call); a row no frame carries is an error at either edition.
   NIST is not a 2002 term (the CCVS85 crosswalk maps 1985 alone, `crosswalk.applies`): `NIST` and `awaiting` print `n/a`, which
   neither fails the line nor reads 0, and the line is COMPLETE when every other term is zero. The transcription term reads
   `TEXT-LAYER-DIFF-2002.json`. The 2002 figures' own readings are in `formats.DECIDED_READINGS` where the drawing cannot be read
   (PDF pages 399 and 213) and the two reader rules the 2002 figures brought: a row that opens with a drawn pair on the margin starts an
   alternative (`formats._alternatives`), and a pair of choice indicators inside a brace is not omittable (§2002:5.1.5.3,
   `points.nullable`).
1. **The pilot** (re-scoped): one slice of about 100 rows end to end with the real tools; its cost per row, per
   test cleared, per test written and per NIST unit sets the stop rule of every later stage (above twice: redesign).
   **Measured** on INSPECT (VI.6.18), the PICTURE clause (VI.5.9), COPY (XII.2) and REPLACE (XII.3), 105 rows:
   the suite witnesses 75 of the 104 observable rows (2 before), 73 rows closed in the whole catalog. Of the 86 tests the
   slice accepts at 85, 34 cleared as they were (lint-clean, WiseOwl PASS, a GnuCOBOL verdict recorded), 21 after a
   mechanical rewrite of each DISPLAY of an unsigned numeric item through a numeric-edited item (output equal to the old
   `.out` under zero suppression, checked by a run), 11 once the lint read the text after REPLACE (a lint defect, not a
   test defect), and 20 stay (15 a numeric DISPLAY the rewrite does not reach: a table item, a multi-line DISPLAY, a
   test with a library text or a second program unit; 3 unclassifiable names, 1 function result, 1 operand `.`).
   Five rows with no test got one written from the text (five tests, each PASS on WiseOwl and GnuCOBOL with the expected
   output derived from the rule). 11 of the 74 NIST INSPECT units of NC115A, NC216A and NC221A were adjudicated to rows.
2. **Clear the existing tests.** A test clears when the portability lint passes, WiseOwl passes it at 85, its expected
   output is the one the 1985 reads recorded for its row, and its GnuCOBOL verdict is recorded; two compilers agreeing
   clear it with no agent. A test the recorded GnuCOBOL failure of which has the cause `non-portable-test` does not clear:
   `generate.py --check` refuses a cleared test with that cause at an edition it is cleared at (`measurements.cleared_non_portable`),
   so the test is withdrawn (`portable: unverified` and a `*> NOT PORTABLE: <reason>` line citing the clause that leaves the
   dependence to the implementor; `NOT PORTABLE AT <edition>:` for a test cleared at other editions, which stays in their
   suites) or its cause is corrected to what the run shows, never both left standing. Recording an edition's measurement drops
   from its baseline a test its suite no longer holds. The residue is bucketed by cause, one fix per bucket; within a bucket each row is ruled
   on its own: a portable test of a consequence no implementor choice changes, or implementor-only (§6.1), whose ruling an
   independent refuter attacks before it is written. Two harness tools do the
   mechanical part: `harness/rewrite.py` routes each DISPLAY of an unsigned numeric item (plain,
   subscripted, in a multi-line DISPLAY or after another statement on its line) through a numeric-edited item, or for a
   one-digit item through a one-character alphanumeric one (§1985:VI.6.19.4 GR3e, GR4a), and writes the rewrite only when a
   run at 85 gives the old `.out` under zero suppression. It never touches an item with BLANK WHEN ZERO (numeric edited
   already, and a move of it to another numeric-edited item is one §1985:VI.6.19.4 GR3d forbids), moves only a DISPLAY
   it rewrites to a line of its own (the test's layout may be what it witnesses), and reads no pseudo-text as statements; `harness/clear.py` removes `portable: unverified` from every
   test accepted at 85 and restores each test `generate.py --check` refuses with the lint's reason, which is the
   residue's cause. A refusal on no test of its run stops it: every file is put back as it was, and the report gives the reason. `clear.py --from FILE` narrows it to the tests a file names, and `rewrite.py --items FILE` shows an item or a
   function's result the lint refuses and the rewrite does not reach by itself (boolean, typed, a constant) through an item of the
   PICTURE the file gives, proved by the same run. The lint does not see locale content held in an item (kb/Work PB9153), so a
   test that names a locale is read for it. Both run at the repository root over EVERY `cases/` folder that holds a test accepted at 85, not only
   `cases/*@1985-*`: a 2023-numbered clause folder (`11.10-PROGRAM-ID`) holds tests that accept at 85 too.
   A test accepted at other editions as well clears only when WiseOwl passes it at each of them, and a rewrite that
   zero-suppresses a displayed number does the same to the test's per-edition `.out` files. Their self-tests are
   `harness/selftests/rewrite/` and `harness/selftests/clear/`.
   The rewrite's reach: a signed item without a separate sign, a COMP or packed item with a
   PICTURE and a scaled item go through an edited item whose picture shows the value (a leading `+` for a sign position,
   the algebraic value for a scaled item, §1985:VI.5.9.4 GR8; a float usage has no PICTURE and stays); a name qualified by
   the groups that hold it (`NI OF G2`) is judged and routed by the entry those groups name, a reference-modified item is
   alphanumeric and stays as written (§2023:8.4.3.3.4 GR2), and a nearest container's non-numeric GLOBAL hides an outer
   numeric one (§1985:X.1.3.8.2). The result of a function whose returned value is a nonnegative integer (a length, an
   ordinal position, a date or day integer, a TEST- function's position) goes through a nine-position zero-suppression
   item, its arguments kept as written; a value wider than nine digits changes the output, and the run then proves
   nothing. Adjacent operands with no separator are proved by a second run that fills the edited
   field with `*` (`field_suppressed`), so each field's own digits are compared; a per-edition `.<edition>.out` is proved
   at its first edition; a test that declares stdin is run with `run_probe.py --stdin`. A test whose point is the
   item's own representation (a blank against zero, the sign position, a debug line, a float, a value read from bytes
   another description wrote, §3.3) cannot become portable through an edited item and stays `portable: unverified`; each
   such test keeps its reason in its note.
3. **Write what is missing**, only for a measured obligation. At 85 the method is the pilot's (kb/Work PB7023): a 1985 row owes
   its accepted test and runs at 85 alone (the refused program of a restriction is §6.1.1's count), so its test is written from the rule's text with the expected result derived
   before anything runs, checked by a refuter, and run on both compilers; §6.1's authoring lane (S18), whose dossier is built
   from the cross-edition slices, is the later editions' and no prerequisite of the 85 content. Deriving the expected result
   is part of WRITING a test and is never batched; everything after it is. A slice writes about ten tests, validates them as one
   batch (the generator's check, both compilers, the recorded coverage and verdicts, the refuter), so a systematic error in its
   clause family shows before it is copied; then it writes the rest of its rows and validates them as one batch, with one
   refuter pass for the slice. The 85 tests depend on no compiler change in flight, so running them
   one at a time buys nothing.
4. **NIST-85 subsumed** (§6.3): the mechanical map's residue adjudicated with a refuter; then `tests/nist/`
   is retired.
5. **The shipped shape**: case files (decision 17, S5b) over the 85 folders, held neutral by both compilers'
   verdicts; results; the archive (S4, held for the license, kb/Work PB3159).

**The owner's order of work** (kb/Work PB7194):
1. **Write every 1985 test**, each expected result derived from the rule's text and never from a compiler's output. A test WiseOwl fails
   (it refuses legal source, cannot parse it, prints other output, or accepts a program it must diagnose) lands as written, uncleared,
   with its failure recorded (§5, `measurements/wiseowl/`); no compiler change rides with a test.
2. **Triage every failure and rewrite each incorrect test**, until the 1985 suite is 100% correct as intended: passes over the
   recorded failures decide test by test, against the 1985 text with an independent refuter on each verdict, whether the test or
   the compiler is wrong. A wrong test is corrected (`test-defect`); a compiler fault becomes a kb/Work defect carrying its harm flag
   (`wiseowl-defect`, its note named in the file). The status line counts the unclassified failures while this phase runs.
3. **Only then fix the compiler bugs**, grouped by feature area, each group fixed at its root in one change with its siblings swept.
   The number of compiler bugs is known only when every test is correct and every failure classified.
4. **The 2002 suite is written concurrently with (3)**, each later edition reusing a prior edition's test wherever it applies unchanged
   (§3.5's placement: `accept {from:}`, flagged twins, a per-edition `.out`), never duplicating a test for a feature identical across
   editions; each edition's differences are cited from its own text.

**The 85 content's notes** (kb/Work PB7023, the partition and its measurement). For one row Stages 2, 3 and 4 are one piece of
work (the test written for a row credits its format's points and subsumes the NIST units mapped to it), so what the status line
still counts is filed by clause family, each slice owning its family's `@1985` case folders alone, eight slices that the decision
note lists by id: III and IV; VI.2 to VI.5; VI.6; VII; VIII and IX; X, XI and XII; XIII; and XIV, XV, XVI with the 1989
amendment's functions. Three notes it lists take what cuts across the families: the Stage 2 residue (the rows whose
only accepted tests stay `portable: unverified`, most of them withdrawn because their expected lines are the implementor's,
bucketed by cause), the second compiler's unrecorded verdicts, and the documented non-support rows the `awaiting` units
wait on. No slice blocks another: the records every slice writes (the baselines, the measurements, the status reads and the
points) are one file per test (§4), so two slices that record different tests merge with plain git, and two that record one
test differently conflict on that test's file alone, a real conflict, resolved by recording that test again on the merged tree.

**The 85 suite is portable as the others are**: it flags obsolete elements, nonstandard extensions and the violations a compiler could
only accept as an extension (§3.2), each judged at its site. The refused program a 1985 restriction owes is counted by `strength.py`
(§6.1.1) and is no term of the 85 status line. Stage 0's tooling may change no test's expected behaviour. The 2002, 2014 and 2023 suites, and the slices only they need (S10-S13, S20; S5 is built), are
planned after the 85 suite, each from its own edition's catalog.

## 9. The catalog's completeness

The catalog holds these facts:

- `format-points.json` matches the printed figures where the PDF is held, and its shape and digest everywhere; every
  point's window agrees with its words unless a construct governs it, and no construct window contradicts them.
- Every row of a point catalog has a grammar frame or a stated reason it has none (`coverage.frames_of`, a self-test).
- Every operand-kind point of an implemented format maps to a grammar element (the operand-kind map, S15's remainder).
- Every SR row has a decided `restricts`, every SR and FMT row an `identified-as` equal to its heading, every DOC row a
  decided `enumerates`; every row and edition outside documented non-support and derivations yields an obligation.
- Every normative sentence of clauses 6-16 and the A.1 references is held by a row or recorded as covered by one,
  read from `specs/ISO_COBOL_2023.md`; it starts red (about 129 sentences) and S19 brings it to zero.
- Every row starting after 85 names a resolvable facility, its band lies within the window, and a later start records
  its own edge.
- Every edge below 2023 has a class that can prove it; every `iso-` locator passes `cite.py --check`;
  every 85 start, and the 85 side of every 85|2002 edge, is `iso-1985` or `inferred`.
- Every obsolete and archaic flag's editions equal its construct's.
- Every construct window and grammar version predicate whose edge the held editions span rests on a lineage edge its
  citation names.
- No inventory `test-ref` names a NIST program.

## 10. Rejected alternatives

- **Four physical copies** of inherited tests: copies drift (CLAUDE.md rules 4, 5). **Today's layout run forward**:
  WiseOwl-specific. **A separate repository**: every compiler fix spans two. **A .NET harness**: no z/OS.
  **NIST-style self-checking programs**: more code for no gain.
- **Must-refuse negatives, vendor codes in tests, a portable judgment of severity**: the standard leaves message form
  to the implementor.
- **The clause in the test id**: a mis-filed test could never move. **Two block parsers**: two semantics.
- **One test per file**: 12,758 files (decision 17). **Tests as paragraphs of one shared program**, CCVS's shape:
  shared data-names, configuration and directives. **Files split by edition band** (1,215 files) **or by construct**:
  per-profile groups and the solo fallback make both unnecessary. **A label on every output line**: every DISPLAY
  rewritten.
- **One row per format alternative**: about 2,000 rows with no rule text. **Pairwise coverage**: INSPECT alone needs
  700 statements.
- **Points declared by hand or read from the markdown figures**: drift and inherited transcription defects.
- **A control judged by "no diagnostic at all"**: informational messages make it unportable.
- **Hand-written flagged tests kept in step with controls**: 413 hand-kept copies of the control for Table 10 alone.
- **Polarity from "shall"**: misses "may ... only" (`review-fidelity/fmt_shall_source.py`).
- **Windows copied into one register**: 533 rows are bounded by windows held elsewhere.
- **A removed facility witnessed by one accepted and one flagged test**: 605 NIST units covered by about six tests.
- **Re-keying ids to each edition's numbers**: 1,787 rows and 173 folders for 2027 alone
  (`review-feasibility/cd13_new.py`). **One generator module**: slices contending for one 1,936-line file.
- **Hand lists** of intake target rows or enumerating A.1 items: a second work list, and nothing catches an omission.

## 11. Open

- The suite's license and product name (kb/Work PB3159).
- The IBM and Rocket adapters are unverified: no access to either compiler.

## 12. Why the 85 suite is ordered this way (kb/Work PB6046)

The measurement scripts this design cites by folder (`review-feasibility/`, `review-fidelity/`, `check17/`, `rev3*/`)
are in `E:/COBOL-coord/scratch/pb4614/`. §1.1's "Lands in" column maps each decision to its sections.

The 1985 text is held and its catalog complete, so the 85 suite is counted on the 1985 rows, not on 2023 rows banded at
85, and a 1985 row's test runs at 85 alone, which takes the cross-edition slices (S5, S10-S13) off the 85 path. NIST's
ANSI-REFERENCE settings resolve in the held 1985 text (`cite.py --edition 1985`), so the crosswalk starts mechanically and
its `unit` disposition goes: the 1985 catalog holds Segmentation, Debug and ALTER. The tree doubled (11,098 tests), so
revision 3's whole-tree migrations (S5b, S7) move after the suite they package. Denominators come first (the owner's
lesson from 1985), so the point catalog (S14, S15) moves into Stage 0, cut to the 1985 figures.

## 13. Implementation slices

**The stages' notes** are kb/Work's, cluster PB3160 (the notes hold status, §8 scope). Stage 0 holds the status
line and the 1985 completeness count, the 1985 row obligations and the 647 unnamed rows, the NIST-85 unit list and its
mechanical map (S17's first half), the 1985 coverage-point catalog and its credit from the parse (S14 and S15 cut to
85), the second-compiler denominator (GnuCOBOL at 85, its baseline and buckets) and the second independent check of
`specs/ANSI_COBOL_1985.md` (the text-layer diff). Stage 5 is S5b and S4. The slices below that revision 4 did not name
are revision 3's, planned with the editions after 85.

S0a-S2, S5 and S9 (with the refuter, the 65 and the AR field) are built. S4, the release archives, waits until the owner
chooses the license (kb/Work PB3159).

**Filed from revision 3**, in this order; each owns one module or register. Each is blocked by the one before it except where revision 4 moved it: S8
 waits on the pilot, and S5b and S10 on the 85 suite's content notes (§8; kb/Work PB7023 lists them): S5b is §8's Stage 5, the
whole-tree migration that packages the 85 suite once its content stages are done, and S10 is a cross-edition slice §8
plans after the 85 suite (a 1985 row's test runs at 85 alone, §12), so S11 to S13, which wait on S10, follow it. S5, the
other cross-edition slice, is built.
- **S5 — the edition schema (§3.5), built.** Band start and optional end in schema, validator and C# twin; per-edition clause
  locators; `@<edition>` ids and folders; `{from: <edition>}`.
- **S8 — the free-to-fixed converter (§6).** `reformat.py`, ahead of S5b, which uses it. The converter exists
  (§3.6, kb/Work PB5754: built for the free-form cases 1985 rows name, its cases under `harness/selftests/reformat/`);
  S8 is complete as a tool: `--dry-run` over the 4,812 case files headed `source-format: free` converts 4,246 and refuses 566
  (532 of them a `>>` directive, the rest undecided lines, past-margin-r, continuation, tab, comment-entry, library-text and
  unreadable), each refusal naming its line. Its run over the mixed folders is `group.py`'s step
  (§6 step 2, S5b), where a refused test stays free in its folder's free-form file; it is not run alone, so no case
  is rewritten ahead of the grouping.
- **S5b — the case file (§3-§5, §6 step 2; decision 17).** `casefile.py`: blocks, solo programs, per-profile grouped
  programs and their driver (`generate.py --profile`), sectioned outputs, `main` and what runs alone, the case-file
  refusals; the three-step run and INTERFERENCE in both runners, one xUnit result per test; the adapters' entry
  statement; the per-file WiseOwl layer and options keyed by test; `group.py` and the one migration of §6 step 2.
- **S6 — diagnosis legs and derived flagged tests (§3.2, §5).** `derive.py` and `<file>.flagged.jsonl`; labelled sites
  and derived controls; the mechanism table as data and the kinds' legs in the generator and both runners; the verdict
  order; the `flag` and `control` fields deleted; module rows and per-edition profile claims; `archaicIn`; GnuCOBOL's
  archaic and obsolete warnings.
- **S7 — the WiseOwl layer (§3.2).** The 3,370 diagnoses respelled once to `{test, lines, at}`, the 1,021 carrying
  message text turned into codes; judged at lines; warnings recordable.
- **S3 — the pilot (§8).** Its measurements set S14's and S15's scope and size S11, S17 and S18.
- **S9 — row fields and obligations (§6.1, §4.1).** `restricts`, `enumerates` and `identified-as`; `obligations.py`,
  `completeness.py` and the report's WiseOwl-only, polarity and newly-measured-scope axes.
- **S10 — facility links (§3.5).** `facility.py`, `facility` on the rows, `band ⊆ window`, `constructs` derived
  through rules, in `placement.py`. LANDED (§3.5 "As built (S10)"): the resolver, the row field and its seed, the audit
  and `placement.py`; the 1,362 rows no register holds a facility for are S11's own edge or S13's construct rows.
- **S11 — edge evidence (§3.5), sized from S3 and S10.** The classes on the windows;
  the change items mapped with a refuter; the per-edition citation check; derived markers.
- **S12 — content variants (§3.5).** `variants`, seeded from the change lists and FLAG directives' options. Blocks the
  85 passes.
- **S13 — removed facilities' rows (§3.5).** The extractor on the 2002 and 2014 texts for the facilities and whole rules 2023
  removed; the `ruleText: none` constructs.
- **S14 — the coverage-point catalog (§3.4), scoped by S3.** (the 1985 catalog landed at Stage 0) The script over the 2023, 2014 and 2002 figures; word ids;
  derived windows; must-diagnose points; the 25 unpaired delimiters; table cells and sub-items; the CI digest check.
- **S15 — crediting points from the parse (§3.4), sized by S14.** (the credit at 85 landed at Stage 0) Keyword points from
  node tokens; the operand-kind map; `wiseowl/points/`; `coverage.py`.
- **S16 — the A.1 verdict (§3.3, §5).** UNDOCUMENTED in both runners; A.1 values held to `docs/CONFORMANCE.md` §7;
  `implementor-defined.json` deleted.
- **S17 — the NIST-85 crosswalk (§6.3), sized by S3.** 459 files adjudicated per program with a refuter; the 17 FIPS
  programs `excluded`; `crosswalk.py`; the 16 `nist:` refs moved; the NIST axis. LANDED (§6.3): the per-program adjudication, the one NIST map
  and the axis; the owed units' witnesses are Stage 3 authoring, filed as §8's content notes.
- **S18 — the authoring lane (§6.1, §6.2).** The dossier, the new overturn kinds, and the validator, which runs the
  INTERFERENCE check on the case files it writes. Not on the 85 path: the 85 content is written by the pilot's method (§8 Stage 3).
- **S19 — the text-to-rows check (§9)**, and the missing rows added through the extractor, 8.3.2.1 and 6.4.2 first.
- **S20 — 2027 from its text (§3.5).**

**The defects the study found** live in kb/Work, not here (CLAUDE.md rule 8): a note for each
finding in `diag/checkpoint.jsonl` and the reviews' checkpoints, filed before any slice names it.

The 85 suite's remaining clauses are filed from S3's measurement as §8's content notes (kb/Work PB7023); the later editions'
are filed with their own suites.
