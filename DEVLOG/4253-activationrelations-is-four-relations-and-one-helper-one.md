## Entry 4253 — 2026-12-01 15:33 PST — ActivationRelations is four relations and one helper, one type each (PB6606); A unit kind the edition gate refuses is not asked again by the shape screens (PB6587)

### ActivationRelations is four relations and one helper, one type each (PB6606)

**Mechanism.** `Runtime/Control/ActivationRelations` (896 lines, 44 members; census R0-0075, R2 finding
`runtime-control-1--architecture--f2#1`) answered four different questions over a pair of `ActivationDescription`s:
the §2023:9.3.6 match, the §2023:9.3.8.2.3 pair-mode identity, the §2023:14.8.2 argument conformance and the §2023:14.8.3
returning conformance with the SET-class relation. Every arm reached one set of private helpers, so a change to one arm
re-reviewed the whole file and three drift tests pinned it as one unit. No DESIGN-architecture-review §8.3 row and no note planned its split.

**Re-probe.** On the base 6d2a655231 the file was still 896 lines with the 44 members the note lists (read whole).

**Fix shape.** A behavior-neutral move into the same namespace: `ActivationMatch` (`Matches`, `MatchViolation`,
`ReturningMatches`), `ActivationSignature` (`SignatureDifference`), `ArgumentConformance` (`ParameterViolation`,
`CallArgumentViolation`, `IsLengthRulePair`, `ActiveClassFormalViolation` and the BY REFERENCE / BY CONTENT arms),
`ReturningConformance` (`CallReturningViolation`, `ReturningViolation`, `ActiveClassReturningViolation`, and the shared pair
rule, renamed `PairViolation` because a member may not carry its type's name) and the internal `ActivationClauses`, which
holds every helper more than one relation reads (`SetClass`, `MaySet`, `MoveViolation`, the clause and object-reference
identities, the §2023:8.5.1.12 walk). Two departures from the note's target, recorded in its Landing: the argument
relation is `ArgumentConformance` because the compiler's bind-time `ParameterConformance` asks it, and the SET and MOVE
validities live in `ActivationClauses` because the match and the argument conformance read them too. Every caller, cref,
the universal switch's emitted calls (`OoEmitter.EmitCobolInvokeCase`), the public API files, the current docs and a new
DESIGN-architecture-review §8.3 row name the new owners; there is no forwarder. The three drift tests that pinned the file
read the five files (`ActivationDescriptionFieldDriftTests.ActivationRelationFiles`), `ObjectReferenceSetDriftTests` reads
`ActivationClauses`, and `ActivationRelationsRoleLabelTests` is `ConformanceRoleLabelTests`.

**Neutrality.** A comment-stripped, member-by-member comparison of the deleted file with the five new ones is identical
apart from the owner prefixes, the access modifiers and the one rename (45 member texts each side). The arch oracle
(`compare_oracle.py`, base 6d2a655231ed, new 5b97fec72a55): `DIFFERENT — 255 of 24062 cases differ`, every one CSHARP and
none DIAGNOSTICS, and a full-text check of all 255 shows each new emitted C# equal byte for byte to the baseline's with
`ActivationRelations.<member>` renamed to its new owner (the emitted universal-dispatch calls), the one expected class.

**Goldens.** None: a restructuring adds no behavior (the wave's contract, PB2119).

**Rows.** 38 inventory rows that cited a moved member re-sited through `record_verdicts` batches with retirements
(2023: 35 rows, GAP 0 -> 0; 2002: 3 rows, GAP 1025 -> 1025); `audit_witness_loss.py --check` GREEN, 0 unexcused. The 30
refused citations of the old file are re-filed unchanged to the files that now hold their text in
`cite-resolve-baseline.json` (count 1846 -> 1846). The note closes no row (`closes_rows: []`).

**Self-review.** Architecture: one relation per type, the shared helpers in one internal type, the runtime layer only.
Full code: every member body unchanged; the sibling arms (the typed lane's `OoBinder.ByReferenceArgumentReason`, the
bind-time `ParameterConformance`, the runtime CALL lane's `BoundaryItem`) all ask the same relation through its new owner.
Performance: no code path changed. Duplication: no second copy; a slash-pair scan of every rewritten reference found one
pair split across two owners (a conformance-suite comment) and corrected it.

**Targeted tests.** Unit (19 classes over the relations and their pins): `Passed! - Failed: 0, Passed: 145`. RepoDrift:
`Passed! - Failed: 0, Passed: 270`. Conformance (universal INVOKE and CALL conformance goldens): `Passed! - Failed: 0,
Passed: 194`. Characterization `RuntimeApiGuardTests`: `Passed: 2`. Unit tree sweeps: `Passed: 102`. Semgrep verify: PASS.

### A unit kind the edition gate refuses is not asked again by the shape screens (PB6587)

`PROGRAM-ID. PROGA IS PROTOTYPE.` at `--std 85` drew COBOL0900 (a 2002 construct), and also COBOL2272 (prototype body) and COBOL2274 (source-unit shape, citing the 1985 END PROGRAM header rule for the missing end marker). The re-probe on this tree showed all three. The `Format` table of `SourceUnitShape` gained an `Introduction` column naming the construct that introduced the kind (program prototype, function definition, function prototype); `SourceUnitShape.GateRefuses` reads the gate verdict through `ConstructRegistry.GateErrorCodeAt`, and `BinderDriver.MakeUnit` skips both screens for a refused kind. A permissive edition warning leaves the kind in force and screened. Tests: two theories in `PrototypeUnitRulesTests` (85 draws COBOL0900 alone for both prototype kinds; 2002 still draws COBOL2272 and COBOL2274) and the refusal case `pb6587-prototype-below-2002`; the filtered conformance run passed 16498 of 16498.

