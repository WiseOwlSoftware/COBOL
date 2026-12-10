## Entry 4508 — 2026-12-08 00:26 PST — PB6905: a GLOBAL bridge of a RECURSIVE container's cell-backed item reads the static backing through the instance

A RECURSIVE program's GLOBAL item passed BY REFERENCE (or declared BASED) did not compile: each contained program's bridge read
the container's static backing as `__outer._redef_G_X` (CS0176). Re-probe on this build: the note's program and a BASED twin both
exited 70 with CS0176 (the BASED one on `_redef_G_B` and `_scell_G_B`). Root cause: `StorageTierSlice.IsStaticMember`, the one
anchor question, did not know the members derived from a static cell (the ADDRESS-OF backing, a BASED bridge's cell property and
backing), though `OoEmitter.EmitPointerBackings` declares them static. `IsViewOfStaticCell` adds them. After: both programs print
`0008` and `0005`. Goldens: `pb6905_global_of_recursive_container` (2002 and later) and `pb6905-recursive-at-85` (COBOL0885).
Targeted tests: the four pb6905 conformance rows pass (`Passed: 4`), 24 unit tests over GlobalBridge, StorageTier and Recursive pass.
This branch also carries PB6908 (the USE tiers and EC selectors as emit-tree nodes), merged from pb6908-program-shell-step-5; its entry is DEVLOG/4505.

