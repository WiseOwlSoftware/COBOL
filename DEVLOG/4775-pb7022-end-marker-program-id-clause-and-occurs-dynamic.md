## Entry 4775 — 2026-12-14 19:45 PST — PB7022: end-marker, program-id clause and OCCURS DYNAMIC messages cite the rule of the edition compiled at; Object-reference descriptions print the name as written, not the comparison key (PB7038)

### PB7022: end-marker, program-id clause and OCCURS DYNAMIC messages cite the rule of the edition compiled at

COBOL2793 (end marker), COBOL0887 (COMMON), COBOL1523 (CAPACITY register) printed a section of the 2023 text at `--std 2002` and
`--std 2014`. Re-probed on the branch: all three reproduced (`e.cob`, `cap.cob`).

- `EndMarkerPass.Report` takes its clause from `EditionInfo.CiteRule` / `CiteRuleFrom2002` with the three editions' end-marker syntax rules
  (§2002:10.6.2, §2014:10.7.2, §2023:10.7.3; SR numbers coincide, each checked with `cite.py`).
- `BinderDriver.MakeUnit`: COBOL0887 plus its siblings COBOL2755 (SR5, SR6) and COBOL1795 (SR2) cite §2002:11.9.2 / §2014:11.10.2.
- `DynamicResolvePass`: OCCURS DYNAMIC is COBOL-2014's. COBOL1522, COBOL1523 and COBOL1526 cite §2014 at 2014 and are silent below it, where
  COBOL0900 refuses the phrase alone (the PB6175 precedent for TURN). The two `pb1629-*-dynamic-table-in-file-section` refusals move to 2014 and 2023.
- `edition-citation-sweep.json` loses the seven codes now fixed. Goldens: five `pb7022-*` refusals; `EditionPinnedCitationTests` gain three theories.
  The `pb988-end-*` refusals match the rule number alone, edition-neutral.
- Not touched, lead: the externalized-name rule string `ISO §2023:11.10.3 SR1` / `§2023:11.5.3 SR1` passed to `ExternalizedName.Screen`.

### Object-reference descriptions print the name as written, not the comparison key (PB7038)

At `--std 2002` a class or interface name holding a character 2002 does not fold (U+10A0) is held as a private-use stand-in for
comparison. The SET refusal (COBOL0867) and the RAISING/GOBACK refusal (COBOL4211) printed that stand-in because
`ObjectRefDescriptor` and the run time's `ObjectReferenceOperand` carried only `Name`, which they also compare.

Re-probe on this build: `SET Q TO P` with class `CႠB` and interface `IႠB` printed `class CB ... interface IB` (stand-ins
invisible); `GOBACK RAISING R` printed the stand-in the same way.

Fix: both types gain `DisplayName` (and a `Written` accessor: display name, else the key). The descriptor's equality still
excludes it, and `ObjectReferenceSet.Refusal` compares `Name` and prints `Written`. `OoDataBinder.DescribeNamedReference` sets it from the
resolved class or interface (or the word as written when the name did not resolve or is a formal); `ObjectReferenceFacts.Facts`
fills it from the class table for descriptors built elsewhere; `RaisingBinder.RaisingObjectMismatch` prints `od.Written`. The
runtime's operand is public, so `PublicAPI.Unshipped.txt` changes (the constructor and `Deconstruct` gain the parameter, plus
`DisplayName` and `Written`).

Goldens: `pb7038-set-object-reference-names-as-written` and `pb7038-goback-raising-class-name-as-written`, each refused at 2002,
2014 and 2023 with the written names in the expected text; unit test `TheTable_PrintsTheDisplayNameAndComparesTheKey`.
Left as a lead: `RaisingTarget.Name` prints the uppercased key the same way.

