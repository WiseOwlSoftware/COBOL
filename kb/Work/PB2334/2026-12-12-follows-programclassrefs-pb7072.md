# PB2334 addendum 2026-12-12 - the USE machinery's move follows PB7072 (ProgramClassRefs)

Source: the design of DESIGN-architecture-review §8.3 (18) (`DispatchEmitter`) and its refuter's finding 5 (DEVLOG entry of that
change).

`DispatchEmitter.UseMachinery`, which this note's R2 amendment moves to `DeclarativeDispatchEmitter`, calls
`DispatchEmitter.BoundedDispatch` (the call of the unit's `__Dispatch` over a pc range), and `BoundedDispatch` reads
`DispatchState` through `DispatchMethod`. Moved as this note is written, the machinery would need a reference back into
`DispatchEmitter`. PB7072 moves `DispatchMethod`, `BoundedDispatch` and the program-class node shorthand to `ProgramClassRefs`,
which `UnitEmitters` builds over `DispatchState` and hands to every emitter that calls the dispatcher. So this note's wave
follows PB7072 and takes `ProgramClassRefs` at construction. PB7058 (the debugging members) follows PB7072 the same way and names
members disjoint from this note's.
