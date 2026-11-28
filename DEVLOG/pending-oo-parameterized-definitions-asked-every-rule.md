## An unexpanded parameterized class or interface is asked the OVERRIDE, IMPLEMENTS, conformance and parameter-name rules

A parameterized class or interface that nothing expands binds as itself (kb/Work PB2051), and every syntax rule of its text
governs it. Three leads (PB6235, PB6236, PB6237) found the post-bind passes still skipped it, one root: the passes iterated
the emitted lists, and the declaration-slot screen was a hand-written list.

**What the re-probe showed.** Nine programs, each a skeleton `CLASS-ID. P USING T` (or `INTERFACE-ID. P USING T`) that an
ordinary definition would be refused for, compiled clean on the unfixed build at `--std 2002` and `--std 2023`: OVERRIDE with
no superclass method, OVERRIDE of a FINAL method, a redefinition without OVERRIDE, a PROPERTY subject named like a superclass
property, an IMPLEMENTS of an interface with an unimplemented prototype, an override with a PIC 9(4) formal over a PIC X(4)
one, a GET RETURNING PIC 9(5) with a SET USING PIC X(3), an interface inheriting two nonconforming prototypes, and a
parameter-name written as an INDEXED BY index-name.

**The fix.** `OoClassTable.ClassDefinitions` and `InterfaceDefinitions` are the one enumeration of the definitions bound as
themselves (the emitted lists plus the unexpanded parameterized ones). `ResolveOverrides` (§2023:11.7.3 SR3 and SR4,
§2023:13.18.42.3 SR4) and the four `OoConformance` passes (§2023:11.6.3 SR5, §2023:11.7.3 SR9, §2023:8.4.3.9.3 SR7,
§2023:11.8.3 SR2) read it, as the interface SR4b loop, the IMPLEMENTS capture and `MethodAt` now do instead of each spelling
its own `Concat`. A skeleton whose superclass is a parameter-name is skipped by `ResolveOverrides` (its inherited method set
is each expansion's, §2023:9.3.8.2.4) and `ValidateImplements` returns no covariant adapter for a skeleton. The pairs that turn
on a parameter-name were already the most-favourable readings (`SetOperands`, `TurnsOnParameterName`), so no comparison was
added. `BinderDriver.Bind` now binds the skeletons before `ResolveOverrides`, because a PROPERTY clause's accessors are a fact
of the bound data.

The new goldens exposed one more defect, found by the 2014 leg: COBOL0838 cited §2023:11.7.3 SR3 at every edition. It now cites the edition in force (§2002:11.6.2 SR3, §2014:11.7.2 SR3, §2023:11.7.3 SR3, each through `cite.py --check`), and the code leaves the 2002 open sweep of `edition-citation-sweep.json`.

For PB6237 the screen's slot list became a table, `OoExpansion.DeclarationSlots`, with `IndexNameListContext` added (and the
cd-name and record-key-name rules). A sweep of every other declaring slot, in the class and in a method, found each already
refused; only the index-name list escaped, in the OBJECT, FACTORY and method elements, which are source elements of their own.
`OoExpansionDeclarationSlotDriftTests` holds the table total over every `def`-labelled name rule of the generated parser.

**Goldens.** Nine refusals, each at 2002, 2014 and 2023 with the code its ordinary twin draws (COBOL0838, 0839, 0837, 2563,
0841, 0829, 2727, 2762, 2239), and `pb6235_skeleton_rules_legal`, which proves a conforming skeleton (including a formal-typed
override over a class-typed base and a formal superclass) is still accepted.

**Rows.** Every rule involved was already OK for the ordinary definition, so no inventory row changed; the three notes carry
`closes_rows: []` with the reason. **Self-review** (architecture, full code, performance, duplication) found nothing further:
the one enumeration replaced three separate `Concat`s, and `IsSkeleton` is a linear `Contains` reached only on the rare
covariant-RETURNING path.
