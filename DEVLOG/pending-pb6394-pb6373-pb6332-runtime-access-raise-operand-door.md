## Every runtime name in emitted text routes through RuntimeApi; RAISE binds its operand through the RAISING phrase's door; four CA1822 members static (PB6394, PB6373, PB6332)

Wave 20262213 group B, three R2 findings of the PB1754 review over the ALTER-switch emitter's neighbourhood.

**PB6394 (CA1822).** `AlterSwitchEmitter.EmitFields` and `EmitSegmentState`, `ArithmeticEmitter.ScaleOf` and its
cascade `SubsidiaryShapeOf` read no instance state. They are static now, and `DispatchEmitter.EmitDispatcher` calls the
two ALTER members by type name. `DispatchEmitter` had no other use for its `AlterSwitchEmitter` constructor parameter,
so the parameter is gone and `UnitEmitters` no longer passes it. Re-probe: a `-p:AnalysisLevel=latest-all` build of the
compiler reports 66 CA1822 sites, none in the three files.

**PB6373 (the RuntimeApi ratchet saw only `Cobol*` names).** Measured with a widened guard: 236 spellings of 132
runtime members in the string literals of 24 CodeGen files. The guard missed all of them because their type names do
not start with `Cobol` (`ExceptionState`, `DispatchResult`, `HostLanding`, `AcceptSource`, `ProgramRegistry` and
others). The old rule also excused `CobolPassMode.*` and `CobolRounding.*` as typed arguments, yet some are written as
text. A Roslyn token rewriter (kept in the wave's scratch, not the tree) replaced each with a hole holding its new
`RuntimeApi.Access` constant (`$"{nameof(T)}.{nameof(T.M)}"`). A plain literal became an interpolated one with its
braces doubled. The emitted text is the same byte for byte. `RuntimeApiGuardTests` gained
`No_codegen_file_spells_a_runtime_type_into_emitted_text`, which reads the runtime assembly's exported type names by
reflection and counts them in every CodeGen file's string-literal and interpolated-text tokens. It reported the 236
before the routing (`guard1.log`, 24 files listed) and 0 after. DESIGN-architecture-review §8.3 (9) records the
measurement.

**PB6332 (two doors for one operand).** `EcBinder.BindRaise` had its own SELF arm: its own PB4153 screen, its own
`host.InMethod` check under COBOL0848, and `BoundRaiseObject(null)` emitted as `this`. The RAISING phrase went through
`RaisingObjectOperand`. That method is now `EcBinder.ObjectReferenceOperand`, shared by both statements. It binds a
computed identifier to its temporary, SELF and SUPER through `OoBinder.OoBindOoIdentifier`, and a data reference through
`ResolveSending`. It then checks for a USAGE OBJECT REFERENCE under the site's own descriptor and cites
`EcRaiseSite.Cite`. `BindRaise` keeps only its own §2023:14.9.29.3 SR2 (NULL and SUPER are not the raised object).
`BoundRaiseObject.Source` is no longer nullable. Intended output changes, all 13 cases the §4 oracle reports out of
23,858:
- `RAISE SELF` outside a method draws COBOL6002, as every other SELF position does (the pb4652 expectation is updated).
- At 2002 and 2014, COBOL0848 cites that edition's clause, §2002:14.8.28.2 SR2 or §2014:14.9.28.2 SR2, so COBOL0848
  leaves the open edition-citation sweep.
- A factory method's RAISE SELF raises SELF's temporary (`l1c23_raise_identifier_sending`, output unchanged).

SET Format 5 keeps its own SELF arm, because its rules name SELF.

**Self-review.** Architecture: each anchor is a nameof constant, so no runtime text is spelled outside the façade, and
the door is one method. Code: the RAISE and RAISING category messages had the same shape and now come from one
statement. Performance: the anchors are compile-time constants. Duplication: the second SR1 check and the second PB4153
screen for SELF are gone.

Three Unit drift tests read emitted spellings in the source (`CheckingScopeDriftTests`,
`CollatingComparisonClassDriftTests` and `ElementReturnProtocolDriftTests`). They now read the anchored spellings.

**Tests.** Unit: `Failed: 3, Passed: 43450` before those three tests were updated, then `Passed! - Failed: 0, Passed: 15`
for their classes. Characterization: `Passed! - Failed: 0, Passed: 38`. RepoDrift: `Passed! - Failed: 0, Passed: 270`.
Conformance, filtered to the drift, citation, RAISE, SELF, GOBACK and EXIT tests: `Passed! - Failed: 0, Passed: 1649`.
`generate.py --check` is GREEN, `work.py check` passes, and `semgrep/verify.py` passes with no count up.
