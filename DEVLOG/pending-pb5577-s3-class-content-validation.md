## PB5577 S3: the CLASS clause, the content-validation entries and VALIDATE stage three

**Re-probe.** At `--std 2002` the build refused a program with `05 R-NAME PIC X(4) CLASS IS ALPHABETIC-UPPER` and a nameless
`88 VALUES 1 THRU 50 VALID` with two COBOL1708 declines (EXIT 65). After the fix the same program runs and prints `done`.

**Mechanism.** The data phase captures two things:
- the CLASS clause with its entry (`ValidationClauses.Class`);
- each format-5 entry, named or nameless, as a `ContentValidationEntry` of its conditional variable. `DataBinder.BindCondition` binds
  its value set as it binds a format-3 entry.

`DeclinedFacilityPass.IsBuilt` lets the CLASS clause and the VALID/INVALID phrase through. `ValidateBinder.ScreenEntry` does two
things:
- it asks CLASS SR1 and format-5 SR27, each COBOL9446 (new, `ContentValidationRule`);
- it binds the CLASS operand once as a class condition through the class condition's own rules.

Each VALIDATE element carries one `ContentValid` condition:
- the CLASS tests: its own, plus a group's above it within the operand, retargeted to the element;
- the 88 entries' sets. A false WHEN omits its entry (GR22), the VALID sets are united (GR23), and the INVALID sets are united and
  negated (GR24);
- the default temporary, read under the GR1 condition when stage three reads the default.

`ValidateEmitter` makes the indicator bit flags, adds stage three (asked only when the format test holds, GR5) and raises
EC-VALIDATE-CONTENT after EC-VALIDATE-FORMAT. `StatementRaiseDeclarations` declares it.

**Found and fixed beside it.**
- The format-5 connective rule (§2002:13.16.61.2 SR29) was unchecked. It is now `CheckContentEntryConnective`, COBOL2177.
- A descending format-5 range cited format 3's literal names and rule. It now cites SR28/SR38.
- The 2014 number of SR27 is SR30.

**Preflight findings, fixed.**
- Two new Binding -> Validation pairs. The "is this stage built" and "the format-5 phrase of an entry" questions now live in Binding
  (`ValidationClauses.IsBuilt`, `ContentValidationEntry.PhraseOf`). `DeclinedFacilityPass` and `LevelNumberRules` read them, and
  `LevelNumberRules.HasContentValidationPhrase` is deleted.
- The CLASS subject screen asked the class lattice, which answers alphanumeric for a strongly-typed group. `IsCharacterClass` now
  refuses that group too: its class is its type-name (§2023:8.5.2.1). It is listed in `StrongGroupClassScreenDriftTests`.
- `ClassTestOn`'s throw arm is pinned as a partial function.
- EC-VALIDATE-CONTENT leaves `declined-raise-sites.json`.
- `compiler-facts.json` is regenerated (COBOL9446).
- The `validation-clauses-2002` construct row writes the still-declined INVALID WHEN clause in place of CLASS.

**Decisions.**
- The VARYING validation leg moves from S3 to S4: only the WHEN and INVALID WHEN conditions read its counters.
- No per-occurrence indicator: the format test is asked again of unchanged content (GR5, GR9).

**Staged refusals (COBOL7363):**
- a WHEN condition that reads storage of the operand;
- a container's WHEN entry in a contained program;
- a group CLASS clause over a subordinate of another class.

**Review round 1 (R1-1), fixed.** Stage three checked a group before its subordinates, because the binder's step list was flat
and put a group before them; §2002:14.8.46.3 GR6c asks the reverse. A group that is an element of its own is now a `ValidateGroup`
step holding its subordinates' steps, and each stage of the emitter states its `GroupOrder`: stages one and two take the group first,
stage three takes it last (stage four will take the same order, GR6d). The reviewer's probe also showed a second fault: a function in
a WHEN condition was activated before stage one, in definition order, because the statement hoisted it. `ValidateBinder.BindWhen` now
attaches those activations to the condition as a per-evaluation window, so they run at the check, after stage two's moves
(§2023:8.4.3.2.4 GR1).

**Review round 2 (R2-1), fixed.** Attaching the activations to each WHEN condition activated a function once per place the check
rendered that condition, and a check whose VALID entries all carry a WHEN phrase renders each one twice (whether any entry applies,
then whether the value is in an applying entry's set): a function written once ran twice per check. `BindWhen` now drains each
condition's activations onto the element's `ContentChecks`, and `ContentChecks.On` runs them once, in entry order, ahead of the
composed check (`BoundUdfEvaluated` around it), so each entry's condition-1 is decided once per check (§2002:13.16.61.3 GR22).

**Goldens.**
- `cases/14.9.50-VALIDATE/pb5577-validate-content-order` (2002/2014/2023): nested groups and a table of groups print the check order
  A B H C X T X T G, and a WHEN function reads a DESTINATION receiver after stage two.
- `cases/14.9.50-VALIDATE/pb5577-validate-content-when-once` (2002/2014/2023): two VALID entries with WHEN, two INVALID entries with
  WHEN, and a VALID entry beside one with WHEN each activate every WHEN function once per check.
- `cases/14.9.50-VALIDATE/pb5577-validate-content-stage` (2002/2014/2023, 12 cases computed from the spec). It runs identically at
  2002 and 2023.
- Refusals: `pb5577-class-numeric-subject`, `pb5577-valid-and-invalid`, `pb5577-content-entry-false`,
  `pb5577-content-entry-connective`, `pb5577-content-entry-descending`.
- `pb3831-validate-class-boolean` and `pb563-validate-value-format5-no-connective` are converted to accepted programs.
- The declined CLASS and format-5 goldens are deleted.

**Rows.** record_verdicts batch `w20262462a-pb5577-s3`: 29 rows re-witnessed. The GAP count is unchanged at 0. The verdicts stay
DOCUMENTED-NON-SUPPORT until S5.

**Tests.**
- Conformance, filtered: Passed 121/121.
- Unit, filtered: Passed 61/61.
- RepoDrift, filtered: Passed 4/4.
- `generate.py --check`: GREEN.
