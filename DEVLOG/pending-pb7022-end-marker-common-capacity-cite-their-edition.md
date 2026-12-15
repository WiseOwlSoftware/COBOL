## PB7022: end-marker, program-id clause and OCCURS DYNAMIC messages cite the rule of the edition compiled at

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
