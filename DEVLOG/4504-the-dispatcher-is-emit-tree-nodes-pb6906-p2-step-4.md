## Entry 4504 — 2026-12-07 21:32 PST — The dispatcher is emit-tree nodes (PB6906, P2 step 4)

`DispatchEmitter` now declares the program class's dispatcher as emit-tree nodes: `__N`, the debugging fields, `__Activate`, `__useActive`, `__RunUse`, `__IoCheck`, the debug runners and `__Dispatch`, a `While` over a `Switch` of one section per paragraph with the transfer `Label` after it. Each paragraph's sentences remain runs of the statement emitters' text inside its section. An OO method builds the same bodies and writes them into its text as local functions, which no node declares (kb/Work PB6907).

The C# printer gained `Switch` (a section prints `break;` only when its body can complete), `Label`, `Goto` and `params`. The checker gained B7 (switch sections), B8 (label names), D12's parameter-array half and the comparison of two runtime enum values. A member of a primitive type (`string`'s indexer, `int.ToString`, `Int128.Parse`) is now declared by its `PrimitiveType`. The program class's self type is its qualified name, so a contained program's dispatcher refers to its own class.

What stays text, with an owner for each, is listed in kb/Work PB6906. Its decisions 1 to 8 record the shape. The text sites stay in the three members the hatch ratchet already listed, and three others leave the list.

Proof: `compare_oracle.py --conversion --families ProgramShell` against 560c8c4061 printed CONVERSION: 9528 of 24438 cases moved their tree or C# text, and the Roslyn IL and the diagnostics are identical. After that verdict, the 14 characterization snapshots of `EmittedCSharpSnapshotTests` (`tests/WiseOwl.Cobol.Tests.Characterization/Snapshots/char_*.g.cs.txt`) were re-recorded.

Measure (`git diff -w` of `src`): 888 converted lines, 58 printer lines, 68 infrastructure lines, no fix-lane changes. The P2 total to date is about 3,340 converted and 251 printer lines.

Step 5's rest is next: `UseTierEmitter`, `HostEntryEmitter`, `UnitEmitters` and the GLOBAL bridges.

