## Entry 4533 — 2026-12-08 13:18 PST — PB6912 step 4b: the host entry's Call is emit-tree nodes, and P2 is complete

**The mechanism.** `HostEntryEmitter.CallBuilder` builds `Call` as a `MethodDecl`.
- **Parameters.** By `ref` for BY REFERENCE. `Nullable<T>` or a nullable reference for OPTIONAL. Each carries its repository
  `FormalAttributes`, and the RETURNING record goes on `ReturnAttributes`.
- **Body.** The parts DESIGN-external-repository §4.3 lists, in order:
  - the registration;
  - the landing, with `RequireDistinct` or the `Unsafe.AreSame` alias arm;
  - `CallProgram` inside try/finally decodes;
  - the first refusal's throw;
  - the result.
- **Cells.** A record that holds references has its cell captured in one `DisplayClassDecl`, which the argument's `OverField`
  closures read and write.
- **Arguments.** Each is `CallEmitter.Described`'s new node twin: a `CloneWith`, which the C# printer now prints
  (`record with { … }`; it threw before). Every argument of `CallProgram`, `Area` included, is positional.
- **Deleted text helpers.** `EmitCallBody`, `Storage`, `ReceiverSeed`, `Arg`, `ArgOver`, `Decode`, the text `NumericDecode`
  and `Unsigned16`, `GroupCrossing` and `GroupImage`.
- **The atom table.** `GroupAtomTable` declares `__GroupAtoms` as a `StaticClass` `TypeDecl` (`RefNode`), so a node can name an
  atom array.

**What the work found, and fixed at its root.**
- `RuntimeRefsRenderer` typed a generic type that names itself in its own signature as the open definition. So
  `ManagedPointer<string>.Cell(…)` typed as `ManagedPointer`1`, and the checker refused its initializer. It now writes the
  instance over the definition's parameters.
- An object-reference formal names its class as a `ModuleType`. The OO emitter still writes that class as text, so the checker
  refused it in 13 suite cases (for example 2002/g2exi04). `EmitModule.OoTypes` now names the classes, interfaces and
  skeletons that the text declares. The checker resolves those names, and B9 treats them as references. Test:
  `EmitTreeCheckerTests.AnObjectTypeTheModuleDoesNotDeclare_Resolves_AndIsAReference`.
- The branch's gate found a sibling case: a formal whose class another assembly declares (REPO-11,
  `ExternalRepositoryResolutionTests.AnEntryNamingAClassNoEntryPublishes_IsRepo11`, kb/Work PB6927). `OoTypes` therefore
  holds the compilation's imported classes and interfaces too, which reserve no name in the module.

**The conversion oracle.** Run against base 4b2b290138, `--conversion --families ProgramShell,Repository,GroupRecords,ParametersAndLinkage`.
- 9532 of 24444 cases moved their tree or their C# text, and 8 changed their IL.
- The 8 are exactly the OPTIONAL value-type formals: 2002/pb971, pb2671, pb5623, pb6107, pb615, pb2087,
  g2002-call-restricted-pointer, and 2014/pb971_function.
- The text's `x is null` on a `ref Nullable<T>` made Roslyn copy the value to a temporary before reading `HasValue`. Rule B9
  makes the node read `HasValue` on the parameter in place.
- An experiment let B9 accept `is null` on `Nullable<T>` and printed it. It gave `=== ARCH-ORACLE: CONVERSION — 9532 of 24444
  cases moved … the Roslyn IL and the diagnostics are identical`, so the copy is the only IL difference. The experiment was
  reverted, and B9 is kept because the in-place read is the IL a CIL back end emits.
- The conformance runs of those cases and of the object-reference cases passed: 14 of 14.

**Re-recorded (DESIGN-test-build-ci §3.3).** The change to their text is intended, and the oracle shows their IL is unchanged.
- In each `tests/WiseOwl.Cobol.Tests.Characterization/Snapshots/char_*.g.cs.txt` (the 14 files: arithmetic, call,
  conditionals, group_move, initialize, intrinsics, move_basic, occurs, perform, redefines, renames, seq_file, string_ops, and
  typedef.2002), one line changed: `CallProgram(…, "EC-PROGRAM-NOT-FOUND", true)`, which is now positional.
- `UnconvertedCSharpSites.json` lost `EmitCallBody`, `EmitEntry` and `GroupAtomTable.Emit`.
- The `ThrowArmRatchet` pin for `HostEntryEmitter` is 3.
- `src/WiseOwl.Cobol.Runtime/RuntimeAbi.pin`'s `boundary-hash` is repinned with `abi_pin.py repin`. It hashes the tokens of the fixture's
  `CallProgram` calls. Their text changed (the positional not-found name, the explicit `(ManagedPointer)` and `Nullable<NumProfile>`
  conversions) and their IL did not, so the call ABI stays 6.

**Tests.**
- `HostEntryShapeDriftTests` reads the node text: folded whitespace, typed cells, positional `Area`, qualified record names.
- `RepositoryReaderTests` accepts the `Nullable<T>` of an OPTIONAL value formal.

**Stop rule.** This step's `git diff -w` of `src` is 335 added and 202 deleted lines. PB6838 P2 is complete: the program shell,
the registrar, the USE tiers and the host entry class are all nodes.

