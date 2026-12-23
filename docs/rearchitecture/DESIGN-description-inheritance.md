# DESIGN — How a data description gets what it does not write itself

Status: step 1 of §8 is implemented; the rest is design. Scope: the clauses and attributes that reach a data item from somewhere other than
its own entry (USAGE, GROUP-USAGE, SIGN, the implied PICTURE, VALUE, SYNCHRONIZED and ALIGNED, JUSTIFIED, BLANK WHEN
ZERO, BASED, ANY LENGTH, DYNAMIC LENGTH, EXTERNAL, GLOBAL, the type identity), through an enclosing group, a TYPE
clause, a SAME AS clause, an implication rule or a description the compiler makes.

Relation to the other designs:

- It **replaces** `DESIGN-data-model.md` §2.4's placement of `Pic`, `OwnSign`, `OwnUsage` and `RawValue` in a "declared
  core" of `DataItem`, §2.5 steps 0 to 3 (the order of `SynthesizeImpliedPictures`, `ExpandTypesPass`,
  `UsageInheritancePass` and the sign pass) and §2.5.1 (the one classified copy).
- It **extends** `DESIGN-binder-bound-tree.md`: the description-completion passes leave the pipeline, the other passes
  stay.
- It **extends** `DESIGN-architecture-review.md` §8.1: the new model types live in `compiler.model`, the computation in
  `compiler.binding`; no new edge.

Until a step of §8 lands, those documents describe the code and this one describes the target.

## 1. Recommendation

Split what `DataItem` holds in one set of mutable fields into three things with three types:

1. **`WrittenEntry`**: the clauses one entry writes, immutable, each with its position. Made once by entry bind.
2. **`EffectiveDescription`**: what the item is described as, immutable, each attribute carrying its **origin** (the
   entry and the clause the user wrote, and the rule that brought it here). Made once per item by one function, the
   `Describer`, from (the clauses in force at the item, what the enclosing group hands down, whether the item is
   elementary). Asked on demand and kept, so no reader depends on a pass having run.
3. **Structure** (`DataItem` as it is: identity, parent, children, OCCURS, REDEFINES, level 66 and 88, storage facts).
   TYPE and SAME AS composition builds structure only. It copies no clause.

A reader takes the type it means. A rule about what the user wrote takes `WrittenEntry`. A rule about what the item is
takes `EffectiveDescription`. Neither can be had in a half-finished state. A diagnostic is reported through one
function that takes the origins of the clauses in the fault and decides where it is reported and what it names.

Full unification of `DataItem` is **not** recommended. OCCURS, REDEFINES, RENAMES, names, condition-names and the storage
facts stay where they are: they are structure, they are not inherited, and their defects (§5) have other causes.

The smallest part worth doing alone is steps 1 and 2 of §8 (the written entry as a type, and one closed list of clause
kinds that the compiler checks). The part that removes the defect class is steps 3 and 4. Steps 5 and 6 are optional
and are judged again after step 4.

## 2. The rules this subsystem implements

The standard gives five ways a description gets a clause it does not write. Each edition is cited where it was checked.

| Way | Rule | Editions checked |
|---|---|---|
| From the enclosing group, USAGE | "If the USAGE clause is specified or implied at a group level, it applies only to each elementary item in the group" | §2023:13.18.60.4 GR1, §2014:13.18.60.3 GR1, §2002:13.16.58.3 GR1, §1985:VI.5.14.4 GR1 |
| From the enclosing group, SIGN | "or for each numeric item subordinate to the group to which it applies" | §2023:13.18.52.4 GR1, §2014:13.18.52.3 GR1, §2002:13.16.50.3 GR1, §1985:VI.5.12.4 GR1 |
| From the enclosing group, SYNCHRONIZED | "it is treated as though it had instead been separately specified for each of the subordinate elementary items for which this clause is permitted" | §2023:13.18.55.4 GR1 (the group form is in 2023 only) |
| From the enclosing group, GROUP-USAGE | "All subordinate group items shall be explicitly or implicitly described as GROUP-USAGE NATIONAL" | §2023:13.18.29.3 SR3 |
| From the enclosing record, GLOBAL | "All data-names subordinate to a global name are global names" | §2023:13.18.27.4 GR1 |
| From a type | "as though the data description identified by type-name-1 had been coded in place of the TYPE clause" | §2023:13.18.57.4 GR1, §2014:13.18.57.3 GR1, §2002:13.16.55.3 GR1 |
| From a type, EXTERNAL | "the record descriptions in which it is specified are also external and subject to the same rules" | §2023:13.18.22.4 GR3 |
| From another entry | "as though the data description identified by data-name-1 had been coded in place of the SAME AS clause" | §2023:13.18.49.4 GR1, §2014:13.18.49.3 GR1, §2002:13.16.47.3 GR1 |
| From another entry's groups | "the effect is as though that USAGE clause had been specified for the subject of the entry" (and GR4 for GROUP-USAGE, GR5 for SIGN) | §2023:13.18.49.4 GR3, GR4, GR5 |
| Implied PICTURE | "The PICTURE clause may be omitted for an elementary item when an alphanumeric, boolean, or national literal" is the VALUE | §2023:13.16.3 SR9 |
| Implied PICTURE through a type | "that implicit PICTURE clause becomes part of the description of the subject of the entry" | §2023:13.18.57.4 GR3, §2014:13.18.57.3 GR3 |
| A compiler temporary | "the description, class, and category of the temporary data item is that specified by the description in the linkage section" of the returning item | §2023:8.4.3.2.4 GR1 |

Four facts of the text shape the design.

**The standard's model is substitution.** TYPE and SAME AS are "as though ... coded in place". The result is then an
ordinary description, to which the group rules apply. So the right computation is: put the clauses in place, then
describe the tree once. It is not: describe the source, copy the result, patch it.

**Both copies state what they leave out.** TYPE leaves out "the level-number, name, alignment, and the GLOBAL, SELECT
WHEN, and TYPEDEF clauses" (§2023:13.18.57.4 GR1). SAME AS leaves out the level-number, the name and five clauses. So
a clause is carried unless a list names it, and a new clause is carried by default.

**The subject of TYPE or SAME AS writes almost nothing itself.** §2023:13.16.3 SR14 admits beside TYPE only BASED,
CONSTANT RECORD, EXTERNAL, GLOBAL, OCCURS, PROPERTY, TYPEDEF, VALUE and the validation clauses. §2023:13.16.3 SR12 admits
beside SAME AS only CONSTANT RECORD, EXTERNAL, GLOBAL and OCCURS. Only VALUE (§2023:13.18.57.4 GR3, the subject's is
used) and BASED (§2023:13.18.57.4 GR4, "that BASED clause applies") can meet a clause of the same kind from the type.
The merge is two named cases, not a general "the receiver's own wins".

**Representation does not cross into a copy from outside.** "No group item to which the subject of the entry is
subordinate shall contain a GROUP-USAGE, SIGN, or USAGE clause" (§2023:13.18.57.3 SR5; §2023:13.18.49.3 SR9 for SAME
AS). What still crosses from the placement into a copy is SYNCHRONIZED from a group (2023), a group VALUE and its
rules (§2023:13.18.63.3 SR13), CONSTANT RECORD, the record's EXTERNAL and GLOBAL, and the section. So a copied member
must be described where it is placed, and usually gets the description it has in its declaration.

## 3. Measurement of the code as it is

All counts are of `src/` at the head this branch was cut from, comment lines left out.

### 3.1 Sizes

| What | Size |
|---|---|
| `Binding/DataBinder.cs` and its 14 partials | 6,719 lines (`DataBinder.cs` 4,776) |
| `Binding/Model/DataItem.cs` | 1,912 lines, 82 stored properties with a `[DescriptionCopy]` attribute |
| `Binding/Model/PicInfo.cs`, `Binding/PictureAnalyzer.cs` | 1,388 and 1,642 lines |
| `Binding/TypeExpansion.cs`, `DescriptionInheritance.cs`, `DescriptionDemand.cs`, `CompilerTemps.cs` | 885, 531, 488, 262 lines |
| `Binding/Passes/` | 47 files, 7,847 lines; 37 passes per unit and 5 for the group |
| References to `.Pic` | 480 in 167 files (313 in the compiler, 167 in lowering, none in a back end) |
| `new DataItem` | 39 sites in 16 files |

### 3.2 One field, two meanings

`DataItem` stores the written clause and the effective one in the same fields, at different times.

| Field | Holds at entry bind | Holds later | Rewritten after entry bind at |
|---|---|---|---|
| `Pic` | the PICTURE analyzed with the entry's own USAGE; on a group, a profile "synthesized" for a picture-less usage | the effective profile | 21 statements in 8 files (11 in `DescriptionInheritance.cs`) |
| `OwnUsage` | the written USAGE | also a copied one (`CopyEntryDescription`) and one taken from another entry's group (`TypeExpansion.cs`, SAME AS GR3) | 2 |
| `OwnSign` | the written SIGN | also a copied or transferred one, or null after a refusal (`CheckSignClausesPass`) | 3 |
| `Synchronized` | the written clause | the group's, on each leaf (`InheritSynchronized`), or null after a refusal | 3 |
| `GroupUsage` | the written clause | also the enclosing group's (`ImplyGroupUsage`), or none after a refusal | 3 |
| `RawValue`, `TableValues` | the written VALUE | also the type's; a screened literal; null after a refusal | 5 and 6 |

Because the field cannot say which it holds, the code keeps the answer elsewhere:

| Device | Count | What it records |
|---|---|---|
| `PicIsUsageSynthesized`, `PicIsValueImplied`, `Pending` (`PicPending`) | 15, 8 and about 20 references | whether `Pic` was written, implied by USAGE, implied by VALUE, or is still owed |
| `ValueCopiedFrom`, `ExternalFromType` | 7 and 20 references | that a clause came through a copy |
| `DescriptionDemand.PictureAsWritten`, `_picAsWrittenAhead`, `_completedAhead` | 1 snapshot type, 2 tables | what `Pic` was before the usage walk, for a subtree that was completed early |
| `ClonedFrom`, `ReferenceSite`, `IsCopiedUnder`, `EditionContext.Muted` | 27, 30, 9 and 5 uses | whether a fault belongs to the declaration or to the place of the copy, decided at each rule |
| Five forest walks (`ConformanceForest`, `CompositionForest`, `DeclaredForest`, `ClauseResolutionForest`, `AllItems`) | 45 calls | whether a rule's subject is the written entry or the composed one, decided by the choice of walk |

Which clauses the entry itself writes needs no such device: it is `DataItem.Written` (§4.1), which nothing copies and nothing
changes.

Eight readers ask both fields because neither is the usage of an item: `d.Pic?.Usage ?? d.OwnUsage` and its variants
in `CheckConditionNameAssociationsPass`, `CheckUsageDeclarationsPass` (twice), `ResolveRedefinesPass`,
`ItemCategory` (twice), `FileKeyMatching`, `SymbolTableFinish` and `FileControlBinder.ObsoleteFdClauses`.

### 3.3 Who writes and who reads each inherited attribute

"W" is a reader that wants the written clause, "E" the effective one.

| Attribute | Sources | Written by | Read by | Readers want |
|---|---|---|---|---|
| USAGE | own; group; GROUP-USAGE implies it; type; SAME AS and its GR3; default DISPLAY; a temporary's model | `BindEntry`; `CopyEntryDescription`; `ExpandSameAsEntry`; `UsageInheritanceWalk` (into `Pic`) | 24 references to `OwnUsage` in 12 files; `Pic.Usage` everywhere | W: `Level85Forbidden`. The clause in force, own or copied: the "same usage in both entries" rule, the SR5 and SR9 screens of TYPE and SAME AS, the edition gate, the implied PICTURE. E: every other reader |
| WITH NO SIGN | part of the USAGE clause | `BindEntry`; `CopyEntryDescription`; `ExpandSameAsEntry`; `ApplyEffectiveNoSign` | 5 references | E |
| GROUP-USAGE | own; the enclosing GROUP-USAGE group; type; SAME AS GR4 | `BindEntry`; `CopyEntryDescription`; `ImplyGroupUsage`; the elementary refusal | 55 references in 27 files | W: 2 rules of the clause. E: class, category, length, MOVE, comparison |
| SIGN | own; group; type; SAME AS and its GR5 | `BindEntry`; `CopyEntryDescription`; `ExpandSameAsEntry`; `CheckSignClausesPass`; `InheritSignWalk` (into `Pic`) | 18 references to `OwnSign` in 9 files; `Pic.SignKind` | W: `CheckSignClausesPass`. E: the rest |
| PICTURE | own; implied by VALUE; implied by a picture-less USAGE; type; SAME AS | `BindEntry`; `SynthesizeImpliedPicturesPass`; `CopyEntryDescription`; the usage walk; `CheckPictureRequiredPass` | `Pic` (480), `PictureText` (9) | W: "PICTURE shall not be specified" (§2023:13.16.3 SR8), the size rules of a written string. E: the rest |
| VALUE | own; type; SAME AS; a group VALUE above | `BindEntry`; `CopyEntryDescription`; the usage walk and `ExpandType` (dropped after a refusal) | `RawValue` 22 references in 15 files, `TableValues` 20 in 11 | W: placement rules of the clause. E: initial values, the literal screens |
| SYNCHRONIZED, ALIGNED | own; group (2023); type members; SAME AS; not onto a TYPE subject | `BindEntry`; `CopyEntryDescription`; `InheritSynchronized`; `CheckClauseSubjectsPass` | 26 and 14 references | W: the group gate, the subject rules. E: layout |
| JUSTIFIED, BLANK WHEN ZERO | own; type; SAME AS | `BindEntry`; `CopyEntryDescription` | 40 and 43 references | E (W in the entry's own rules) |
| BASED, ANY LENGTH, DYNAMIC LENGTH | own; type; SAME AS | `BindEntry`; `CopyEntryDescription`; placement sweeps that clear the flag | 28, 46 and 69 references | E |
| EXTERNAL | own; file; type (GR3); SAME AS of an item whose type is external | `BindEntry`; `AcquireExternalFromType`; the importer (`IsImportedExternal`) | `Writes(External)` 7, `ExternalFromType` 20 | W: the rules of the clause's own entry. E: is the record external |
| GLOBAL | own; the record above; the file | `BindEntry`; `CallBindExternalAndGlobalPass` | `Writes(Global)` 5 | W and E |
| Type identity (`TypeName`, `TypeDeclaration`, `StrongType`) | TYPE; SAME AS of a typed item | `ExpandType`; `CopyEntryDescription` | 49, 13 and 19 references | E |

### 3.4 The copiers

There is one clause copier, `DataBinder.CopyEntryDescription` (about 100 lines, 27 fields named by hand), reached from
five places: the TYPE subject, the SAME AS subject, `TypeExpansion.CloneItem` (a reproduced subordinate),
`CompilerTemps.Create` and `CompilerTemps.CloneNode`. Beside it:

| Other place that lists description fields | Fields | What forces it to agree with the copier |
|---|---|---|
| `CloneItem`, `CloneRenamesOnto`, `CompilerTemps.CloneNode`: the structure fields (level, names, OCCURS, REDEFINES, index names) | 7 to 9 each | nothing |
| `DataBinder.CloneOccursSpec` | 10 | nothing |
| `Condition88.CopyOnto` | the whole level 88 state | a unit test (`Condition88CloneDriftTests`) |
| `RepositoryCodec` with `DescriptionRecord` (an imported formal, returning item or type) | 26 | a unit test of the schema (`RepositorySchemaDriftTests`); the record has no `OwnUsage`, `OwnSign` or VALUE, so an imported item is effective only |
| `StrongTypeModel` and `DescriptionClauses` (the §2023:8.5.3.1 comparison), the activation clause key | the clause list of the rule | `PicInfo`'s record equality for PICTURE, SIGN and USAGE; nothing for the rest |
| The 82 `[DescriptionCopy]` attributes on `DataItem` (17 `Clause`, 3 `Alignment`, 9 `MemberOnly`, 6 `EntryOnly`, 2 `CopyWritten`, 45 `None`) | all stored properties | **nothing**: no code reads the attribute, and the test the comments name (`DescriptionCopyCompletenessDriftTests`) is not in the tree |
| `ReportItemDescription` (the report section's own description of an entry, with `InheritedUsage` and `InheritedSign`) | 10 | it shares `WithInheritedSign` and `PictureAnalyzer.Analyze` with the data division; nothing else |
| 39 `new DataItem` sites | each sets what it thinks of | nothing: a field left out takes its default |

### 3.5 Order

The description of an item is complete after four passes in a fixed order (`SynthesizeImpliedPicturesPass`,
`ExpandTypesPass` with `InheritSynchronized` inside it, `UsageInheritancePass`, `InheritSignClausesPass`), with
eleven other passes between them, ten of them checks. `BindPipeline.ValidateDag` checks a phase number per pass. It does not check which fields a
pass reads.

A constant entry may measure an item before the pipeline runs. `DescriptionDemand.CompleteDescriptionAhead` then runs
the four completion steps on one subtree, records the subtree, and the pipeline's walks skip it. A later copy of an
entry in that subtree must read `Pic` as it was before, from the snapshot table. `InheritSynchronized` is not among
the steps run ahead.

A TYPE clause in a contained program copies a GLOBAL declaration its container has already completed, so the walks
must give the same result when they run over their own output.

The report section does not work this way. `DataBinder.DescribeReportItem` computes an entry's description on first
ask from the entry and its enclosing entries, keeps it, and needs no completion step. This design does for the data
division what that function does for report entries.

## 4. The target

### 4.1 Types

In `WiseOwl.Cobol.Compiler.Binding.Model`:

```csharp
/// One clause as the programmer wrote it. Immutable. A clause whose operand a rule reads as written is a derived record.
public record WrittenClause(DataClauseKind Kind, DiagnosticCursor At);
public sealed record WrittenUsageClause(Usage Usage, DiagnosticCursor At) : WrittenClause(DataClauseKind.Usage, At);
public sealed record WrittenTypeClause(string TypeName, DiagnosticCursor At) : WrittenClause(DataClauseKind.Type, At);
public sealed record WrittenSameAsClause(DataReferenceContext DataName1, DiagnosticCursor At) : WrittenClause(DataClauseKind.SameAs, At);

/// The clauses one entry writes. Immutable.
public sealed class WrittenEntry
{
    public ImmutableArray<WrittenClause> Clauses { get; }
    public DataClauseKind Kinds { get; }
    public bool Writes(DataClauseKind kind);
    public T? Get<T>() where T : WrittenClause;
}
```

The closed list of clauses is the front end's `DataClauseKind` (`Frontend/Cst/DataClauseKind.cs`), which
`DataClauseKindDriftTests` holds equal to the grammar's alternatives. There is no second list. It is a flags enum, so a
set of clauses is a value of it. Two members are not clauses: `None`, the empty set, and `Unrecognized`, a word the
grammar recovers from.

Three facts of the entry shape `WrittenEntry`:

- It holds the clauses that the entry's composition and placement screens admitted. A refused clause is reported there
  and dropped, so that no later rule is asked of it: EXTERNAL refused beside REDEFINES must not make the record external.
- An entry holds one clause of each kind, except the validation-clauses, which are one kind for a group of clauses. Of a
  clause the entry repeats, it holds the one the entry binds.
- The level, the name, the section and the position are the item's own, which nothing rewrites. They are not kept twice.

PICTURE, SIGN, VALUE and the usage phrases become derived records in step 4, when the `Describer` reads their operands. An
item with no entry of its own (a reproduced subordinate, a temporary, a register, an imported item) has no `WrittenEntry`.

Where a description comes from, one case per kind of item:

```csharp
public abstract record EntrySource
{
    public sealed record Written(WrittenEntry Entry) : EntrySource;                       // the programmer wrote it here
    public sealed record Member(DataItem Of, DataItem Site, Composition Via) : EntrySource; // a subordinate a TYPE or SAME AS brought
    public sealed record Renaming(DataItem From, DataItem? Thru) : EntrySource;            // a level 66 item
    public sealed record Temporary(DataItem Model, TemporaryRule Rule) : EntrySource;      // described by a model's description
    public sealed record Synthesized(SynthesisRule Rule) : EntrySource;                    // a register, an implicit record area
    public sealed record Imported(RepositoryRecord From) : EntrySource;                    // from another compilation group
}
```

The origin of one effective attribute:

```csharp
public abstract record ClauseOrigin
{
    public sealed record Own(WrittenClause Clause, DataItem Entry) : ClauseOrigin;
    public sealed record FromGroup(ClauseOrigin Clause, DataItem Group, RuleId By) : ClauseOrigin;       // §2023:13.18.60.4 GR1 and its kin
    public sealed record Composed(ClauseOrigin Clause, DataItem Site, Composition Via) : ClauseOrigin;   // through TYPE or SAME AS at Site
    public sealed record Transferred(ClauseOrigin Clause, DataItem Group, DataItem Site, RuleId By) : ClauseOrigin; // §2023:13.18.49.4 GR3 to GR5
    public sealed record Implied(RuleId By, ClauseOrigin? Because) : ClauseOrigin;                       // SR9, a picture-less usage, DISPLAY
    public sealed record Given(EntrySource Source) : ClauseOrigin;                                       // temporary, synthesized, imported
    public sealed record Placement(DataItem Site) : ClauseOrigin;                                        // the place itself: section, level, record

    public WrittenClause? Written { get; }   // the clause the user wrote that this goes back to
    public DataItem? EditSite { get; }       // the entry of this source element the user would change
}

public readonly record struct Effective<T>(T Value, ClauseOrigin Origin);
```

What a group hands to what is under it, and the description itself:

```csharp
public sealed record GroupContext
{
    public required Effective<UsageClause>? Usage { get; init; }
    public required Effective<GroupUsage>? GroupUsage { get; init; }
    public required Effective<SignSpec>? Sign { get; init; }
    public required Effective<SynchronizedPhrase>? Synchronized { get; init; }
    public required Effective<ValueClause>? GroupValue { get; init; }
    public required DataItem? ConstantRecord { get; init; }
    public required RecordAttributes Record { get; init; }   // section, EXTERNAL, GLOBAL, inside a type declaration
}

public abstract record EffectiveDescription
{
    public required GroupContext Received { get; init; }
    public required Effective<ValueClause>? Value { get; init; }
    public required Effective<bool> External { get; init; }
    public required Effective<bool> Global { get; init; }
    public required Effective<bool> Based { get; init; }
    public required TypeIdentity? Type { get; init; }         // type-name, declaration, STRONG
    public required Alignment Alignment { get; init; }        // ALIGNED, level-one alignment (§2023:13.18.57.4 GR2)
}

public sealed record ElementaryDescription : EffectiveDescription
{
    public required Effective<Usage> Usage { get; init; }                 // never absent: DISPLAY is Implied
    public required Effective<PictureSource> Picture { get; init; }       // written text, implied by VALUE, or none (picture-less usage)
    public required Effective<SignSpec>? Sign { get; init; }
    public required Effective<SynchronizedPhrase>? Synchronized { get; init; }
    public required Effective<bool> Justified { get; init; }
    public required Effective<bool> BlankWhenZero { get; init; }
    public required LengthClauses Length { get; init; }                   // ANY LENGTH, DYNAMIC LENGTH with LIMIT and structure
    public required PicInfo Profile { get; init; }                        // the one analysis, of the clauses above
}

public sealed record GroupDescription : EffectiveDescription
{
    public required Effective<GroupUsage>? GroupUsage { get; init; }      // written, or implied by the group above
    public required GroupKinds Kind { get; init; }                        // alphanumeric, bit, national, strongly typed, variable-length
    public required GroupContext HandsDown { get; init; }
}
```

`DataItem` gains `Source` (an `EntrySource`, set at construction) and `Effective`. `DataItem.Pic` stays as the
read-only projection `(Effective as ElementaryDescription)?.Profile`, so the 480 readers of the profile do not change.
The stored fields of §3.2 and §3.3 become read-only projections of `Effective`, or go (§4.7).

### 4.2 The rule set, checked by the compiler

One record per edition states how each clause kind travels. Every member is a `switch` expression over `DataClauseKind`
with no discard arm. The build treats warnings as errors, so a named member with no arm does not compile (CS8509). A
switch that has an arm for every named member still draws CS8524, for a value no name has; the file of the rule set
disables that warning alone, and such a value (a set of two clauses) throws `SwitchExpressionException`. `None` and
`Unrecognized` have an arm that throws.

```csharp
public sealed class DescriptionRuleSet(EditionInfo edition)
{
    /// §2023:13.18.57.4 GR1's list, and each edition's own.
    public Carry OntoTypeSubject(DataClauseKind kind) => kind switch
    {
        DataClauseKind.Synchronized or DataClauseKind.Aligned => Carry.Excluded("alignment"),
        DataClauseKind.Global or DataClauseKind.SelectWhen or DataClauseKind.Typedef => Carry.Excluded("named in GR1"),
        DataClauseKind.Value => Carry.SubjectsOwnIsUsed,      // §2023:13.18.57.4 GR3
        DataClauseKind.Based => Carry.SubjectsOwnApplies,     // §2023:13.18.57.4 GR4
        DataClauseKind.Validation => Carry.EachOnce,
        DataClauseKind.Occurs or DataClauseKind.Redefines or DataClauseKind.Type or DataClauseKind.SameAs => Carry.Structure,
        DataClauseKind.Usage or DataClauseKind.GroupUsage or DataClauseKind.Sign or DataClauseKind.Picture or DataClauseKind.Justified
            or DataClauseKind.BlankWhenZero or DataClauseKind.AnyLength or DataClauseKind.DynamicLength or DataClauseKind.External
            or DataClauseKind.Property or DataClauseKind.ConstantRecord => Carry.Carried,
    };
    public Carry OntoSameAsSubject(DataClauseKind kind) => ...;   // §2023:13.18.49.4 GR1; the 2002 and 2014 lists differ
    public Carry OntoTemporary(DataClauseKind kind) => ...;       // VALUE, ANY LENGTH, BASED, PROPERTY, validation stay behind
    public Descent FromGroup(DataClauseKind kind) => ...;         // to elementary items, to numeric items, to groups, to all, none
    public GroupKinds SameAsTransfersFrom(DataClauseKind kind) => ...;   // §2023:13.18.49.4 GR3, GR4, GR5
}
```

Adding a clause is: one member of `DataClauseKind`, one `WrittenClause` record, one arm in each switch (the build names
each missing one), one `required` member of the effective record if the clause has an effect to read (the build then
names each place that makes a description: the `Describer`'s two constructions, the factory for synthesized items,
the importer). `Effective.ForTemporary()` and a member's description use `with` on the record, so a new member is
carried unless an arm says otherwise, which is the standard's default.

This table replaces the `[DescriptionCopy]` attributes.

### 4.3 What computes what, and when

1. **Entry bind** decodes each entry into a `WrittenEntry` and a `DataItem` with `Source = Written`. It applies the
   rules of one entry (which clauses may stand together, the clause's own operands). It analyzes no PICTURE. The order
   in which records are decoded stays `DescriptionDemand`'s job, because a PICTURE or OCCURS may name a constant.
2. **Composition** (`TypeExpansion`, renamed `Composer`) builds the subordinate items a TYPE or SAME AS clause brings:
   items with `Source = Member(of, site, via)`, their OCCURS specifications, level 88 and level 66 entries and index
   names. It copies no clause and reads no effective description. It is asked per record, on demand, and kept.
3. **Description** is `Describer.Describe(item)`: a function of the clauses in force at the item, the `GroupContext`
   the parent hands down, and whether the item has subordinates. It is asked on demand, top down, and the result is
   written once into the item. The clauses in force are:
   - for a written entry without TYPE or SAME AS: its own;
   - for a TYPE subject: its own, and those in force at the declaration that `OntoTypeSubject` carries, each wrapped
     in `Composed(site)`;
   - for a SAME AS subject: the same with `OntoSameAsSubject`, and the clauses §2023:13.18.49.4 GR3 to GR5 transfer
     from the groups above data-name-1 (found from those groups' own descriptions, asked on demand);
   - for a member: those in force at the entry it reproduces, wrapped in `Composed(site)`;
   - for a temporary: none; its description is `Model.Effective.ForTemporary()`;
   - for a level 66 item: none; its description derives from the items it renames;
   - for a synthesized or imported item: none; its description is given when the item is made.
4. **The checks** are the remaining passes. A pass takes `WrittenEntry` when its rule is about a written clause, and
   `EffectiveDescription` when it is about the item. It can run anywhere after entry bind.

`PictureAnalyzer.Analyze` is called once per elementary item, by the `Describer`, with the effective USAGE, SIGN,
BLANK WHEN ZERO and PICTURE. The functions that today bring an analyzed profile up to date
(`ApplyEffectiveUsage`, `ApplyEffectiveSign`, `ApplyEffectiveNoSign`, `WithInheritedSign`) go: a clause in the entry
and the same clause from a group run the same code, and differ only in the origin the diagnostic names.

A request that reaches an item whose description is being computed is one of the standard's forbidden cycles (a type
that references itself, a SAME AS chain back to its subject, a constant whose value depends on its own length). The
`Describer` detects it in one place and reports it under the rule of the clause that closed the cycle. Today each has
its own detector.

Readers inside the binder ask `Describer.Of(item)`. After bind, `item.Effective` is set for every item of the bound
compilation; `BinderDriver` asserts it before lowering starts, and a read of an unset `Effective` throws. It never
returns a default.

### 4.4 Ownership and dependency direction

- `frontend` owns `DataClauseKind`. `compiler.model` owns `WrittenClause`, `WrittenEntry`, `EntrySource`, `ClauseOrigin`, `Effective<T>`,
  `GroupContext`, `EffectiveDescription` and its two cases. These are data. They depend on `editions` and on
  `frontend` (the clause list, the parse context of an operand that is resolved later).
- `compiler.binding` owns `DescriptionRuleSet`, `Composer`, `Describer` and `DescriptionDiagnostics`. The `Describer`
  is one class in one folder (`Binding/Description/`), a file per clause family: usage and group usage, sign, picture,
  value, alignment, record attributes.
- Lowering and the back ends read `EffectiveDescription` through `DataItem`. They never see a `WrittenEntry`. All
  three back ends consume the one emit tree, which this design does not change.
- The repository codec writes a `DescriptionRecord` from an `EffectiveDescription` and reads one back into an item
  with `Source = Imported`. The §2023:8.5.3.1 comparison and the activation clause key read the same record.

### 4.5 Provenance in diagnostics

Every diagnostic of this subsystem goes through one function:

```csharp
DescriptionDiagnostics.Report(DiagnosticDescriptor rule, DataItem subject, string message, params ClauseOrigin[] involved);
```

It decides three things, once, for every rule:

- **Whether to report.** If the subject is a member and every origin involved is `Composed` through the subject's own
  site, the fault lies wholly inside the copied description. That description is described where it is written (a
  type declaration is described as a declaration, also when nothing references it; a GLOBAL declaration by its
  container; a SAME AS source as the item it is), and reports the fault there. The copy reports nothing. If any
  origin is the site's own clause, a group outside the copy, a transfer or the `Placement`, the copy reports.
- **Where.** At the entry the user can change in this source element: the subject's entry when it is written, else the
  `EditSite` of the outermost origin, which is the entry that wrote the TYPE or SAME AS clause.
- **What it names.** The subject's entry, then for each origin the clause and the entry that wrote it, read from
  `ClauseOrigin.Written`, and the route: "USAGE COMP-5, written for group G (line 12)", or "brought by TYPE T at R
  (line 40), written at X of T (line 7)".

This replaces `AnsweredByTypeDeclaration`, `GroupUsagePairIsTheDeclarations`, `Sr14CopiedMember`, the `ClonedFrom is
null` tests, `IsCopiedUnder`, the uses of `Muted`, `ValueCopiedFrom`, and the choice among five forest walks.

### 4.6 Editions

Composition and description do not ask the edition whether a construct exists. A construct an edition does not have is
refused by its gate, as now (`DESIGN-version-conformance-pipeline.md`), at the entry that wrote it.

The edition enters in two places only:

- `DescriptionRuleSet` is made per edition, where one construct has different rules. Examples: the SAME AS exclusion
  list (§2002:13.16.47.3 GR1 and §2014:13.18.49.3 GR1 do not print the same list); SYNCHRONIZED descending from a group
  (2023); the sentence that an implied PICTURE becomes part of the subject's description (§2014:13.18.57.3 GR3 and
  §2023:13.18.57.4 GR3 have it; a search of the 2002 text does not find it, and what 2002 requires there is not
  derived in this document).
- Citations, through the existing `Edition.CiteRule`. A `RuleId` in an origin is a row of the rule set, which holds
  the citation of each edition.

### 4.7 What is deleted

- `DataItem`: `OwnUsage`, `OwnSign`, `OwnNoSign`, `PicIsUsageSynthesized`, `PicIsValueImplied`, `Pending` and
  `PicPending`, `ValueCopiedFrom`, `ExternalFromType`; the setters of `Pic`, `GroupUsage`, `Synchronized`, `RawValue`, `TableValues`, `Justified`,
  `BlankWhenZero`, `IsAligned`, `AlignedAsLevelOne`, `IsBased`, `IsAnyLength`, `IsDynamicLength`, `TypeName`,
  `TypeDeclaration`, `StrongType`.
- `DescriptionCopyAttribute`, `DescriptionCopyKind`, `DescriptionCopyScope`, `CopyEntryDescription`,
  `CopyClauseDescription`, `CopyDescriptionToTemp`.
- `DescriptionInheritance.cs` as a file; its rules move into the `Describer`, each once.
- `SynthesizeImpliedPicturesPass`, `UsageInheritancePass`, `InheritSignClausesPass`, `InheritSynchronized`,
  `IDescriptionCompletion`, `DescriptionStage`, `BindPipeline.DescriptionCompletion` and its validation.
- `DescriptionDemand.CompleteDescriptionAhead`, `ComposeAhead`, `PictureAsWritten`, `_picAsWrittenAhead`,
  `_completedAhead`. The entry-order half of the class stays.
- The per-rule copy tests named in §4.5.

`PictureText` is not in this list. It is the text of the PICTURE in force, copied with the PICTURE and set by the
implication of §2023:13.16.3 SR9 and by the report and communication binders, not the text the entry writes.

## 5. Real defects, by structural cause

"Impossible" means the design leaves no place to make the mistake. "Build" means the compiler refuses it. "Test"
means a behavior test of this design catches it. "Not affected" means the design does nothing for it.

| Note | Structural cause | Verdict |
|---|---|---|
| PB522 | `GroupUsage` was in neither of two hand lists of copied fields | Impossible: no clause is copied; a member's clauses are those of the entry it reproduces |
| PB888 | Two more hand lists for compiler temporaries carried five fields | Impossible: a temporary's description is the model's record, `with` the exclusions |
| PB1300 (second part) | A template's VALUE-implied PICTURE was lost because the copy ran before the implication pass | Impossible: no order; the implication is part of describing the member where it is placed |
| PB1300 (first and third parts) | BASED was classified wrongly; SAME AS GR3 took any group kind | Not affected: a wrong arm in the rule set is still wrong, though it is one arm beside its citation |
| PB570 | WITH NO SIGN was read from the entry's own clause, so the group's lost its rule and its effect | Impossible: the phrase is part of `UsageClause`, and the analysis receives the effective clause |
| PB7929 | The PICTURE analysis at entry bind saw the written USAGE where the rule means the item's | Impossible: entry bind has no analysis; the only analysis takes `Effective<Usage>` |
| PB7928 | The "no VALUE for class index, pointer, object" rule (§2023:13.16.3 SR10) existed on two of three routes by which a usage arrives | Impossible: one rule over `ElementaryDescription`, whatever the origin |
| PB7927 | The rules of EXTERNAL were asked of the written clause, not of a record made external by its type | Impossible for rules typed on `Effective<bool> External`; the placement rows must take that type (step 5) |
| PB819 | A rule keyed on the analyzed profile missed the spelling where the clause is in the entry and no profile exists | Impossible: every elementary item has a description with a usage |
| PB1312 (open) | The usage walk judges a PICTURE implied by VALUE as though written, and a category changed before inheritance | Impossible: "shall not be specified" takes `WrittenEntry`; the origin of the picture is `Implied` |
| PB3682 | GROUP-USAGE rules ran over storage roots only, so a type declaration was not screened | Impossible: a declaration is described like any tree; which trees a rule visits is not chosen per rule |
| PB7895 (the half "a TYPE clause brings it") | A rule of the composed entry was asked of written entries only | Impossible: the rule takes the placed item; §4.5 decides who reports |
| PB7895 (the other half), PB7896 | The check looked for condition-names and missed level 88 entries without one | Not affected |
| PB889 | A rule names three clauses and the walk tested two | Not affected by the types. The set is written once, as a `DataClauseKind` set beside its citation, instead of twice |
| PB836 | A REDEFINES clause the compiler supplied was judged by the syntax rules of a written one | Impossible in kind: a syntax rule takes a `WrittenClause`, which only a written entry has |
| PB8190 | The type comparison read no OCCURS | Not affected: the comparison walks structure. The rule set makes the question visible, no more |
| PB7957 | The external record's key was the type-name, not the declaration | Not affected |
| PB7899, PB8180 | Initial values and storage form in lowering and the storage pass | Not affected |
| PB7914, PB7991, PB8191, PB8125, PB7893, PB8221, PB7938, PB884, PB831 | Comparison of dynamic tables, a table VALUE bound, locale identity, OCCURS outside the type, a citation, the report VALUE format, an undefined type-name, a report entry bound more than once, the length of ALL literal | Not affected |

Totals over the 27 notes in the table: 12 made impossible (counting PB1300 and PB7895 once each, for the half the
design covers), 0 caught only at build, 0 caught only by a test, 15 not affected. The build check of §4.2 covers the next
clause to be added, which no existing note is. The twelve are the notes whose cause is a field with two meanings, a
copy by list, a rule on one route of several, or an order of passes. The fifteen have causes in single rules, in the
type comparison or in lowering.

## 6. The hard cases, worked through

**A TYPE of a TYPE, with a group USAGE.** `01 T TYPEDEF USAGE COMP-5. 05 X PIC 9(4).`, `01 U TYPEDEF. 05 A TYPE T.
05 B PIC X.`, `01 V TYPE U.` `V` is `Written` with composition `Type(U)`. Nothing of `U`'s root is in force at `V`
but the type identity. The `Composer` gives `V` the members `A'` (`Member(Of: A of U, Site: V)`) and `B'`, and gives
`A'` the member `X''`. In force at `A'` is what is in force at `A` of `U`: its TYPE clause, and through it `T`'s USAGE
COMP-5 with origin `Composed(Composed(Own(T's clause), Site: A of U), Site: V)`. `Describe(A')` is a
`GroupDescription` whose `HandsDown.Usage` is COMP-5. `Describe(X'')` is an `ElementaryDescription` with
`Usage = (Comp5, FromGroup(...))` and `Profile = Analyze("9(4)", Comp5)`: 2 bytes. `V` is 3 bytes. Any fault of
`X`'s PICTURE has only origins composed through `V`, so `V` reports nothing and `T` reports it. With a group USAGE
above the subject (`01 G USAGE COMP-5. 05 A TYPE U.`) the rule §2023:13.18.57.3 SR5 is reported at `A` with the
origins `Placement(A)` and `Own(G's USAGE clause)`, so the message names `G` and its clause.

**SAME AS of an item inside a type.** A member of a declaration is referenced "only as subordinate items of groups
defined using the type-name" (§2023:13.18.58.4 GR1), and data-name-1 is "an elementary item or a level 1 group item"
(§2023:13.18.49.3 SR7), so the source is a placed member: with `T` as above, `01 R TYPE T.`, `01 S SAME AS X OF R.` In force at `S`:
what is in force at `X` of `R`, less the SAME AS exclusions, wrapped in `Composed(Site: S)`; and, by GR3, the USAGE
of the nearest group above `X` of `R` whose `GroupDescription.Kind` is alphanumeric or strongly typed, with origin
`Transferred(..., By: GR3)`. That needs `Describe(R)`, asked on demand. `S` is 2 bytes whether `R` is described
before or after it.

**An external record described by a strong type.** `01 ST TYPEDEF STRONG EXTERNAL. 05 A PIC X(3).`, `01 XR TYPE ST.`
EXTERNAL is not in TYPE's exclusion list, so it is in force at `XR` with origin `Composed(Own(ST's clause), Site:
XR)`, and `XR.Effective.External` is true. The rules of an external record take `Effective<bool> External` and so
apply to `XR`. "Is the record external because of its type" is `External.Origin is Composed`. §2023:13.18.22.3 SR5
reads the record's `Effective.External` and the declaration's `Written.Writes(DataClauseKind.External)`.

**A type in another compilation group.** No clause names a type of another compilation group. Such a type is in a
repository record because a formal or a returning item is described with it. The importer makes items with `Source =
Imported` and constructs their `EffectiveDescription` from the record. There is no `WrittenEntry` to read, and the
type system says so: a rule that needs one cannot be asked. The `required` members make the importer supply every
attribute, so an attribute the record does not hold is a build error in the importer, not a default.

**GROUP-USAGE over an item with its own PICTURE.** `01 G GROUP-USAGE NATIONAL. 05 A PIC 9(3). 05 B PIC X(2).
05 H. 10 C PIC N(2).` `Describe(G)` has `GroupUsage = (National, Own)`, `Kind = National`, and hands down the group
usage and `Usage = (National, Implied(By: §2023:13.18.29.3 SR3, Because: G's clause))`. `A` is analyzed as `9(3)`
with usage national: 6 bytes. `B` is refused by the PICTURE rule, with the origins `Own(B's PICTURE)` and the implied
usage, so the message names `B`'s PICTURE and `G`'s GROUP-USAGE. `H` writes no clause and gets `GroupUsage =
(National, FromGroup(G))`. A subordinate group that writes GROUP-USAGE BIT is reported with both clauses.

**SIGN across a type boundary.** Inside the type: `01 TS TYPEDEF SIGN LEADING SEPARATE. 05 SX PIC S9(3).`, `01 RS TYPE
TS.` SIGN is carried, `RS` hands it down, `SX'` is 4 bytes. From outside (`01 G SIGN TRAILING SEPARATE. 05 A TYPE
TS.`): §2023:13.18.57.3 SR5 at `A`, naming `G`'s clause. Through SAME AS: §2023:13.18.49.4 GR5 transfers the SIGN of
the group above data-name-1.

**VALUE on a group whose type has VALUEs.** `01 TV TYPEDEF. 05 TV1 PIC X(2) VALUE "AB".`, `01 RW TYPE TV VALUE
"WXYZ".` At `RW` its own VALUE is in force (`SubjectsOwnIsUsed`). `RW` is a group, so `HandsDown.GroupValue` is that
clause. `TV1'` has a VALUE in force, composed through `RW`. The rule "The VALUE clause shall not be specified at
subordinate levels within this group" (§2023:13.18.63.3 SR13) has the origins `Composed(TV1's VALUE, Site: RW)` and
`Own(RW's VALUE)`: not both inside the copy, so it is reported at `RW` and names `TV1` and the type. A VALUE on a
subject of a STRONG type is §2023:13.18.63.3 SR1, read from `Type.Strong`.

**A level 88 brought by a type.** Level 88 entries are structure: the `Composer` reproduces them on the placed item,
with `Source = Member`. Their literals are screened against the placed variable's `Profile`. A rule about the
conditional variable (§2023:13.18.63.3 SR1) takes the placed item, so it is asked where a weak type's group arrives
inside a STRONG type, and §4.5 reports it at the entry that wrote the TYPE clause.

**OCCURS DYNAMIC and OCCURS DEPENDING inside a type.** OCCURS is structure. Each placed table has its own
`OccursSpec`, and the DEPENDING object and the capacity register are resolved per placed table, as now.
`GroupDescription.Kind` includes "variable-length", computed from the placed subtree, so "not a variable-length group"
(§2023:13.18.29.3 SR1) is asked of every placed group. This design changes nothing else here.

**REDEFINES of a typed item.** `01 A TYPE T.`, `01 B REDEFINES A PIC X(3).` REDEFINES is structure on `B`. The size
rule asks `A`'s layout, which asks `Describe` of `A`'s subtree, in whatever order the records stand. "Shall not be
implicitly or explicitly redefined" (§2023:13.18.57.3 SR4) reads `A.Effective.Type.Strong`. A member's REDEFINES is
reproduced with the member; on a SAME AS subject it is `Excluded`.

**A parameterized class's formal type.** An object reference to a formal parameter is a `UsageClause` whose operand
is the formal (`ObjectRefDescriptor.FormalParameter`). The description is computed once and holds the formal. Putting
the actual class in place of the formal belongs to the expansion of the class, which is outside this design. How
`OoDataBinder` does it was not read for this document (§10).

**A report group entry.** `DataBinder.DescribeReportItem` already computes a description on demand from the entry and
its enclosing entries and keeps it. In step 6 its `InheritedUsage` and `InheritedSign` become `Effective<T>` values
with origins, merged by the `Describer`'s usage and sign functions, so a report entry and a data entry share the
rule and the wording. Until then it stays as it is.

**A level 66 over inherited usages.** `01 G USAGE COMP-5. 05 A PIC 9(4). 66 RA RENAMES A.` `RA` has `Source =
Renaming(A, null)` and its description derives from `A.Effective`, asked on demand: the COMP-5 profile. With THRU it
is the description of the span. Today the profile is copied from `A` by a pass that must run after the usage walk.

## 7. The alternative: keep the passes, add phase types and one exhaustive copier

This is a real option, and steps 1 and 2 of §8 are close to it.

What it is: `DataItem` keeps its mutable fields and the passes keep their order. Each pass receives a view type
(`AsWritten`, `Composed`, `Described`) that exposes only the fields valid in its phase. The copier iterates
`DataClauseKind` through the exhaustive switches of §4.2, and the attributes go.

What it gives: a new clause is one compiler-checked change (the same as §4.2). The copier class (PB522, PB888) is
closed. A pass cannot read `Pic` before the usage walk through its view.

What it does not give:

- A view over a mutable object is a promise, not a fact. Any code that holds the `DataItem` reads the field. Making
  the fields private to force the views touches the same readers the recommendation touches.
- `Pic` is still analyzed with the written usage and then brought up to date by three functions that must do what the
  analysis would have done. PB7929, PB570, PB819 and PB1312 come from that.
- The completion ahead of the pipeline stays, with its snapshot table and the walks that skip what was completed.
- The walks must still give the same result over their own output (a GLOBAL declaration copied in a contained
  program).
- Each rule still decides for itself whether a copy reports.

Against the twelve defects of §5 it covers two (PB522, PB888). It costs about a third of the full plan.

The recommendation is the full plan through step 4, because the cause of most of the twelve is the field with two
meanings, and only a second type removes that. If the owner wants the cheapest change that stops the next forgotten
clause and nothing more, steps 1 and 2 are that change and stand alone.

## 8. Migration

Every step is proved by `scripts/arch/compare_oracle.py` over the whole population (diagnostics, listings and run
output equal), the four edition suites of the conformance suite, and the changed cases under the cecil and srm back
ends. A step is behavior-neutral unless it names a defect. A difference the comparison shows is either a regression
to fix or a defect to name in the step.

| Step | What | Size | Model | Changes behavior |
|---|---|---|---|---|
| 1 (done) | `WrittenClause`, `WrittenEntry`. `BindEntry` builds the entry beside the fields. Readers that mean "written" read it: SIGN, VALUE, SAME AS, EXTERNAL, GLOBAL and TYPE as written, and the one written reader of `OwnUsage`. The readers of `OwnUsage`, `OwnSign` and `PictureText` that mean the clause in force wait for step 4 | 1 new file, 18 changed, about 200 lines | Opus | no |
| 2 | `DescriptionRuleSet` per edition with the exhaustive switches. `CopyEntryDescription` and the two structure cloners are driven by it. The `[DescriptionCopy]` attributes and their two enums go | 2 new files, 6 changed, about 600 lines | Sonnet | no |
| 3 | `EntrySource` and `ClauseOrigin` on the item; `DescriptionDiagnostics.Report`. `ClonedFrom`, `IsCompilerTemp`, `IsImported`, `ValueCopiedFrom` and `ExternalFromType` become projections of `Source` and of origins. The copy tests of §4.5 move to the one function | 3 new files, about 25 changed, 800 to 1,000 lines | Opus | only where a copy's diagnostic is reported twice or at the wrong entry; each such case is named |
| 4a | `GroupContext`, `EffectiveDescription`, the `Describer` for USAGE, GROUP-USAGE, SIGN and PICTURE, computed beside the passes. A checking build compares, for every elementary item of the population, the `Describer`'s `Profile` with the `Pic` the passes left, and the set of diagnostics | 8 new files, about 1,500 new lines, 5 changed | Opus | no (the comparison is the proof) |
| 4b | Readers move to `Effective`. `Pic` becomes a projection. The three completion passes, `DescriptionInheritance.cs`, the bringing-up-to-date functions, `PicPending`, the two `PicIs...` flags and the completion half of `DescriptionDemand` go. Entry bind stops analyzing | about 40 changed, 2,000 to 2,500 lines, net shorter | Opus | fixes PB1312 |
| 5a | VALUE: own, composed, the group VALUE in the context; `RawValue` and `TableValues` become projections | about 20 changed, 700 lines | Opus | no |
| 5b | SYNCHRONIZED, ALIGNED, level-one alignment | about 15 changed, 400 lines | Sonnet | no |
| 5c | EXTERNAL, GLOBAL and BASED as `Effective<bool>`; `ClausePlacementRules` takes them | about 15 changed, 600 lines | Opus | no |
| 5d | JUSTIFIED, BLANK WHEN ZERO, the length clauses, the type identity, PROPERTY, validation. Composition stops copying; `CopyEntryDescription` goes; a temporary is `Model.Effective.ForTemporary()` | about 30 changed, 900 lines | Sonnet | no |
| 6 | The repository record, the §2023:8.5.3.1 comparison and the activation clause key are written from `EffectiveDescription`. A behavior test exports and imports every formal, returning item and type of the suites and requires the two descriptions equal. The report section's description uses `Effective<T>` | about 15 changed, 900 lines | Opus for the comparison, Sonnet for the rest | no |

Order: 1, 2, 3, 4a, 4b, then 5a to 5d in any order, then 6. Each row is one landable change. Rows 1 to 4b are one
chunk on one integration branch; 5 and 6 are a second chunk.

**The smallest prefix worth doing alone: steps 1 and 2.** They give the written entry as a type and the
compiler-checked clause list, and they are the alternative of §7 in substance.

**Where the defect class ends: after 4b.** The four clause families with the most defects are then computed once.

**Where to stop if the rest does not pay: after 4b.** Step 5 is then judged per family. 5a and 5c carry real defects
(PB7928, PB7927). 5b and 5d are tidying: do them only if a defect appears there, or when the last use of the copier
is worth deleting. Step 6 is worth doing when the next field is added to the repository record.

Total through 4b: about 6,000 to 7,000 changed lines. Through 6: about 10,000. The line count of the subsystem stays
about the same; what changes is the kind of code.

## 9. Risks, and what would show the design wrong

- **The code gives right answers today.** Every hard case of §6 was run on the pinned compiler and is right. The
  design buys a lower rate of new defects and cheaper changes, not a fix for standing wrong answers (one open note,
  PB1312). This is the strongest argument against it: step 4 moves about forty diagnostics and the whole
  representation of four finished editions for no visible change. If the notes of the next months show no new defect
  of the kinds in §5's "impossible" rows, stop after step 2.
- **Step 4a's comparison may show differences that are not defects of the passes.** A few are expected (an order of
  two diagnostics on one entry). If many items need a profile that depends on when a clause arrived, the function of
  §4.3 is not a function and the design is wrong. One known place to watch: BLANK WHEN ZERO changes a numeric item's
  category before the usage is known (PB1312's second example).
- **The reporting rule of §4.5 may have exceptions.** It assumes that a fault with no origin outside the copy fails in
  the source description too. A rule that passes where the description is written and fails where it is placed, with
  nothing but copied clauses to name, breaks the assumption. Such a rule must name `Placement`. If more than a handful
  cannot be told apart this way, the single function does not hold and step 3 should be reverted to per-rule tests.
- **Cycles in legal source.** A description asked on demand can ask for itself. The design holds that every such cycle
  is one the standard forbids. A legal program in which an item's description needs its own (through a constant, a
  SAME AS or a layout) would show that composition or description must be finer than one item.
- **Cost.** A member is described where it is placed, so a type used a thousand times is analyzed a thousand times.
  The analysis is cheap and its result for equal inputs is equal, so it can be kept by (entry, received context) if
  the compile time of the largest suite programs moves. Measure in 4a.
- **Readers of `Pic` on a group.** Entry bind today leaves a profile on a group header until the usage walk removes
  it. Code that reads it in between would change. Step 4a's comparison finds each.

## 10. Not checked

- `OoDataBinder.cs` and how a parameterized class binds its formal types were not read beyond the descriptor.
- `ExternalRecordDescription*.cs`, `ExternalFileConnectorRules.cs` and `InheritStep.cs` (the GLOBAL names a contained
  program takes from its containers) were read in outline. The design treats GLOBAL and EXTERNAL as record attributes
  in the context and does not redesign how a contained program sees its container's names.
- The 2002 and 1985 texts were checked only for the rules cited in §2. The SAME AS and TYPE exclusion lists of 2002
  and 2014 were seen to differ from 2023's and were not transcribed.
- The reader counts of §3 come from text search, not from the compiler's symbol table.
- Of the notes in §5, PB819, PB836, PB3682, PB570, PB522, PB884 and PB831 were read by their title and summary only.
- No test suite and no whole-solution build was run. The probes are small programs on the pinned compiler, C# back
  end only.
- The sizes of §8 are estimates from the reference counts of §3.
