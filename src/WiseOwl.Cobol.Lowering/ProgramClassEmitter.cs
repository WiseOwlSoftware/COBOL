// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Lowering.DataDivision;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Verbs;
using WiseOwl.Cobol.Lowering.Tree;
using System.Collections.Immutable;

namespace WiseOwl.Cobol.Lowering;

/// <summary>
/// ⛔ ONE PROGRAM'S INSTANTIABLE CLASS (DESIGN-architecture-review §8.3, its ProgramEmitter row; design D3/D4): its
/// <see cref="ICobolProgram"/> surface (the bridges and formal carriers, Activate, EndStorage, CloseFiles, the nonfatal
/// selector), its contained programs as nested classes, and the cross-program GLOBAL USE dispatch a contained program walks.
/// Each unit begins through the run-unit orchestrator (<see cref="ProgramEmitter.BeginUnit"/>) and reads the live
/// collaborator set (<see cref="ProgramEmitter.Current"/>), never a captured copy; the activated half of the argument
/// boundary is <see cref="ActivatedFormalEmitter"/>'s.
/// </summary>
internal sealed class ProgramClassEmitter
{
    private readonly ProgramEmitter _owner;
    private readonly DispatchState _dispatchState;
    private readonly EcState _ecState;
    private readonly OoEmitter _oo;
    private readonly ActivatedFormalEmitter _formals;

    internal ProgramClassEmitter(ProgramEmitter owner, DispatchState dispatchState, EcState ecState, OoEmitter oo, ActivatedFormalEmitter formals)
    {
        _owner = owner;
        _dispatchState = dispatchState;
        _ecState = ecState;
        _oo = oo;
        _formals = formals;
    }

    /// <summary>Emit one program's instantiable class (design D3 — a static class cannot recurse or hold the
    /// per-activation copies INITIAL/RECURSIVE need; the registry's cached singleton realizes last-used state,
    /// §2023:14.6.2.3.3), its <see cref="ICobolProgram"/> ABI surface, and its contained programs as nested classes.
    /// <para>⛔ THE CLASS IS A DECLARATION (kb/Work PB6902, plan r2 section 4.2 P2 step 3): its header, its interface and the fields that open its field table are nodes,
    /// its contained programs are its nested declarations, and each run of members whose emitters still write text stands in place among them as a class-body door
    /// (<see cref="UnconvertedMembers"/>), so the members keep the order they always had.</para></summary>
    internal TypeDecl EmitProgramClass(BoundUnit unit, CodeWriter w)
    {
        var data = unit.Data;
        // The program's facts are built once, here, as the root of its unit's emission context: a containing
        // program with USE … GLOBAL declaratives makes this unit's I-O hooks walk outward on a no-local-match (ISO §2023:14.9.49.4 GR4b),
        // through the containing program's class.
        var element = ElementEmissionScope.OfProgram(unit, unit.Places, outerGlobalUse: ChainHasGlobalUse(unit.Parent),
            outerClass: unit.Parent is { } parent ? QualifiedClassName(parent) : null);
        _owner.BeginUnit(w, data, unit.Places, unit.Parent, element, QualifiedClassName(unit), referenceBridges: ReferenceBridges(unit), cellBridges: CellBridges(unit),
            classRegisters: element.DebugActive ? unit.Bound.DebugSubRegisters : null);
        var places = _owner.Current.Places;

        // Per-formal carrier shape, resolved once: a carrier-resident formal aliases per access; an AREA formal (a
        // group / redefined / addressed one) is laid over its argument's cell, and its crossing names the carrier it
        // is FILLED from when the argument has no cell — a variable-length group formal's is its
        // §2023:8.5.1.12 component carrier.
        var formals = data.Linkage.Formals
            .Select(f =>
            {
                // A CARRIER-RESIDENT formal has no Place (its storage IS the carrier's Value), so it is classified from its
                // own DataItem; a non-resident formal whose item resolves to NO place keeps the character arm, whose copy-in
                // stages the existing loud — an unresolvable formal must not acquire a silently-typed cell.
                Place? place = f.CarrierResident ? null : places.Of(f.Item);
                var crossing = f.CarrierResident ? ActivationCrossing.Of(f.Item)
                    : place is null ? CallCrossing.Text
                    : ActivationCrossing.Of(place);
                return (Formal: f, Place: place, Crossing: crossing, Carrier: ActivatedFormalEmitter.FormalCarrierType(f, crossing));
            })
            .ToList();

        var b = _owner.Current.Ctx.Tree!.Builder;
        using var shell = b.Family(EmitFamily.ProgramShell);
        // The members in declaration order (kb/Work PB6902): ONE run of members holds the class body (ClassBody, the door), each member node written into it where it
        // stands (CodeWriter.Member) and each stretch an emitter still writes as text recorded in place between them, so the class is written in the order it always was
        // and a blank line before a member is that member's trivia.
        var program = (RuntimeType)RuntimeRefs.Types.ICobolProgram;
        ImmutableArray<EmitMember> members = ClassBody(w, () =>
        {
            FieldDecl Field(string name, EmitType type, bool isStatic = false, bool isReadOnly = false) =>
                b.Stamp(new FieldDecl(name, type, type is ModuleType ? Nullability.NotNull : Nullability.Oblivious, isStatic, isReadOnly, Visibility.Private, []));
            var flag = new PrimitiveType(Primitive.Boolean);
            var self = new ModuleType(QualifiedClassName(unit));
            // the containing program's instance (GLOBAL storage lives there, ISO §2023:13.18.27)
            if (unit.Parent is { } container)
            {
                var outer = new ModuleType(QualifiedClassName(container));
                w.Member(Field(RuntimeApi.OuterField, outer, isReadOnly: true));
                // its constructor, which stores the instance (the registrar's factory passes it)
                var instance = b.Stamp(new ParameterDecl("__o", outer, Nullability.NotNull, null));
                w.Member(b.Stamp(new ConstructorDecl([instance], Visibility.Public, b.Block(
                    b.Do(b.Store(b.FieldAt(b.Load(b.ThisAt(self)), new FieldRef(self, RuntimeApi.OuterField, outer, false)), b.Load(b.ParamAt(0, "__o", outer))))))));
            }
            // true during a CALL activation: EXIT PROGRAM is CONTINUE otherwise (ISO §2023:14.9.14.4 GR2)
            w.Member(Field("__asCalled", flag));
            // The guard's storage duration IS the connector's scope: §2023:14.6.2.3.2 action 3 puts internal connectors in no open mode only when data
            // enters the INITIAL state (for a non-INITIAL unit's static data that is cases 1 to 3), and §2023:14.6.2.3.3 keeps them LAST-USED otherwise. A RECURSIVE unit's
            // fresh per-activation instances therefore share ONE registration (static; __ResetStatics returns it to false on the initial-state cases), while an INITIAL
            // or canceled unit re-registers per fresh instance.
            if (data.Files.Declared.Count > 0) w.Member(Field("__filesRegistered", flag, isStatic: data.UnitStaticWs));
            // The report ENGINES are per-INSTANCE objects with their own per-INSTANCE guard (riding the sometimes static registration
            // guard would let a RECURSIVE unit's second activation skip the block and NRE on a null __RPT_n). One guard per scope.
            if (data.Reports.Declared.Count > 0) w.Member(Field("__reportsConstructed", flag));

            // The OBJECT-COMPUTER members — __COLLATE / __COLLATE_NAT / the __CLASSIFY field — from the ONE helper the OO
            // emitter shares (a CLASS-ID with either clause needs them on its emitted methods).
            foreach (var member in ObjectComputerEmit.Members(b, data, classificationField: true)) w.Member(member);

            foreach (var bridge in unit.Bridges) w.Member(bridge.Kind == CallBridgeKind.Presence ? GlobalPresence(unit, bridge, b) : GlobalBridge(unit, bridge, b));
            foreach (var member in _oo.ExternalBackings(b, data, self)) w.Member(member);

            // ONE DataEmitter per program class: it emits the data fields, and the same instance (its PhysicalModel memo
            // included) composes the formals' unbound seeds below and in the Call method. A second instance would build
            // the physical model again for every program (DeepNestingTests pins one model per program).
            var dataEmitter = new DataEmitter(_owner.Current.Ctx);
            dataEmitter.Emit();
            // BASED bridges + ADDRESS-OF cells — the ONE renderer the OO type-half shares. AFTER the
            // data fields: a RECURSIVE unit's cell is STATIC, and C# runs static field initializers in TEXTUAL order,
            // so a cell declared above the NumProfile fields its seed image reads encoded every numeric leaf through a
            // still-default profile — the type initializer threw (a RECURSIVE program's ADDRESS-OF-taken
            // `01 R. 05 N PIC 9.` would fail before its first statement; every group such a program
            // passes by reference gets one).
            foreach (var member in _oo.PointerBackings(b, data, self)) w.Member(member);

            foreach (var (f, _, crossing, carrier) in formals)
            {
                // An AREA formal's carrier IS its class's implicit data-address pointer, which PointerBackings
                // declared above with the class's deref bridge; only its presence member is its own.
                if (f.IsArea)
                {
                    if (f.Item.OmittedGuard is { } aog)
                        w.Member(FormalPresence(b, aog.PresenceName, b.Load(AreaCarrier(b, data, self, f))));
                    continue;
                }
                // The UNBOUND seed (ISO §2023:13.7.4 GR3 and GR5 — a linkage item referenced outside an activation that
                // supplied it; docs/CONFORMANCE.md DOC-A.1-116). Native AND Managed default through the item's OWN
                // PicInfo.DefaultInitializer (0L / 0UL / (Int128)0 / (UInt128)0 / ManagedPointer.Null /
                // ProgramPointer.Null / FunctionPointer.Null / null), so the cell type and the seed cannot drift
                // (kb/Work R12 — the managed seed IS §2023:13.18.63's initial state for its class). A character
                // carrier seeds the CATEGORY-DEFAULT value of its description with no VALUE applied
                // (DataEmitter.UnboundFormalCarrier — the carrier's shape of the one unbound value an AREA formal's
                // record-shaped cell takes too, DataEmitter.UnboundFormalRecord): spaces for a character item, the zero ENCODING for an image-stored numeric of any usage — a
                // space image read as binary or packed data is a nonzero, invalid value — and EMPTY for a
                // dynamic-length item (§2023:14.6.2.3.2 GRL2.7: "The length of each dynamic-length elementary item that is
                // specified without a VALUE clause is set to zero"). A variable-length carrier seeds EMPTY — a
                // space image of its collapsed width would be a wrong-shaped value, not a benign one.
                var value = ActivatedFormalEmitter.FormalCarrierTreeType(f, crossing);
                var cell = new GenericInstance(RuntimeRefs.Types.ManagedPointer_1, [value]);
                string carrierNote = $"LINKAGE formal #{f.Position + 1} — the caller-storage carrier (ISO §2023:13.7.1; design D1)";
                var seed = crossing switch
                {
                    CallCrossing.Native or CallCrossing.Managed => SeedNodes.DefaultOf(b, f.Item.Pic!, f.Item.Carrier),
                    CallCrossing.VarGroup => b.Load(b.FieldAt(null, RuntimeRefs.CobolVarGroup.Empty)),
                    _ => dataEmitter.UnboundFormalCarrierNode(f.Item, Math.Max(1, f.Item.ImageWidth)),
                };
                w.Member(b.Stamp(new FieldDecl(f.CarrierField, cell, Nullability.Oblivious, false, false, Visibility.Private, [],
                    b.Call(RuntimeRefs.ManagedPointer_1.Cell.On(value), null, seed))) with { Comments = [Note(b, carrierNote)] });
                // the argument's storage area this formal occupies, passed on by a forward (ISO §2023:14.2.3 GR8)
                if (f.KeepsArgumentArea)
                    w.Member(b.Stamp(new FieldDecl(f.ArgumentAreaField, RuntimeRefs.Types.CellPointer, Nullability.Nullable, false, false, Visibility.Private, [])));
                // The presence member every guarded reference to this formal reads: Uid-keyed, so
                // a contained program's GLOBAL bridge of it (BinderDriver) cannot collide with its own formals.
                if (f.Item.OmittedGuard is { } og)
                    w.Member(FormalPresence(b, og.PresenceName, b.Convert(b.Load(b.FieldAt(b.Load(b.ThisAt(self)), new FieldRef(self, f.CarrierField, cell, false))),
                        RuntimeRefs.Types.ManagedPointer, ConversionKind.Reference)));
            }

            // the opaque-ABI Call method, a blank line after the formals' members
            w.Member(_formals.EmitCallMethod(unit, formals, dataEmitter, _owner.Current.Ctx, w, self, ActivateBody(unit), _owner.Current.Call) with { BlankLinesBefore = 1 });
            // ⛔ THE MAIN-PROGRAM ENTRY BINDS NO FORMAL (ISO §2023:13.7.4 GR3 and GR5; docs/CONFORMANCE.md DOC-A.1-116):
            // an AREA formal no earlier Call laid over an argument still holds its class's never-set NULL
            // data-address pointer, so it takes the same category-default cell an omitted argument gives it
            // (DataEmitter.AreaFormalShape) — the value an elementary formal's carrier is declared with above — instead
            // of failing its first reference with
            // EC-DATA-PTR-NULL. A pointer an earlier Call set is kept: the formal still refers to what it bound.
            var unboundAreas = formals.Where(x => x.Formal.IsArea).Select(x => x.Formal).ToList();
            bool describes = OoEmitter.WantsExternalDescribes(data);
            var activate = ImmutableArray.CreateBuilder<EmitStmt>();
            foreach (var f in unboundAreas)
            {
                // CobolArgAdapt.Unbound over the formal's shape and fresh cell (DataEmitter.AreaFormalShape)
                var (shape, fresh) = dataEmitter.AreaFormalShape(b, f.Item);
                var carrier = AreaCarrier(b, data, self, f);
                activate.Add(b.Do(b.Store(carrier, b.Call(RuntimeRefs.CobolArgAdapt.Unbound, null, b.Load(carrier), b.Constant(new PrimitiveType(Primitive.Int32), f.Item.Class!.Width), shape, fresh))));
            }
            // §2023:14.8.4: the main-program activation registers its external descriptions too (the ACTIVATOR mask is zero there, store-only). A CALLed activation gets
            // it from the activation BOUNDARY, which calls DescribeExternals() before Call() (§2023:14.9.4.4 GR3e precedes GR3g).
            if (describes) activate.Add(b.Do(b.Call(new MethodRef(self, "DescribeExternals", [], VoidType, false, 0), b.Load(b.ThisAt(self)))));
            activate.Add(b.Do(b.Call(ActivateBody(unit), b.Load(b.ThisAt(self)))));
            w.Member(b.Stamp(new MethodDecl("Activate", [], VoidType, Nullability.Oblivious, false, Visibility.Private, b.Block(activate.ToImmutable()), [], program)));
            if (describes)
                w.Member(_oo.ExternalDescribes(b, data, unit.RegistryKey, classHalf: false));
            // The INSTANCE-owned ADDRESS-OF cells (WORKING-STORAGE of a non-recursive program) end when the instance is
            // discarded — an INITIAL program's activation exit, any other program's CANCEL (ISO §2023:8.6.4; ICobolProgram.
            // EndStorage). Emitted only when the unit owns such a cell (zero scaffolding). §2023:8.6.4 / §2023:8.6.5: the instance's storage ends, and
            // pointers into it are invalid (§2023:13.18.5.4 GR4). Each cell is an instance field (CellLifetime.Instance, OoEmitter.PointerBackings).
            var instanceCells = data.CellFieldsOf(CellLifetime.Instance).ToList();
            if (instanceCells.Count > 0 || _owner.Current.Transactions.NeedsEndStorage)
            {
                var storageEnd = RuntimeRefs.Types.StorageEnd;
                var why = b.Load(b.ParamAt(0, "__why", storageEnd));
                var end = ImmutableArray.CreateBuilder<EmitStmt>();
                foreach (string cell in instanceCells)
                    end.Add(b.Do(b.Call(RuntimeRefs.StorageCell.End, b.Load(b.FieldAt(b.Load(b.ThisAt(self)), new FieldRef(self, cell, RuntimeRefs.Types.StorageCell, false))), why)));
                // a canceled or returned-INITIAL element's APPLY COMMIT clause is retired
                if (_owner.Current.Transactions.EmitRetire() is { } retire) end.Add(retire);
                w.Member(b.Stamp(new MethodDecl("EndStorage", [b.Stamp(new ParameterDecl("__why", storageEnd, Nullability.Oblivious, null))], VoidType, Nullability.Oblivious,
                    false, Visibility.Public, b.Block(end.ToImmutable()), [])));
            }
            foreach (var member in _owner.Current.Transactions.EmitMembers()) w.Member(member);
            foreach (var member in _owner.Current.Communication.EmitMembers()) w.Member(member);
            // The implicit CLOSE of a CANCEL (§2023:14.9.5.4 GR9; §1985:X.5.3.4 GR10), which an INITIAL program's return
            // also executes (§2023:14.9.18.4 GR2; §1985:X.5.4.4 GR3). It is THE ONE CLOSE an explicit CLOSE is, reached
            // through OpenCloseEmitter.EmitImplicitClose, so it stores the I-O status as every CLOSE does.
            var closes = ImmutableArray.CreateBuilder<EmitStmt>();
            foreach (var file in data.Files.Declared)
                // CANCEL closes INTERNAL connectors only (§2023:14.9.5.4 GR9); an EXTERNAL connector persists
                // (GR8 / §2023:13.18.22.4 GR4a). An SD is not a file connector at all — it never registers
                // (the same skip every registration/IO loop takes), so closing it would Require() a
                // name the registry cannot hold. Each CLOSE is the sequential I-O emitter's statement node.
                if (!file.IsExternal && !file.IsSortMerge)
                    closes.Add(_owner.Current.SeqIo.OpenClose.EmitImplicitClose(file));
            w.Member(b.Stamp(new MethodDecl("CloseFiles", [], VoidType, Nullability.Oblivious, false, Visibility.Public, b.Block(closes.ToImmutable()), [])));
            // §2023:14.6.13.1.4 #3 for a condition raised at a RUNTIME site: the ABI face of this unit's Format-3
            // selection, so the raise site — which has no statement-level node to hang a dispatch on — reaches
            // the declaratives of the ACTIVATION that is executing (kb/Work PB367b; the activation boundary in
            // ProgramTable installs it). A unit with no F3 machinery emits nothing and takes the interface
            // default's "no qualifying declarative", which is what keeps the zero-scaffolding invariant.
            if (_owner.Current.Ec.UnitHasDispatchFunnel)
            {
                var str = new PrimitiveType(Primitive.String);
                var select = _owner.Current.Ec.EcDispatchNode(b, self, b.Load(b.ParamAt(0, "__ec", str)), b.Constant(str, ""));
                w.Member(b.Stamp(new MethodDecl("NonfatalDispatch", [b.Stamp(new ParameterDecl("__ec", str, Nullability.Oblivious, null))], new PrimitiveType(Primitive.Int32),
                    Nullability.Oblivious, false, Visibility.Private, b.Block(b.Return(select)), [], (RuntimeType)RuntimeRefs.Types.INonfatalSelector)));
            }
            // A COBOL-85 element's intrinsic argument that breaks its function's argument rules terminates the run unit
            // (§1989:A.2.2 p3: the result is undefined; §1993:p.B-46 allows termination). The activation
            // boundary installs this for the activation; a later edition emits nothing and raises EC-ARGUMENT-FUNCTION.
            if (unit.IsCobol85Element)
            {
                w.Member(b.Stamp(new PropertyDecl("IsCobol85", flag, Nullability.Oblivious, false, Visibility.Private,
                    b.Block(b.Return(b.Constant(flag, true))), program)));
            }
            if (unit.Children.Count > 0 && ChainHasGlobalUse(unit))
            {
                w.Member(EmitRunGlobalUse(unit, b));
            }
            // The Format-2 half of §2023:14.9.49.4 GR4: per visible report, the selector its GENERATE
            // and TERMINATE statements hand the engine. Emitted BEFORE the dispatcher, which emits the statements.
            foreach (var selector in _owner.Current.ReportWriter.EmitBeforeReportingSelectors(unit)) w.Member(selector);

            // the dispatcher's declarations (kb/Work PB6906), a blank line before them; a program with no paragraph has nothing to dispatch: its activation is an empty method
            IReadOnlyList<EmitMember> dispatcher = unit.Bound.Paragraphs.Count > 0
                ? _owner.Current.Dispatch.EmitDispatcher(unit.Bound, w)
                : [b.Stamp(new MethodDecl("__Activate", [], VoidType, Nullability.Oblivious, false, Visibility.Public, b.Block(), []))];
            for (int i = 0; i < dispatcher.Count; i++) w.Member(i == 0 ? dispatcher[i] with { BlankLinesBefore = dispatcher[i].BlankLinesBefore + 1 } : dispatcher[i]);

            // the contained programs, each beginning its own unit, so after this class's members are recorded
            foreach (var child in unit.Children) w.Member(EmitProgramClass(child, w));
        });
        return b.Stamp(new TypeDecl(unit.ClassName, TypeDeclKind.SealedClass, Visibility.Internal, [program], members, []));
    }

    /// <summary>⛔ THE CLASS BODY'S DOOR (kb/Work PB6906 decision 9, PB6939): the one run of members a program class is written into, opened, filled by
    /// <paramref name="write"/> and closed. The member nodes the shell and every converted family write (<see cref="CodeWriter.Member"/>) come back as themselves;
    /// a stretch of text a producer still writes between them (the data division's unconverted families) comes back as the <see cref="UnconvertedMembers"/> hatch,
    /// which admission declines by this site. It belongs to no family until those producers convert (<see cref="EmitFamilies.Doors"/>).</summary>
    private static ImmutableArray<EmitMember> ClassBody(CodeWriter w, Action write)
    {
        var run = w.OpenMembers();
        write();
        return run.Close();
    }

    private static readonly EmitType VoidType = new PrimitiveType(Primitive.Void);

    /// <summary>The class's own activation, <c>__Activate()</c>, which the dispatcher (or the empty body of a program with no paragraph) declares.</summary>
    private static MethodRef ActivateBody(BoundUnit unit) => new(new ModuleType(QualifiedClassName(unit)), "__Activate", [], VoidType, false, 0);

    /// <summary>The qualified name of <paramref name="u"/>'s program class in the module (<c>Outer.Inner</c>: a contained program's class is nested in its container's).</summary>
    internal static string QualifiedClassName(BoundUnit u) => u.Parent is { } p ? $"{QualifiedClassName(p)}.{u.ClassName}" : u.ClassName;

    /// <summary>The omitted-argument condition of a formal (ISO §2023:8.8.4.8.4 GR1; §2023:14.9.4.4 GR11): <c>private bool P =&gt; carrier.IsNull;</c>, the presence member
    /// every guarded reference to it reads, Uid-keyed so a contained program's GLOBAL bridge of it cannot collide with its own formals. <paramref name="carrier"/> is the formal's
    /// carrier as the <c>ManagedPointer</c> that declares <c>IsNull</c>: a <c>ManagedPointer&lt;T&gt;</c> carrier is cast up to it (rule B2: a receiver takes no implicit
    /// conversion), which is the member Roslyn binds <c>carrier.IsNull</c> to, so the IL is the same <c>callvirt ManagedPointer::get_IsNull</c>.</summary>
    private static PropertyDecl FormalPresence(EmitBuilder b, string name, EmitExpr carrier) =>
        b.Stamp(new PropertyDecl(name, Flag, Nullability.Oblivious, false, Visibility.Private, b.Block(b.Return(b.Call(RuntimeRefs.ManagedPointer.IsNull.Getter!, carrier)))));

    /// <summary>A GLOBAL formal's omitted-argument presence in a contained program (ISO §2023:8.8.4.8.4 GR1): <c>private bool P =&gt; __outer.P;</c>, the presence
    /// property of the program that declares the formal, reached through the chain of containing instances its anchor names (the <see cref="ContainerAnchor.Instance"/> arm
    /// of <see cref="Anchored"/>). A presence member is an instance property, so a static anchor is a binder defect, refused here.</summary>
    private static PropertyDecl GlobalPresence(BoundUnit unit, CallBridge bridge, EmitBuilder b)
    {
        if (bridge.Anchor is not ContainerAnchor.Instance { Depth: > 0 })
            throw new InvalidOperationException($"the GLOBAL presence bridge '{bridge.MemberClrName}' is anchored {bridge.Anchor}: a presence member lives on a containing instance");
        var (_, declaring, receiver) = Anchored(unit, bridge, b);
        var getter = new MethodRef(declaring, "get_" + bridge.MemberClrName, [], Flag, false, 0, MethodRole.Getter, [], false);
        return b.Stamp(new PropertyDecl(bridge.MemberClrName, Flag, Nullability.Oblivious, false, Visibility.Private, b.Block(b.Return(b.Call(getter, receiver)))));
    }

    /// <summary>The members of <paramref name="unit"/>'s class that alias a containing program's storage by reference (<see cref="GlobalBridge"/>'s <c>ref</c> form): every
    /// GLOBAL bridge but a formal's presence and a cell, each read and written by the unit's code as the variable its getter returns.</summary>
    internal static IReadOnlySet<string> ReferenceBridges(BoundUnit unit) =>
        unit.Bridges.Where(bridge => IsByReference(bridge.Kind)).Select(bridge => bridge.MemberClrName).ToHashSet(StringComparer.Ordinal);

    /// <summary>The members of <paramref name="unit"/>'s class that alias a containing program's storage cell by value (<see cref="GlobalBridge"/>'s cell form): an instance property
    /// over the container's cell, which the unit's code reads through its getter, never as a field.</summary>
    internal static IReadOnlySet<string> CellBridges(BoundUnit unit) =>
        unit.Bridges.Where(bridge => bridge.Kind == CallBridgeKind.Cell).Select(bridge => bridge.MemberClrName).ToHashSet(StringComparer.Ordinal);

    /// <summary>Whether a bridge of <paramref name="kind"/> aliases its member by reference: every member that holds storage; a presence is a <c>bool</c> computed per read
    /// and a cell a <c>StorageCell</c> object, both aliased by value.</summary>
    private static bool IsByReference(CallBridgeKind kind) => kind is not (CallBridgeKind.Presence or CallBridgeKind.Cell);

    /// <summary>⛔ A GLOBAL ITEM'S BRIDGE IN A CONTAINED PROGRAM (ISO §2023:13.18.27.4 GR2: the storage stays the containing program's, the name is visible in the contained one):
    /// a property of the contained program's class over the declaring program's member of the same name, reached through the bridge's anchor.
    /// Every member but a cell is aliased by reference, <c>private ref T X =&gt; ref anchor.X;</c>, so a store through the bridge stores the container's storage; a cell is a
    /// <c>StorageCell</c> object, aliased by value, <c>private StorageCell X =&gt; anchor.X;</c>, since an EXTERNAL or BASED item's cell is computed on every read. The declaring
    /// program's member is a field or a property as the backing renderers declare it (<see cref="OoEmitter.BackingIsProperty"/>, <see cref="OoEmitter.CellIsProperty"/>): a field is
    /// aliased by its address, a by-reference
    /// property by the variable its getter returns, a cell property by its value.</summary>
    private static PropertyDecl GlobalBridge(BoundUnit unit, CallBridge bridge, EmitBuilder b)
    {
        var (container, declaring, receiver) = Anchored(unit, bridge, b);
        string name = bridge.MemberClrName;
        bool isStatic = receiver is null;
        // the container's member is a field, or a property where the backing renderers declare one
        bool property = bridge.Kind switch
        {
            CallBridgeKind.Backing => OoEmitter.BackingIsProperty(bridge.Item!.Class!),
            CallBridgeKind.Cell => OoEmitter.CellIsProperty(container.Data, bridge.Item!.Class!),
            _ => false,
        };
        if (bridge.Kind == CallBridgeKind.Cell)
        {
            var cell = RuntimeRefs.Types.StorageCell;
            EmitExpr value = property
                ? b.Call(new MethodRef(declaring, "get_" + name, [], cell, isStatic, 0, MethodRole.Getter, [], false), receiver)
                : b.Load(b.FieldAt(receiver, new FieldRef(declaring, name, cell, isStatic)));
            return b.Stamp(new PropertyDecl(name, cell, Nullability.Oblivious, false, Visibility.Private, b.Block(b.Return(value))));
        }
        EmitType type = bridge.Kind switch
        {
            CallBridgeKind.Index => new PrimitiveType(Primitive.Int64),
            CallBridgeKind.Backing => new PrimitiveType(Primitive.String),
            CallBridgeKind.Address => RuntimeRefs.Types.ManagedPointer,
            CallBridgeKind.ArgumentArea => RuntimeRefs.Types.CellPointer,
            // the carrier's cell type is the formal's own crossing form, the one dispatch the container declares it with (a resident formal has no Place, so it classifies
            // from its DataItem)
            CallBridgeKind.Carrier => new GenericInstance(RuntimeRefs.Types.ManagedPointer_1, [ActivatedFormalEmitter.FormalCarrierTreeType(bridge.Formal!, ActivationCrossing.Of(bridge.Formal!.Item))]),
            CallBridgeKind.Field => bridge.Item!.FieldTreeType(),
            // a partial function over the open CallBridgeKind: a presence is GlobalPresence's and a cell is aliased by value above
            _ => throw new InvalidOperationException($"the GLOBAL bridge '{name}' is of kind {bridge.Kind}, which no member form aliases by reference"),
        };
        var byRef = new ByRefType(type, EmitRefKind.Ref);
        EmitPlace target = property
            ? b.DerefAt(b.Call(new MethodRef(declaring, "get_" + name, [], byRef, isStatic, 0, MethodRole.Getter, [], false), receiver))
            : b.FieldAt(receiver, new FieldRef(declaring, name, type, isStatic));
        var nullability = bridge.Kind == CallBridgeKind.ArgumentArea ? Nullability.Nullable : Nullability.Oblivious;
        return b.Stamp(new PropertyDecl(name, byRef, nullability, false, Visibility.Private, b.Block(b.Return(b.AddressOf(target)))));
    }

    /// <summary>⛔ THE ONE FORM OF A <see cref="ContainerAnchor"/>: the program that declares <paramref name="bridge"/>'s member, its
    /// class, and the receiver its instance member is read through, the chain of containing instances out of <paramref name="unit"/> (<c>__outer.__outer</c>), or null for a
    /// static member, which is reached through its class (a RECURSIVE program's WORKING-STORAGE is static data, ISO §2023:13.5.4 GR1).</summary>
    private static (BoundUnit Container, ModuleType Declaring, EmitExpr? Receiver) Anchored(BoundUnit unit, CallBridge bridge, EmitBuilder b) => bridge.Anchor switch
    {
        ContainerAnchor.Instance { Depth: var depth } => OutTo(unit, bridge, depth, b),
        ContainerAnchor.Static { Depth: var depth } => OutTo(unit, bridge, depth, null),
    };

    /// <summary>The containing program <paramref name="depth"/> levels out of <paramref name="unit"/> (1, the directly containing one), its class, and, when <paramref name="b"/>
    /// builds it (an instance member), its instance, read through each class's <c>__outer</c> field in turn; a static member has no receiver.</summary>
    private static (BoundUnit Container, ModuleType Declaring, EmitExpr? Receiver) OutTo(BoundUnit unit, CallBridge bridge, int depth, EmitBuilder? b)
    {
        if (depth <= 0) throw new InvalidOperationException($"the GLOBAL bridge '{bridge.MemberClrName}' is anchored {depth} levels out of '{unit.Name}': a bridge names a containing program's member");
        var type = new ModuleType(QualifiedClassName(unit));
        EmitExpr? receiver = b?.Load(b.ThisAt(type));
        var at = unit;
        for (int level = 0; level < depth; level++)
        {
            at = at.Parent ?? throw new InvalidOperationException($"the GLOBAL bridge '{bridge.MemberClrName}' is anchored {depth} levels out of '{unit.Name}'");
            var outer = new ModuleType(QualifiedClassName(at));
            if (b is not null) receiver = b.Load(b.FieldAt(receiver, new FieldRef(type, RuntimeApi.OuterField, outer, false)));
            type = outer;
        }
        return (at, type, receiver);
    }

    /// <summary>An AREA formal's carrier, the class's implicit data-address pointer: static on a static channel exactly as <c>OoEmitter.PointerBackings</c>
    /// declares it (<see cref="StorageTierSlice.StaticBasedBridgeAddrs"/>).</summary>
    /// <summary>An AREA formal's carrier: its class's data-address pointer field, static when the class's based bridge is (a RECURSIVE unit's static storage).</summary>
    internal static FieldPlace AreaCarrier(EmitBuilder b, DataBindResult data, ModuleType self, LinkageFormal f)
    {
        bool isStatic = data.StorageTier.StaticBasedBridgeAddrs.Contains(f.CarrierField);
        return b.FieldAt(isStatic ? null : b.Load(b.ThisAt(self)), new FieldRef(self, f.CarrierField, RuntimeRefs.Types.ManagedPointer, isStatic));
    }

    private static readonly PrimitiveType Flag = new(Primitive.Boolean);

    private static Comment Note(EmitBuilder b, string text) => b.Stamp(new Comment(text, CommentPlacement.EndOfLine));

    /// <summary>True when <paramref name="u"/> or any of its containers declares a FORMAT 1 <c>USE GLOBAL AFTER …</c>
    /// declarative (ISO §2023:14.9.49.4 GR4b — the containment chain a contained program's I-O check walks outward). A
    /// Format-2 <c>USE GLOBAL BEFORE REPORTING</c> is GR4's other half and has its own walk, the per-report selector
    /// (<c>ReportWriterEmitter.EmitBeforeReportingSelectors</c>) — it never reaches an I-O check.</summary>
    private static bool ChainHasGlobalUse(BoundUnit? u)
    {
        for (; u is not null; u = u.Parent)
            if (u.Bound.Declaratives is { } ds && ds.Any(d => d.Global && d.ReportGroup is null)) return true;
        return false;
    }

    /// <summary>The cross-program GLOBAL USE dispatch member, <c>public bool __RunGlobalUse(string __f)</c> (ISO §2023:14.9.49.4 GR4b): a contained program's
    /// <c>__IoCheck</c> fallthrough (no local match, GR4a) calls the container instance's
    /// <c>__RunGlobalUse</c>, which examines THIS program's <c>USE … GLOBAL</c> declaratives — file-name scope
    /// before open-mode scope (GR5) — and on a match runs the handler in THIS instance (the declaring program's
    /// data, §2023:8.4.6.2); otherwise the walk continues to the next container ("repeated with the next higher
    /// directly containing source element", GR4b) or stops false at the outermost. Emitted only on classes a
    /// contained program can actually reach (children exist + the chain has GLOBAL declaratives), so a
    /// declarative-free compilation group's generated source is unchanged.</summary>
    private MethodDecl EmitRunGlobalUse(BoundUnit unit, EmitBuilder b)
    {
        var decls = unit.Bound.Declaratives ?? [];
        var self = new ModuleType(QualifiedClassName(unit));
        var str = new PrimitiveType(Primitive.String);
        var flag = new PrimitiveType(Primitive.Boolean);
        EmitExpr File() => b.Load(b.ParamAt(0, "__f", str));
        // Both GLOBAL tiers come from the ONE UseTierEmitter the two local selectors use, and both are
        // edition-invariant — the determination is written there.
        // ⛔ __RunUse CAN NEVER HAND A RESUME ACTION BACK HERE, SO THERE IS NOTHING TO DISCARD.
        // Every declarative this selector can run is a GLOBAL one (globalOnly). A RESUME written in it is
        // refused (§2023:14.9.33.3 SR2), and a RESUME in a procedure it PERFORMs is executed "within the scope of
        // execution of a global declarative", which ISO §2023:14.9.33.4 GR1 makes "the equivalent of the execution
        // of a CONTINUE statement" — EcEmitter.EmitResume renders that as a no-op while this program's
        // __useActive[global ids] is set, so the action is never produced. That is the rule's REALIZATION; it
        // is not this call site's decision, and a declarative's action is not "discarded by GR1" (the raiser
        // is not what GR1 is about). __IoCheck's LOCAL
        // tier is the one that hands the action back.
        var body = new List<EmitStmt>(UseTierEmitter.EmitScopeTiers(b, decls, File, self,
            i => [b.Do(_dispatchState.RunUseNode(b, self, i, decls[i].Range, _ecState.Active)), b.Return(b.Constant(flag, true))], globalOnly: true));
        if (unit.Parent is { } p && ChainHasGlobalUse(p))
        {
            var outer = new ModuleType(QualifiedClassName(p));
            var walk = b.Call(new MethodRef(outer, "__RunGlobalUse", [str], flag, false, 0), b.Load(b.FieldAt(b.Load(b.ThisAt(self)), new FieldRef(self, RuntimeApi.OuterField, outer, false))), File());
            body.Add(b.Commented(b.Return(walk), "continue outward (§2023:14.9.49.4 GR4b)"));
        }
        else body.Add(b.Commented(b.Return(b.Constant(flag, false)), "outermost source element reached — no qualifying GLOBAL declarative (GR4b)"));
        return b.Stamp(new MethodDecl("__RunGlobalUse", [b.Stamp(new ParameterDecl("__f", str, Nullability.Oblivious, null))], flag, Nullability.Oblivious, false,
            Visibility.Public, b.Block([.. body]), []));
    }
}
