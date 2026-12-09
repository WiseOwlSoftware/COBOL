# Rulings on the three disagreeing re-reads after SymbolTable train A (2026-11-29)

SymbolTable decomposition train A (kb/Work PB6258) moved `Binding/SymbolTable/` to `Binding/NameTables/`, which
orphaned 25 stored 1985 code reads. A reader and a refuter re-read all 25 at commit `c3afd99305`. 22 are
confirmed. The refuter disagreed with the reader's CONFORMS on three rows. This file rules each one in CLAUDE.md
rule 1's order: the 1985 text first, then what GnuCOBOL does.

Every citation below was run through `python scripts/spec/cite.py --check` in the tree at `c3afd99305` and
answered OK. The probes were run with `scripts/orchestrator/run_probe.py --std 85` on that tree's compiler
(`src/WiseOwl.Cobol.Cli/bin/Debug/net11.0/cobol.exe`). Sources:
`E:/COBOL-coord/scratch/reread-1985-symtabA/adjudicate/src/`. Runs: `.../adjudicate/probes/`. GnuCOBOL 3.2.0
(`cobc -std=cobol85`, WSL) ran the same sources in `.../adjudicate/cobc/`.

| # | Row | Reader | Refuter | Ruling | Note |
|---|---|---|---|---|---|
| 1 | `1985-SR-IV.4.3.8.1-1` | CONFORMS | OVERTURNED | PARTIAL: a defect, under_rejects | PB6497 |
| 2 | `1985-SR-IV.4.3.8.1-L2.1` | CONFORMS | OVERTURNED | PARTIAL: a defect, under_rejects | PB6497 |
| 3 | `1985-SR-IV.4.3.8.1-L2.2` | CONFORMS | DOUBTFUL | PARTIAL: a defect, rejects_legal_source (the procedure arm) | PB6498 |

## 1 and 2. An unqualified switch condition-name that a data item also spells is accepted at 1985 (PB6497)

**Ruling: PARTIAL, both rows. The 1985 text decides it, and GnuCOBOL agrees.**

The text:
- `§1985:IV.4.2.2.1.1` puts condition-names, data-names and record-names in one disjoint set ("4. condition-names,
  data-names, and record-names"). All words within a set "must be unique, except as specified in the rules for
  uniqueness of reference".
- `§1985:IV.4.2.2.1.1.1`: "Condition-names may be defined in the Data Division or in the SPECIAL-NAMES paragraph".
  A switch's ON STATUS or OFF STATUS name is a condition-name, so it belongs to the same set.
- `§1985:IV.4.3.8.1 SR1` allows an unqualified reference only when "No other name has the identical spelling and
  hyphenation". `§1985:IV.4.3.8.1 SRL2.1` says: "For each nonunique user-defined name that is explicitly referenced,
  uniqueness must be established through a sequence of qualifiers which precludes any ambiguity of reference."

So `IF SW-ON`, where SW-ON names a switch condition-name and also a data item of the same program, is a nonunique
reference with no qualifier, and it must be refused. A switch condition-name has no qualifier (format 1 qualifies a
condition-name only by its conditional variable, its groups and a level indicator, `§1985:IV.4.3.8.1 SRL2.4`). So
the only way to write the reference is to qualify the data item, and the bare spelling stays ambiguous.

The compiler, `--std 85`:

| Probe | Shape | Result | Expected |
|---|---|---|---|
| `a1swrec.cob` | `SWITCH-1 ON STATUS IS SW-ON`; `01 R1. 05 SW-ON PIC 9`; `IF SW-ON` | EXIT 0, prints `OFF` (the switch) | refused (COBOL1639) |
| `a2sw77.cob` | the same with `77 SW-ON` | EXIT 0, `OFF` | refused |
| `a3swnot.cob` | `OFF STATUS IS SW-OFF` and data item SW-OFF; `IF NOT SW-OFF` | EXIT 0, `OFF` | refused |
| `a5swset.cob` | `PERFORM UNTIL SW-ON OR ...`, `EVALUATE TRUE WHEN SW-ON` | EXIT 0, `E-OFF` | refused |
| `a4c88.cob` (control) | a level-88 X and a data item X; `IF X` | COBOL1639 "1 level-88 and 1 data item: ... one disjoint set" | refused (right) |

GnuCOBOL refuses a1, a2 and a4 alike: "'SW-ON' is ambiguous; needs qualification". The other direction is
already right: PB5972's witness `pb5972-switch-condition-data-name-85` refuses `DISPLAY SW-ON` over the same pair.

**Mechanism, confirmed in the code.** `ConditionBinder.AnalyzeBareOperand` asks `ConditionOf` first. Its 1985 rivalry
count, `SymbolTable.DataItemsRivalingCondition`, returns 0 when there are no level-88 matches. When no level-88
of the spelling exists, the next arm (`ConditionBinder.cs:1535`) takes `SetAlterBinder.SwitchCondOf` and binds the
switch. Nothing on that path counts the data items of the spelling. Every condition position (IF, EVALUATE,
PERFORM UNTIL, NOT, the combined conditions) reaches the switch through that one arm. At `--std 2023` the pair is
refused at its declaration (COBOL2692), so only the 1985 arm is affected.

The register has no note for this hole. PB5972 (landed) counts the switch against an unqualified data reference and
the data items against a level-88 reference, but not the data items against a switch reference. PB3347 is the
level-88-versus-switch pair. A new defect, **PB6497**, carries it. Row 1 (the SR1 uniqueness rule) and row 2
(SRL2.1, the qualification that would make it unique) fail on the same reference, so both are PARTIAL with one
note. The 88 pair, the data direction and the other disjoint-set pairs the refuter probed (paragraph and data,
index-name and data, file-name and data) are all refused correctly.

## 3. `P2 OF S1` with section S1 declared twice and P2 in only one of them is legal at 1985 (PB6498)

**Ruling: PARTIAL. The 1985 text decides it. The data arm conforms. The procedure arm wrongly refuses legal source.**

The refuter found that the two arms treat a nonunique qualifier differently:

| Probe | Shape | Result |
|---|---|---|
| `b1dataq.cob` | `01 R1. 05 G. 10 A.` / `01 R2. 05 G. 10 B.`; `DISPLAY A OF G B OF G` | EXIT 0, prints `12` |
| `b5dataqq.cob` (control) | A under both Gs; `DISPLAY A OF G` | COBOL1639 (right) |
| `b2procq.cob` | `S1 SECTION. P2.` then `S1 SECTION. P3.`; `PERFORM P2 OF S1` | COBOL2121 "PERFORM 'S1': the reference is not unique ... a duplicated SECTION-name takes no qualifier at all" |
| `b6goto.cob` | the same with `GO TO P2 OF S1` | COBOL2121, the same text |
| `b3procuq.cob` | the same program with `PERFORM P2` unqualified | EXIT 0, `S1 P2` |
| `b4procdup.cob` | P2 in both S1 sections; `PERFORM P2 OF S1` | COBOL2121 (refusing is right; the text is not) |

The question is whether a written qualifier must itself be unique. The 1985 text says it need not:
- `§1985:IV.4.3.8.1 SR3`: a name is uniquely referenced when "reference to the name can be made unique by
  mentioning one or more of the higher level names in the hierarchy. These higher level names are called
  qualifiers". A qualifier is mentioned in the reference to another name. It is not referenced as a resource itself.
- The glossary (`§1985:III.2`) defines the two kinds of qualifier in parallel: "A data-name or a name associated
  with a level indicator which is used in a reference either together with another data-name", and "A
  section-name which is used in a reference together with a paragraph-name specified in that section." The
  reference is the paragraph's. Nothing in the definitions gives a section qualifier a uniqueness duty that a
  data qualifier lacks.
- `§1985:IV.4.3.8.1 SRL2.1` asks for "a sequence of qualifiers which precludes any ambiguity of reference".
  `P2 OF S1` names one paragraph, so it precludes any ambiguity.
- `§1985:IV.4.3.8.1 SRL2.2`: "A name can be qualified even though it does not need qualification; if there is
  more than one combination of qualifiers that ensures uniqueness, then any such set can be used." P2 needs no
  qualifier (b3 runs), and `P2 OF S1` is a set that ensures uniqueness, so it "can be used".
- The program is legal. `§1985:IV.4.3.8.1 SR3`: "Identical user-defined names may appear in a source program;
  however, uniqueness must then be established through qualification for each user-defined name explicitly
  referenced". Neither S1 is referenced as a procedure, and the only `PERFORM` is unambiguous.
  `§1985:IV.4.3.8.1 SRL2.6` restricts only duplicated paragraph-names within one section.

So the data arm (b1) conforms and the procedure arm (b2, b6) refuses legal source. The cause is
`SymbolTable.ProcedureNamed` (`SymbolTable.Procedures.cs:151-152`). After it resolves the qualifier, it refuses any
reference whose qualifying section-name is duplicated, before it looks at the paragraphs. Its summary states the
wrong reading as a rule ("the qualifier must itself identify one section"). The COBOL2121 text
(`StatementValidation.RejectAmbiguousProcedureName`) then misleads twice. It names the qualifier `'S1'` as the
reference, and it tells the user to "Write the qualifier — paragraph-name IN section-name", which they already
did. The right resolution looks for P2 among the paragraphs of every section named S1. It accepts exactly one
match. It refuses two or more as a nonunique paragraph reference (b4), which no qualifier can repair.

GnuCOBOL cannot arbitrate: at `-std=cobol85` it refuses the duplicated section declaration itself ("redefinition
of 'S1'", b2, b3 and b4). The 1985 text permits the declaration (SR3 above), and the compiler's own design
reports duplicates at the reference, never at the declaration (kb/Work PB466). GnuCOBOL's declaration-time
refusal comes after the text in rule 1's order, so it does not decide this. It agrees on the data arm: b1 prints
`12` and b5 is refused.

The procedure arm is the same code at every edition (b2 at `--std 2023` gives COBOL2121 with the §2023 wording).
This ruling decides only 1985. Whoever fixes PB6498 decides the later editions from their own text.

## What follows
- The store: rows 1 and 2 are adjudicated PARTIAL with this file as their reference and kb/Work PB6497 as their
  work note. Row 3 is adjudicated PARTIAL with this file and kb/Work PB6498.
- The register: PB6497 (under_rejects, silent) and PB6498 (rejects_legal_source, misleads_diagnosis) are filed as
  open defects for the fix lane.
