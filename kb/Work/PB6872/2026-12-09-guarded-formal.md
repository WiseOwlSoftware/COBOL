# PB6872: arm A's guarded-formal root, finished on the existing presence fact (2026-12-09)

PB6872 landed through `pb6872-numeric-move-b` (merge d722e9deb4). PB6959 (reversed) sent `pb6872-numeric-move-a` to a finisher to land the one piece main lacked. Commit by commit:

- `880b26b1c6`: the numeric MOVE as nodes, plus the profile owner of a contained program's GLOBAL item. Main has it: `Verbs/NumericMove.cs`, `Emit/NumValue.cs`, `TreeEmission.ProfileOwners` (merge d722e9deb4). Arm A's `NumericSending.cs` and `Int128Operators.cs` were dropped.
- `980b0097f7`: ZERO and literals past 18 digits. Main has both: `NumericMove` takes ZERO, and `Int128.Parse` came in merge d722e9deb4's round 1, `9138f62b3e`. `WideIntegerRefs.cs` was dropped.
- `81f9860069`: DESIGN-emit-tree section 4. Main's text is merge d722e9deb4's.
- `0e6ac72f27`: the guarded root of a program or function formal. Main did not have it; `PlaceTree` refused it. It is kept, but reshaped. Arm A's `OmittedPresence {Member, Parameter}` duplicated `OmittedProbe {Carrier, MethodFlag}` (PB6885 run 2), so the guard now carries the formal's own `OmittedProbe`. The program class's presence member is `OmittedProbe.Carrier.PresenceMember`, and `OmittedPresence` is not added.

PB6878's first line, "a root guarded by an *-ARG-OMITTED condition", is now built for program and function formals (`PlaceTree.Guarded`). Its METHOD-formal arm still refuses by name: the presence is a method parameter, and the OO classes carry no tree. That arm belongs to the family package that first converts an OO class's places.
