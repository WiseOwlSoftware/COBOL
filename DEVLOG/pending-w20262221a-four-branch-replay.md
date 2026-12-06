## Four unlanded branches replayed onto one tree: the NUMVAL/STANDARD group, the edition-pinned citations, the grammar regroup and the OperandText extract

Wave 20262221 group A finished four predecessors that were SPLIT or held by a review finding: w20262141b (PB5575, PB5655, PB5718, PB5719,
PB6069), w20262179a (PB6219), w20262196a (PB2410) and w20262213a (PB6285, PB6287). Each branch's own commits were cherry-picked onto
ecfe312f6d; their entries beside this one describe the mechanisms. This entry is the replay.

**Conflicts.** Main had added DialectBehavior members 62-77 and VCR rows 7.118-7.133 since the NUMVAL branch was cut (77 and 7.133,
PB5612's SORT/MERGE disposition, arrived at the finisher's merge of f6c9b6da28), so its `NumvalFExponentRules` became member 78
and VCR row 7.134 (the note, the 2002 inventory row and `compiler-facts.json` follow); main took 78-84 and 7.134-7.140 before
this branch landed (the merge of 371f0fc214), so it is member 85 and VCR row 7.141.
`IntrinsicRenderer` had moved to the `IntrinsicBody` enum and COBOL names; the branch's `ExponentDigitsFlag`, `CapacityExponentFlag` and
INTEGER-PART's arithmetic argument were re-applied on main's form. The PB6219 sites in `SymbolTable.ClassNames.cs` were re-applied where
main moved them (`ObjectClassNames`, `OoNameResolution`), and the PB2410 grammar move carried main's three comment renames into the new
fragments and re-sited three inventory rows main had edited. The branch's runtime-major bump and API sort were regenerated, not replayed:
`abi_pin.py bump --runtime-major` (the replayed tree drops three shipped signatures) and `public_api_baselines.py --write`.

**Train reds answered.** Trains 20261129T061915Z and 20261130T044546Z-b2 were RED at CITATIONS: three citations the moves carried into new
files spelled a list item with a parenthesis designator the citation parser cannot read. They are now §2023:8.3.5 SR1/SR2,
§2023:14.9.18.3 SR4a/SR4c with §2023:14.9.14.3 SR5a/SR5c, and §2023:15.2 GR4-GR5, each checked with `cite.py`; the cite-resolve
baseline lost its stale entries (1860 to 1856).

**Review finding R1-1 (PB6219).** The RAISING phrase's 2002 citation read `§2002:14.1.2 SR7–SR8`, with a comment that 2002 states no
interface-name rule. §2002:14.1.2 SR9 states it ("Interface-name-1 shall be the name of an interface specified in the REPOSITORY
paragraph"), so the citation is SR7–SR9 at every edition and the comment says so. Probe: `PROCEDURE DIVISION RAISING NOSUCHNAME` at
`--std 2002` prints `(ISO §2002:14.1.2 SR7–SR9 / ISO §2002:8.4.5.3)`; a 2002 `RAISING` of a REPOSITORY interface compiles and runs.
`EditionPinnedCitationTests.ProcedureHeaderRaisingUnknownName_CitesSr7ThroughSr9` pins the three editions.

**Sibling sweep.** PB6219's drift test, run on the replayed tree, found three calls main gained after that branch was cut
(`DeclarationFact`'s CAPACITY and TYPEDEF citations, `IntrinsicBinder`'s IN-ARITHMETIC-RANGE citation). Each now uses its introducing
edition's helper, with the same output wherever the edition gate admits the construct. The two-arm ratchet went from 667 to 662.

**Not done here.** PB2410 moves grammar rules that 61 stored 1985 code reads name, so `code_read_landing.py` refuses the landing until a
reader and a refuter re-read those rows (`code_reads.py plan --edition 1985`, then `import --replace`).
