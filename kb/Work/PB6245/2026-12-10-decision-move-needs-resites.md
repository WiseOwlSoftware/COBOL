## PB6245 decision (2026-12-10): scheduled as its own slice; the move is blocked on code-read re-sites, not on design

Measured on this tree. The move is mechanical and behavior-neutral: `FunctionValueField` is in namespace `WiseOwl.Cobol.Runtime` (a
file move to `Intrinsics/` changes no name), and the table(ALL) argument ABI is named only through `RuntimeApi.TableAllArgs`,
`TableRequireOccurrences`, `TableArgConcat` and `TableWith` (`nameof`-driven), so the emitted text follows from one file. What makes
it a slice of its own is the evidence that names the members by file:
- 4 stored 1985 code reads (`1989-RV-A.2.25.4-1`, `-2`, `1989-RV-A.2.45.4-1`, `-3`) name `CobolTable.cs#AllArgs`; `code_read_landing`
  refuses a move until each is re-sited (`code_reads.py resite`, valid only while the member text is unchanged) or re-read.
- about a dozen inventory rows (`AR-15.74.3-2`, `FMT-15.60.2`, `FMT-15.61.2`, `FMT-15.62.2`, `FMT-15.76.2`, `FMT-15.98.2`,
  `RV-15.61.4-1`, `-2`, `1989-AR-A.2.12.3-1` for `FunctionValueField.cs`) need one `record_verdicts` retire-and-name batch.
- `PublicAPI.Shipped.txt` carries `CobolTable.AllArgs`, `ArgConcat` and `With`; moving them is one re-baseline.
- the §2023:15.3 unification (one raise for `CobolTable.RequireOccurrences` and `CobolIntrinsics.RequireArguments`) changes the member
  text of both, so the code reads naming them are owed the re-read by a reader and a refuter, which an implementer cannot supply.
Order for the slice: (1) move the members verbatim and `resite` the four reads and the inventory rows; (2) in a second change,
unify the raise and carry the re-reads. Owner of the step: the R-step Move waves of the runtime (DESIGN-architecture-review §8.2).
The note stays open on 1985 because its two code reads and the unified raise are 1985 evidence (`§1989:A.2.2 p5`).
