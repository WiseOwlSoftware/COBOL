// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Lowering.DataDivision;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Verbs;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering;

using static WiseOwl.Cobol.Lowering.Emit.EmitText;
/// <summary>
/// ⛔ THE ACTIVATED HALF OF THE §2023:14.2.3 ARGUMENT BOUNDARY (kb/Work PB6286; DESIGN-architecture-review §8.3, its ProgramEmitter row): how a
/// program's formals are carried, adopted from the arguments and copied back, and how its RETURNING item is delivered: the
/// program class's opaque <c>Call</c> body and the per-crossing adoption and carrier dispatches it and the class's formal
/// fields share. Its activating twin is <see cref="CallEmitter"/>; both classify a crossing
/// through <see cref="ActivationCrossing"/>, so a new <see cref="CallCrossing"/> arm is one arm in each half. One per run unit,
/// beside <see cref="ProgramClassEmitter"/>, which calls it.
/// </summary>
internal sealed class ActivatedFormalEmitter
{
    private readonly GroupAtomTable _atoms;
    private readonly CallUnitState _callState;
    private readonly OoEmitter _oo;

    /// <param name="atoms">The module's one §2023:8.5.1.12 atom table.</param>
    /// <param name="callState">The run unit's CALL state (the current unit's RETURNING place).</param>
    /// <param name="oo">The OO emitter, whose activation pointer seeds a cached-singleton program re-seeds at each entry.</param>
    internal ActivatedFormalEmitter(GroupAtomTable atoms, CallUnitState callState, OoEmitter oo)
    {
        _atoms = atoms;
        _callState = callState;
        _oo = oo;
    }

    /// <summary>⛔ THE ONE PLACE A CHARACTER-CARRIED LINKAGE FORMAL'S LENGTH REGIME IS DECIDED — and the
    /// standard describes THREE of them, where this dispatch used to have two (kb/Work PB165).
    /// <list type="bullet">
    ///   <item><b>ANY LENGTH</b> (ISO §2023:13.18.2.4 GR1) — the formal's length IS the argument's, fixed for the
    ///     activation: the full-string view, width sentinel −1.</item>
    ///   <item><b>DYNAMIC LENGTH</b> (ISO §2023:13.18.19.4 GR1/GR2) — the length VARIES during execution, minimum
    ///     zero, maximum the LIMIT phrase: the full-string view whose store carries §2023:8.5.1.10.4's replace-and-
    ///     truncate rule. This arm was MISSING, and §2023:13.18.19.3 SR1 makes its absence maximally destructive —
    ///     the PICTURE of a dynamic-length item is exactly ONE symbol, so the fixed arm below delivered a
    ///     ONE-CHARACTER formal for every such crossing (measured: a 7-character argument arrived as
    ///     <c>LEN=1</c>, and the callee's store spliced one character into the caller's seven).</item>
    ///   <item><b>fixed</b> — the declared width window (§2023:14.2.3 GR8: the callee touches only its formal's
    ///     character positions).</item>
    /// </list>
    /// The BY VALUE leg is the detached value copy (§2023:14.2.3 GR10). A BY VALUE dynamic-length formal cannot
    /// arise — §2023:14.2.2 SR2 admits only class numeric, message-tag, object or pointer BY VALUE — so the dynamic
    /// arm is stated first without a mode test rather than duplicated under both.</summary>
    private string FormalTextCarrier(LinkageFormal f, int fixedWidth, DataEmitter seeds) =>
        f.Item.IsDynamicLength
            ? RuntimeApi.ArgAdaptDynText("__args", f.Position, $"{f.Item.DynMaxSize}")
        : f.ByValue
            // GR10's record is of the FORMAL's description (kb/Work PB873), so its profile rides along — the
            // profile field RecordStructEmitter declares for every elementary numeric item.
            ? f.Item.IsElementary && f.Item.Pic is { Category: PicCategory.Numeric } fp && fp.Usage is not Usage.Index
                ? RuntimeApi.ArgAdaptTextValue("__args", f.Position, $"{fixedWidth}", f.Item.ProfileName, $"{fp.Scale}",
                    null, UnboundFactory(f, fixedWidth, seeds))
                : RuntimeApi.ArgAdaptTextValue("__args", f.Position, $"{fixedWidth}", "null", "0", GroupFormalAtoms(f.Item),
                    UnboundFactory(f, fixedWidth, seeds))
            : RuntimeApi.ArgAdaptText("__args", f.Position, f.Item.IsAnyLength ? "-1" : $"{fixedWidth}",
                GroupFormalAtoms(f.Item), UnboundFactory(f, fixedWidth, seeds));

    /// <summary>The factory of a character-carried formal's UNBOUND value (kb/Work PB992, PB2671), which an unchecked
    /// reference to the formal reads when its argument is OMITTED (the documented §2023:14.9.4.4 GR12 leniency,
    /// docs/CONFORMANCE.md DOC-A.1-141): the same category-default value its declared carrier starts with at the
    /// main-program entry (<see cref="DataEmitter.UnboundFormalCarrier"/>), so an omitted formal and an unbound one
    /// read alike — spaces, boolean zeros, a numeric zero image — in every arm.</summary>
    private string UnboundFactory(LinkageFormal f, int width, DataEmitter seeds) =>
        $"static () => {seeds.UnboundFormalCarrier(f.Item, Math.Max(1, width))}";

    /// <summary>A fixed-length GROUP formal's §2023:8.5.1.12 atoms, the one fact a VARIABLE-LENGTH group argument
    /// needs to meet it (ISO §2023:14.8.2.2 / §2023:8.5.1.12.2; kb/Work PB965, PB2280) — its atoms literal when it has a table,
    /// <see cref="RuntimeApi.NoTableGroupAtoms"/> when it has none (its length is then the whole description),
    /// and null for a formal that is not a group, which no variable-length group is compatible with
    /// (§2023:8.5.1.12.1).</summary>
    private string? GroupFormalAtoms(DataItem formal) =>
        // A bit / national group crosses as its ELEMENTARY value (kb/Work PB1166 — CallEmitter.CallStringRead),
        // which has no §2023:8.5.1.12 image layout to meet.
        !ItemCategory.IsGroupItem(formal) || formal.IsAsIfElementary
            || VariableLengthCompatibility.GroupAtoms(formal) is not { } atoms ? null
        : VariableLengthCompatibility.HasTableOrVariable(atoms) ? _atoms.Ref(atoms)
        : RuntimeApi.NoTableGroupAtoms;

    /// <summary>⛔ THE ONE ADOPTION EXPRESSION for a formal's carrier at the activation boundary — one arm per
    /// <see cref="CallCrossing"/>, each with its BY REFERENCE (§2023:14.2.3 GR8 aliasing) and BY VALUE (GR10
    /// detached copy) form. The RESIDENT and the ROUND-TRIP loops call THIS rather than each spelling the
    /// dispatch out: they had two copies of it and both were missing the managed arm (kb/Work PB663), which is
    /// this repo's two-arm-dispatch shape with the arms one method apart.
    /// <paramref name="textWidth"/> is the character arm's window — the formal's PICTURE length for a resident
    /// formal, its whole record image for a round-tripped one.</summary>
    internal string FormalAdopt(LinkageFormal f, CallCrossing crossing, string carrier, int textWidth, DataEmitter seeds) =>
        crossing switch
        {
            CallCrossing.Native => f.ByValue
                ? RuntimeApi.ArgAdaptNumValue("__args", f.Position, f.Item.ProfileName, $"{f.Item.Pic!.Scale}", carrier)
                : RuntimeApi.ArgAdaptNum("__args", f.Position, f.Item.ProfileName, $"{f.Item.Pic!.Scale}", carrier),
            // The managed slot aliases (or, BY VALUE, copies) the caller's REFERENCE — §2023:14.2.3 GR10 makes that
            // copy "a SET statement" for a formal of class object or pointer, which is the reference copy
            // itself; §2023:14.8.2.3.2 forces both sides to the same category and class, so the carrier type is the
            // same T on both ends and the adoption needs no conversion machinery at all.
            CallCrossing.Managed => f.ByValue
                ? RuntimeApi.ArgAdaptSlotValue("__args", f.Position, carrier)
                : RuntimeApi.ArgAdaptSlot("__args", f.Position, carrier),
            // §2023:8.5.1.12's component carrier, adopted whole — there is no width window to apply, because the
            // receiving group's own FromVarImage is what re-fits both halves (kb/Work PB204). The formal's own
            // §2023:8.5.1.12 atoms ride along so a FIXED-length group argument can be met at the spans the pair
            // corresponds at (§2023:14.8.2.2; kb/Work PB965) and a variable-length one of another shape is rebuilt in the
            // formal's (kb/Work PB2280).
            CallCrossing.VarGroup => f.ByValue
                ? RuntimeApi.ArgAdaptVarGroupValue("__args", f.Position, FormalAtoms(f.Item))
                : RuntimeApi.ArgAdaptVarGroup("__args", f.Position, FormalAtoms(f.Item)),
            _ => FormalTextCarrier(f, textWidth, seeds),
        };

    /// <summary>The <c>T</c> of the formal's <c>ManagedPointer&lt;T&gt;</c> field, one per crossing form.
    /// Native AND Managed carry the formal's OWN cell type (kb/Work R12 + PB663): a wide or unsigned numeric
    /// formal used to get a <c>ManagedPointer&lt;long&gt;</c> cell its carrier-typed reads could not compile
    /// against, and a pointer/object-reference formal got a <c>ManagedPointer&lt;string&gt;</c> SPACE IMAGE
    /// that every reference to it was a Roslyn CS1503 against. A VARIABLE-LENGTH group formal takes the
    /// §2023:8.5.1.12 component carrier (kb/Work PB204): its storage has no fixed record window.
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
    /// stated as nodes. Native AND Managed are the item's element type (<see cref="StorageTypes.ElementTreeType"/>, the twin of <c>EmitElementType</c>), a variable-length group
    /// the component carrier, every other crossing the character image.</summary>
    internal static EmitType FormalCarrierTreeType(LinkageFormal f, CallCrossing crossing) => crossing switch
    {
        CallCrossing.Native or CallCrossing.Managed => f.Item.ElementTreeType(),
        CallCrossing.VarGroup => RuntimeRefs.Types.CobolVarGroup,
        _ => new PrimitiveType(Primitive.String),
    };

    /// <summary>The opaque-ABI <c>Call</c> method of the program class <paramref name="self"/> (<c>ICobolProgram.Call</c>; kb/Work PB6939: a member node): positional formal
    /// mapping (ISO §2023:14.2.3 GR2), the activation (<paramref name="activate"/>, <c>__Activate()</c>, between <c>__asCalled</c> set and cleared), boundary copy-out for image
    /// formals, and RETURNING delivery (GR7). The formals' adaptation, copy-out and delivery are their emitters' text, runs of statements inside the node; a program with no
    /// formal, no LOCAL-STORAGE and no RETURNING item has none. <paramref name="seeds"/> is the program class's one DataEmitter, which composes the formals' unbound values (kb/Work PB2671).</summary>
    internal MethodDecl EmitCallMethod(
        BoundUnit unit, List<(LinkageFormal Formal, Place? Place, CallCrossing Crossing, string Carrier)> formals,
        DataEmitter seeds, EmitContext ctx, CodeWriter w, ModuleType self, MethodRef activate)
    {
        var b = ctx.Tree!.Builder;
        using var shell = b.Family(EmitFamily.ProgramShell);
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        var asCalled = b.FieldAt(b.Load(b.ThisAt(self)), new FieldRef(self, "__asCalled", Flag, false));
        // the activation's adaptation of its storage and formals is the formals' text, a run of statements before the node that marks the activation as called
        var prefix = w.OpenStatements();
        // §2023:14.9.4.4 GR3e runs OUTSIDE this method: the external-conformance check is an activation-ATTEMPT
        // step that precedes GR3g's transfer of control, so the activation boundary calls
        // ICobolProgram.DescribeExternals() before Call() (kb/Work PB233). Keeping it here made every
        // EC-EXTERNAL raise indistinguishable from an exception escaping the callee's BODY, which is the
        // fact GR3i turns on — the ordering guarantee (before LOCAL-STORAGE re-initialization and formal
        // adoption) is strictly stronger now, not weaker.
        // LOCAL-STORAGE is AUTOMATIC data (ISO §2023:13.6.4 GR1): "placed in the initial state every time the
        // … program … is activated" (§2023:14.6.2.3.2) — for an INITIAL or RECURSIVE unit the fresh instance
        // per activation already IS that state, but a cached-singleton unit (neither attribute) re-enters
        // the SAME instance, so its LS roots re-initialize HERE, at every CALL activation entry, through
        // the SAME composed initializers the field declarations carry (the ONE ValueInitializer channel —
        // §2023:13.18.63 VALUE semantics; the OoEmitMethod LS-local pattern, program-class edition). An LS
        // table's INDEXED BY cell resets with its table. Emitted only when an LS section EXISTS.
        // ⛔ A CELL-BACKED root has no root field — a BASED item's storage is its implicit data-address pointer and an
        // ADDRESS-OF-taken record's is its StorageCell — so the field loop below skips it, and those channels are
        // re-seeded by the ONE per-activation seed the method arm uses (OoEmitter.ActivationPointerSeeds; kb/Work
        // PB1132): §2023:14.6.2.3.2 action 5 "The address of each based item is set to null", and the record's cell starts
        // at its initial image. The activation's non-formal LINKAGE roots join it: §2023:8.6.5 ends a linkage-section
        // based association "at the end of the execution of the runtime element", so the next activation starts
        // with none — NULL, the method arm's answer (a formal's storage is the activator's, adopted below, and the
        // RETURNING item keeps the last-used state every other program RETURNING item keeps).
        if (!unit.Initial && !unit.Recursive)
            foreach (var (member, _, fresh, _) in _oo.ActivationPointerSeeds(unit.Data, unit.Data.Forest.LocalStorageRoots
                         .Concat(unit.Data.Linkage.Roots.Where(r => !ReferenceEquals(r, unit.Data.Linkage.Returning)
                             && !unit.Data.Linkage.Formals.Any(f => ReferenceEquals(f.Item, r))))))
                w.Line($"{member} = {fresh};   // per-activation data-pointer storage (ISO §2023:14.6.2.3.2 action 5; §2023:8.6.4; §2023:8.6.5)");
        if (!unit.Initial && !unit.Recursive && unit.Data.Forest.LocalStorageRoots.Count > 0)
        {
            var fields = new DataEmitter(ctx);
            foreach (var root in unit.Data.Forest.LocalStorageRoots)
            {
                if (unit.Data.Linkage.SuppressedRootFields.Contains(root.ClrName)) continue;
                if (root.IsAliasView) continue;   // Tier-A view — no field
                if (fields.MethodRedefinesBackingDecl(root) is { } bkl)   // Tier-B canonical → the ONE string backing
                    w.Line($"{bkl.Name} = {bkl.Init};   // LOCAL-STORAGE {root.CobolName} (Tier-B backing) — initial state each activation (§2023:13.6.4 GR1 / §2023:14.6.2.3.2)");
                else if (root.Class is { Tier: RedefinesTier.StringCanonical })
                    continue;   // a non-canonical Tier-B member — a window over the backing, no field
                else
                    w.Line($"{root.ClrName} = {fields.RootDecl(root).Init};   // LOCAL-STORAGE {root.CobolName ?? "FILLER"} — initial state each activation (§2023:13.6.4 GR1 / §2023:14.6.2.3.2)");
                foreach (var idx in IndexDeclaration.Under(root))
                    if (!unit.Data.Linkage.SuppressedRootFields.Contains(idx.Cell))
                        w.Line($"{idx.Cell} = 1;   // INDEX-NAME {idx.Name} (LOCAL-STORAGE table cell)");
            }
        }
        foreach (var (f, place, crossing, carrier) in formals)
        {
            if (f.CarrierResident)
            {
                // Per-access aliasing of the caller's storage (§2023:14.2.3 GR8): every reference to the formal
                // reads/writes through this carrier (every access path to it starts at the carrier,
                // DataItem.ResidentCarrier). An ANY LENGTH formal (ISO §2023:13.18.2.4 GR1 — its length IS the caller's argument length) takes the FULL-STRING
                // view (the width -1 sentinel), never a Pic.Length=1 window that would truncate the caller.
                // A BY VALUE formal adopts the DETACHED value-copy cell instead (§2023:14.2.3 GR10 — the
                // activated element's stores reach only the copy, never the caller; §2023:14.2.2 SR2 restricts
                // the carried shape to class numeric, object or pointer, so the text leg has no BY VALUE
                // arm while the managed one does).
                w.Line($"{f.CarrierField} = {FormalAdopt(f, crossing, carrier, CallEmitter.ElementaryFormalWindow(f.Item), seeds)};");
                if (f.KeepsArgumentArea)
                    w.Line($"{f.ArgumentAreaField} = {RuntimeApi.ArgAdaptArgumentArea("__args", f.Position)};");
                continue;
            }
            // ⛔ AN AREA FORMAL IS LAID OVER ITS ARGUMENT'S STORAGE (kb/Work PB2087; §2023:14.2.3 GR8 — "the activated
            // runtime element operates as if the formal parameter occupies the same storage area as the
            // argument"): its carrier is its class's data-address pointer, set to the argument's own cell area,
            // so nothing is copied and every store either element makes is the other's. Only an argument with no
            // cell area — BY CONTENT (GR9's record allocated by the activating element), a BY VALUE formal
            // (GR10's), or storage that is not a cell — gets a fresh area FILLED from the argument's carrier
            // below; a BY REFERENCE one is stored back at return. A variable-length group formal is an area formal
            // like any other (kb/Work PB2094): it states its atoms and its seeded fresh cell, and is laid over an
            // argument of the same storage. A formal whose area no cell carries (DataBinder.CellCanCarry) is the one
            // shape whose carrier field takes the copy itself.
            string copyCarrier = f.CarrierField;
            string copyGuard = RuntimeApi.ArgAdaptPresent("__args", f.Position);
            string adopt = FormalAdopt(f, crossing, carrier, Math.Max(1, CallEmitter.BoundaryImageWidth(f.Item)), seeds);
            if (f.IsArea)
            {
                copyCarrier = AreaCopyCarrier(f);
                var (shape, fresh) = seeds.AreaFormalShape(f.Item);
                w.Line($"{f.CarrierField} = {RuntimeApi.ArgAdaptArea("__args", f.Position, f.Item.Class!.Width, f.ByValue, shape, fresh)};");
                w.Line($"ManagedPointer<{carrier}>? {copyCarrier} = null;");
                copyGuard += $" && !{RuntimeApi.ArgAdaptAliased("__args", f.Position, f.CarrierField)}";
            }
            else
                w.Line($"{f.CarrierField} = {adopt};");
            using (w.Block($"if ({copyGuard})"))
            {
                if (f.IsArea) w.Line($"{copyCarrier} = {adopt};");
                if (place is null)
                    w.Line(LoudStmt($"LINKAGE formal '{f.Item.CobolName}' is not resolvable to storage"));
                else if (crossing is CallCrossing.VarGroup)
                    w.Line(PlaceRenderer.WriteVarGroupImage(place, $"{copyCarrier}.Value",
                        "LINKAGE formal copy-in of", formalStorage: true));
                else if (crossing is CallCrossing.Text)
                    w.Line(CallEmitter.BoundaryCopyWrite(place, $"{copyCarrier}.Value"));
                else
                    // Native AND Managed write the storage's own value — for a managed slot that is the
                    // reference itself (kb/Work PB663), never an image of it.
                    w.Line(PlaceRenderer.Write(place, $"{copyCarrier}.Value"));
                // The filled fresh area records the receiving references made through it from now on, which a view
                // over storage a store can grow takes back at return (ManagedPointer.Watch; kb/Work PB2690).
                if (f.IsArea && !f.ByValue && place is not null)
                    w.Line($"{copyCarrier}.{nameof(ManagedPointer<string>.Watch)}({f.CarrierField});");
            }
        }
        // An ANY LENGTH RETURNING item (§2023:13.18.2.3 SR3b) has no length of its own: §2023:13.18.2.4 GR1b makes it
        // "the length of the corresponding … returning item of the activating runtime element", which only the
        // activator's receiver (__ret) states. The item is seeded with that length before the first statement runs,
        // so FUNCTION LENGTH, a MOVE and the delivery below all see n (kb/Work PB1167).
        if (_callState.ReturningPlace is { DescribedItem: { IsAnyLength: true, Pic: { } anyPic } } anyRet)
            w.Line(PlaceRenderer.Write(anyRet, RuntimeApi.ArgAdaptReturningSeed("__ret", anyPic)));
        body.AddRange(prefix.CloseAsNodes(b));
        body.Add(b.Do(b.Store(asCalled, b.Constant(Flag, true))));
        // The activation's LOCAL-STORAGE cells end with it (ISO §2023:8.6.4 — "persists while that instance of the runtime
        // element is in active state"), for EVERY kind of unit: a fresh INITIAL / RECURSIVE instance and the cached
        // singleton alike. A pointer returned past this point names storage that is no longer a valid address
        // (§2023:8.6.5; §2023:13.18.5.4 GR4 — kb/Work PB1216). The same DataBindResult.LifetimeOfCell answer the cell's declaration
        // modifier reads, so a cell cannot be declared per-activation and never ended.
        var cells = unit.Data.CellFieldsOf(CellLifetime.Activation).ToList();
        string endCells = string.Concat(cells.Select(c => $" {c}.End({RuntimeApi.Access.StorageEndActivationEnded});"));
        // Store a COPIED formal back into the caller's storage at activation end (§2023:14.2.3 GR8/GR9; a BY CONTENT cell
        // absorbs it invisibly; a BY VALUE formal is SKIPPED — its stores must never reach the caller, §2023:14.2.3 GR10).
        // An area formal laid over its argument's own cell has no copy: its local carrier was never set, so its guard
        // is false (kb/Work PB2087).
        var copyOuts = formals.Where(x => !x.Formal.CarrierResident && x.Place is not null && !x.Formal.ByValue).ToList();
        if (copyOuts.Count == 0)
        {
            var ended = ImmutableArray.CreateBuilder<EmitStmt>();
            ended.Add(b.Do(b.Store(asCalled, b.Constant(Flag, false))));
            foreach (string cell in cells)
                ended.Add(b.Do(b.Call(RuntimeRefs.StorageCell.End, b.Load(b.FieldAt(b.Load(b.ThisAt(self)), new FieldRef(self, cell, RuntimeRefs.Types.StorageCell, false))),
                    b.Constant(RuntimeRefs.Types.StorageEnd, (int)StorageEnd.ActivationEnded))));
            body.Add(b.Try(b.Block(b.Do(b.Call(activate, b.Load(b.ThisAt(self))))), [], b.Block(ended.ToImmutable())));
        }
        else
        {
            var tail = w.OpenStatements();
            // ⛔ THE ACTIVATION ENDS TWO WAYS THAT OWE THE COPY-OUT (kb/Work PB1177): it returns, or a USE procedure
            // that did not complete normally terminated the format 1 SORT whose range activated it (§2023:14.9.40.4 GR17;
            // GR10/GR13 put this activation in that range), and the SORT's signal unwinds it to the statement's
            // landing. The activator resumes after that SORT, so the stores this element made through a copied
            // BY REFERENCE formal must reach it either way — "the same storage area as the argument" (§2023:14.2.3 GR8).
            // A condition that terminates the run unit owes nothing, so it is not noted.
            w.Line("bool __ended = false;   // returned, or ended with a terminated SORT's range (§2023:14.9.40.4 GR17)");
            w.Line("try { __Activate(); __ended = true; }");
            w.Line($"catch ({RuntimeApi.SortTerminationSignalType}) when ({RuntimeApi.SortTerminationEndsActivation("__ended")}) {{ throw; }}   // the filter declines (never runs): the signal goes on");
            using (w.Block("finally"))
            {
                w.Line($"__asCalled = false;{endCells}");
                using (w.Block("if (__ended)"))
                    foreach (var (f, place, crossing, _) in copyOuts)
                    {
                        string copyCarrier = f.IsArea ? AreaCopyCarrier(f) : f.CarrierField;
                        string copyGuard = f.IsArea ? $"{copyCarrier} is not null" : RuntimeApi.ArgAdaptPresent("__args", f.Position);
                        using (w.Block($"if ({copyGuard})"))
                            w.Line(crossing switch
                            {
                                CallCrossing.VarGroup =>
                                    $"{copyCarrier}.Value = {PlaceRenderer.VarGroupBoundaryImage(place!, "LINKAGE formal copy-out of")};",
                                CallCrossing.Text => $"{copyCarrier}.Value = {CallEmitter.CallStringRead(place!)};",
                                _ => $"{copyCarrier}.Value = {PlaceRenderer.Read(place!)};",
                            });
                    }
            }
            body.Add(tail.Close());
        }
        var delivery = w.OpenStatements();
        if (_callState.ReturningPlace is { } ret)
            w.Line($"{ReturningDelivery(ret)};");
        body.AddRange(delivery.CloseAsNodes(b));
        return b.Stamp(new MethodDecl("Call",
            [b.Stamp(new ParameterDecl("__args", new ArrayType(RuntimeRefs.Types.CobolArg), Nullability.Oblivious, null)),
             b.Stamp(new ParameterDecl("__ret", new GenericInstance(RuntimeRefs.Types.Nullable_1, [RuntimeRefs.Types.CobolArg]), Nullability.Oblivious, null))],
            new PrimitiveType(Primitive.Void), Nullability.Oblivious, false, Visibility.Public, b.Block(body.ToImmutable()), []));
    }

    /// <summary>The local that holds an AREA formal's argument carrier for the one case its area is a copy (kb/Work
    /// PB2087) — read at entry to fill the area and, BY REFERENCE, written at return.</summary>
    private static readonly PrimitiveType Flag = new(Primitive.Boolean);

    private static string AreaCopyCarrier(LinkageFormal f) => $"__lc{f.Position}";

    /// <summary>⛔ THE RETURNING DELIVERY (ISO §2023:14.6.5 — "The result of the execution of a program, function, or
    /// method that specifies a RETURNING phrase in its procedure division header, is the content of the data
    /// item referenced by that RETURNING phrase"), with the SENDING item's description beside its content
    /// (kb/Work PB962/PB965) — the receiver's arrives on <c>__ret</c> itself (<c>CobolArg</c>):
    /// <list type="bullet">
    /// <item>a variable-length group — its §2023:8.5.1.12 carrier plus its layout (§2023:14.8.3.2's compatibility
    /// sentence admits a FIXED-length receiver, which the runtime meets at the corresponding spans);</item>
    /// <item>a fixed-length group with a table — its image plus its layout (the same sentence, other way
    /// round);</item>
    /// <item>a fixed-point numeric item — its content plus its <c>NumProfile</c>: §2023:14.8.3.3 gives a conforming
    /// receiver the same PICTURE and USAGE, so the delivery is a content transfer under that one description,
    /// never a re-parse of the text as a number (which aborted on spaces);</item>
    /// <item>anything else — its content alone.</item>
    /// </list></summary>
    private string ReturningDelivery(Place ret)
    {
        // A strongly-typed group with an object-reference or pointer leaf has no character image: its content is its
        // AREA — the characters and the references of its cell — delivered into the receiver's area (kb/Work PB1940;
        // PtrBindBasedAndAddressablesPass claims both onto cells).
        if (ret.DescribedItem is { } leafGroup && ActivationCrossing.LeafCarried(leafGroup)
            && CallEmitter.AreaOf(ret, _atoms) is { } area)
            return RuntimeApi.ArgAdaptStoreReturnArea("__ret", area, leafGroup.ByteWidth, CellComponents.PerOccurrence(leafGroup));
        string? atoms = CallEmitter.BoundaryAtoms(ret, _atoms);
        if (ActivationCrossing.Of(ret) is CallCrossing.VarGroup)
            return RuntimeApi.ArgAdaptStoreReturn("__ret", PlaceRenderer.VarGroupBoundaryImage(ret, "RETURNING item"), atoms!);
        string? profile = ret.DescribedItem is { Pic: { Category: PicCategory.Numeric, IsFloat: false, Usage: not Usage.Index } } item
            ? item.ProfileName : null;
        if (CallEmitter.CallPlaceIsString(ret))
            return atoms is not null
                ? RuntimeApi.ArgAdaptStoreReturnGroup("__ret", CallEmitter.CallStringRead(ret), atoms)
                : RuntimeApi.ArgAdaptStoreReturn("__ret", CallEmitter.CallStringRead(ret), profile);
        return RuntimeApi.ArgAdaptStoreReturn("__ret", PlaceRenderer.Read(ret), profile);
    }

    /// <summary>A variable-length group formal's §2023:8.5.1.12 atoms, emitted for its adapter (kb/Work PB965, PB2280).</summary>
    private string FormalAtoms(DataItem formal) =>
        _atoms.Ref(VariableLengthCompatibility.GroupAtoms(formal)
            ?? throw new InvalidOperationException($"variable-length formal '{formal.CobolName}' has no §2023:8.5.1.12 atoms"));
}
