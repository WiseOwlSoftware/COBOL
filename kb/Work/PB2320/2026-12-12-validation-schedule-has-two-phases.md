# PB2320 — the ValidationSchedule target has two phases; the pre-bind one exists (kb/Work PB6390, wave 20262476 group B)

This file stands beside the note (CLAUDE.md rule 8); the note's body is unchanged.

The extract's second target, ValidationSchedule, cannot be one `Run(BoundCompilation)`: six of the Validation passes are pre-bind
syntax screens over the raw tree, and moving them behind the bind would reorder every pre-bind diagnostic behind the bind's
(kb/Work PB6390). The schedule therefore has two phases in today's order. The first exists:
`WiseOwl.Cobol.Compiler.Validation.ValidationSchedule.Screen(tree, edition, directiveSites)`, called at the head of
`BinderDriver.Bind`. When this extract lands, the driver calls `Screen` before `CompilationGroupBinder.Bind` and
`ValidationSchedule.Run(BoundCompilation)` after it; DESIGN-architecture-review §8.3's BinderDriver row says so.

**Sites:**
- `src/WiseOwl.Cobol.Compiler/Validation/ValidationSchedule.cs` (`ValidationSchedule.Screen`)
- `src/WiseOwl.Cobol.Compiler/Binding/BinderDriver.cs` (`BinderDriver.Bind`)
