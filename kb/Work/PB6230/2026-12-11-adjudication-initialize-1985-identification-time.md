## ADJUDICATION: when COBOL-85 INITIALIZE identifies identifier-1's subscripts and reference modifier (kind: adjudication, row 1985-GR-IV.4.3.8.4.4-3)

**The question.** `INITIALIZE K W(K:1) REPLACING NUMERIC DATA BY 2 ALPHANUMERIC DATA BY "Z"` with `K PIC 9 VALUE 3`, `W PIC X(6) VALUE "abcdef"`: at `--std 85` the compiler prints `2 aZcdef`
(W(2:1) stored, the reference modifier read with the new K). Is that what §1985 requires, or `2 abZdef` (W(3:1), every identifier-1 identified once as the statement begins)?
The question arose in the re-read of the code read `1985-GR-IV.4.3.8.4.4-3` that PB6230's move of identification into the binder owed (the cited `PlaceIdentification.Freeze` no longer exists).
Probe: `E:/COBOL-coord/scratch/op1985/init-order/init1.cob` (the refuter's `r1.cob`, unchanged); behaviour is the same before and after PB6230 (the oracle's C# text is identical modulo local names).

**Reading A, the refuter's (`1985-pb6230-a-refute.json`, OVERTURNED).** 1985 INITIALIZE has no timing rule of its own, so §1985:IV.4.3.8.4.4 GR3b's fallback applies: a reference modifier with no subscript is evaluated "at the time
subscripting would be evaluated" (the same GR3b), which is the once-as-the-first-operation default of §1985:IV.4.3.8, so `abZdef`. §1985:VI.6.17.4 GR2's "an implicit MOVE statement to the identified item" says what is moved,
not when identifier-1 is identified, and "a series of MOVE statements" describes the elementary stores, not a fresh identification of identifier-1. Beside it: §2023:14.9.20.4 GR3 needed an explicit sentence ("the same as
if a separate INITIALIZE statement had been written for each identifier-1") to make the per-identifier-1 statement, which argues the 1985 text did not already say it. The refuter itself marked the verdict DOUBTFUL
rather than overturned if GR2 is read as making each identifier-1 its own statement.

**Reading B, the implemented one.** §1985:IV.4.3.8 applies only "Unless otherwise specified by the rules for a statement"; §1985:VI.6.17.4 GR2 is that rule: "all operations are performed as if a series of MOVE
statements had been written, each of which has an elementary item as its receiving field", GR6 orders the stores left to right, and a MOVE identifies its receiver "immediately before the data is moved to the
respective data item" (§1985:VI.6.19.4 GR2). "All operations" includes identifying each receiver; so K is stored first and `W(K:1)` is identified at its own implied MOVE. The project already reads the same
sentence shape for MOVE CORRESPONDING that way (§1985:VI.6.19.4 GR1 "in separate MOVE statements", docs/conformance/3/D-CORR85.md, `BoundCorresponding.PairIdentification`); a once-at-start INITIALIZE would contradict it.
The 2023 explicit sentence states the existing effect, as §2002:F.1 not listing INITIALIZE among the changes affecting existing programs is consistent with (informative only).

**The ruling.** An independent adjudicator (`E:/COBOL-coord/scratch/op1985/init-order/verdict.md`, run by the coordinator, not by this branch's implementer) ruled CONFORMS: `2 aZcdef`, reading B, every citation run
through `cite.py --check`. Evidence it observed: Wise Owl at `--std 85` `I1=2 aZcdef`, `I2=0   cdef`, `I3=4 aaaabbbbccccdddQ`; GnuCOBOL 3.2.0 `cobc -x -std=cobol85` identical. Were the text judged silent, CLAUDE.md rule 1
(kb/Work R13) hands the choice to GnuCOBOL, which prints the same. Neither reading yields `abZdef` as required behaviour. This implementer did not decide the dispute; an earlier edit of the refuter's record by the
implementer was a defect and has been reverted (the record is the refuter's own text again).

**Applied.** `code_reads.py adjudicate --edition 1985 1985-GR-IV.4.3.8.4.4-3 --verdict CONFORMS --ref` this note (the register's path for an adjudicated dispute; the refuter's record stays OVERTURNED beside it).
The documentation gap the adjudicator found is closed: `docs/conformance/3/D-INIT85.md`, DESIGN-binder-bound-tree.md section 3.10, the `InitializeBinder.cs#Bind` comment, CONTROL_FLOW_DESIGN.md, and the witness
`conformance:cases/VI.6.17@1985-INITIALIZE-STATEMENT/pb6230_initialize_receiver_identified_at_store_85` (expected `I1=2 aZcdef`, `I2=0   cdef`, `I3=4 aaaabbbbccccdddQ`, computed from the rules above).
