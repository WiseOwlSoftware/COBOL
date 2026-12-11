## Entry 4668 — 2026-12-11 05:04 PST — PB6488 S2: statement validation names its 2002 and 2014 clauses

Slice S2 of the two-arm `EditionInfo.Cite` sweep (kb/Work PB6488, the cut in `kb/Work/PB6488/2026-12-10-ratchet-exact-and-slices.md`): the 62 two-arm
calls of `Binding/Validation/*` (`StatementValidation.cs` 52, `SearchAllFormat2Rules.cs` 8, `RecordAreaRule.cs` 2) each carry a 2002 and a 2014
arm. `TwoArmCiteRatchetDriftTests.Baseline` falls 576 to 514, exactly the calls filled. A scan of the three files for a two-arm call finds none.

**What the re-probe showed.** At `--std 2002` and `--std 2014` the messages of these checks cited the 2023 clause, or in places the 1985 one's
2023 neighbour: INSPECT's size rules named §2023:14.9.22.3, the OPEN tape phrases §2023:14.9.27.3, READ's KEY and access rules §2023:14.9.30,
PERFORM's declaratives range §2023:14.9.28.3 SR11. Each edition stands on its own text (CLAUDE.md rule 1), and the numbering moves between
editions (INSPECT is 14.8.21 in 2002, 14.9.21 in 2014 and 14.9.22 in 2023; SEARCH 14.8.34, 14.9.34, 14.9.37; the SR numbers shift by one or two).

**Fix shape.**
- A message fragment whose 2002, 2014 and 2023 words are alike is one constant, or one method taking the clause, passed to all three arms
  (`SearchAllFormat2Rules` words, `PerformRangeDeclarativesRule`, `DeclarativeNoReference`, `SameUniquenessRules`).
- `OpenTapePhraseRule` holds each of its two rules as an `EditionCite`; `CorrespondingOperandRule` carries `Clause2002` and `Clause2014`;
  `StatementValidation.IoRule` takes the 2023, 2002 and 2014 rule as arguments it cannot omit, and its three callers in `KeyedIoBinder` name them
  (they passed the 2023 rule for every edition after 1985).
- Where an edition words the rule differently the fragment says so: SEARCH identifier-1 is one rule, SR1, in §2002:14.8.34.2 and §2014:14.9.34.2;
  the 2002 text has no "rule 6" for a paragraph reference inside its own section, only §2002:8.4.1.1.2 SR5's sentence; at 2002 a zero-length
  alphanumeric literal is refused by the literal's own rule, §2002:8.3.1.2.1.2 SR1, because SEARCH ALL has no SR for it before 2014.
- REVERSED (COBOL2210, COBOL2211) is reached at `--std 85` only, so its later arms name the removal (§2002:F.1 item 1); `RecordAreaRule` is in force
  below 2014 only.
- The citation `§2023:8.8.4.2.1 item 6` names the numbered rule GR6; its entry left `cite-resolve-baseline.json`, which the write-baseline run
  re-keyed for the lines the edit moved.

**Each locator** went through `scripts/spec/cite.py --check` in its own edition.

**Goldens.** 31 refusals at `--std 2002` (`pb6488-s2-*-2002`, each the 2002 counterpart of an existing refusal, its program unchanged but for the
unique PROGRAM-ID) expecting this edition's own clause. `ProcedureRangeDeclarativesDriftTests` now expects each edition's own PERFORM-range rule.
Targeted tests: Unit 46205 passed; Conformance refusals, citation net and warns 13043 passed; `pb6488` refusals 39 passed (31 here, 8 from S1);
RepoDrift `TwoArmCiteRatchetDriftTests` 18 passed.

**Self-review.** Architecture: one constant per alike-wording, no second copy of a rule; `IoRule`'s signature cannot under-fill. Code: each arm
quotes the edition's text, checked; sibling arms (`SearchIdentifier1Rule`, `SearchOccursQuote`, `SearchVariesIndexRule`, `SetConditionRule`) agree.
Seen and left to later slices: `SortBinder.cs` passes its own 2023-only citation for RETURN without AT END (S3), and plain message text naming a
§2023 clause with no `Cite` call (the closing net).

