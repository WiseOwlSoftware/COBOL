## FUNCTION LENGTH walks the group cursor; a fill that sends a number is decided at bind (PB6723, PB6322; PB6677 discharged)

Wave 20262298 group A (branch `worktree-wf_ca67efa7-47d-1`). The group bundled six notes. Two landed and one was discharged.
PB6321, PB6230 and PB2622 were not done. Each has an addendum beside its note that says why.

**PB6723: one component-ordinal law.** On this tree `IntrinsicBinder.VariableLengthGroupSum` still had its own `CellOrdinal`
for a cell-backed group. It took DynBase, added the member's class ordinal minus the group's, then added a per-occurrence
shift. That is the third copy of the law that PB6314 unified. The walk now carries the group's `ViewCursor`
(`Over`, `Child`, and `Indexed` for each fixed occurrence it unrolls). A dynamic-capacity table takes its cell segment
from `StoragePath`, and a dynamic-length member takes its slot window from `ToPlace`. `CellOrdinal` is deleted, and so is
the last `WindowComposers` exemption in `WindowLevelStepDriftTests`. Probe `pb6723.cob` is an EXTERNAL record with a fixed
OCCURS 2 group, and each occurrence holds a dynamic-length item and a dynamic-capacity table. It printed LENGTH 25, 10
and 9, the hand-computed values. The emitted ordinal is now written in the shared law's expression form, so the oracle
reports C# text differences in those cases.

**PB6322: `MoveKind.FillNumber`.** A digit-only ALL literal, or a HIGH-VALUE or LOW-VALUE that the PROGRAM COLLATING
SEQUENCE makes a digit (PB5677), sends a NUMBER to a numeric or numeric-edited receiver. Until now only the emitter knew
this. It re-called `MoveClassifier.Kind` and re-derived the fill character, while `MarkFillImageStorage` had already
forced the receiver into image storage. Now one producer builds every written figurative,
`ExpressionBinder.FigurativeOperand` (INITIALIZE's VALUE senders included). It records the digit in the alphanumeric and
national sequences (`BoundFigurative.AlphanumericDigit`, `NationalDigit`). `MoveClassifier.SendsNumber` and `FillDigit`
pick the digit that matches the receiver's class (§2023:8.3.3.6.4 GR6/GR7, §2023:14.9.25.4 GR7 Table 17). `Kind` answers
`FillNumber` before the image-fill arm. The emitter takes the bound kind. Its edition test is the new register row
`DialectBehavior.FillNumberSpansReceiverDigits`, VCR 7.137, which replaces an inline `DialectLevel < 2002`; the
`InlineEditionComparisonDriftTests` entry for it is deleted. `FillNumberKindDriftTests` pins the shape.

The first version carried only the alphanumeric digit. The targeted conformance run caught the mistake:
`2002/g2mov13_figurative_category_numeric` printed `NNI=[555]` where the golden expects `[777]`. NNI is a USAGE NATIONAL
numeric-edited receiver, so it reads the national sequence. Carrying both digits and choosing by the receiver's class
fixed it. In the rerun, 3153 of 3153 passed.

**PB6677: discharged.** PB3252 slice 1 (022c58e817) already made `PicInfo.ZonedWidth` the one width read by every site.

**Self-review.** Architecture: the fill decision now lives at bind, the emitter only renders it, and one producer builds
figuratives. Code: the digit is read through the cited Table 17 class context, and the two predicates are shared by
classifier and emitter. Performance: two nullable chars per figurative, no hot-path allocation. Duplication: removed the
emit-time re-classification and the third ordinal walk.

**Targeted verdicts.**
- Unit: `Passed! - Failed: 0, Passed: 103`.
- Conformance (MOVE, figurative, national, collating, LENGTH, INITIALIZE and the PB5677, PB5176 and PB426 cases):
  `Passed! - Failed: 0, Passed: 3153`.
- RepoDrift (InlineEditionComparison, DialectBehavior, VersionChange): `Passed! - Failed: 0, Passed: 19`.
- `doc_audits.py --check`: GREEN.
