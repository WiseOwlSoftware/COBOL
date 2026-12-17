// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.DataDivision;

/// <summary>The record-struct / profile / root-field emitter of the DATA DIVISION (P7 Step 9l): a nested
/// <c>record struct</c> per group, a static <c>NumProfile</c> per numeric leaf, the INDEXED BY cells, and one
/// field per top-level item — a COBOL record IS a .NET record; no byte substrate, no flattening. Wired by
/// <see cref="DataEmitter"/>.</summary>
internal sealed class RecordStructEmitter(EmitContext ctx, PhysicalModel phys, GroupImageCodec codec, ImageInitializer images, FieldInitializer fields)
{
    /// <summary>Emit every WORKING-STORAGE / FILE-SECTION type, profile, index field, and root field.</summary>
    public void Emit()
    {
        var w = ctx.Writer;
        foreach (var root in ctx.Data.Forest.Roots) EmitStructTypeDecls(root, w);
        // FLOATS INCLUDED: a float leaf's profile carries the Ieee byte form its image
        // lanes dispatch on — an IsFloat:false filter would leave a float leaf in a group referencing a `_P_n`
        // the emitter never declared (CS0103 in generated code).
        // INTERNAL (not private): an INVOKE BY CONTENT conversion composes the FORMAL's value/image at
        // the CALL SITE, qualifying the profile by its owner class ({OWNER}._P_n) — same assembly, one
        // generated file (the cross-class-profile rule).
        // Each profile and root field is a member node of its item's data family, the family its initializer was built under.
        foreach (var item in ProfiledItems(ctx.Data))
            w.Member(Field(item.ProfileName, RuntimeRefs.Types.NumProfile, NumProfileTree.Of(item.Pic!, ctx.SignEncoding), isStatic: true, isReadOnly: true, Visibility.Internal));
        // Programs are instantiable classes (interprogram design D3): root + index fields are INSTANCE fields —
        // a fresh instance IS the §2023:14.6.2.3.2 initial state; the registry's cached singleton IS last-used state.
        // EXCEPT the static channel (StaticRootFields/StaticIndexCells): a RECURSIVE unit's WS is STATIC data
        // (ISO §2023:13.5.4 GR1) — ONE copy in last-used state across all activations (§2023:14.6.2.3.3) — while its
        // fresh-per-activation instance carries the automatic data (LOCAL-STORAGE, §2023:13.6.4 GR1) and formals.
        // The suppression filter skips members another mechanism provides: a carrier-resident LINKAGE formal
        // (it has no field: its storage is the caller's, reached through its carrier, ISO §2023:13.7.1 /
        // DataItem.ResidentCarrier). An inherited GLOBAL table's index cell
        // is never among the unit's OWN declarations — the container emits it and a ref-bridge reaches it
        // (§2023:13.18.27.4 GR2).
        foreach (var idx in ctx.Data.Forest.OwnIndexes)
            if (!ctx.Data.Linkage.SuppressedRootFields.Contains(idx.Cell))
                // A RECURSIVE unit's WS table cell rides its table's static storage (RouteStaticUnitStorage —
                // a last-used table with per-activation indexes would silently lose SET positions).
                w.Member(IndexCell(idx));
        // (A METHOD's table cells are never here: a method owns no WORKING-STORAGE, §2023:13.5.3 SR1, and its LOCAL/LINKAGE
        // table cells are per-activation method locals, emitted in OoEmitMethod.)
        foreach (var f in phys.RootPhysicals())
            if (!ctx.Data.Linkage.SuppressedRootFields.Contains(f.Name))
                // A static-channel root is a STATIC field: a RECURSIVE unit's WS (§2023:13.5.4 GR1 — see
                // RouteStaticUnitStorage).
                w.Member(Field(f.Name, FieldType(f), fields.InitOf(f), ctx.Data.StorageTier.StaticRootFields.Contains(f.Name), isReadOnly: false, Visibility.Private, f.Comment));
        if (ctx.Data.EmitsStaticReset) w.Member(StaticReset());
    }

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
    private FieldDecl IndexCell(IndexDeclaration idx)
    {
        var b = new EmitBuilder();
        using var family = b.Family(EmitFamily.Tables);
        return Field(idx.Cell, new PrimitiveType(Primitive.Int64), b.Constant(new PrimitiveType(Primitive.Int64), 1L), ctx.Data.StorageTier.StaticIndexCells.Contains(idx.Cell),
            isReadOnly: false, Visibility.Private, $"INDEX-NAME {idx.Name}");
    }

    /// <summary>The tree type of a root field (the node twin of <see cref="PhysicalModel.Physical.Type"/>): a Tier-B class backing and a stored implicit filler are strings, any other field its
    /// item's field type (<see cref="StorageTypes.FieldTreeType"/>).</summary>
    private static EmitType FieldType(PhysicalModel.Physical f) =>
        f.Source is null || f.Source.Class is { Tier: RedefinesTier.StringCanonical } ? new PrimitiveType(Primitive.String) : f.Source.FieldTreeType();

    /// <summary>Emit the <c>__ResetStatics</c> of a unit with STATIC data — a RECURSIVE program or a function
    /// (static working-storage, §2023:13.5.4 GR1) — the
    /// §2023:14.6.2.3.2 initial-state action for that static data AND a unit's file-registration guard. A program
    /// registers it with the run-unit ProgramTable; a class's factory adopts it when the run unit first creates the
    /// factory object (<c>OoEmitter.EmitClassUnit</c>); either way the run unit runs it at its start AND at its
    /// termination (<c>RunUnit.AdoptStaticStorage</c> / <c>RunUnit.Terminate</c>; §2023:14.6.11 items 3, 4 and 6 — a
    /// static POINTER, OBJECT REFERENCE or dynamic item does not keep storage alive past the run unit). It reassigns
    /// every static WS root field / Tier-B backing to the SAME composed initializer its declaration carries (the ONE
    /// ValueInitializer channel — §2023:13.18.63 VALUE semantics identical to first-load), every static WS index cell
    /// to 1, and <c>__filesRegistered</c> to false so the next activation re-registers fresh connectors in no open mode
    /// (action 3). Invoked by the runtime at run-unit start (§2023:14.6.2.3.2 case 1 — robust to a re-run of the same
    /// loaded module), after CANCEL (case 3 / §2023:14.9.5.4 GR3), and via an INITIAL container's implicit cancel
    /// cascade (case 2). EXTERNAL records never enter the static channel (they are run-unit ExternalStore cells,
    /// untouched per §2023:14.9.5.4 GR8). Emission and hook registration read THE ONE shared condition
    /// (<c>DataBindResult.EmitsStaticReset</c> — the caller's gate and ProgramEmitter's), so the pair cannot
    /// diverge into a CS0103 in generated code.</summary>
    private MethodDecl StaticReset()
    {
        var b = new EmitBuilder();
        using var family = b.Family(EmitFamily.GroupRecords);
        var unit = new ModuleType(ctx.UnitType ?? throw new InvalidOperationException("__ResetStatics is declared where no unit is open (EmitContext.UnitType)"));
        EmitStmt Assign(string field, EmitType type, EmitExpr value, string comment) =>
            b.Commented(b.Do(b.Store(b.FieldAt(null, new FieldRef(unit, field, type, true)), value)), comment);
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
                // The class's ONE string backing is the storage; members are windows. Reset once, at the canonical.
                if (ReferenceEquals(cls.Canonical, root) && ctx.Data.StorageTier.StaticRootFields.Contains(cls.BackingClrName))
                    stmts.Add(Assign(cls.BackingClrName, SeedNodes.StringType, images.AreaImage(root, cls.Width), $"{root.CobolName ?? "FILLER"} (Tier-B backing)"));
                // An ADDRESS-OF-taken record's static StorageCell: re-seeded IN PLACE with the SAME
                // image its declaration carries (ImageInitializer.ReseedCell, NewCell's twin — one composer), so a
                // pointer taken before the CANCEL still names the unit's one copy (§2023:13.5.4 GR1).
                else if (ReferenceEquals(cls.Canonical, root)
                         && ctx.Data.StorageTier.AddressableCellOf.TryGetValue(cls, out var cell)
                         && ctx.Data.StorageTier.StaticAddressableCells.Contains(cell))
                    stmts.Add(b.Commented(b.Do(images.ReseedCell(cell, root, cls.Width)), $"{root.CobolName ?? "FILLER"} (ADDRESS-OF cell, §2023:14.6.2.3.2 #2)"));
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
        // connectors; FileRegistry.Register closes anything it displaces.
        if (ctx.Data.UnitStaticWs && ctx.Data.Files.Declared.Count > 0)
            stmts.Add(Assign("__filesRegistered", SeedNodes.BoolType, b.Constant(SeedNodes.BoolType, false),
                "internal file connectors → no open mode via re-registration (§2023:14.6.2.3.2 #3; kb/Work PB168)"));
        var method = b.Stamp(new MethodDecl("__ResetStatics", [], new PrimitiveType(Primitive.Void), Nullability.Oblivious, true, Visibility.Internal, b.Block([.. stmts]), []));
        return method with { BlankLinesBefore = 1, Comments = [b.Stamp(new Comment("static WS → initial state (ISO §2023:14.6.2.3.2; §2023:14.9.5.4 GR3)", CommentPlacement.OwnLine))] };
    }

    /// <summary>The reset of a static root field: its declared type (an object reference is a possibly-null declaration of its class, which a store into the field is of its class), its initializer.</summary>
    private static EmitStmt AssignField(EmitBuilder b, ModuleType unit, string field, EmitType type, EmitExpr value, string comment)
    {
        EmitType declared = type is NullableType { Inner: var reference } ? reference : type;
        return b.Commented(b.Do(b.Store(b.FieldAt(null, new FieldRef(unit, field, declared, true)), value)), comment);
    }

    /// <summary>The C# (type, initializer) pair for declaring one root as a METHOD LOCAL (the OO slice-2
    /// LINKAGE/LOCAL-STORAGE mapping) — the same composed initializer a field declaration gets, so a group
    /// local's OCCURS arrays and VALUE seeds are identical to field semantics (§2023:8.6.4: LOCAL-STORAGE
    /// re-initializes on every activation — a C# local declaration does exactly that).</summary>
    public (string Type, string Init) RootDecl(DataItem item) => (item.EmitFieldType(), EmitHole.Text(fields.FieldInit(item)));

    /// <summary>The (name, init) of a method-scoped Tier-B REDEFINES class's ONE string backing when
    /// <paramref name="root"/> is that class's canonical (M2-OO-1h step 3). The class-level field loop suppresses
    /// this backing (it is method-scoped), so <c>OoEmitMethod</c> emits it as a method LOCAL of type
    /// <c>string</c> — the members are windows over it (via <see cref="RedefViewPlace"/>). Null otherwise.</summary>
    public (string Name, string Init)? MethodRedefinesBackingDecl(DataItem root) =>
        // A CELL-BACKED class (BASED / ADDRESS OF) has no stored string: its backing is the
        // class-level `ref` bridge over the cell, and a local of the same name would SHADOW it, splitting the
        // one storage area in two.
        root.Class is { Tier: RedefinesTier.StringCanonical, IsCellBacked: false } cls && ReferenceEquals(cls.Canonical, root)
            ? (cls.BackingClrName, EmitHole.Text(images.AreaImage(root, cls.Width)))
            : null;

    private void EmitStructTypeDecls(DataItem item, CodeWriter w)
    {
        if (!item.IsGroup) return;
        // ⛔ A GROUP COLLAPSED INTO A TIER-B REDEFINES BACKING HAS NO TYPE, because it has no FIELD: the whole
        // class is ONE string backing and every member — the canonical included — is a window over it
        // (DESIGN §4.2; PhysicalModel.BuildPhysicals). Emitting a type anyway was the CRASH half of
        // the type's members come from the PHYSICAL model (empty for a collapsed group) while
        // BitImageCodec.EmitBitMethods composes AsBits()/FromBits() from group.Children, so a GROUP-USAGE BIT
        // member of a redefines class emitted `AsBits() => BV1 + BV2` over fields that do not exist — four
        // CS0103 on legal source. The two arms are reconciled by not emitting the dead type at all: its
        // AsImage()/AsBits() could only ever have been "", which is a FALSE contract for a group that occupies
        // storage, and PlaceRenderer never calls them for a view (a RedefViewPlace's Read is its window).
        if (item.Class is { Tier: RedefinesTier.StringCanonical }) return;
        foreach (var child in item.Children) EmitStructTypeDecls(child, w);   // nested types first (any order is fine)
        w.Member(StructDecl(item, w));
    }

    /// <summary>The record struct of one group (§2023:13.18.38 and the group items' storage, DESIGN §4): a private <c>record struct</c> nested in the unit's class, a public field
    /// per physical child and the group's image members.</summary>
    private TypeDecl StructDecl(DataItem item, CodeWriter w)
    {
        var b = new EmitBuilder();
        using var family = b.Family(EmitFamily.GroupRecords);
        var members = ImmutableArray.CreateBuilder<EmitMember>();
        foreach (var f in phys.PhysicalChildrenOf(item)) members.Add(StructField(b, f));
        var scope = new StructScope(ctx, b, item);
        // An image-capable group gets the whole-group image facility (DESIGN §14.4), as members the tree holds; the variable-length group's
        // current-extent members below are still a run of text that names those nodes through holes.
        if (item.ElementTransferImageCapable) members.AddRange(codec.ImageMembers(scope, item));
        var run = w.OpenMembers();
        {

            // An image-capable group gets the whole-group image facility (DESIGN §14.4): AsImage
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
            if (item.ElementTransferImageCapable) { }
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
            else if (item.CurrentExtentTransferImageCapable)
            {
                codec.EmitCurrentImageMethod(item, w, scope);
                if (item.CurrentExtentImageCapable || item.CurrentExtentMessageImageCapable) codec.EmitVarImageMethods(item, w, scope);
            }
            // A strong group with no character image crosses an activation boundary as its LEAF VECTOR
            // (ActivationCrossing.LeafCarried) — so it, and every group struct nested in it, gets the pair.
            if (WithinLeafCarried(item)) EmitLeafMethods(item, w);
        }
        members.AddRange(run.Close());
        return b.Stamp(new TypeDecl(item.StructName, TypeDeclKind.RecordStruct, Visibility.Private, [], members.ToImmutable(), []));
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

    /// <summary>The leaf-vector pair of one record struct: <c>AsLeaves()</c> boxes each PHYSICAL field
    /// in declaration order — an elementary field by value (an object reference as the reference), a fixed table of
    /// elementary items as a copy of its array, a nested group by its own vector, a table of groups as an array of their
    /// vectors, a dynamic-capacity table as an array of its CURRENT occurrences in the same element forms
    /// — and <c>WithLeaves</c> returns this struct with every field made from such a vector. Two record structs of one
    /// strong type have corresponding physical fields (§2023:8.5.3.1: the same elementary items at the same relative
    /// positions with the same clauses), so a vector made by one is read by the other field for field — the copy-in
    /// and copy-out of a BY REFERENCE crossing, the copy of a BY CONTENT one, a RETURNING delivery and a group MOVE.
    /// <para>⛔ AN INSTANCE METHOD, BECAUSE A DYNAMIC-CAPACITY TABLE IS RECREATED IN ITS RECEIVER'S DESCRIPTION (ISO
    /// §2023:14.6.9.2: "The operation recreates or overwrites the receiving table with a copy of the sending table"):
    /// the receiving struct's own table states the FROM minimum, the expected capacity and the seed of every element it
    /// creates, which a vector cannot carry, so the store asks the receiver's table for a recreated copy
    /// (<c>CobolDynTable.Recreated</c>) and never shares a table, an array or an element with the sender.</para></summary>
    private void EmitLeafMethods(DataItem item, CodeWriter w)
    {
        // ⛔ A STORED IMPLICIT FILLER IS NO MEMBER (Physical.FillerBits) but it IS DATA OF THE GROUP (§2023:8.5.1.6.3:
        // "implicitly described as a filler elementary bit data item"), so it rides the vector AFTER the members, one string of
        // boolean positions per entry of BitLayout.FillersOf, in that list's order: the cell-backed twin builds the
        // same entries from BitLayout.WindowFillersOf, which enumerates the same positions (PlaceRenderer.CellLeaves).
        var fillers = BitLayout.FillersOf(item);
        var fs = phys.PhysicalChildrenOf(item).Where(f => f.FillerBits == 0).ToList();
        // A strongly-typed group holds no REDEFINES subject (§2023:13.18.44.3 SR14), so its physical fields are its
        // subordinate groups and elementary items one for one (PlaceRenderer.LeafFieldsOf walks the same members).
        var members = item.Children.Where(c => c.IsGroup || c.IsElementary).ToList();
        if (members.Count != fs.Count)
            throw new InvalidOperationException(
                $"the leaf vector of '{item.CobolName}' has {fs.Count} physical fields for {members.Count} members (kb/Work PB1116)");
        string Out(PhysicalModel.Physical f, DataItem m) =>
            m.IsDynamicTable
                ? $"{f.Name}.CurrentOccurrencesAs(static __e => (object?){(m.IsGroup ? "__e.AsLeaves()" : "__e")})"
                : (f.IsGroupStruct, f.Occurs > 0) switch
                {
                    (false, false) => f.Name,
                    (false, true) => $"{f.Name}.Clone()",
                    (true, false) => $"{f.Name}.AsLeaves()",
                    (true, true) => $"global::System.Array.ConvertAll({f.Name}, __e => (object?)__e.AsLeaves())",
                };
        string In(PhysicalModel.Physical f, DataItem m, string v) =>
            m.IsDynamicTable
                // §2023:14.6.9.2's recreation in the receiver's description; the occurrences the sender carried are at least
                // the FROM minimum (the two tables are one type's), so the blank part is never asked for.
                ? $"__s.{f.Name} = __s.{f.Name}.Recreated((object?[]){v}!, (object?)null, static (__e, __p) => __p is null ? __e : "
                  + (m.IsGroup ? "__e.WithLeaves((object?[])__p)" : $"({m.EmitElementType()})__p") + ");"
                : (f.IsGroupStruct, f.Occurs > 0) switch
                {
                    (false, false) => $"__s.{f.Name} = ({f.TypeText}){v}!;",
                    (false, true) => $"__s.{f.Name} = ({f.TypeText})(({f.TypeText}){v}!).Clone();",
                    (true, false) => $"__s.{f.Name} = __s.{f.Name}.WithLeaves((object?[]){v}!);",
                    (true, true) => FixedGroupTableIn(f, v),
                };
        w.Line($"public readonly object?[] {RecordStructMembers.AsLeavesName}() => [{string.Join(", ", fs.Select((f, i) => Out(f, members[i])).Concat(fillers.Select(f => f.ClrName)))}];   // kb/Work PB1116");
        using (w.Block($"public readonly {item.StructName} {RecordStructMembers.WithLeavesName}(object?[] __l)"))
        {
            w.Line("var __s = this;");
            for (int i = 0; i < fs.Count; i++) w.Line(In(fs[i], members[i], $"__l[{i}]"));
            for (int j = 0; j < fillers.Count; j++) w.Line($"__s.{fillers[j].ClrName} = (string)__l[{fs.Count + j}]!;");
            w.Line("return __s;");
        }
    }

    /// <summary>The <c>WithLeaves</c> store of a fixed table of group structs: a copy of the receiver's array whose every
    /// occurrence takes its own vector, so no occurrence is shared with the array the struct was copied from.</summary>
    private static string FixedGroupTableIn(PhysicalModel.Physical f, string v) =>
        "{ " + $"var __a = ({f.TypeText})__s.{f.Name}.Clone(); var __v = (object?[]){v}!; "
        + "for (int __i = 0; __i < __a.Length; __i++) __a[__i] = __a[__i].WithLeaves((object?[])__v[__i]!); "
        + $"__s.{f.Name} = __a; " + "}";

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
