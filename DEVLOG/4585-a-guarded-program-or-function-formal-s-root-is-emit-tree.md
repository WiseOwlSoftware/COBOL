## Entry 4585 — 2026-12-09 13:15 PST — A guarded program or function formal's root is emit-tree nodes, and its presence is the formal's OmittedProbe

kb/Work PB6872 (arm A, `pb6872-numeric-move-a`), PB6878. PB6872's numeric MOVE landed through arm B (#2511); this branch merged main and keeps only arm A's one piece main lacked, reshaped onto the existing presence fact rather than arm A's new type (PB6885 run 2's decision: `OmittedPresence` duplicated `OmittedProbe`).

- `OmittedFormalGuard.Presence` is the formal's `OmittedProbe`, no longer a C# boolean expression: `EcBinder.MarkFormals` passes `LinkageFormal.Probe` (program, function) or `OoFormal.Probe` (method). `OmittedFormalGuard.PresenceName` names the boolean; the static `PresenceMember(DataItem)` is gone.
- A program or function formal's presence member is `OmittedProbe.Carrier.PresenceMember`, `__lnk{Uid}Omitted`, named from its Uid-keyed carrier (was `__omit{Uid}`). `ProgramClassEmitter` declares it, `LinkageBinder` bridges it into a contained program, and `PlaceRenderer` reads it.
- `PlaceTree.Guarded` builds a guarded root (§2023:14.9.4.4 GR12) as the runtime guard around the root's storage: `OmittedFormal.Ref(ref root, …)` for a storage root, `OmittedFormal.Carrier(carrier, …)` for a carrier-resident formal. It reads the presence member through its getter on `this`, which `CSharpExprPrinter` prints by name. A method formal's presence parameter still refuses by name, because the OO classes carry no tree.
- Tests: `PlaceTreeTests.AGuardedRoot_IsTheRuntimeGuard_AndAMethodFormalsPresenceRefuses`. `PlaceTreeDriftTests` adds four ARG-OMITTED witnesses and requires a guarded carrier root in the census. `BackendContract` moves the guard's text members out of row L9.
- Docs: INTERPROGRAM_DESIGN (the presence member), DESIGN-backend-abstraction L9, DESIGN-emit-tree (what `PlaceTree` refuses).

