## 2026-11-30 - the route decided and the line held; the threading waits for Cut 3 (wave 20262216 group A)

Re-read on main: 16 `Values/` files name `ExceptionState.` or `RunUnit.` 54 times outside comments (CobolNum.Image 6, CobolFloat,
CobolIndex, CobolDynString and LocaleCollation 5 each, ...); the note's 52 lines at the pin grew by two.

**Landed:** the Target's first half. DESIGN-architecture-review §8.3 (7) now states the values layer's raise contract (an interface
in the values namespace with exactly the members the kernels call, implemented by `ExceptionEngine`, handed down by the caller;
`LocaleCollation` takes the `LocaleState` from its caller) and why its threading lands with PB2349: the emitted call passes the
captured run unit's engine through the `RuntimeMembers` handle Cut 3 introduces, so before Cut 3 there is no emitted handle to
pass. `ValuesLayerRaiseDriftTests` (new) is the ratchet the note asked for as ExceptionLayeringDriftTests: each `Values/` file
names the ambient facade at most its measured count, and a fall lowers the count in the same change.

**Open:** the interface, the engine's implementation and the per-kernel threading. `blocked_by: [PB2349]` records the order.

**Sites:** `docs/rearchitecture/DESIGN-architecture-review.md` §8.3 (7), `tests/WiseOwl.Cobol.Tests.Unit/ValuesLayerRaiseDriftTests.cs` (whole: a new file).
