// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Lowering.DataDivision;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Verbs;
using WiseOwl.Cobol.Lowering.Tree;
using System.Collections.Immutable;

namespace WiseOwl.Cobol.Lowering;

/// <summary>
/// One program's instantiable class: its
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
    private readonly ActivatedFormalEmitter _formals;

    internal ProgramClassEmitter(ProgramEmitter owner, DispatchState dispatchState, EcState ecState, ActivatedFormalEmitter formals)
    {
        _owner = owner;
        _dispatchState = dispatchState;
        _ecState = ecState;
        _formals = formals;
    }

    /// <summary>Emit one program's instantiable class (a static class cannot recurse or hold the
    /// per-activation copies INITIAL/RECURSIVE need; the registry's cached singleton realizes last-used state,
    /// §2023:14.6.2.3.3), its <see cref="ICobolProgram"/> ABI surface, and after it the classes of its contained programs.
    /// <para>The class is a declaration: its header, its interface and the fields that open its field table are nodes,
    /// and every member its emitters return stands in the order they return it. A contained program reads its container's GLOBAL storage (§2023:13.18.27.4 GR2) through the container's own
    /// members, so those of a program that contains others are internal where they would be private.</para></summary>
    internal ImmutableArray<TypeDecl> EmitProgramClasses(BoundUnit unit)
    {
        var types = ImmutableArray.CreateBuilder<TypeDecl>();
        var pending = new Stack<BoundUnit>([unit]);
        while (pending.TryPop(out var next))   // each begins its own unit, so one ends before the next begins
        {
            types.Add(EmitProgramClass(next));
            for (int i = next.Children.Count - 1; i >= 0; i--) pending.Push(next.Children[i]);
        }
        return types.ToImmutable();
    }

    private TypeDecl EmitProgramClass(BoundUnit unit)
    {
        var data = unit.Data;
        // The program's facts are built once, here, as the root of its unit's emission context: a containing
        // program with USE … GLOBAL declaratives makes this unit's I-O hooks walk outward on a no-local-match (ISO §2023:14.9.49.4 GR4b),
        // through the containing program's class.
        var element = ElementEmissionScope.OfProgram(unit, unit.Places, outerGlobalUse: ChainHasGlobalUse(unit.Parent),
            outerClass: unit.Parent is { } parent ? parent.ClassName : null);
        _owner.BeginUnit(data, unit.Places, unit.Parent, element, unit.ClassName, referenceBridges: ReferenceBridges(unit), cellBridges: CellBridges(unit),
            classRegisters: element.DebugActive ? unit.Bound.DebugSubRegisters : null);
        var places = _owner.Current.Places;

        // Per-formal carrier shape, resolved once: a carrier-resident formal aliases per access; an area formal (a
        // group / redefined / addressed one) is laid over its argument's cell, and its crossing names the carrier it
        // is filled from when the argument has no cell, a variable-length group formal's is its
        // §2023:8.5.1.12 component carrier.
        var formals = data.Linkage.Formals
            .Select(f =>
            {
                var crossing = ActivatedFormalEmitter.CrossingOf(f, places, out var place);
                return (Formal: f, Place: place, Crossing: crossing);
            })
            .ToList();

        var b = _owner.Current.Ctx.Tree!.Builder;
        using var shell = b.Family(EmitFamily.ProgramShell);
        // The members in declaration order: each producer returns its member nodes, added where they stand, so the class is written in the order of
        // the calls below.
        var program = (RuntimeType)RuntimeRefs.Types.ICobolProgram;
        var members = ImmutableArray.CreateBuilder<EmitMember>();
        {
            FieldDecl Field(string name, EmitType type, bool isStatic = false, bool isReadOnly = false) =>
                b.Stamp(new FieldDecl(name, type, type is ModuleType ? Nullability.NotNull : Nullability.Oblivious, isStatic, isReadOnly, Visibility.Private, []));
            var flag = new PrimitiveType(Primitive.Boolean);
            var self = new ModuleType(unit.ClassName);
            // What the instance is created over (StaticStorage.NewInstance): the containing program's instance (GLOBAL storage lives there, ISO §2023:13.18.27), and the
            // unit's static storage, the one copy of a run unit (§2023:8.6.4). The constructor stores each, and the farther container of a deep program (ContainerWalk).
            var over = new List<(ParameterDecl Parameter, string Field)>();
            if (unit.Parent is { } container)
                over.Add((b.Stamp(new ParameterDecl("__o", new ModuleType(container.ClassName), Nullability.NotNull, null)), MemberNames.OuterField));
            if (data.HasStaticStorage)
                over.Add((b.Stamp(new ParameterDecl("__s", StaticStorage.TypeOf(self), Nullability.NotNull, null)), MemberNames.StaticStorageField));
            foreach (var (parameter, field) in over) members.Add(Field(field, parameter.Type, isReadOnly: true));
            if (over.Count > 0)
            {
                EmitStmt Hold(string field, EmitType type, EmitExpr value) => b.Do(b.Store(b.FieldAt(b.Load(b.ThisAt(self)), new FieldRef(self, field, type, false)), value));
                var stores = ImmutableArray.CreateBuilder<EmitStmt>();
                for (int i = 0; i < over.Count; i++) stores.Add(Hold(over[i].Field, over[i].Parameter.Type, b.Load(b.ParamAt(i, over[i].Parameter.Name, over[i].Parameter.Type))));
                var containers = Containers(unit);
                if (ContainerWalk.Span(containers.Count) is > 1 and var span)
                {
                    var direct = over[0].Parameter;
                    var (farther, instance) = ContainerWalk.Out(b, (ModuleType)direct.Type, b.Load(b.ParamAt(0, direct.Name, direct.Type)), containers.Count - 1, span - 1,
                        levels => new ModuleType(containers[levels].ClassName));
                    members.Add(Field(MemberNames.FartherField, farther, isReadOnly: true));
                    stores.Add(Hold(MemberNames.FartherField, farther, instance));
                }
                members.Add(b.Stamp(new ConstructorDecl([.. over.Select(static o => o.Parameter)], Visibility.Public, b.Block([.. stores]))));
            }
            // true during a CALL activation: EXIT PROGRAM is CONTINUE otherwise (ISO §2023:14.9.14.4 GR2)
            members.Add(Field("__asCalled", flag));
            // The guard's storage duration is the connector's scope: §2023:14.6.2.3.2 action 3 puts internal connectors in no open mode only when data
            // enters the INITIAL state (for a non-INITIAL unit's static data that is cases 1 to 3), and §2023:14.6.2.3.3 keeps them last-used otherwise. A RECURSIVE unit's
            // fresh per-activation instances therefore share one registration (its guard is in the unit's static storage, whose __Reset returns it
            // to false on the initial-state cases), while an INITIAL or canceled unit re-registers per fresh instance.
            if (data.Files.Declared.Count > 0 && !data.UnitStaticWs) members.Add(Field(MemberNames.FilesRegisteredField, flag));
            // The report engines are per-instance objects with their own per-instance guard, because their delegates read the instance's data. The state an engine
            // works on is the instance's own, or the report's in the static storage of a unit that has one (ReportSectionEmitter.EmitReportConstruction; §2023:8.6.4).
            if (data.Reports.Declared.Count > 0) members.Add(Field("__reportsConstructed", flag));
            // The screen engines likewise: one per instance, because their callbacks read the instance's data. The attribute settings an engine reads are the
            // instance's own, or the record's in the static storage of a unit that has one (ScreenSectionEmitter.EmitScreenConstruction; §2023:8.6.4).
            if (data.Screens.Declared.Count > 0) members.Add(Field("__screensConstructed", flag));

            // The OBJECT-COMPUTER members (__COLLATE / __COLLATE_NAT / the __classify field) from the one helper the OO
            // emitter shares (a CLASS-ID with either clause needs them on its emitted methods).
            foreach (var member in ObjectComputerEmit.Members(b, data, classificationField: true)) members.Add(member);

            int bridges = members.Count;
            foreach (var member in ObjectCellEmitter.ExternalBackings(_owner.Current.Ctx, b, data, self)) members.Add(member);

            // The unit's one DataEmitter: it emits the data fields, and composes the formals' unbound seeds below and in the Call method
            // over the same physical model (DeepNestingTests pins one model per program).
            var dataEmitter = _owner.Current.Ctx.DataDivision;
            members.AddRange(dataEmitter.Emit());
            // BASED bridges + ADDRESS-OF cells: the one renderer the OO type-half shares.
            foreach (var member in ObjectCellEmitter.PointerBackings(_owner.Current.Ctx, b, data, self)) members.Add(member);

            if (data.HasStaticStorage) members.Add(StaticStorage.Declaration(_owner.Current.Ctx, b, unit, self, dataEmitter) with { BlankLinesBefore = 1 });

            foreach (var (f, _, crossing) in formals)
            {
                // An area formal's carrier is its class's implicit data-address pointer, which PointerBackings
                // declared above with the class's deref bridge; only its presence member is its own.
                if (f.IsArea)
                {
                    if (f.Item.OmittedGuard is { } aog)
                        members.Add(FormalPresence(b, aog.PresenceName, ActivatedFormalEmitter.CarrierPointer(b, _owner.Current.Ctx.Tree!, f, crossing)));
                    continue;
                }
                // The unbound seed (ISO §2023:13.7.4 GR3 and GR5, a linkage item referenced outside an activation that
                // supplied it; docs/conformance DOC-A.1-116). Native and Managed default through the item's own
                // PicInfo.InitialState (0L / 0UL / (Int128)0 / (UInt128)0 / ManagedPointer.Null /
                // ProgramPointer.Null / FunctionPointer.Null / null), so the cell type and the seed cannot drift
                // (the managed seed IS §2023:13.18.63's initial state for its class). A character
                // carrier seeds the CATEGORY-DEFAULT value of its description with no VALUE applied
                // (DataEmitter.UnboundFormalCarrierNode, the carrier's shape of the one unbound value an area formal's
                // record-shaped cell takes too, ImageInitializer.AreaImage): spaces for a character item, the zero encoding for an image-stored numeric of any usage, a
                // space image read as binary or packed data is a nonzero, invalid value, and empty for a
                // dynamic-length item (§2023:14.6.2.3.2 GRL2.7: "The length of each dynamic-length elementary item that is
                // specified without a VALUE clause is set to zero"). A variable-length carrier seeds empty: a
                // space image of its collapsed width would be a wrong-shaped value, not a benign one.
                var value = ActivatedFormalEmitter.FormalCarrierTreeType(f, crossing);
                var cell = new GenericInstance(RuntimeRefs.Types.ManagedPointer_1, [value]);
                string carrierNote = $"LINKAGE formal #{f.Position + 1} — the caller-storage carrier (ISO §2023:13.7.1; design D1)";
                var seed = crossing switch
                {
                    CallCrossing.Native or CallCrossing.Managed => SeedNodes.DefaultOf(b, f.Item.Pic!.InitialState),
                    CallCrossing.VarGroup => b.Load(b.FieldAt(null, RuntimeRefs.CobolVarGroup.Empty)),
                    _ => dataEmitter.UnboundFormalCarrierNode(f.Item, Math.Max(1, f.Item.ImageWidth)),
                };
                if (EmitTypeText.Is(value, Primitive.String) && seed is not Constant)
                {
                    members.Add(b.Stamp(new FieldDecl(f.UnboundField, value, Nullability.Oblivious, IsStatic: true, IsReadOnly: true, Visibility.Private, [], seed)));
                    seed = b.Load(b.FieldAt(null, new FieldRef(self, f.UnboundField, value, true)));
                }
                members.Add(b.Stamp(new FieldDecl(f.CarrierField, cell, Nullability.Oblivious, false, false, Visibility.Private, [],
                    b.Call(RuntimeRefs.ManagedPointer_1.Cell.On(value), null, seed))) with { Comments = [Note(b, carrierNote)] });
                // the argument's storage area this formal occupies, passed on by a forward (ISO §2023:14.2.3 GR8)
                if (f.KeepsArgumentArea)
                    members.Add(b.Stamp(new FieldDecl(f.ArgumentAreaField, RuntimeRefs.Types.CellPointer, Nullability.Nullable, false, false, Visibility.Private, [])));
                // The presence member every guarded reference to this formal reads: Uid-keyed, so
                // a contained program's GLOBAL bridge of it (CompilationGroupBinder) cannot collide with its own formals.
                if (f.Item.OmittedGuard is { } og)
                    members.Add(FormalPresence(b, og.PresenceName, ActivatedFormalEmitter.CarrierPointer(b, _owner.Current.Ctx.Tree!, f, crossing)));
            }

            // the opaque-ABI Call method, a blank line after the formals' members
            members.Add(_formals.EmitCallMethod(unit, formals, dataEmitter, _owner.Current.Ctx, self, ActivateBody(unit), _owner.Current.Boundary, _owner.Current.ArgumentFacts, _owner.Current.ResultLengths) with { BlankLinesBefore = 1 });
            // The main-program entry binds no formal (ISO §2023:13.7.4 GR3 and GR5; docs/conformance DOC-A.1-116):
            // an area formal no earlier Call laid over an argument still holds its class's never-set NULL
            // data-address pointer, so it takes the same category-default cell an omitted argument gives it
            // (DataEmitter.AreaFormalShape) (the value an elementary formal's carrier is declared with above) instead
            // of failing its first reference with
            // EC-DATA-PTR-NULL. A pointer an earlier Call set is kept: the formal still refers to what it bound.
            var unboundAreas = formals.Where(x => x.Formal.IsArea).Select(x => x.Formal).ToList();
            bool describes = ExternalDescriptionEmitter.WantsExternalDescribes(data);
            var activate = ImmutableArray.CreateBuilder<EmitStmt>();
            foreach (var f in unboundAreas)
            {
                // CobolArgAdapt.Unbound over the formal's shape and fresh cell (DataEmitter.AreaFormalShape)
                var (shape, fresh) = dataEmitter.AreaFormalShape(b, f.Item);
                var carrier = _owner.Current.Ctx.Tree!.Places.PointerFieldPlace(f.CarrierField);
                activate.Add(b.Do(b.Store(carrier, b.Call(RuntimeRefs.CobolArgAdapt.Unbound, null, b.Load(carrier), b.Constant(new PrimitiveType(Primitive.Int32), f.Item.Class!.Width), shape, fresh))));
            }
            // §2023:14.8.4: the main-program activation registers its external descriptions too (the activator mask is zero there, store-only). A CALLed activation gets
            // it from the activation boundary, which calls DescribeExternals() before Call() (§2023:14.9.4.4 GR3e precedes GR3g).
            if (describes) activate.Add(b.Do(b.Call(new MethodRef(self, "DescribeExternals", [], VoidType, false, 0), b.Load(b.ThisAt(self)))));
            activate.Add(b.Do(b.Call(ActivateBody(unit), b.Load(b.ThisAt(self)))));
            members.Add(b.Stamp(new MethodDecl("Activate", [], VoidType, Nullability.Oblivious, false, Visibility.Private, b.Block(activate.ToImmutable()), [], program)));
            if (describes)
                members.Add(ExternalDescriptionEmitter.ExternalDescribes(b, data, unit.RegistryKey, classHalf: false));
            // The instance-owned ADDRESS-OF cells (WORKING-STORAGE of a non-recursive program) end when the instance is
            // discarded: an INITIAL program's activation exit, any other program's CANCEL (ISO §2023:8.6.4; ICobolProgram.
            // EndStorage). Emitted only when the unit owns such a cell (zero scaffolding). §2023:8.6.4 / §2023:8.6.5: the instance's storage ends, and
            // pointers into it are invalid (§2023:13.18.5.4 GR4). Each cell is an instance field (CellLifetime.Instance, ObjectCellEmitter.PointerBackings).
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
                members.Add(b.Stamp(new MethodDecl("EndStorage", [b.Stamp(new ParameterDecl("__why", storageEnd, Nullability.Oblivious, null))], VoidType, Nullability.Oblivious,
                    false, Visibility.Public, b.Block(end.ToImmutable()), [])));
            }
            foreach (var member in _owner.Current.Transactions.EmitMembers()) members.Add(member);
            foreach (var member in _owner.Current.Communication.EmitMembers()) members.Add(member);
            // The implicit CLOSE of a CANCEL (§2023:14.9.5.4 GR9; §1985:X.5.3.4 GR10), which an INITIAL program's return
            // also executes (§2023:14.9.18.4 GR2; §1985:X.5.4.4 GR3). It is the one CLOSE an explicit CLOSE is, reached
            // through OpenCloseEmitter.EmitImplicitClose, so it stores the I-O status as every CLOSE does.
            var closes = ImmutableArray.CreateBuilder<EmitStmt>();
            foreach (var file in data.Files.Declared)
                // CANCEL closes internal connectors only (§2023:14.9.5.4 GR9); an EXTERNAL connector persists
                // (GR8 / §2023:13.18.22.4 GR4a). An SD is not a file connector at all: it never registers
                // (the same skip every registration/IO loop takes), so closing it would Require() a
                // name the registry cannot hold. Each CLOSE is the sequential I-O emitter's statement node.
                if (!file.IsExternal && !file.IsSortMerge)
                    closes.Add(_owner.Current.SeqIo.OpenClose.EmitImplicitClose(file));
            members.Add(b.Stamp(new MethodDecl("CloseFiles", [], VoidType, Nullability.Oblivious, false, Visibility.Public, b.Block(closes.ToImmutable()), [])));
            // §2023:14.6.13.1.4 #3 for a condition raised at a runtime site: the ABI face of this unit's Format-3
            // selection, so the raise site (which has no statement-level node to hang a dispatch on) reaches
            // the declaratives of the activation that is executing (the activation boundary in
            // ProgramTable installs it). A unit with no F3 machinery emits nothing and takes the interface
            // default's "no qualifying declarative", which is what keeps the zero-scaffolding invariant.
            if (_owner.Current.Raises.UnitHasDispatchFunnel)
            {
                var str = new PrimitiveType(Primitive.String);
                var select = _owner.Current.Raises.EcDispatchNode(b, self, b.Load(b.ParamAt(0, "__ec", str)), b.Constant(str, ""));
                members.Add(b.Stamp(new MethodDecl("NonfatalDispatch", [b.Stamp(new ParameterDecl("__ec", str, Nullability.Oblivious, null))], new PrimitiveType(Primitive.Int32),
                    Nullability.Oblivious, false, Visibility.Private, b.Block(b.Return(select)), [], (RuntimeType)RuntimeRefs.Types.INonfatalSelector)));
            }
            // The element's edition, which the activation boundary installs for the activation: a run-time answer that differs by
            // edition is this element's, and a run-time message cites its rules. The interface's default is COBOL-2023.
            if (!Editions.EditionInfo.Of(unit.Data.DialectLevel).IsLatest)
            {
                var year = new PrimitiveType(Primitive.Int32);
                members.Add(b.Stamp(new PropertyDecl("Edition", year, Nullability.Oblivious, false, Visibility.Private,
                    b.Block(b.Return(b.Constant(year, unit.Data.DialectLevel))), program)));
            }
            if (unit.Children.Count > 0 && ChainHasGlobalUse(unit))
            {
                members.Add(EmitRunGlobalUse(unit, b));
            }
            // The Format-2 half of §2023:14.9.49.4 GR4: per visible report, the selector its GENERATE
            // and TERMINATE statements hand the engine. Emitted before the dispatcher, which emits the statements.
            foreach (var selector in _owner.Current.ReportWriter.EmitBeforeReportingSelectors(unit)) members.Add(selector);

            // the dispatcher's declarations, a blank line before them. A program with no paragraph has them too: what its data division
            // declares (a report's engine and its members, a file's registration) belongs to the class whether or not a statement uses it.
            IReadOnlyList<EmitMember> dispatcher = _owner.Current.Dispatch.EmitDispatcher(unit.Bound);
            for (int i = 0; i < dispatcher.Count; i++) members.Add(i == 0 ? dispatcher[i] with { BlankLinesBefore = dispatcher[i].BlankLinesBefore + 1 } : dispatcher[i]);
            // the cached LINAGE readers the statements named (FileRegistrationEmitter.LinageArg)
            members.AddRange(_owner.Current.SeqIo.Registration.TakeLinageReaderFields(b));
            // the held CONTROL subscripts the report construction named (ReportControlEmitter.Control)
            members.AddRange(_owner.Current.ReportControls.TakeHeldControlFields(b));
            // the members that evaluate the clause operands' subscripts the class's code named (ClauseSubscriptMembers)
            if (unit.Children.Count > 0) _owner.Current.ClauseSubscripts.NameGlobal();
            members.AddRange(_owner.Current.ClauseSubscripts.TakeMembers(b));

            // Every global name of every container is a name of this program (§2023:8.4.6.2.1 GR1), and a class has a bridge for those its code names: all of them would make a run unit of
            // many contained programs and many global items as large as their product.
            if (unit.Bridges.Count > 0)
            {
                var named = new HashSet<string>(StringComparer.Ordinal);
                foreach (var member in members)
                    EmitWalk.Walk(member, node =>
                    {
                        if (node is Call { Target: MethodRef { Role: MethodRole.Getter, DeclaringType: ModuleType declaring } getter } && declaring.Equals(self)) named.Add(getter.Name);
                        return true;
                    });
                members.InsertRange(bridges, unit.Bridges.Where(bridge => named.Contains("get_" + bridge.MemberClrName))
                    .Select(bridge => bridge.Kind == CallBridgeKind.Presence ? GlobalPresence(unit, bridge, b) : GlobalBridge(unit, bridge, b)));
            }
        }
        return b.Stamp(new TypeDecl(unit.ClassName, TypeDeclKind.SealedClass, Visibility.Internal, [program], unit.Children.Count == 0 ? members.ToImmutable() : [.. members.Select(Shared)], []));

        // A member of a program that contains others, and of the types in it: its contained programs' classes may name it.
        static EmitMember Shared(EmitMember member) => member switch
        {
            FieldDecl { Visibility: Visibility.Private } field => field with { Visibility = Visibility.Internal },
            PropertyDecl { Visibility: Visibility.Private, ExplicitInterface: null } property => property with { Visibility = Visibility.Internal },
            MethodDecl { Visibility: Visibility.Private, ExplicitInterface: null } method => method with { Visibility = Visibility.Internal },
            TypeDecl type => type with { Visibility = type.Visibility is Visibility.Private ? Visibility.Internal : type.Visibility, Members = [.. type.Members.Select(Shared)] },
            _ => member,
        };
    }

    private static readonly EmitType VoidType = new PrimitiveType(Primitive.Void);

    /// <summary>The class's own activation, <c>__Activate()</c>, which the dispatcher (or the empty body of a program with no paragraph) declares.</summary>
    private static MethodRef ActivateBody(BoundUnit unit) => new(new ModuleType(unit.ClassName), "__Activate", [], VoidType, false, 0);

    /// <summary>The omitted-argument condition of a formal (ISO §2023:8.8.4.8.4 GR1; §2023:14.9.4.4 GR11): <c>private bool P =&gt; carrier.IsNull;</c>, the presence member
    /// every guarded reference to it reads, Uid-keyed so a contained program's GLOBAL bridge of it cannot collide with its own formals. <paramref name="carrier"/> is the formal's
    /// carrier as the <c>ManagedPointer</c> that declares <c>IsNull</c>: a <c>ManagedPointer&lt;T&gt;</c> carrier is cast up to it (a receiver takes no implicit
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

    /// <summary>A GLOBAL item's bridge in a contained program (ISO §2023:13.18.27.4 GR2: the storage stays the containing program's, the name is visible in the contained one):
    /// a property of the contained program's class over the declaring program's member of the same name, reached through the bridge's anchor.
    /// Every member but a cell is aliased by reference, <c>private ref T X =&gt; ref anchor.X;</c>, so a store through the bridge stores the container's storage; a cell is a
    /// <c>StorageCell</c> object, aliased by value, <c>private StorageCell X =&gt; anchor.X;</c>, since an EXTERNAL or BASED item's cell is computed on every read. The declaring
    /// program's member is a field or a property as the backing renderers declare it (<see cref="ObjectCellEmitter.CellIsProperty"/>): a field is
    /// aliased by its address, a cell property by its value.</summary>
    private static PropertyDecl GlobalBridge(BoundUnit unit, CallBridge bridge, EmitBuilder b)
    {
        var (container, declaring, receiver) = Anchored(unit, bridge, b);
        string name = bridge.MemberClrName;
        if (bridge.Kind == CallBridgeKind.Cell)
        {
            var cell = RuntimeRefs.Types.StorageCell;
            EmitExpr value = ObjectCellEmitter.CellIsProperty(container.Data, bridge.Item!.Class!)   // a property where the backing renderers declare one
                ? b.Call(new MethodRef(declaring, "get_" + name, [], cell, false, 0, MethodRole.Getter, [], false), receiver)
                : b.Load(b.FieldAt(receiver, new FieldRef(declaring, name, cell, false)));
            return b.Stamp(new PropertyDecl(name, cell, Nullability.Oblivious, false, Visibility.Private, b.Block(b.Return(value))));
        }
        EmitType type = bridge.Kind switch
        {
            CallBridgeKind.Index => new PrimitiveType(Primitive.Int64),
            CallBridgeKind.Backing => RuntimeRefs.Types.CharacterArea,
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
        EmitPlace target = b.FieldAt(receiver, new FieldRef(declaring, name, type, false));
        // a declaration carries a reference type's possibly-null annotation as its nullability, never inside its type: an object-reference field (held as possibly null,
        // StorageTypes.ElementTreeType) is aliased as `ref T?` the way RecordStructEmitter declares the field itself
        var (declared, nullability) = type is NullableType { Inner: var reference } ? (new ByRefType(reference, EmitRefKind.Ref), Nullability.Nullable)
            : (byRef, bridge.Kind == CallBridgeKind.ArgumentArea ? Nullability.Nullable : Nullability.Oblivious);
        return b.Stamp(new PropertyDecl(name, declared, nullability, false, Visibility.Private, b.Block(b.Return(b.AddressOf(target)))));
    }

    /// <summary>The one reading of a <see cref="ContainerAnchor"/>: the program that declares <paramref name="bridge"/>'s member, the class
    /// that declares it, and the receiver it is read through: the way out of <paramref name="unit"/> to its instance (<see cref="ContainerWalk"/>), and for a
    /// static item the static storage of the last (<c>__statics</c>; a RECURSIVE program's WORKING-STORAGE is static data, ISO §2023:13.5.4 GR1).</summary>
    private static (BoundUnit Container, ModuleType Declaring, EmitExpr Receiver) Anchored(BoundUnit unit, CallBridge bridge, EmitBuilder b)
    {
        return bridge.Anchor switch
        {
            ContainerAnchor.Instance { Depth: var depth } => OutTo(unit, bridge, depth, b),
            ContainerAnchor.Static { Depth: var depth } => InStaticStorage(OutTo(unit, bridge, depth, b)),
        };

        (BoundUnit, ModuleType, EmitExpr) InStaticStorage((BoundUnit Container, ModuleType Type, EmitExpr Instance) at) =>
            (at.Container, StaticStorage.TypeOf(at.Type), b.Load(StaticStorage.Holder(b, at.Type, at.Instance)));
    }

    /// <summary>The containing program <paramref name="depth"/> levels out of <paramref name="unit"/> (1, the directly containing one), its class, and its instance.</summary>
    private static (BoundUnit Container, ModuleType Declaring, EmitExpr Receiver) OutTo(BoundUnit unit, CallBridge bridge, int depth, EmitBuilder b)
    {
        if (depth <= 0) throw new InvalidOperationException($"the GLOBAL bridge '{bridge.MemberClrName}' is anchored {depth} levels out of '{unit.Name}': a bridge names a containing program's member");
        var containers = Containers(unit);
        if (depth > containers.Count) throw new InvalidOperationException($"the GLOBAL bridge '{bridge.MemberClrName}' is anchored {depth} levels out of '{unit.Name}'");
        var type = new ModuleType(unit.ClassName);
        var (declaring, receiver) = ContainerWalk.Out(b, type, b.Load(b.ThisAt(type)), containers.Count, depth, levels => new ModuleType(containers[levels - 1].ClassName));
        return (containers[depth - 1], declaring, receiver);
    }

    /// <summary>The programs that contain <paramref name="unit"/>, the nearest first.</summary>
    private static List<BoundUnit> Containers(BoundUnit unit)
    {
        var containers = new List<BoundUnit>();
        for (var at = unit.Parent; at is not null; at = at.Parent) containers.Add(at);
        return containers;
    }

    private static readonly PrimitiveType Flag = new(Primitive.Boolean);

    private static Comment Note(EmitBuilder b, string text) => b.Stamp(new Comment(text, CommentPlacement.EndOfLine));

    /// <summary>True when <paramref name="u"/> or any of its containers declares a FORMAT 1 <c>USE GLOBAL AFTER …</c>
    /// declarative (ISO §2023:14.9.49.4 GR4b, the containment chain a contained program's I-O check walks outward). A
    /// Format-2 <c>USE GLOBAL BEFORE REPORTING</c> is GR4's other half and has its own walk, the per-report selector
    /// (<c>ReportWriterEmitter.EmitBeforeReportingSelectors</c>): it never reaches an I-O check.</summary>
    private static bool ChainHasGlobalUse(BoundUnit? u)
    {
        for (; u is not null; u = u.Parent)
            if (u.Bound.Declaratives is { } ds && ds.Any(d => d.Global && d.ReportGroup is null)) return true;
        return false;
    }

    /// <summary>The cross-program GLOBAL USE dispatch member, <c>public bool __RunGlobalUse(string __f)</c> (ISO §2023:14.9.49.4 GR4b): a contained program's
    /// <c>__IoCheck</c> fallthrough (no local match, GR4a) calls the container instance's
    /// <c>__RunGlobalUse</c>, which examines this program's <c>USE … GLOBAL</c> declaratives, file-name scope
    /// before open-mode scope (GR5), and on a match runs the handler in this instance (the declaring program's
    /// data, §2023:8.4.6.2); otherwise the walk continues to the next container ("repeated with the next higher
    /// directly containing source element", GR4b) or stops false at the outermost. Emitted only on classes a
    /// contained program can actually reach (children exist + the chain has GLOBAL declaratives), so a
    /// declarative-free compilation group's generated source carries none of it.</summary>
    private MethodDecl EmitRunGlobalUse(BoundUnit unit, EmitBuilder b)
    {
        var decls = unit.Bound.Declaratives ?? [];
        var self = new ModuleType(unit.ClassName);
        var str = new PrimitiveType(Primitive.String);
        var flag = new PrimitiveType(Primitive.Boolean);
        EmitExpr File() => b.Load(b.ParamAt(0, "__f", str));
        // Both GLOBAL tiers come from the one UseTierEmitter the two local selectors use, and both are
        // edition-invariant: the determination is written there.
        // __RunUse never hands a RESUME action back here, so there is none to discard. Every declarative this selector
        // can run is a GLOBAL one (globalOnly). A RESUME written in it is refused (§2023:14.9.33.3 SR2), and a RESUME in
        // a procedure it PERFORMs is executed "within the scope of execution of a global declarative", which ISO
        // §2023:14.9.33.4 GR1 makes "the equivalent of the execution of a CONTINUE statement":
        // RaiseStatementEmitter.EmitResume renders that as a no-op while this program's __useActive[global ids] is set,
        // so the action is never produced. __IoCheck's local tier is the one that hands an action back.
        var body = new List<EmitStmt>(UseTierEmitter.EmitScopeTiers(b, decls, File, self,
            i => [b.Do(_dispatchState.RunUseNode(b, self, i, decls[i].Range, _ecState.Active)), b.Return(b.Constant(flag, true))], globalOnly: true));
        if (unit.Parent is { } p && ChainHasGlobalUse(p))
        {
            var outer = new ModuleType(p.ClassName);
            var walk = b.Call(new MethodRef(outer, "__RunGlobalUse", [str], flag, false, 0), b.Load(b.FieldAt(b.Load(b.ThisAt(self)), new FieldRef(self, MemberNames.OuterField, outer, false))), File());
            body.Add(b.Commented(b.Return(walk), "continue outward (§2023:14.9.49.4 GR4b)"));
        }
        else body.Add(b.Commented(b.Return(b.Constant(flag, false)), "outermost source element reached — no qualifying GLOBAL declarative (GR4b)"));
        return b.Stamp(new MethodDecl("__RunGlobalUse", [b.Stamp(new ParameterDecl("__f", str, Nullability.Oblivious, null))], flag, Nullability.Oblivious, false,
            Visibility.Public, b.Block([.. body]), []));
    }
}
