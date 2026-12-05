## PB5580: multiple class inheritance by the copy model; COBOL0849 retired

Wave 20262297 group B. §2002:3.1 makes only the communication facility optional, so at 2002 multiple CLASS inheritance is
mandatory, and the compiler refused every multi-superclass class with COBOL0849 (the Annex A.4.10 item 1 decline).

**Re-probe (before).** diamond.cob, mi_final.cob and mi_factory_impl.cob (scratch w20262297b/p) each exited 65 with
COBOL0849 at `--std 2002`.

**Mechanism 1, the links and the one linearization.** `OoClassSymbol.Base` became `Superclasses` (INHERITS order, `Base` the
first); `Lineage()` is depth-first, left to right, each class once (§2002:9.3.5 item L2.2; §2023:9.3.6). Every walk that
followed `Base` (method lookup, `FindInheritedMethod`, roster marking, property screens, the RETURNING reach, the repository
provider, the cycle walk) reads it. `OoClassTable` links every written name, keeps SR7 on the written names, cuts a cycle
through any superclass, and marks the carried classes.

**Mechanism 2, the copy model.** The C# class derives from the first superclass; every other lineage class the first
lineage lacks is re-emitted from its own bound unit as `__COPY_{k}_<CLASS>` stacked above it (`OoEmitter.EmitCopy`), so one
copy of each inherited class's data exists (§2002:11.2.3 GR4). A carried class emits `__CLASSIF_`/`__FACTORYIF_`
interfaces, and an object reference of it is typed by the interface (`ObjectRefDescriptor.Carried`).

**Mechanism 3, the rules.** §2023:11.3.3 SR6 and §2002:11.2.2 SR7 (COBOL2791, `ValidateMultipleInheritance`);
§2023:8.4.3.8.3 SR5, a bare SUPER, COBOL8990; qualified SUPER over every superclass. Two shapes are not built and are
refused by decision (kb/Work/PB5580/2026-12-03-decision-copy-model-limits.md): BASE or an imported class off the first
lineage (COBOL8989) and a SUPER the first lineage shadows (COBOL8991).

**After.** diamond prints A-M1-FINAL, mi_final A-M1/Z-MZ, mi_factory_impl FA-FACTORY-SPEAKS; the rich probe's 17 lines
match the spec-derived expectation at 2002 and 2023.

**Goldens.** `cases/11.2@2002-CLASS-ID-PARAGRAPH/pb5580_multiple_inheritance` (2002) and `cases/11.3-CLASS-ID/oo-inherits-diamond`
(2002-2023, replacing the wiseowl refusal); refusals pb5580-final-inherited-twice, pb5580-inherited-prototypes-conflict,
wiseowl pb5580-inherited-copy-unavailable and pb5580-super-through-copy; oo-multi-base-super now expects COBOL8990 and
oo-multi-base-inherits is the 85 refusal (COBOL0900).

**Rows.** 2002: ten closed, two PARTIAL (2002-GR-11.2.3-2, 2002-GR-8.4.2.8.3-4), GAP 1020 → 1011; PB5580 is `half`.
2023: GR-11.3.4-4, SR-11.3.3-7 and SR-8.4.3.8.3-5 DOCUMENTED-NON-SUPPORT → CONFORMS, notes restated on four more; the
`oo-optional-items-only` selector keeps item 3 alone. GAP 0 → 0.

**Replay onto main (wave 20262322, group A).** The first branch did not land: its train (20261203T141038Z) went RED at preflight. Its
commits were cherry-picked onto main (base 8b8025eb9b) and the red was fixed at its root:
- PB6234 had moved `Build` into `OoClassTableBuilder`, so the superclass links, the multi-superclass cycle cut, the carried-class
  marking (COBOL8989) and SR7's screen were ported there, and every inventory row naming the old site was re-pointed.
- The copy model's CLR names (`ClassInterfaceName`, `FactoryInterfaceName`, `CopyClassName`, their prefixes, `OnLastSegment`) are
  classified neutral on the backend contract (BackendContractDriftTests).
- The SR5, SR6 and SR7 messages designate their citation through `EditionInfo.Designated` (StandardDesignationDriftTests).
- The stale `CompilerTemps.ForSelf(string, bool)` entry leaves `string-parameter-members.json`.

Verdicts at the replay head f97c4fe372:
- RepoDrift `Passed! - Failed: 0, Passed: 280`;
- Conformance OO filter `Passed! - Failed: 0, Passed: 802`;
- `=== GATE AUDITS: GREEN`.
