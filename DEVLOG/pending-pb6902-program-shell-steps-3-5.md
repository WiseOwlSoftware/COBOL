## Program shell steps 3 to 5: the program class is an emit-tree declaration

PB6882 landed steps 1 and 2 (the declaration shapes and the data initializers as nodes); this is its successor, kb/Work PB6902 (plan r2 section 4.2 P2 steps 3 to 5, kb/Work PB6838).

### Step 3, first checkpoint

The program class is now a `TypeDecl` the module declares: its header, its `ICobolProgram` interface, the shell's own fields (`__outer`, `__asCalled`, `__filesRegistered`, `__reportsConstructed`) and its contained programs are nodes, and the members whose emitters still write text stand among them as class-body doors (`UnconvertedMembers`, recorded by `CodeWriter.Members`). A type's members became one list in declaration order (`TypeDecl.Members`) because the first oracle run, which printed members by kind, changed the IL of 27 contained-program cases: Roslyn names a constructor's lambdas by the constructor's position among all the type's members, and the constructor had moved below a field. The checker does not refute what a door may declare (D17, B1), and admission refuses a type with a door. `compare_oracle.py --conversion --families ProgramShell` against 4e654c712c: CONVERSION, 9526 of 24436 cases moved, Roslyn IL and diagnostics identical. Unit tests (Lowering, Drift, Printing, Backend, Emit, CodeWriter filter) 32184 passed; RepoDrift 330 passed; `gate.py --audits-only` GREEN.
