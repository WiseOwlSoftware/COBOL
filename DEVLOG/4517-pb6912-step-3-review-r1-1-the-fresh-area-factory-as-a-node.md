## Entry 4517 — 2026-12-08 06:16 PST — PB6912 step 3: review R1-1, the fresh-area factory as a node, and the published record's node set

kb/Work PB6912 (PB6838 P2's last step) continues after #2533. This branch fixes review round 1's open lead, converts the
fresh-area factory (step 3b), and adds the node set the published record struct needs (step 3a's first half). It SPLITs
before the producer: a converted record is a `TypeDecl`, which cannot stand inside the host entry class while that class is
text, so the producer and step 4 must land together (`kb/Work/PB6912/2026-12-08-record-node-set.md`).

**R1-1.** `EmitBodyChecker` started a lambda's body with only its own environment's stored variables. It refused a lambda of
an inner environment that reads an outer one's variable, though Roslyn compiles it. Now every environment in scope counts.
The new theory holds both arms to Roslyn: clean, and CS0165 when the outer store follows the lambda.

**Step 3b.** `DataEmitter.FreshArea` returns the node `static () => cell`. The variant sweep found one other producer of the
same text, `ExternalCellSeed`'s factory arm, and converted it the same way. The text callers take a hole. A hole prints as an
operand, so the host entry's seed initializer is now parenthesized. `HostEntryShapeDriftTests` reads through the parentheses,
and the ABI boundary hash, which reads those tokens, was re-pinned (`abi_pin.py repin`; the call ABI stays 6). Re-pinned file:
`src/WiseOwl.Cobol.Runtime/RuntimeAbi.pin`. Conversion oracle against cc1d3484ed: CONVERSION, 203 of 24444 cases moved
their tree or C# text, and the Roslyn IL and diagnostics are identical.

**Step 3a's node set.** Declarations: `AutoPropertyDecl` (`{ get; set; }`, named through its accessors), a record struct's
one public parameterless constructor (D19), `MethodDecl.IsReadOnly` under a new rule D20, and `out` parameters, which the
body checker holds to definite assignment. Expressions and statements: `For`, `Coalesce`, `ThrowExpr`, `ArrayLength`,
`IsPattern` with a property pattern and a designation assigned only where the test is true, and `NullConditionalGet`. Each
planted defect is held to the Roslyn error it predicts (CS8958, CS0708, CS0082, CS0523, CS8657, CS0106, CS1604, CS1605,
CS0266, CS0269, CS0177, CS8115, CS0019, CS0103, CS1061, CS0165, CS0117). `PublishedRecordNodeSetTests` compiles every
shape clean. No producer builds them yet, so no generated IL moved. The IL backends read no emit tree yet, so "both IL
backends" stays N/A for these nodes, as for steps 1 and 2.

**Self-review.** A readonly method's call of a get-only property's getter through `this` passed silently; C# calls it on a
copy, so D20 now refuses it, as it refuses a non-readonly method. A throw expression printed as an operand would be
parenthesized, which C# refuses (CS8115), so the printer writes a conditional's arm and `??`'s right bare.
`x?.P` is no atom, so a member access after it never joins its chain.

**Proof.** Targeted unit filter (Lowering, Drift, Printing, Backend, Emit, CodeWriter, Repository, HostEntry, External,
Linkage): 32561 of 32562 passed before the re-pin, the one red the boundary hash; at the branch's last code change, 32571 of
32571 passed, and Characterization 39 of 39.

**Stop rule.** `git diff -w` of `src` against cc1d3484ed: 389 added, 44 deleted, 433 lines. Add this to C.

