## Program shell steps 3 to 5: the program class is an emit-tree declaration

PB6882 landed steps 1 and 2 (the declaration shapes and the data initializers as nodes); this is its successor, kb/Work PB6902 (plan r2 section 4.2 P2 steps 3 to 5, kb/Work PB6838).

### Step 3, first checkpoint

The program class is now a `TypeDecl` the module declares: its header, its `ICobolProgram` interface, the shell's own fields (`__outer`, `__asCalled`, `__filesRegistered`, `__reportsConstructed`) and its contained programs are nodes, and the members whose emitters still write text stand among them as class-body doors (`UnconvertedMembers`, recorded between `CodeWriter.OpenMembers` and its run's `Close`). A type's members became one list in declaration order (`TypeDecl.Members`) because the first oracle run, which printed members by kind, changed the IL of 27 contained-program cases: Roslyn names a constructor's lambdas by the constructor's position among all the type's members, and the constructor had moved below a field. The checker does not refute what a door may declare (D17, B1), and admission refuses a type with a door. `compare_oracle.py --conversion --families ProgramShell` against 4e654c712c: CONVERSION, 9526 of 24436 cases moved, Roslyn IL and diagnostics identical. Unit tests (Lowering, Drift, Printing, Backend, Emit, CodeWriter filter) 32184 passed; RepoDrift 330 passed; `gate.py --audits-only` GREEN.

### Step 3, second checkpoint

A class body is now written as runs: `CodeWriter.OpenMembers()` opens a run of text members and its `Close()` returns the door that stands where the run was written, so a node member converts in place between two runs. `ICobolProgram.Activate` (the plain `__Activate();` form), `ICobolProgram.IsCobol85` of a COBOL-85 element and the empty `__Activate()` of a program with no paragraph are nodes. `compare_oracle.py --conversion --families ProgramShell` against 4e654c712c: CONVERSION, 9526 of 24436 cases moved, Roslyn IL and diagnostics identical. Unit filter 32184 passed.

### Where the row stops (SPLIT at step 3)

Steps 4 and 5 are not started. The rest of the class body needs node shapes the set does not have yet: a constructor (a contained program's, which stores the readonly `__outer`), a by-ref returning property (the GLOBAL bridges), and a method-group delegate (the registrar's `RegisterModule(…, Register)`, `staticReset: C.__ResetStatics` and `RunModule(__CobolModule.EnsureRegistered, …)`, step 5). Each other member is text from a producer outside the row; kb/Work PB6902 lists them.

**The measure (plan section 4.2's stop rule).** This change, whitespace ignored: converted lines changed 124 (`ProgramClassEmitter` 111, `ModuleRegistrarEmitter` 11, `ProgramEmitter` 2); printer lines 24 (`CSharpDeclPrinter`); infrastructure 130 (`EmitNodes` 41, `CodeWriter` 65, the checkers, `Admission` and `EmitCensus` 24); fix-lane changes re-expressed: none. For the total: PB6882's step 2, about 1,960 converted and 0 printer lines (DEVLOG 4493); P1a, MOVE alphanumeric 113 (DEVLOG 4485), numeric MOVE 147 (4488), group MOVE 369 and 1 printer (4492), SET 493 changed in `src` with 18 printer (merge 61669fde12); P1b, DISPLAY 172 changed in `src`, 0 printer (merge 8a2c8f1f13); the termination statements (kb/Work PB6893) had not landed at 4e654c712c and are not counted here.
