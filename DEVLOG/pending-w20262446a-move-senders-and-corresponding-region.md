## Floating-point and de-editing MOVE senders, and MOVE CORRESPONDING's deferral region, as emit-tree nodes (PB6886, PB6894; PB6892 landed)

Wave 20262446 A took the DISPLAY-node group (kb/Work PB6892, PB6886, PB6894, PB6874) and converted the two shapes whose prerequisites had landed.

**PB6886, the numeric MOVE.** The re-probe on main 40861371e6 (`probes/fsend.cob`, `probes/fstd.cob`) showed seventeen MOVEs still text: every
floating-point sender into a fixed-point, edited or other-usage floating-point receiver, and every numeric-edited sender. `Verbs/NumericMove.cs` now builds
them: `FloatSent` reads a floating-point item of another usage as `double` (checked by `CobolFloat.Sending` for a standard usage, §2023:14.6.13.2 GR3), `Landed`
lands it at the receiver's `ReceiverScale` through `CobolFloat.ToScaledUnchecked` with truncation (§2023:14.6.8.2 GR4; the approximation twin for a frozen function
value), `FloatStored` stores it into a floating-point receiver (`StoreSingleChecked` for binary32, §2023:14.9.25.4 GR6d.4.a), and `DeEdited` gives a numeric-edited
sender's value as de-editing establishes it (§2023:14.9.25.4 GR6d.1; `CobolEdit.DeEdit` with its editing configuration as typed constants, or
`CobolLocaleEdit.DeEdit`). Each is the text's arm (`NumericRenderer.FieldNumCore`, `StoreArgs`, `EditedLanding`, `MoveEmitter.ConvertSource`'s float arm) as nodes.
The probe's run output is byte-identical before and after; the printed C# loses only the trailing default arguments the printer drops.

**PB6894, MOVE CORRESPONDING.** Under EC-DATA-INCOMPATIBLE checking the implied MOVEs run inside §2023:14.7.6 GR6's deferral region, which was text because the
tree had no `Try`. It has one now, and `CodeWriter.OpenStatements`/`CloseAsNodes` records the pairs as nodes, so `CorrespondingEmitter.Deferred` builds the region
as Move statement nodes (`DeferralRegion`) for every CORRESPONDING verb; a pair still on text, such as ADD and SUBTRACT CORRESPONDING's arithmetic, is the one hatch
in the `try` body. The first shape put the run in a new member, and the preflight's `UnconvertedCSharpRatchetDriftTests` refused it (a member that opens a run is a
raw-text site, and the list takes no new member): the run now opens in the listed `Deferred(Action)` and the nodes come from a static builder.

**Register.** PB6892 is `landed`: DisplayNodes landed in 64b4203335 and every shape it refused is a line of PB6895. The stale `blocked_by` of PB6886 (PB6872) and
PB6894 (PB6873) are cleared, both blockers being landed. PB6874 was re-probed (SET pointer TO ADDRESS OF and SET ADDRESS OF a based item are still text: their
cell and based-pointer members are places `PlaceTree` does not name) and carries no work this wave. No conformance row moves (`closes_rows: []`, behaviour-neutral).

**Proof.** `python scripts/arch/compare_oracle.py --conversion --families Move,Display,Set --base 40861371e6`: `=== ARCH-ORACLE: CONVERSION — 74 of 24471 cases
moved their tree and/or C# text and nothing else: the Roslyn IL and the diagnostics are identical ===`, exit 0. `NumericMoveTests` (25 Move nodes) and
`GroupMoveTests.TheDeferralRegionOfMoveCorresponding_IsMoveStatementNodes` hold the shapes; the targeted unit filter passed 94 of 94.

**Self-review.** The float sender's same-usage exclusion keeps GR6c's copy with `SameUsageFloat` (a checked same-usage read is text, never the conversion); the
de-edit arm refuses PICTURE EDITING rules as the edited receiver does; the region's local name is taken before the pairs emit, as the text took it, so every later
name is unchanged.
