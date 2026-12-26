// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.DataDivision;

/// <summary>The record-struct / profile / root-field emitter of the DATA DIVISION (P7 Step 9l): a nested
/// <c>record struct</c> per group, a static <c>NumProfile</c> per numeric leaf, the INDEXED BY cells, and one
/// field per top-level item — a COBOL record IS a .NET record; no byte substrate, no flattening. Wired by
/// <see cref="DataEmitter"/>.</summary>
internal sealed partial class RecordStructEmitter(EmitContext ctx, PhysicalModel phys, GroupImageCodec codec, ImageInitializer images, FieldInitializer fields)
{
    /// <summary>Every WORKING-STORAGE / FILE-SECTION type, profile, index field, and root field, as the member nodes of the unit's class, in declaration order.</summary>
    public ImmutableArray<EmitMember> Emit()
    {
        var members = ImmutableArray.CreateBuilder<EmitMember>();
        foreach (var root in ctx.Data.Forest.Roots) StructTypeDecls(root, members);
        // FLOATS INCLUDED: a float leaf's profile carries the Ieee byte form its image
        // lanes dispatch on — an IsFloat:false filter would leave a float leaf in a group referencing a `_P_n`
        // the emitter never declared (CS0103 in generated code).
        // INTERNAL (not private): an INVOKE BY CONTENT conversion composes the FORMAL's value/image at
        // the CALL SITE, qualifying the profile by its owner class ({OWNER}._P_n) — same assembly, one
        // generated file (the cross-class-profile rule).
        // Each profile and root field is a member node of its item's data family, the family its initializer was built under.
        foreach (var item in ProfiledItems(ctx.Data))
            members.Add(Field(item.ProfileName, RuntimeRefs.Types.NumProfile, NumProfileTree.Of(item.Pic!, ctx.SignEncoding), isStatic: true, isReadOnly: true, Visibility.Internal));
        // Programs are instantiable classes (interprogram design D3): root + index fields are INSTANCE fields —
        // a fresh instance IS the §2023:14.6.2.3.2 initial state; the registry's cached singleton IS last-used state.
        // EXCEPT the static channel (StaticRootFields/StaticIndexCells): a RECURSIVE unit's WS is STATIC data
        // (ISO §2023:13.5.4 GR1) — ONE copy in last-used state across all activations (§2023:14.6.2.3.3), in the unit's
        // static storage (StaticFields below) — while its fresh-per-activation instance carries the automatic data
        // (LOCAL-STORAGE, §2023:13.6.4 GR1) and formals.
        // The suppression filter skips members another mechanism provides: a carrier-resident LINKAGE formal
        // (it has no field: its storage is the caller's, reached through its carrier, ISO §2023:13.7.1 /
        // DataItem.ResidentCarrier). An inherited GLOBAL table's index cell
        // is never among the unit's OWN declarations — the container emits it and a ref-bridge reaches it
        // (§2023:13.18.27.4 GR2).
        foreach (var idx in ctx.Data.Forest.OwnIndexes)
            if (!ctx.Data.Linkage.SuppressedRootFields.Contains(idx.Cell) && !ctx.Data.StorageTier.StaticIndexCells.Contains(idx.Cell))
                members.Add(IndexCell(idx, Visibility.Private));
        // (A METHOD's table cells are never here: a method owns no WORKING-STORAGE, §2023:13.5.3 SR1, and its LOCAL/LINKAGE
        // table cells are per-activation method locals, emitted in OoEmitMethod.)
        foreach (var f in phys.RootPhysicals())
            if (!ctx.Data.Linkage.SuppressedRootFields.Contains(f.Name) && !ctx.Data.StorageTier.StaticRootFields.Contains(f.Name))
                members.Add(RootField(f, Visibility.Private));
        return members.ToImmutable();
    }

    /// <summary>The index cells and root fields of the unit's static storage (<see cref="StaticStorage"/>, §2023:13.5.4 GR1), in declaration order: the ones
    /// <see cref="Emit"/> leaves out of the unit's own class. A table's index cell rides its table's storage (<c>RouteStaticUnitStoragePass</c>: a last-used table with
    /// per-activation indexes would lose its SET positions).</summary>
    public IEnumerable<EmitMember> StaticFields()
    {
        foreach (var idx in ctx.Data.Forest.OwnIndexes)
            if (ctx.Data.StorageTier.StaticIndexCells.Contains(idx.Cell))
                yield return IndexCell(idx, Visibility.Internal);
        foreach (var f in phys.RootPhysicals())
            if (ctx.Data.StorageTier.StaticRootFields.Contains(f.Name))
                yield return RootField(f, Visibility.Internal);
    }

    /// <summary>The field of a top-level item, with its initial value.</summary>
    private FieldDecl RootField(PhysicalModel.Physical f, Visibility visibility) =>
        Field(f.Name, FieldType(f), fields.InitOf(f), isStatic: false, isReadOnly: false, visibility, f.Comment);

    /// <summary>A field of the program's data, stamped with the family that built its initializer, the item's own data family, and its end-of-line comment.</summary>
    private static FieldDecl Field(string name, EmitType type, EmitExpr initializer, bool isStatic, bool isReadOnly, Visibility visibility, string? comment = null)
    {
        var b = new EmitBuilder();
        using var family = b.Family(initializer.Origin);
        // an object reference held as possibly null (StorageTypes.ElementTreeType) is a nullable declaration of its class: the annotation stands on the
        // declaration, and inside a type only as a type argument (rule D10)
        var (declared, nullability) = type is NullableType { Inner: var reference } ? (reference, Nullability.Nullable) : (type, Nullability.Oblivious);
        var field = b.Stamp(new FieldDecl(name, declared, nullability, isStatic, isReadOnly, visibility, [], initializer));
        return comment is null ? field : field with { Comments = [b.Stamp(new Comment(comment, CommentPlacement.EndOfLine))] };
    }

    /// <summary>The cell of an INDEXED BY index-name: a <c>long</c> occurrence number, 1 when the program's storage is created, of the tables family.</summary>
    private static FieldDecl IndexCell(IndexDeclaration idx, Visibility visibility)
    {
        var b = new EmitBuilder();
        using var family = b.Family(EmitFamily.Tables);
        return Field(idx.Cell, new PrimitiveType(Primitive.Int64), b.Constant(new PrimitiveType(Primitive.Int64), 1L), isStatic: false,
            isReadOnly: false, visibility, $"INDEX-NAME {idx.Name}");
    }

    /// <summary>The tree type of a root field (the node twin of <see cref="PhysicalModel.Physical.Type"/>): a Tier-B class backing and a stored implicit filler are strings, any other field its
    /// item's field type (<see cref="StorageTypes.FieldTreeType"/>).</summary>
    private static EmitType FieldType(PhysicalModel.Physical f) =>
        f.Source is null ? SeedNodes.StringType : f.Source.Class is { Tier: RedefinesTier.StringCanonical } ? RuntimeRefs.Types.CharacterArea : f.Source.FieldTreeType();

    /// <summary>The <c>__Reset</c> of the static storage of <paramref name="unit"/> (<see cref="StaticStorage"/>): a RECURSIVE program's or a function's static
    /// working-storage (§2023:13.5.4 GR1) AND its file-registration guard placed in the §2023:14.6.2.3.2 initial state. It reassigns
    /// every static WS root field / Tier-B backing to the SAME composed initializer its declaration carries (the ONE
    /// ValueInitializer channel — §2023:13.18.63 VALUE semantics identical to a new storage object's), every static WS index cell
    /// to 1, and <c>__filesRegistered</c> to false so the next activation re-registers fresh connectors in no open mode
    /// (action 3). The runtime runs it after a CANCEL (case 3 / §2023:14.9.5.4 GR3) and in an INITIAL container's implicit cancel
    /// cascade (case 2); case 1, the first activation in a run unit, is the new object each run unit has. EXTERNAL records never enter the static channel (they are run-unit
    /// ExternalStore cells, untouched per §2023:14.9.5.4 GR8).</summary>
    public MethodDecl StaticReset(ModuleType unit)
    {
        var b = new EmitBuilder();
        using var family = b.Family(EmitFamily.GroupRecords);
        EmitStmt Assign(string field, EmitType type, EmitExpr value, string comment) =>
            b.Commented(b.Do(b.Store(StaticStorage.Own(b, unit, field, type), value)), comment);
        var stmts = new List<EmitStmt>();
        foreach (var root in ctx.Data.Forest.WorkingStorageRoots)
        {
            // §2023:14.6.2.3.2 action 5: "The address of each based item is set to null" — the static bridge
            // field (the DATA lives in the allocated cell, so there is no value to re-seed).
            // FIRST in the chain: a BASED root's class can be any tier (a plain X(n) BASED is Tier-B), and
            // BASED-ness decides its reset shape before tier does. Emitted from THIS source-ordered walk,
            // like every other reset line — never by iterating the membership set (a HashSet's enumeration
            // order is not generated-source-worthy).
            if (root.IsBased && root.Class?.BasedPointerField is { } bp
                && ctx.Data.StorageTier.StaticBasedBridgeAddrs.Contains(bp))
                stmts.Add(Assign(bp, RuntimeRefs.Types.ManagedPointer, b.Load(b.FieldAt(null, RuntimeRefs.ManagedPointer.Null)),
                    $"{root.CobolName ?? "FILLER"} BASED address → NULL (§2023:14.6.2.3.2 #5)"));
            else if (root.Class is { Tier: RedefinesTier.StringCanonical } cls)
            {
                // The class's ONE character area is the storage; members are windows. Reset once, at the canonical.
                if (ReferenceEquals(cls.Canonical, root) && ctx.Data.StorageTier.StaticRootFields.Contains(cls.BackingClrName))
                    stmts.Add(Assign(cls.BackingClrName, RuntimeRefs.Types.CharacterArea, SeedNodes.Area(b, images.AreaImage(root, cls.Width)), $"{root.CobolName ?? "FILLER"} (Tier-B backing)"));
                // An ADDRESS-OF-taken record's static StorageCell: re-seeded IN PLACE with the SAME
                // image its declaration carries (ImageInitializer.ReseedCell, NewCell's twin — one composer), so a
                // pointer taken before the CANCEL still names the unit's one copy (§2023:13.5.4 GR1).
                else if (ReferenceEquals(cls.Canonical, root)
                         && ctx.Data.StorageTier.AddressableCellOf.TryGetValue(cls, out var cell)
                         && ctx.Data.StorageTier.StaticAddressableCells.Contains(cell))
                    stmts.Add(b.Commented(b.Do(images.ReseedCell(b.Load(StaticStorage.Own(b, unit, cell, RuntimeRefs.Types.StorageCell)), root, cls.Width)), $"{root.CobolName ?? "FILLER"} (ADDRESS-OF cell, §2023:14.6.2.3.2 GR2)"));
            }
            else if (!root.IsAliasView   // a Tier-A view has no field
                && ctx.Data.StorageTier.StaticRootFields.Contains(root.ClrName))
                stmts.Add(AssignField(b, unit, root.ClrName, root.FieldTreeType(), fields.FieldInit(root), root.CobolName ?? "FILLER"));
            foreach (var idx in IndexDeclaration.Under(root))
                if (ctx.Data.StorageTier.StaticIndexCells.Contains(idx.Cell))
                    stmts.Add(Assign(idx.Cell, SeedNodes.LongType, b.Constant(SeedNodes.LongType, 1L), $"INDEX-NAME {idx.Name}"));
        }
        // The unit-scoped file-registration guard returns to false on the initial-state cases so the next
        // activation re-registers — §2023:14.6.2.3.2 action 3's "not ... in any open mode" realized as fresh
        // connectors; FileRegistration.Register closes anything it displaces.
        if (ctx.Data.UnitStaticWs && ctx.Data.Files.Declared.Count > 0)
            stmts.Add(Assign(MemberNames.FilesRegisteredField, SeedNodes.BoolType, b.Constant(SeedNodes.BoolType, false),
                "internal file connectors → no open mode via re-registration (§2023:14.6.2.3.2 GR3; kb/Work PB168)"));
        stmts.AddRange(Verbs.ScreenSectionEmitter.AttributeResets(b, ctx.Data, unit));   // action 4: the attributes of screen items
        stmts.AddRange(Verbs.ReportSectionEmitter.StateResets(b, ctx.Data, unit));   // the reports of the connectors that action 3 puts in no open mode
        stmts.AddRange(Verbs.CommunicationEmitter.StateResets(b, ctx.Data, unit));   // with the areas of the communication section
        return StaticStorage.Reset(b, stmts);
    }

    /// <summary>The reset of a static root field: its declared type (an object reference is a possibly-null declaration of its class, which a store into the field is of its class), its initializer.</summary>
    private static EmitStmt AssignField(EmitBuilder b, ModuleType unit, string field, EmitType type, EmitExpr value, string comment)
    {
        EmitType declared = type is NullableType { Inner: var reference } ? reference : type;
        return b.Commented(b.Do(b.Store(StaticStorage.Own(b, unit, field, declared), value)), comment);
    }

    /// <summary>The C# (type, initializer) pair for declaring one root as a METHOD LOCAL (the OO slice-2
    /// LINKAGE/LOCAL-STORAGE mapping) — the same composed initializer a field declaration gets, so a group
    /// local's OCCURS arrays and VALUE seeds are identical to field semantics (§2023:8.6.4: LOCAL-STORAGE
    /// re-initializes on every activation — a C# local declaration does exactly that).</summary>
    public (EmitType Type, EmitExpr Init) RootDecl(DataItem item) => (item.FieldTreeType(), fields.FieldInit(item));

    /// <summary>The (name, init) of a method-scoped Tier-B REDEFINES class's ONE character area when
    /// <paramref name="root"/> is that class's canonical (M2-OO-1h step 3). The class-level field loop suppresses
    /// this backing (it is method-scoped), so <c>OoEmitMethod</c> emits it as a method LOCAL of type
    /// <c>string</c> — the members are windows over it (via <see cref="RedefViewPlace"/>). Null otherwise.</summary>
    public (string Name, EmitExpr Init)? MethodRedefinesBackingDecl(DataItem root) =>
        // A CELL-BACKED class (BASED / ADDRESS OF) has no stored string: its backing is the
        // class-level `ref` bridge over the cell, and a local of the same name would SHADOW it, splitting the
        // one storage area in two.
        root.Class is { Tier: RedefinesTier.StringCanonical, IsCellBacked: false } cls && ReferenceEquals(cls.Canonical, root)
            ? (cls.BackingClrName, images.AreaImage(root, cls.Width))
            : null;

    private void StructTypeDecls(DataItem item, ImmutableArray<EmitMember>.Builder members)
    {
        if (!item.IsGroup) return;
        // ⛔ A GROUP COLLAPSED INTO A TIER-B REDEFINES BACKING HAS NO TYPE, because it has no FIELD: the whole
        // class is ONE character area and every member — the canonical included — is a window over it
        // (DESIGN §4.2; PhysicalModel.BuildPhysicals). Emitting a type anyway was the CRASH half of
        // the type's members come from the PHYSICAL model (empty for a collapsed group) while
        // BitImageCodec.EmitBitMethods composes AsBits()/FromBits() from group.Children, so a GROUP-USAGE BIT
        // member of a redefines class emitted `AsBits() => BV1 + BV2` over fields that do not exist — four
        // CS0103 on legal source. The two arms are reconciled by not emitting the dead type at all: its
        // AsImage()/AsBits() could only ever have been "", which is a FALSE contract for a group that occupies
        // storage, and the place builder never calls them for a view (a RedefViewPlace's Read is its window).
        if (item.Class is { Tier: RedefinesTier.StringCanonical }) return;
        foreach (var child in item.Children) StructTypeDecls(child, members);   // nested types first (any order is fine)
        members.Add(StructDecl(item));
    }

    /// <summary>The record struct of one group (§2023:13.18.38 and the group items' storage, DESIGN §4): a <c>record struct</c> nested in the unit's class, a public field
    /// per physical child and the group's image members. It is private to that class, or as visible as the fields of the unit's static storage (<see cref="StaticStorage"/>)
    /// that have it as their type: a field is no more visible than its type.</summary>
    private TypeDecl StructDecl(DataItem item)
    {
        var b = new EmitBuilder();
        using var family = b.Family(EmitFamily.GroupRecords);
        var members = ImmutableArray.CreateBuilder<EmitMember>();
        foreach (var f in phys.PhysicalChildrenOf(item)) members.Add(StructField(b, f));
        var scope = new StructScope(ctx, b, item);
        // An image-capable group gets the whole-group image facility (DESIGN §14.4), as members the tree holds: AsImage
        // concatenates the leaves' character images — a string-stored leaf its characters, a NATIVE
        // fixed-point leaf (DISPLAY/BINARY/PACKED) its zoned digit image (trailing-overpunch sign, the
        // §2023:13.18.60 USAGE GR4 implementor representation) — and FromImage distributes a character image back
        // into them. Used by whole-group MOVE / DISPLAY / compare / WRITE / RELEASE and the READ / RETURN
        // record-area distribution; the SD/FD record codec IS this pair (§2023:8.2). Only a variable-length
        // group or a group with a pointer/object-class leaf stays outside the static codec
        // (DataItem.IsImageCapable + R40 — every NUMERIC leaf kind is in the image).
        // ⚠ Gated on the ELEMENT shape (ElementImageCapable), not IsImageCapable: a dynamic-capacity
        // TABLE's element struct has a well-defined per-occurrence image the current-extent composer
        // concatenates (CS1061 without it) — the STATIC record codec still consults IsImageCapable at
        // every consumer, so no dynamic group joins a record window; methods emitted ⊇ methods used.
        // A group with a class pointer/object leaf gets the ONE-WAY AsImage only (the
        // DISPLAY / MOVE-sender transfer image; EmitImageMethods withholds FromImage).
        // A VARIABLE-LENGTH group instead carries CurrentImage() — the §2023:14.9.11.4 GR7 documented DISPLAY
        // format (A.1 item 57): fixed members by the ONE member-image law, dynamic members
        // at their current extent. DISPLAY-only — such a group stays out of the static record codec (D9).
        // AND the AsVarImage()/FromVarImage() pair its ACTIVATION-BOUNDARY crossing needs (§2023:14.8.2.2 /
        // §2023:14.8.3.2 admit such a group subject to §2023:8.5.1.12 compatibility). Both come from
        // the same capability and the same member-image law, so a group that displays is a group that
        // crosses; it still stays out of the STATIC record codec (D9 — a record window has a fixed width
        // and this group does not).
        // A variable-length group holding a class pointer/object leaf has the one-way CurrentImage()
        // alone: the carrier's receiving side stores components back and a placeholder has no inverse, so the pair
        // is withheld exactly as FromImage is for a fixed group (DataItem.CurrentExtentTransferImageCapable).
        if (item.ElementTransferImageCapable) members.AddRange(codec.ImageMembers(scope, item));
        else if (item.CurrentExtentTransferImageCapable)
        {
            members.Add(codec.CurrentImageMethod(scope, item));
            if (item.CurrentExtentImageCapable || item.CurrentExtentMessageImageCapable)
            {
                members.Add(codec.AsVarImageMethod(scope, item));
                members.AddRange(codec.LayoutMembers(scope, item));
                members.Add(codec.FromVarImageMethod(scope, item));
            }
        }
        // A strong group with no character image crosses an activation boundary as its LEAF VECTOR (ActivationCrossing.LeafCarried) — so it, and every group struct nested in it, gets the pair.
        if (WithinLeafCarried(item)) members.AddRange(LeafMembers(scope, item));
        ImmutableArray<EmitType> interfaces = [];
        if (OccursLevels(item) is > 0 and var levels && FormEmpty(scope, item, levels) is { } formEmpty)
        {
            interfaces = [RuntimeRefs.Types.IOccurrenceRecord];
            members.Add(formEmpty);
        }
        return b.Stamp(new TypeDecl(item.StructName, TypeDeclKind.RecordStruct, ctx.Data.HasStaticStorage ? Visibility.Internal : Visibility.Private, interfaces, members.ToImmutable(), []));
    }

    /// <summary><c>IOccurrenceRecord.FormEmpty</c> of a record that is an occurrence of a table or a part of one, or null when
    /// every field of it is well formed at its default (<see cref="EmptyOf"/>). The empty occurrence a subscript out of range
    /// selects is formed by it (<c>CobolTable.Empty</c>), so the group is read and stored whole like any other.</summary>
    private MethodDecl? FormEmpty(StructScope scope, DataItem item, int levels)
    {
        Subscripts occurrence = default;   // a VALUE may be keyed by it; an empty record is no occurrence, so the first stands for it
        for (int i = 0; i < levels; i++) occurrence = occurrence.With(1);
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        foreach (var f in phys.PhysicalChildrenOf(item))
            if (EmptyOf(scope, f, occurrence) is { } empty) body.Add(scope.Assign(scope.Place(f), empty));
        return body.Count == 0 ? null : scope.Mutating("FormEmpty", [], body);
    }

    /// <summary>The empty value of the field <paramref name="f"/> where its default is none: a fixed table has its number of empty
    /// occurrences, a dynamic-capacity table none, a group that has such a field its empty record, and every field held as characters no
    /// character: a character item, a number held as its image. Null where the default serves: a number held as its value, and the
    /// characters of a redefined item, whose null is no storage to every window over them (<c>CobolString.Window</c>).</summary>
    private EmitExpr? EmptyOf(StructScope scope, PhysicalModel.Physical f, Subscripts occurrence)
    {
        var b = scope.B;
        if (f.Source is not { } child) return null;
        if (child.Class is { Tier: RedefinesTier.StringCanonical }) return null;
        if (child.IsDynamicTable)
            return b.Call(RuntimeRefs.CobolDynTable_1.WithoutOccurrences.On(StructScope.ElementTypeOf(f)), fields.InitOf(f, occurrence));
        if (child.Occurs is { } n)
            return b.Call(new MethodInstance(RuntimeRefs.CobolTable.EmptyOccurrences, [StructScope.ElementTypeOf(f)]), null, scope.I(n));
        if (child.IsGroup)
            return phys.PhysicalChildrenOf(child).Any(c => EmptyOf(scope, c, occurrence) is not null)
                ? b.Call(new MethodInstance(RuntimeRefs.CobolTable.Empty, [StructScope.Declared(f.Type)]), null) : null;
        return f.Type is PrimitiveType { Kind: Primitive.String } ? scope.S("") : null;
    }

    /// <summary>How many OCCURS clauses an occurrence of <paramref name="item"/> is subject to, its own included.</summary>
    private static int OccursLevels(DataItem item)
    {
        int levels = 0;
        for (DataItem? a = item; a is not null; a = a.Parent)
            if (a.IsTable) levels++;
        return levels;
    }

    /// <summary>One physical field of a record struct: a public field of the item's type (an object reference a nullable declaration of its class, rule D10), its COBOL item the end-of-line comment.</summary>
    private static FieldDecl StructField(EmitBuilder b, PhysicalModel.Physical f)
    {
        var (declared, nullability) = f.Type is NullableType { Inner: var reference } ? (reference, Nullability.Nullable) : (f.Type, Nullability.Oblivious);
        return b.Stamp(new FieldDecl(f.Name, declared, nullability, false, false, Visibility.Public, []) { Comments = [b.Stamp(new Comment(f.Comment, CommentPlacement.EndOfLine))] });
    }

    /// <summary>True when <paramref name="item"/> or a group it is subordinate to crosses as a leaf vector.</summary>
    private static bool WithinLeafCarried(DataItem item)
    {
        for (DataItem? a = item; a is not null; a = a.Parent)
            if (ActivationCrossing.LeafCarried(a)) return true;
        return false;
    }

    /// <summary>⛔ THE ITEMS WHOSE <c>NumProfile</c> A UNIT'S CLASS DECLARES, in declaration order: every elementary numeric item of the unit's own data division, and the
    /// register of each OCCURS DYNAMIC CAPACITY table, an implicit VIEW over the table's Capacity with NO storage field whose DISPLAY and MOVE to alphanumeric
    /// still format through its own profile (§2023:13.18.38.4 GR15; data-model D9). The one answer for the declarations above and for the emit tree
    /// (<c>TreeEmission.ProfileOwners</c>, kb/Work PB6872, PB6886), which names each profile by the class that declares it: a GLOBAL item of a containing program
    /// (§2023:13.18.27.4 GR2) has its profile in the container's class.</summary>
    internal static IEnumerable<DataItem> ProfiledItems(DataBindResult data)
    {
        foreach (var root in data.Forest.Roots)
            foreach (var item in NumericLeaves(root)) yield return item;
        foreach (var tbl in data.DeclaredCapacityRegisterTables)
            if (tbl.OccursSpec?.CapacityRegister is { } reg)
                foreach (var item in NumericLeaves(reg)) yield return item;
    }

    private static IEnumerable<DataItem> NumericLeaves(DataItem item)
    {
        if (item.IsElementary && item.Pic is { Category: PicCategory.Numeric }) yield return item;
        foreach (var child in item.Children)
            foreach (var leaf in NumericLeaves(child)) yield return leaf;
    }

}
