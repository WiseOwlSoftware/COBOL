## PB6278: one enumeration of the name set for the hiding questions and OtherThanData

The R2 finding `reference-resolution-2--duplication--f1#1` (kb/Work PB6278) still held on this tree (base 9ee2c7f381).
The cross-class nearest-declaration ranking was written twice. `SymbolTable.NearestInNameSet` ranked the name set as
declared. `SymbolTable.Declarations.OtherThanData` ranked its own list, `NonConditionDeclarationsOf` (constant, index,
file, report, cd-name), plus a condition-name arm, with its own `Offer`. Only prose and `GlobalNameClassDriftTests` kept
the arm order in step. PB4713 and PB5973 each had to add their class to both lists.

**The two lists asked different questions, so a single shared list would change behaviour.** The resolver ranks every
declaration, hidden or not, at the unit's tiers. OtherThanData ranks what a reference written in a scope can still name:
- its index-name and condition-name arms read `IndexCandidates` and `TryResolveCondition`, which see the method tier
  (§2023:11.7.4 GR5);
- a hidden GLOBAL file or report is not an answer;
- an index-name that the qualifiers reach none of ranks at `int.MaxValue`.

**The fix keeps one enumeration and offers it in two views.** `NearestInNameSet` takes `Scope? referencedIn`:
- null ranks the set as declared, which is what every hiding question already asked;
- a scope ranks what a reference there can still name, over the new `SymbolTable.ReferenceableOtherThanData`.

Each class is one arm that holds both views:
- the file arm calls `FileNamed` at `NameReach.Visible` (as named) or `NameReach.Qualifier` (as declared, hidden or not);
- the report arm drops a hidden report only when a scope is given;
- the constant arm carries `DeclarationRefused` in both views. Only OtherThanData's callers read it.

The resolver rejects a referenceable question that asks for a class with no referenceable arm (`ArgumentException`).
OtherThanData now makes one call: index-name only when a data-name is left standing, otherwise
`ReferenceableOtherThanData`. These are deleted: `NonConditionDeclarationsOf`, OtherThanData's `Offer` and
`SymbolTable.ReportNameDepth`, whose only caller was the deleted list.

**There is one arm order now, and it is OtherThanData's: condition-name after cd-name.** A tie at one depth is a
§2023:8.3.2.2 conflict, already reported at the declaration. In such a tie every OtherThanData refusal still names the
class it named before. In the as-declared view, a condition-name tied with a constant-, index-, file-, report- or
cd-name now yields to that other class, which changes only the hider that such a conflict's hiding refusals name.

The moved index comment cited §2023:8.4.6.2.1 GR2 for "qualification is applied over the whole set". GR2 is "If only
one item is identified"; the qualification rule is GR1, and the comment now cites GR1 (checked with cite.py).

**Drift test.** `GlobalNameClassDriftTests` now pins one list: OtherThanData asks the resolver over
`ReferenceableOtherThanData`, `SymbolTable.Declarations.cs` has no `Offer` of its own, and the referenceable view reads
`IndexCandidates(name, qualifiers, scope)`, `TryResolveCondition(name, scope,`, `NameReach.Visible` and
`_hiddenReportNames`. The file asks are now `FileNamed(`.

Docs: `docs/INTERPROGRAM_DESIGN.md` described the ranking as `DataBinder.NonDataDeclarationOf` and
`DataBinder.NonConditionDeclarationsOf`, which were long gone. `docs/rearchitecture/DESIGN-listing.md`'s caller table
for `IndexCandidates` also named the deleted list. Both now describe the current shape.

No golden: the change is behaviour-neutral, and no inventory row is affected (`closes_rows: []`).

Verdicts:
- `=== ARCH-ORACLE: IDENTICAL — 23833 cases (baseline 9ee2c7f38153, new 9ee2c7f38153-dirty) ===`
- targeted unit filter (GlobalNameClass, SymbolTableDeclarations, NameTableOwnership, CapacityRegisterReference,
  UserWordDeclaration, DataBindStateBoundary, SymbolEntry, DataBinderNameReference): `Passed! - Failed: 0, Passed: 58`
