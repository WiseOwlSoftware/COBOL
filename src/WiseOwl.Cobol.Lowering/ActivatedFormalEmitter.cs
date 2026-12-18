// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Lowering.DataDivision;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Verbs;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering;

using static WiseOwl.Cobol.Lowering.Emit.EmitText;
/// <summary>
/// ⛔ THE ACTIVATED HALF OF THE §2023:14.2.3 ARGUMENT BOUNDARY (DESIGN-architecture-review §8.3, its ProgramEmitter row): how a
/// program's formals are carried, adopted from the arguments and copied back, and how its RETURNING item is delivered: the
/// program class's opaque <c>Call</c> body as nodes, and the per-crossing adoption and carrier dispatches it and the class's formal
/// fields share. Its activating twin is <see cref="CallEmitter"/>; both classify a crossing
/// through <see cref="ActivationCrossing"/>, so a new <see cref="CallCrossing"/> arm is one arm in each half. One per run unit,
/// beside <see cref="ProgramClassEmitter"/>, which calls it.
/// </summary>
internal sealed class ActivatedFormalEmitter
{
    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly PrimitiveType Long = new(Primitive.Int64);
    private static readonly PrimitiveType Text = new(Primitive.String);
    private static readonly PrimitiveType Flag = new(Primitive.Boolean);
    private static readonly EmitType AtomArray = new ArrayType(RuntimeRefs.Types.GroupAtom);
    private static readonly EmitType ArgArray = new ArrayType(RuntimeRefs.Types.CobolArg);
    private static readonly EmitType NullableArg = new GenericInstance(RuntimeRefs.Types.Nullable_1, [RuntimeRefs.Types.CobolArg]);
    private static readonly EmitType NullableProfile = new GenericInstance(RuntimeRefs.Types.Nullable_1, [RuntimeRefs.Types.NumProfile]);

    private readonly GroupAtomTable _atoms;
    private readonly OoEmitter _oo;

    /// <param name="atoms">The module's one §2023:8.5.1.12 atom table.</param>
    /// <param name="oo">The OO emitter, whose activation pointer seeds a cached-singleton program re-seeds at each entry.</param>
    internal ActivatedFormalEmitter(GroupAtomTable atoms, OoEmitter oo)
    {
        _atoms = atoms;
        _oo = oo;
    }

    /// <summary>The activation's arguments, <c>Call</c>'s first parameter.</summary>
    private static EmitExpr Args(EmitBuilder b) => b.Load(b.ParamAt(0, "__args", ArgArray));

    /// <summary>The activator's receiver of the RETURNING item, <c>Call</c>'s second parameter.</summary>
    private static EmitExpr Ret(EmitBuilder b) => b.Load(b.ParamAt(1, "__ret", NullableArg));

    /// <summary>⛔ THE ONE PLACE A CHARACTER-CARRIED LINKAGE FORMAL'S LENGTH REGIME IS DECIDED — and the
    /// standard describes THREE of them.
    /// <list type="bullet">
    ///   <item><b>ANY LENGTH</b> (ISO §2023:13.18.2.4 GR1) — the formal's length IS the argument's, fixed for the
    ///     activation: the full-string view, width sentinel −1.</item>
    ///   <item><b>DYNAMIC LENGTH</b> (ISO §2023:13.18.19.4 GR1/GR2) — the length VARIES during execution, minimum
    ///     zero, maximum the LIMIT phrase: the full-string view whose store carries §2023:8.5.1.10.4's replace-and-
    ///     truncate rule. §2023:13.18.19.3 SR1 makes the PICTURE of a dynamic-length item exactly ONE symbol, so the
    ///     fixed arm would deliver a one-character formal for every such crossing.</item>
    ///   <item><b>fixed</b> — the declared width window (§2023:14.2.3 GR8: the callee touches only its formal's
    ///     character positions).</item>
    /// </list>
    /// The BY VALUE leg is the detached value copy (§2023:14.2.3 GR10), whose record is of the FORMAL's description, so an
    /// elementary numeric formal's profile rides along. A BY VALUE dynamic-length formal cannot arise — §2023:14.2.2 SR2 admits
    /// only class numeric, message-tag, object or pointer BY VALUE — so the dynamic arm is stated first without a mode test.</summary>
    private EmitExpr FormalTextCarrier(EmitBuilder b, TreeEmission tree, LinkageFormal f, int fixedWidth, DataEmitter seeds)
    {
        var position = b.Constant(Int, f.Position);
        if (f.Item.IsDynamicLength)
            return b.Call(RuntimeRefs.CobolArgAdapt.DynText, null, Args(b), position, b.Constant(Int, f.Item.DynMaxSize));
        if (!f.ByValue)
            return b.Call(RuntimeRefs.CobolArgAdapt.Text, null, Args(b), position, b.Constant(Int, f.Item.IsAnyLength ? -1 : fixedWidth),
                GroupFormalAtoms(b, f.Item), UnboundFactory(b, f, fixedWidth, seeds));
        bool numeric = f.Item.IsElementary && f.Item.Pic is { Category: PicCategory.Numeric } fp && fp.Usage is not Usage.Index;
        return b.Call(RuntimeRefs.CobolArgAdapt.TextValue, null, Args(b), position, b.Constant(Int, fixedWidth),
            numeric ? b.New(RuntimeRefs.Nullable_1.New.On(RuntimeRefs.Types.NumProfile), tree.Places.ProfileValue(f.Item)) : b.Constant(NullableProfile, null),
            b.Constant(Int, numeric ? f.Item.Pic!.Scale : 0),
            numeric ? b.Constant(AtomArray, null) : GroupFormalAtoms(b, f.Item), UnboundFactory(b, f, fixedWidth, seeds));
    }

    /// <summary>The factory of a character-carried formal's UNBOUND value, which an unchecked
    /// reference to the formal reads when its argument is OMITTED (the documented §2023:14.9.4.4 GR12 leniency,
    /// docs/CONFORMANCE.md DOC-A.1-141): the same category-default value its declared carrier starts with at the
    /// main-program entry (<see cref="DataEmitter.UnboundFormalCarrierNode"/>), so an omitted formal and an unbound one
    /// read alike — spaces, boolean zeros, a numeric zero image — in every arm. A static lambda: it captures nothing.</summary>
    private static Lambda UnboundFactory(EmitBuilder b, LinkageFormal f, int width, DataEmitter seeds) =>
        b.Lambda(null, [], b.Block(b.Return(seeds.UnboundFormalCarrierNode(f.Item, Math.Max(1, width)))), new GenericInstance(RuntimeRefs.Types.Func_1, [Text]), isStatic: true);

    /// <summary>A fixed-length GROUP formal's §2023:8.5.1.12 atoms, the one fact a VARIABLE-LENGTH group argument
    /// needs to meet it (ISO §2023:14.8.2.2 / §2023:8.5.1.12.2) — its atoms when it has a table or a variable-length member,
    /// the empty array when it has none (its length is then the whole description), and null for a formal that is not a
    /// group, which no variable-length group is compatible with (§2023:8.5.1.12.1).</summary>
    private EmitExpr GroupFormalAtoms(EmitBuilder b, DataItem formal) =>
        // A bit / national group crosses as its ELEMENTARY value (CallEmitter.BoundaryImage), which has no §2023:8.5.1.12 image layout to meet.
        !ItemCategory.IsGroupItem(formal) || formal.IsAsIfElementary || VariableLengthCompatibility.GroupAtoms(formal) is not { } atoms ? b.Constant(AtomArray, null)
        : VariableLengthCompatibility.HasTableOrVariable(atoms) ? _atoms.RefNode(b, atoms)
        : b.Call(new MethodInstance(RuntimeRefs.Array.Empty, [RuntimeRefs.Types.GroupAtom]), null);

    /// <summary>⛔ THE ONE ADOPTION EXPRESSION for a formal's carrier at the activation boundary — one arm per
    /// <see cref="CallCrossing"/>, each with its BY REFERENCE (§2023:14.2.3 GR8 aliasing) and BY VALUE (GR10
    /// detached copy) form. <paramref name="textWidth"/> is the character arm's window — the formal's PICTURE length for a
    /// resident formal, its whole record image for a round-tripped one.</summary>
    private EmitExpr FormalAdopt(EmitBuilder b, TreeEmission tree, LinkageFormal f, CallCrossing crossing, int textWidth, DataEmitter seeds)
    {
        var position = b.Constant(Int, f.Position);
        var carrier = FormalCarrierTreeType(f, crossing);
        return crossing switch
        {
            CallCrossing.Native => b.Call(new MethodInstance(f.ByValue ? RuntimeRefs.CobolArgAdapt.NumValue : RuntimeRefs.CobolArgAdapt.Num, [carrier]), null, Args(b), position,
                tree.Places.ProfileValue(f.Item), b.Constant(Int, f.Item.Pic!.Scale)),
            // The managed slot aliases (or, BY VALUE, copies) the caller's REFERENCE — §2023:14.2.3 GR10 makes that copy "a SET statement" for a formal of class object or
            // pointer, which is the reference copy itself; §2023:14.8.2.3.2 forces both sides to the same category and class, so the carrier type is the same T on both ends.
            CallCrossing.Managed => b.Call(new MethodInstance(f.ByValue ? RuntimeRefs.CobolArgAdapt.SlotValue : RuntimeRefs.CobolArgAdapt.Slot, [carrier]), null, Args(b), position),
            // §2023:8.5.1.12's component carrier, adopted whole — the receiving group's own FromVarImage re-fits both halves. The formal's own atoms ride along so a
            // FIXED-length group argument can be met at the spans the pair corresponds at (§2023:14.8.2.2) and a variable-length one of another shape is rebuilt in the formal's.
            CallCrossing.VarGroup => b.Call(f.ByValue ? RuntimeRefs.CobolArgAdapt.VarGroupValue : RuntimeRefs.CobolArgAdapt.VarGroup, null, Args(b), position, FormalAtoms(b, f.Item)),
            _ => FormalTextCarrier(b, tree, f, textWidth, seeds),
        };
    }

    /// <summary>The <c>T</c> of the formal's <c>ManagedPointer&lt;T&gt;</c> field, one per crossing form, as C# text (the carrier drift and ABI pins read it).
    /// Native AND Managed carry the formal's OWN cell type: a wide or unsigned numeric
    /// formal gets its own carrier-typed cell, never a <c>ManagedPointer&lt;long&gt;</c> its carrier-typed reads could
    /// not compile against, and a pointer/object-reference formal gets its own cell, never a
    /// <c>ManagedPointer&lt;string&gt;</c> SPACE IMAGE that every reference to it would be a Roslyn CS1503 against. A
    /// VARIABLE-LENGTH group formal takes the §2023:8.5.1.12 component carrier: its storage has no fixed record window.
    /// <para>⛔ THE INVARIANT <c>LinkageCarrierDriftTests</c> pins: a formal crosses as a CHARACTER IMAGE only
    /// when its own storage IS a C# string. Any class the data model gives a non-string carrier and this
    /// dispatch does not name is therefore a RED TEST, not a silently space-filled cell.</para></summary>
    internal static string FormalCarrierType(LinkageFormal f, CallCrossing crossing) => crossing switch
    {
        CallCrossing.Native or CallCrossing.Managed => f.Item.EmitElementType(),
        CallCrossing.VarGroup => RuntimeApi.VarGroupType,
        _ => "string",
    };

    /// <summary>⛔ THE NODE TWIN OF <see cref="FormalCarrierType"/> (kb/Work PB6902): the same <c>T</c> as the tree's type, for the program class's carrier and presence members
    /// and the <c>Call</c> body. Native AND Managed are the item's element type (<see cref="StorageTypes.ElementTreeType"/>, the twin of <c>EmitElementType</c>), a variable-length
    /// group the component carrier, every other crossing the character image.</summary>
    internal static EmitType FormalCarrierTreeType(LinkageFormal f, CallCrossing crossing) => crossing switch
    {
        CallCrossing.Native or CallCrossing.Managed => f.Item.ElementTreeType(),
        CallCrossing.VarGroup => RuntimeRefs.Types.CobolVarGroup,
        _ => new PrimitiveType(Primitive.String),
    };

    /// <summary>The opaque-ABI <c>Call</c> method of the program class <paramref name="self"/> (<c>ICobolProgram.Call</c>), every statement a node: the activation's automatic
    /// data re-initialized, positional formal mapping (ISO §2023:14.2.3 GR2), the activation (<paramref name="activate"/>, <c>__Activate()</c>, between <c>__asCalled</c> set and
    /// cleared), boundary copy-out for copied formals, and RETURNING delivery (GR7). <paramref name="seeds"/> is the program class's one DataEmitter, which composes the formals'
    /// unbound values; <paramref name="call"/> is the unit's activating half, whose boundary image and copy this half shares; <paramref name="w"/> only reaches the doors of the
    /// values other families still render as text.</summary>
    internal MethodDecl EmitCallMethod(
        BoundUnit unit, List<(LinkageFormal Formal, Place? Place, CallCrossing Crossing, string Carrier)> formals,
        DataEmitter seeds, EmitContext ctx, CodeWriter w, ModuleType self, MethodRef activate, CallEmitter call)
    {
        var tree = ctx.Tree!;
        var b = tree.Builder;
        using var shell = b.Family(EmitFamily.ProgramShell);
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        var asCalled = b.FieldAt(b.Load(b.ThisAt(self)), new FieldRef(self, "__asCalled", Flag, false));
        // the local carrier of each area formal whose area is a copy, which the copy-out stores back through
        var copyLocals = new Dictionary<LinkageFormal, Local>();
        using (b.Family(EmitFamily.ParametersAndLinkage))
        {
            // §2023:14.9.4.4 GR3e runs OUTSIDE this method: the external-conformance check is an activation-ATTEMPT step that precedes GR3g's transfer of control, so the
            // activation boundary calls ICobolProgram.DescribeExternals() before Call(). Keeping it here would make every EC-EXTERNAL raise indistinguishable from an exception
            // escaping the callee's BODY, which is the fact GR3i turns on.
            if (!unit.Initial && !unit.Recursive) body.AddRange(AutomaticData(b, tree, self, unit, ctx));
            foreach (var (f, place, crossing, _) in formals) body.AddRange(Adoption(b, tree, w, call, self, unit, f, place, crossing, seeds, copyLocals));
            // An ANY LENGTH RETURNING item (§2023:13.18.2.3 SR3b) has no length of its own: §2023:13.18.2.4 GR1b makes it "the length of the corresponding … returning item of
            // the activating runtime element", which only the activator's receiver (__ret) states. The item is seeded with that length before the first statement runs, so
            // FUNCTION LENGTH, a MOVE and the delivery below all see n.
            if (ctx.Element.ReturningPlace is { DescribedItem: { IsAnyLength: true, Pic: { } anyPic } } anyRet)
                body.Add(InterProgramDoors.WriteOne(w, tree, anyRet, b.Call(RuntimeRefs.CobolArgAdapt.ReturningSeed, null, Ret(b),
                    b.Constant(new PrimitiveType(Primitive.Char), RuntimeApi.AnyLengthFillChar(anyPic)), b.Constant(Int, anyPic.Length))));
        }
        body.Add(b.Do(b.Store(asCalled, b.Constant(Flag, true))));
        // The activation's LOCAL-STORAGE cells end with it (ISO §2023:8.6.4 — "persists while that instance of the runtime element is in active state"), for EVERY kind of
        // unit: a fresh INITIAL / RECURSIVE instance and the cached singleton alike. A pointer returned past this point names storage that is not a valid address (§2023:8.6.5;
        // §2023:13.18.5.4 GR4). The same DataBindResult.LifetimeOfCell answer the cell's declaration modifier reads, so a cell cannot be declared per-activation and never ended.
        var ended = ImmutableArray.CreateBuilder<EmitStmt>();
        ended.Add(b.Do(b.Store(asCalled, b.Constant(Flag, false))));
        foreach (string cell in unit.Data.CellFieldsOf(CellLifetime.Activation))
            ended.Add(b.Do(b.Call(RuntimeRefs.StorageCell.End, b.Load(b.FieldAt(b.Load(b.ThisAt(self)), new FieldRef(self, cell, RuntimeRefs.Types.StorageCell, false))),
                b.Constant(RuntimeRefs.Types.StorageEnd, (int)StorageEnd.ActivationEnded))));
        var activation = b.Do(b.Call(activate, b.Load(b.ThisAt(self))));
        // Store a COPIED formal back into the caller's storage at activation end (§2023:14.2.3 GR8/GR9; a BY CONTENT cell absorbs it invisibly; a BY VALUE formal is
        // SKIPPED — its stores must never reach the caller, §2023:14.2.3 GR10). An area formal laid over its argument's own cell has no copy: its local carrier was never set,
        // so its guard is false.
        var copyOuts = formals.Where(x => !x.Formal.CarrierResident && x.Place is not null && !x.Formal.ByValue).ToList();
        if (copyOuts.Count == 0)
            body.Add(b.Try(b.Block(activation), [], b.Block(ended.ToImmutable())));
        else
        {
            using var family = b.Family(EmitFamily.ParametersAndLinkage);
            // ⛔ THE ACTIVATION ENDS TWO WAYS THAT OWE THE COPY-OUT: it returns, or a USE procedure that did not complete normally terminated the format 1 SORT whose range
            // activated it (§2023:14.9.40.4 GR17; GR10/GR13 put this activation in that range), and the SORT's signal unwinds it to the statement's landing. The activator resumes
            // after that SORT, so the stores this element made through a copied BY REFERENCE formal must reach it either way — "the same storage area as the argument"
            // (§2023:14.2.3 GR8). A condition that terminates the run unit owes nothing, so it is not noted.
            var done = b.NewLocal("__ended", Flag);
            body.Add(b.Commented(b.LocalDecl(done, b.Constant(Flag, false)), "returned, or ended with a terminated SORT's range (§2023:14.9.40.4 GR17)"));
            // the filter declines (it notes the end and answers false): the signal goes on
            var signal = b.Catch(RuntimeRefs.Types.SortTerminationSignal, null,
                b.Call(RuntimeRefs.SortTerminationSignal.EndsActivation, null, b.AddressOf(b.LocalAt(done))), b.Block(b.Rethrow()));
            var copies = ImmutableArray.CreateBuilder<EmitStmt>();
            foreach (var (f, place, crossing, _) in copyOuts)
            {
                var carrierType = FormalCarrierTreeType(f, crossing);
                var (copyCarrier, guard) = copyLocals.TryGetValue(f, out var local)
                    ? (b.Load(b.LocalAt(local)), (EmitExpr)b.IsNull(b.Load(b.LocalAt(local)), negated: true))
                    : (b.Load(CarrierField(b, self, f, carrierType)), b.Call(RuntimeRefs.CobolArgAdapt.Present, null, Args(b), b.Constant(Int, f.Position)));
                EmitExpr value = crossing switch
                {
                    CallCrossing.VarGroup => InterProgramDoors.Text(b, PlaceRenderer.VarGroupBoundaryImage(place!, "LINKAGE formal copy-out of"), RuntimeRefs.Types.CobolVarGroup),
                    CallCrossing.Text => call.BoundaryImage(place!),
                    _ => InterProgramDoors.Read(tree, place!),
                };
                copies.Add(b.If(guard, b.Block(b.Do(b.Call(RuntimeRefs.ManagedPointer_1.set_Value.On(carrierType), copyCarrier, value)))));
            }
            ended.Add(b.If(b.Load(b.LocalAt(done)), b.Block(copies.ToImmutable())));
            body.Add(b.Try(b.Block(activation, b.Do(b.Store(b.LocalAt(done), b.Constant(Flag, true)))), [signal], b.Block(ended.ToImmutable())));
        }
        if (ctx.Element.ReturningPlace is { } ret)
        {
            using var family = b.Family(EmitFamily.ParametersAndLinkage);
            body.Add(b.Do(ReturningDelivery(b, tree, call, ret)));
        }
        return b.Stamp(new MethodDecl("Call",
            [b.Stamp(new ParameterDecl("__args", ArgArray, Nullability.Oblivious, null)), b.Stamp(new ParameterDecl("__ret", NullableArg, Nullability.Oblivious, null))],
            new PrimitiveType(Primitive.Void), Nullability.Oblivious, false, Visibility.Public, b.Block(body.ToImmutable()), []));
    }

    /// <summary>⛔ THE ACTIVATION'S AUTOMATIC DATA of a cached-singleton unit (neither INITIAL nor RECURSIVE), placed in its initial state at every CALL activation entry. LOCAL-STORAGE
    /// is AUTOMATIC data (ISO §2023:13.6.4 GR1): "placed in the initial state every time the … program … is activated" (§2023:14.6.2.3.2) — for an INITIAL or RECURSIVE unit the
    /// fresh instance per activation already IS that state, but a cached singleton re-enters the SAME instance, so its LS roots re-initialize here through the SAME composed
    /// initializers the field declarations carry (§2023:13.18.63 VALUE semantics). An LS table's INDEXED BY cell resets with its table.
    /// <para>⛔ A CELL-BACKED root has no root field — a BASED item's storage is its implicit data-address pointer and an ADDRESS-OF-taken record's is its StorageCell — so those
    /// channels are re-seeded by the one per-activation seed the method arm uses (<see cref="OoEmitter.ActivationPointerSeeds"/>): §2023:14.6.2.3.2 action 5 "The address
    /// of each based item is set to null", and the record's cell starts at its initial image. The activation's non-formal LINKAGE roots join it: §2023:8.6.5 ends a
    /// linkage-section based association "at the end of the execution of the runtime element", so the next activation starts with none (a formal's storage is the
    /// activator's, adopted below, and the RETURNING item keeps the last-used state every other program RETURNING item keeps).</para></summary>
    private IEnumerable<EmitStmt> AutomaticData(EmitBuilder b, TreeEmission tree, ModuleType self, BoundUnit unit, EmitContext ctx)
    {
        var linkage = unit.Data.Linkage;
        var seeded = unit.Data.Forest.LocalStorageRoots
            .Concat(linkage.Roots.Where(r => !ReferenceEquals(r, linkage.Returning) && !linkage.Formals.Any(f => ReferenceEquals(f.Item, r))));
        foreach (var seed in _oo.ActivationPointerSeeds(b, self, unit.Data, seeded))
            yield return b.Commented(b.Do(b.Store(seed.At(b), seed.Fresh)),
                "per-activation data-pointer storage (ISO §2023:14.6.2.3.2 action 5; §2023:8.6.4; §2023:8.6.5)");
        if (unit.Data.Forest.LocalStorageRoots.Count == 0) yield break;
        var fields = new DataEmitter(ctx);
        foreach (var root in unit.Data.Forest.LocalStorageRoots)
        {
            if (linkage.SuppressedRootFields.Contains(root.ClrName)) continue;
            if (root.IsAliasView) continue;   // Tier-A view — no field
            if (fields.MethodRedefinesBackingDeclNode(root) is var (backing, image))   // Tier-B canonical → the ONE string backing
                yield return b.Commented(b.Do(b.Store(tree.Places.MemberPlace(backing, Text), image)),
                    $"LOCAL-STORAGE {root.CobolName} (Tier-B backing) — initial state each activation (§2023:13.6.4 GR1 / §2023:14.6.2.3.2)");
            else if (root.Class is { Tier: RedefinesTier.StringCanonical })
                continue;   // a non-canonical Tier-B member — a window over the backing, no field
            else
            {
                var (type, init) = fields.RootDeclNode(root);
                yield return b.Commented(b.Do(b.Store(tree.Places.MemberPlace(root.ClrName, type), init)),
                    $"LOCAL-STORAGE {root.CobolName ?? "FILLER"} — initial state each activation (§2023:13.6.4 GR1 / §2023:14.6.2.3.2)");
            }
            foreach (var idx in IndexDeclaration.Under(root))
                if (!linkage.SuppressedRootFields.Contains(idx.Cell))
                    yield return b.Commented(b.Do(b.Store(tree.Places.IndexCellPlace(idx.Cell), b.Constant(Long, 1L))), $"INDEX-NAME {idx.Name} (LOCAL-STORAGE table cell)");
        }
    }

    /// <summary>The adoption of one formal at activation entry.
    /// <para>A CARRIER-RESIDENT formal aliases the caller's storage per access (§2023:14.2.3 GR8): every reference to it reads and writes through its carrier
    /// (DataItem.ResidentCarrier). An ANY LENGTH formal (ISO §2023:13.18.2.4 GR1 — its length IS the caller's argument length) takes the FULL-STRING view (the width −1
    /// sentinel). A BY VALUE formal adopts the DETACHED value-copy cell instead (§2023:14.2.3 GR10 — the activated element's stores reach only the copy).</para>
    /// <para>⛔ AN AREA FORMAL IS LAID OVER ITS ARGUMENT'S STORAGE (§2023:14.2.3 GR8 — "the activated runtime element operates as if the formal parameter occupies the same
    /// storage area as the argument"): its carrier is its class's data-address pointer, set to the argument's own cell area, so nothing is copied and every store either element
    /// makes is the other's. Only an argument with no cell area — BY CONTENT (GR9's record allocated by the activating element), a BY VALUE formal (GR10's), or storage that is
    /// not a cell — gets a fresh area FILLED from the argument's carrier; a BY REFERENCE one is stored back at return, and its fresh area records the receiving references made
    /// through it (<c>ManagedPointer.Watch</c>), which a view over storage a store can grow takes back at return. A formal whose area no cell carries (DataBinder.CellCanCarry) is
    /// the one shape whose carrier field takes the copy itself.</para></summary>
    private IEnumerable<EmitStmt> Adoption(EmitBuilder b, TreeEmission tree, CodeWriter w, CallEmitter call, ModuleType self, BoundUnit unit, LinkageFormal f, Place? place,
        CallCrossing crossing, DataEmitter seeds, Dictionary<LinkageFormal, Local> copyLocals)
    {
        var position = b.Constant(Int, f.Position);
        var carrierType = FormalCarrierTreeType(f, crossing);
        if (f.CarrierResident)
        {
            yield return b.Do(b.Store(CarrierField(b, self, f, carrierType), FormalAdopt(b, tree, f, crossing, CallEmitter.ElementaryFormalWindow(f.Item), seeds)));
            if (f.KeepsArgumentArea)
                yield return b.Do(b.Store(b.FieldAt(b.Load(b.ThisAt(self)), new FieldRef(self, f.ArgumentAreaField, RuntimeRefs.Types.CellPointer, false)),
                    b.Call(RuntimeRefs.CobolArgAdapt.ArgumentArea, null, Args(b), position)));
            yield break;
        }
        var adopt = FormalAdopt(b, tree, f, crossing, Math.Max(1, CallEmitter.BoundaryImageWidth(f.Item)), seeds);
        EmitExpr guard = b.Call(RuntimeRefs.CobolArgAdapt.Present, null, Args(b), position);
        EmitExpr copyCarrier;
        var filled = ImmutableArray.CreateBuilder<EmitStmt>();
        FieldPlace? area = null;
        if (f.IsArea)
        {
            area = ProgramClassEmitter.AreaCarrier(b, unit.Data, self, f);
            var (shape, fresh) = seeds.AreaFormalShape(b, f.Item);
            yield return b.Do(b.Store(area, b.Convert(b.Call(RuntimeRefs.CobolArgAdapt.Area_CobolArgArray_Int32_Int32_Boolean_GroupAtomArray_Func_StorageCell, null,
                Args(b), position, b.Constant(Int, f.Item.Class!.Width), b.Constant(Flag, f.ByValue), shape, fresh), RuntimeRefs.Types.ManagedPointer, ConversionKind.Reference, isImplicit: true)));
            var local = b.NewLocal($"__lc{f.Position}", new GenericInstance(RuntimeRefs.Types.ManagedPointer_1, [carrierType]));
            copyLocals[f] = local;
            yield return b.LocalDecl(local, b.Constant(local.Type, null));
            guard = b.Logical(LogicalOp.AndAlso, guard, b.Unary(UnaryOp.Not, b.Call(RuntimeRefs.CobolArgAdapt.Aliased, null, Args(b), position, b.Load(area))));
            filled.Add(b.Do(b.Store(b.LocalAt(local), adopt)));
            copyCarrier = b.Load(b.LocalAt(local));
        }
        else
        {
            yield return b.Do(b.Store(CarrierField(b, self, f, carrierType), adopt));
            copyCarrier = b.Load(CarrierField(b, self, f, carrierType));
        }
        var value = b.Call(RuntimeRefs.ManagedPointer_1.get_Value.On(carrierType), copyCarrier);
        filled.Add(place is null ? InterProgramDoors.TextStatement(w, b, LoudStmt($"LINKAGE formal '{f.Item.CobolName}' is not resolvable to storage"))
            : crossing is CallCrossing.VarGroup ? InterProgramDoors.TextStatement(w, b, PlaceRenderer.WriteVarGroupImage(place, EmitHole.Text(value), "LINKAGE formal copy-in of", formalStorage: true))
            : crossing is CallCrossing.Text ? call.BoundaryCopy(place, value)
            // Native AND Managed write the storage's own value — for a managed slot that is the reference itself, never an image of it.
            : InterProgramDoors.WriteOne(w, tree, place, value));
        if (area is not null && !f.ByValue && place is not null)
            filled.Add(b.Do(b.Call(RuntimeRefs.ManagedPointer_1.Watch.On(carrierType), copyCarrier, b.Load(area))));
        yield return b.If(guard, b.Block(filled.ToImmutable()));
    }

    /// <summary>⛔ THE ONE CLASSIFIER OF A PROGRAM FORMAL'S CROSSING (<see cref="CallCrossing"/>), which types its carrier (<see cref="FormalCarrierTreeType"/>): a CARRIER-RESIDENT
    /// formal has no place (its storage IS the carrier's Value), so it is classified from its own item; a non-resident one from its place (<paramref name="place"/>), and one whose
    /// item resolves to NO place keeps the character arm, whose copy-in stages the existing loud — an unresolvable formal must not acquire a silently-typed cell.</summary>
    internal static CallCrossing CrossingOf(LinkageFormal f, PlaceTable places, out Place? place)
    {
        place = f.CarrierResident ? null : places.Of(f.Item);
        return f.CarrierResident ? ActivationCrossing.Of(f.Item)
            : place is null ? CallCrossing.Text
            : ActivationCrossing.Of(place);
    }

    /// <summary>The formal's carrier as the <c>ManagedPointer</c> whose null state is the formal's presence (ISO §2023:14.9.4.4 GR11: an omitted argument is the NULL carrier)
    /// and which a forward of a carrier-resident formal passes on (§2023:14.2.3 GR8): an AREA formal's class data-address pointer (<see cref="PlaceTree.PointerFieldPlace"/>), any
    /// other formal's <c>ManagedPointer&lt;T&gt;</c> field as its base (<see cref="PlaceTree.FormalCarrierPlace"/>), each the program's own member or a contained program's GLOBAL
    /// bridge over the container's (§2023:13.18.27.4 GR2).</summary>
    internal static EmitExpr CarrierPointer(EmitBuilder b, TreeEmission tree, LinkageFormal f, CallCrossing crossing) =>
        f.IsArea ? b.Load(tree.Places.PointerFieldPlace(f.CarrierField))
        : b.Convert(b.Load(tree.Places.FormalCarrierPlace(f.CarrierField, new GenericInstance(RuntimeRefs.Types.ManagedPointer_1, [FormalCarrierTreeType(f, crossing)]))),
            RuntimeRefs.Types.ManagedPointer, ConversionKind.Reference);

    /// <summary>⛔ THE PROGRAM ARM OF THE PRESENCE FACT (§2023:8.8.4.8.4 GR1; <see cref="OmittedProbe.Carrier"/>): true when the argument of the formal whose carrier is
    /// <paramref name="probe"/>'s was omitted, its carrier's null state. §2023:8.8.4.8.3 SR1 confines the condition to a formal of the element it is written in, so the formal is
    /// one of <paramref name="element"/>'s (a contained program's forward reaches a container formal it sees as a GLOBAL name, GR1c); any other is a binder defect, refused here.</summary>
    internal static EmitExpr CarrierOmitted(EmitBuilder b, TreeEmission tree, ElementEmissionScope element, OmittedProbe.Carrier probe)
    {
        var formal = element.Formals.FirstOrDefault(f => f.CarrierField == probe.CarrierField)
            ?? throw new InvalidOperationException($"the presence of the carrier {probe.CarrierField}, which is no formal of the element (§2023:8.8.4.8.3 SR1)");
        return b.Call(RuntimeRefs.ManagedPointer.IsNull.Getter!, CarrierPointer(b, tree, formal, element.FormalCrossings[formal]));
    }

    /// <summary>The formal's carrier field, the instance's <c>ManagedPointer&lt;T&gt;</c> the program class declares for it.</summary>
    private static FieldPlace CarrierField(EmitBuilder b, ModuleType self, LinkageFormal f, EmitType carrierType) =>
        b.FieldAt(b.Load(b.ThisAt(self)), new FieldRef(self, f.CarrierField, new GenericInstance(RuntimeRefs.Types.ManagedPointer_1, [carrierType]), false));

    /// <summary>⛔ THE RETURNING DELIVERY (ISO §2023:14.6.5 — "The result of the execution of a program, function, or
    /// method that specifies a RETURNING phrase in its procedure division header, is the content of the data
    /// item referenced by that RETURNING phrase"), with the SENDING item's description beside its content
    /// — the receiver's arrives on <c>__ret</c> itself (<c>CobolArg</c>):
    /// <list type="bullet">
    /// <item>a strongly-typed group with an object-reference or pointer leaf — its AREA, the characters and references of its cell;</item>
    /// <item>a variable-length group — its §2023:8.5.1.12 carrier plus its layout (§2023:14.8.3.2's compatibility
    /// sentence admits a FIXED-length receiver, which the runtime meets at the corresponding spans);</item>
    /// <item>a fixed-length group with a table — its image plus its layout (the same sentence, other way
    /// round);</item>
    /// <item>a fixed-point numeric item — its content plus its <c>NumProfile</c>: §2023:14.8.3.3 gives a conforming
    /// receiver the same PICTURE and USAGE, so the delivery is a content transfer under that one description,
    /// never a re-parse of the text as a number;</item>
    /// <item>anything else — its content alone.</item>
    /// </list></summary>
    private static EmitExpr ReturningDelivery(EmitBuilder b, TreeEmission tree, CallEmitter call, Place ret)
    {
        if (ret.DescribedItem is { } leafGroup && ActivationCrossing.LeafCarried(leafGroup) && call.AreaNode(ret) is { } area)
            return b.Call(RuntimeRefs.CobolArgAdapt.StoreReturnArea, null, Ret(b), area, b.Constant(Int, leafGroup.ByteWidth), b.Constant(Int, CellComponents.PerOccurrence(leafGroup)));
        var atoms = call.BoundaryAtomsNode(ret);
        if (ActivationCrossing.Of(ret) is CallCrossing.VarGroup)
            return b.Call(RuntimeRefs.CobolArgAdapt.StoreReturn_Nullable_CobolArg_CobolVarGroup_GroupAtomArray, null, Ret(b),
                InterProgramDoors.Text(b, PlaceRenderer.VarGroupBoundaryImage(ret, "RETURNING item"), RuntimeRefs.Types.CobolVarGroup),
                atoms ?? throw new InvalidOperationException($"variable-length RETURNING item '{ret.Item.CobolName}' has no §2023:8.5.1.12 atoms"));
        var profile = ret.DescribedItem is { Pic: { Category: PicCategory.Numeric, IsFloat: false, Usage: not Usage.Index } } item ? tree.Places.ProfileValue(item) : null;
        if (CallEmitter.CallPlaceIsString(ret))
            return atoms is not null
                ? b.Call(RuntimeRefs.CobolArgAdapt.StoreReturnGroup, null, Ret(b), call.BoundaryImage(ret), atoms)
                : StoreReturn(b, call.BoundaryImage(ret), profile);
        var value = InterProgramDoors.Read(tree, ret);
        // an object reference of an interface type crosses as the universal object reference, the type StoreReturn<T> constrains T to
        if (ret.DescribedItem?.Pic?.ObjectRef is { IsClrInterface: true }) value = b.Convert(value, RuntimeRefs.Types.CobolObject, ConversionKind.Reference);
        return StoreReturn(b, value, profile);
    }

    /// <summary>The <c>CobolArgAdapt.StoreReturn</c> overload a value of its type binds to, with the conversion C# applies to the argument stated: a fixed-point numeric with its
    /// profile delivers as <c>Int128</c> (an unsigned 16-byte carrier as <c>UInt128</c>) or as its image, every other value as itself.</summary>
    private static EmitExpr StoreReturn(EmitBuilder b, EmitExpr value, EmitExpr? profile)
    {
        string Refused() => $"a RETURNING item delivered as {value.Type}{(profile is null ? "" : " with its profile")} binds no CobolArgAdapt.StoreReturn overload";
        if (profile is not null)
            return value.Type switch
            {
                PrimitiveType { Kind: Primitive.String } => b.Call(RuntimeRefs.CobolArgAdapt.StoreReturn_Nullable_CobolArg_String_NumProfile, null, Ret(b), value, profile),
                PrimitiveType { Kind: Primitive.UInt128 } => b.Call(RuntimeRefs.CobolArgAdapt.StoreReturn_Nullable_CobolArg_UInt128_NumProfile, null, Ret(b), value, profile),
                // a ulong converts to Int128 and to UInt128 alike: the C# call is ambiguous (CS0121)
                PrimitiveType { Kind: Primitive.UInt64 } => throw new NotSupportedException(Refused()),
                _ when NumValue.Widened(b, value) is { } wide => b.Call(RuntimeRefs.CobolArgAdapt.StoreReturn_Nullable_CobolArg_Int128_NumProfile, null, Ret(b), wide, profile),
                _ => throw new NotSupportedException(Refused()),
            };
        return value.Type switch
        {
            PrimitiveType { Kind: Primitive.String } => b.Call(RuntimeRefs.CobolArgAdapt.StoreReturn_Nullable_CobolArg_String, null, Ret(b), value),
            PrimitiveType { Kind: Primitive.Int64 } => b.Call(RuntimeRefs.CobolArgAdapt.StoreReturn_Nullable_CobolArg_Int64, null, Ret(b), value),
            PrimitiveType { Kind: Primitive.Int32 } => b.Call(RuntimeRefs.CobolArgAdapt.StoreReturn_Nullable_CobolArg_Int64, null, Ret(b), b.Convert(value, Long, ConversionKind.NumericWiden)),
            PrimitiveType { Kind: Primitive.UInt64 } => b.Call(RuntimeRefs.CobolArgAdapt.StoreReturn_Nullable_CobolArg_UInt64, null, Ret(b), value),
            PrimitiveType { Kind: Primitive.Int128 } => b.Call(RuntimeRefs.CobolArgAdapt.StoreReturn_Nullable_CobolArg_Int128, null, Ret(b), value),
            PrimitiveType { Kind: Primitive.UInt128 } => b.Call(RuntimeRefs.CobolArgAdapt.StoreReturn_Nullable_CobolArg_UInt128, null, Ret(b), value),
            PrimitiveType { Kind: Primitive.Double } => b.Call(RuntimeRefs.CobolArgAdapt.StoreReturn_Nullable_CobolArg_Double, null, Ret(b), value),
            PrimitiveType { Kind: Primitive.Single } => b.Call(RuntimeRefs.CobolArgAdapt.StoreReturn_Nullable_CobolArg_Double, null, Ret(b), b.Convert(value, new PrimitiveType(Primitive.Double), ConversionKind.NumericWiden)),
            PrimitiveType => throw new NotSupportedException(Refused()),
            _ when value.Type.Equals(RuntimeRefs.Types.ManagedPointer) => b.Call(RuntimeRefs.CobolArgAdapt.StoreReturn_Nullable_CobolArg_ManagedPointer, null, Ret(b), value),
            _ when value.Type.Equals(RuntimeRefs.Types.ProgramPointer) => b.Call(RuntimeRefs.CobolArgAdapt.StoreReturn_Nullable_CobolArg_ProgramPointer, null, Ret(b), value),
            _ when value.Type.Equals(RuntimeRefs.Types.FunctionPointer) => b.Call(RuntimeRefs.CobolArgAdapt.StoreReturn_Nullable_CobolArg_FunctionPointer, null, Ret(b), value),
            _ when value.Type.Equals(RuntimeRefs.Types.MessageTag) => b.Call(RuntimeRefs.CobolArgAdapt.StoreReturn_Nullable_CobolArg_MessageTag, null, Ret(b), value),
            // an object reference: StoreReturn<T> where T : CobolObject, T the reference's own class
            _ => b.Call(new MethodInstance(RuntimeRefs.CobolArgAdapt.StoreReturn_Nullable_CobolArg_T, [value.Type]), null, Ret(b), value),
        };
    }

    /// <summary>A variable-length group formal's §2023:8.5.1.12 atoms, the module field its adapter reads.</summary>
    private EmitExpr FormalAtoms(EmitBuilder b, DataItem formal) =>
        _atoms.RefNode(b, VariableLengthCompatibility.GroupAtoms(formal)
            ?? throw new InvalidOperationException($"variable-length formal '{formal.CobolName}' has no §2023:8.5.1.12 atoms"));
}
