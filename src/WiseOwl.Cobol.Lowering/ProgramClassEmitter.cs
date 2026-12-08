// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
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
using System.Collections.Immutable;

namespace WiseOwl.Cobol.Lowering;

using static WiseOwl.Cobol.Lowering.Emit.EmitText;
/// <summary>
/// ⛔ ONE PROGRAM'S INSTANTIABLE CLASS (kb/Work PB6286; DESIGN-architecture-review §8.3, its ProgramEmitter row; design D3/D4): its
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
    private readonly CallUnitState _callState;
    private readonly OoEmitter _oo;
    private readonly ActivatedFormalEmitter _formals;

    internal ProgramClassEmitter(ProgramEmitter owner, DispatchState dispatchState, EcState ecState, CallUnitState callState,
        OoEmitter oo, ActivatedFormalEmitter formals)
    {
        _owner = owner;
        _dispatchState = dispatchState;
        _ecState = ecState;
        _callState = callState;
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
        _owner.BeginUnit(w, data, unit.Places, unit.Parent, QualifiedClassName(unit));
        var places = _owner.Current.Places;
        _callState.SelfPath = unit.RegistryKey;
        _callState.ReturningPlace = data.Linkage.Returning is { } ret ? places.Of(ret) : null;
        // §2023:8.8.4.8.4 GR1c forwarding (kb/Work PB165) — of this unit's own formals AND of every container formal it sees
        // as a GLOBAL name, whose forward passes on the same carrier, presence and argument area (kb/Work PB2096).
        _callState.Formals = [.. data.Linkage.Formals, .. unit.InheritedFormals];
        _ecState.UnitHasF3 = unit.Bound.Declaratives?.Any(d => d.EcEntries is not null) ?? false;   // → __EcDispatch exists
        _ecState.UnitHasF3Perform = unit.Bound.Ec?.HasF3Perform ?? false;   // → __EcPerform + the F3-frame interceptor (§2023:14.9.28)
        _ecState.UnitHasF4 = unit.Bound.Declaratives?.Any(d => d.Eo is not null) ?? false;   // → __EcObjDispatch exists (EC-OO F4)
        // §2023:7.3.21.4 GR1 — this program or function's automatic propagation (kb/Work PB1119), read at its fatal default.
        _ecState.Propagation = AutomaticPropagation.Of(data.UnitChecking.AutomaticPropagation, inMethod: false);
        // §2023:14.6.13.1.5 GR1 and GR2 (its EXIT or GOBACK arm) — this element's header RAISING census (kb/Work PB1121), read by every GOBACK /
        // EXIT … RAISING LAST EXCEPTION and by the activator's pickup, PROPAGATE ON or not.
        _ecState.PdRaisingObjectCsTypes = EcState.RaisingObjectCsTypes(unit.RaisingObjects);
        // A containing program with USE … GLOBAL declaratives makes this unit's I-O hooks walk outward on a
        // no-local-match (ISO §2023:14.9.49.4 GR4b) — consumed by EmitDispatcher/EmitUseMachinery.
        _dispatchState.OuterGlobalUse = ChainHasGlobalUse(unit.Parent);
        _dispatchState.OuterClass = unit.Parent is { } parent ? QualifiedClassName(parent) : null;

        // Per-formal carrier shape, resolved once: a carrier-resident formal aliases per access; an AREA formal (a
        // group / redefined / addressed one) is laid over its argument's cell, and its crossing names the carrier it
        // is FILLED from when the argument has no cell (kb/Work PB2087) — a variable-length group formal's is its
        // §2023:8.5.1.12 component carrier (kb/Work PB2094).
        var formals = data.Linkage.Formals
            .Select(f =>
            {
                // A CARRIER-RESIDENT formal has no Place (its storage IS the carrier's Value), so it is classified from its
                // own DataItem; a non-resident formal whose item resolves to NO place keeps the character arm, whose copy-in
                // stages the existing loud — an unresolvable formal must not acquire a silently-typed cell (kb/Work PB663).
                Place? place = f.CarrierResident ? null : places.Of(f.Item);
                var crossing = f.CarrierResident ? ActivationCrossing.Of(f.Item)
                    : place is null ? CallCrossing.Text
                    : ActivationCrossing.Of(place);
                return (Formal: f, Place: place, Crossing: crossing, Carrier: ActivatedFormalEmitter.FormalCarrierType(f, crossing));
            })
            .ToList();

        var b = _owner.Current.Ctx.Tree!.Builder;
        using var shell = b.Family(EmitFamily.ProgramShell);
        // The members in declaration order (kb/Work PB6902): the shell's own fields are nodes, and each run of members an emitter still writes as text is recorded in place
        // between them (a class-body door), so the class is written in the order it always was.
        var members = ImmutableArray.CreateBuilder<EmitMember>();
        FieldDecl Field(string name, EmitType type, bool isStatic = false, bool isReadOnly = false) =>
            b.Stamp(new FieldDecl(name, type, type is ModuleType ? Nullability.NotNull : Nullability.Oblivious, isStatic, isReadOnly, Visibility.Private, []));
        var flag = new PrimitiveType(Primitive.Boolean);
        var self = new ModuleType(QualifiedClassName(unit));
        var program = (RuntimeType)RuntimeRefs.Types.ICobolProgram;
        // the containing program's instance (GLOBAL storage lives there, ISO §2023:13.18.27)
        if (unit.Parent is { } container)
        {
            var outer = new ModuleType(QualifiedClassName(container));
            members.Add(Field("__outer", outer, isReadOnly: true));
            // its constructor, which stores the instance (the registrar's factory passes it)
            var instance = b.Stamp(new ParameterDecl("__o", outer, Nullability.NotNull, null));
            members.Add(b.Stamp(new ConstructorDecl([instance], Visibility.Public, b.Block(
                b.Do(b.Store(b.FieldAt(b.Load(b.ThisAt(self)), new FieldRef(self, "__outer", outer, false)), b.Load(b.ParamAt(0, "__o", outer))))))));
        }
        // true during a CALL activation: EXIT PROGRAM is CONTINUE otherwise (ISO §2023:14.9.14.4 GR2)
        members.Add(Field("__asCalled", flag));
        // The guard's storage duration IS the connector's scope (kb/Work PB168): §2023:14.6.2.3.2 action 3 puts internal connectors in no open mode only when data
        // enters the INITIAL state (for a non-INITIAL unit's static data that is cases 1 to 3), and §2023:14.6.2.3.3 keeps them LAST-USED otherwise. A RECURSIVE unit's
        // fresh per-activation instances therefore share ONE registration (static; __ResetStatics returns it to false on the initial-state cases), while an INITIAL
        // or canceled unit re-registers per fresh instance.
        if (data.Files.Declared.Count > 0) members.Add(Field("__filesRegistered", flag, isStatic: data.UnitStaticWs));
        // The report ENGINES are per-INSTANCE objects with their own per-INSTANCE guard (the PB168 review fleet caught them riding the sometimes static registration
        // guard: a RECURSIVE unit's second activation skipped the block and NRE'd on a null __RPT_n). One guard per scope.
        if (data.Reports.Declared.Count > 0) members.Add(Field("__reportsConstructed", flag));

        var run = w.OpenMembers();
        // The OBJECT-COMPUTER members — __COLLATE / __COLLATE_NAT / the __CLASSIFY field — from the ONE helper the OO
        // emitter shares (kb/Work PB111: a CLASS-ID with either clause used to be a CS0103 on its emitted methods).
        ObjectComputerEmit.EmitMembers(data, w, classificationField: true);

        foreach (var bridge in unit.Bridges)
        {
            // The container's member of the same name, reached through the bridge's anchor (kb/Work PB4320).
            string target = PlaceRenderer.Anchored(bridge.Anchor, bridge.MemberClrName);
            switch (bridge.Kind)
            {
                case CallBridgeKind.Presence:
                    w.Line($"private bool {bridge.MemberClrName} => {target};   // a GLOBAL formal's omitted-argument presence (ISO §2023:8.8.4.8.4 GR1; kb/Work PB971)");
                    continue;
                case CallBridgeKind.Cell:
                    w.Line($"private StorageCell {bridge.MemberClrName} => {target};   // the cell behind a GLOBAL cell-backed item of a containing program (ISO §2023:13.18.27.4 GR2; kb/Work PB1009)");
                    continue;
            }
            string type = bridge.Kind switch
            {
                CallBridgeKind.Index => "long",
                CallBridgeKind.Backing => "string",
                CallBridgeKind.Address => "ManagedPointer",
                CallBridgeKind.ArgumentArea => $"{nameof(CellPointer)}?",
                // The carrier's cell type is the formal's own crossing form — the ONE dispatch the container
                // declares it with (a resident formal has no Place, so it classifies from its DataItem).
                CallBridgeKind.Carrier => $"ManagedPointer<{ActivatedFormalEmitter.FormalCarrierType(bridge.Formal!, ActivationCrossing.Of(bridge.Formal!.Item))}>",
                _ => bridge.Item!.Occurs is not null ? bridge.Item.EmitElementType() + "[]" : bridge.Item.EmitElementType(),
            };
            w.Line($"private ref {type} {bridge.MemberClrName} => ref {target};   // GLOBAL item of a containing program (ISO §2023:13.18.27.4 GR2 — container storage, contained visibility)");
        }
        _oo.EmitExternalBackings(data, w);

        // ONE DataEmitter per program class: it emits the data fields, and the same instance (its PhysicalModel memo
        // included) composes the formals' unbound seeds below and in the Call method. A second instance would build
        // the physical model again for every program (DeepNestingTests pins one model per program; kb/Work PB2671).
        var dataEmitter = new DataEmitter(_owner.Current.Ctx);
        dataEmitter.Emit();
        // BASED bridges + ADDRESS-OF cells — the ONE renderer the OO type-half shares (kb/Work PB956). AFTER the
        // data fields: a RECURSIVE unit's cell is STATIC, and C# runs static field initializers in TEXTUAL order,
        // so a cell declared above the NumProfile fields its seed image reads encoded every numeric leaf through a
        // still-default profile — the type initializer threw (measured: a RECURSIVE program's ADDRESS-OF-taken
        // `01 R. 05 N PIC 9.` failed before its first statement; kb/Work PB2087 made every group such a program
        // passes by reference one).
        _oo.EmitPointerBackings(data, w);

        foreach (var (f, _, crossing, carrier) in formals)
        {
            // An AREA formal's carrier IS its class's implicit data-address pointer, which EmitPointerBackings
            // declared above with the class's deref bridge (kb/Work PB2087); only its presence member is its own.
            if (f.IsArea)
            {
                if (f.Item.OmittedGuard is { } aog)
                    w.Line($"private bool {aog.Presence} => {f.CarrierField}.IsNull;   "
                        + "// the omitted-argument condition of this formal (ISO §2023:8.8.4.8.4 GR1; §2023:14.9.4.4 GR11)");
                continue;
            }
            // The UNBOUND seed (ISO §2023:13.7.4 GR3 and GR5 — a linkage item referenced outside an activation that
            // supplied it; docs/CONFORMANCE.md DOC-A.1-116). Native AND Managed default through the item's OWN
            // PicInfo.DefaultInitializer (0L / 0UL / (Int128)0 / (UInt128)0 / ManagedPointer.Null /
            // ProgramPointer.Null / FunctionPointer.Null / null), so the cell type and the seed cannot drift
            // (kb/Work R12 + PB663 — the managed seed IS §2023:13.18.63's initial state for its class). A character
            // carrier seeds the CATEGORY-DEFAULT value of its description with no VALUE applied
            // (DataEmitter.UnboundFormalCarrier — the carrier's shape of the one unbound value an AREA formal's
            // record-shaped cell takes too, DataEmitter.UnboundFormalRecord; kb/Work PB2671): spaces for a character item, the zero ENCODING for an image-stored numeric of any usage — a
            // space image read as binary or packed data is a nonzero, invalid value — and EMPTY for a
            // dynamic-length item (§2023:14.6.2.3.2 GRL2.7: "The length of each dynamic-length elementary item that is
            // specified without a VALUE clause is set to zero"). A variable-length carrier seeds EMPTY — a
            // space image of its collapsed width would be a wrong-shaped value, not a benign one (kb/Work PB204).
            string init = crossing switch
            {
                CallCrossing.Native or CallCrossing.Managed
                    => $"ManagedPointer<{carrier}>.Cell({f.Item.Pic!.DefaultInitializer})",
                CallCrossing.VarGroup => $"ManagedPointer<{carrier}>.Cell({RuntimeApi.VarGroupEmpty})",
                _ => $"ManagedPointer<string>.Cell({dataEmitter.UnboundFormalCarrier(f.Item, Math.Max(1, f.Item.ImageWidth))})",
            };
            w.Line($"private ManagedPointer<{carrier}> {f.CarrierField} = {init};   "
                + $"// LINKAGE formal #{f.Position + 1} — the caller-storage carrier (ISO §2023:13.7.1; design D1)");
            // the argument's storage area this formal occupies, passed on by a forward (ISO §2023:14.2.3 GR8; kb/Work PB2089)
            if (f.KeepsArgumentArea)
            {
                members.Add(run.Close());
                members.Add(b.Stamp(new FieldDecl(f.ArgumentAreaField, RuntimeRefs.Types.CellPointer, Nullability.Nullable, false, false, Visibility.Private, [])));
                run = w.OpenMembers();
            }
            // The presence member every guarded reference to this formal reads (kb/Work PB971): Uid-keyed, so
            // a contained program's GLOBAL bridge of it (BinderDriver) cannot collide with its own formals.
            if (f.Item.OmittedGuard is { } og)
                w.Line($"private bool {og.Presence} => {f.CarrierField}.IsNull;   "
                    + "// the omitted-argument condition of this formal (ISO §2023:8.8.4.8.4 GR1; §2023:14.9.4.4 GR11)");
        }
        w.Line();

        _formals.EmitCallMethod(unit, formals, dataEmitter, _owner.Current.Ctx, w);
        // ⛔ THE MAIN-PROGRAM ENTRY BINDS NO FORMAL (ISO §2023:13.7.4 GR3 and GR5; docs/CONFORMANCE.md DOC-A.1-116; kb/Work
        // PB2671): an AREA formal no earlier Call laid over an argument still holds its class's never-set NULL
        // data-address pointer, so it takes the same category-default cell an omitted argument gives it
        // (DataEmitter.AreaFormalShape) — the value an elementary formal's carrier is declared with above — instead
        // of failing its first reference with
        // EC-DATA-PTR-NULL. A pointer an earlier Call set is kept: the formal still refers to what it bound.
        var unboundAreas = formals.Where(x => x.Formal.IsArea).Select(x => x.Formal).ToList();
        bool describes = OoEmitter.WantsExternalDescribes(data);
        members.Add(run.Close());
        var activate = ImmutableArray.CreateBuilder<EmitStmt>();
        if (unboundAreas.Count > 0)
        {
            // the adaptation is the formals' text (RuntimeApi.ArgAdaptUnboundArea over DataEmitter.AreaFormalShape), a run of statements inside the node
            var adapt = w.OpenStatements();
            foreach (var f in unboundAreas)
            {
                var (shape, fresh) = dataEmitter.AreaFormalShape(f.Item);
                w.Line($"{f.CarrierField} = {RuntimeApi.ArgAdaptUnboundArea(f.CarrierField, f.Item.Class!.Width, shape, fresh)};");
            }
            activate.Add(adapt.Close());
        }
        // §2023:14.8.4: the main-program activation registers its external descriptions too (the ACTIVATOR mask is zero there, store-only). A CALLed activation gets
        // it from the activation BOUNDARY, which calls DescribeExternals() before Call() (§2023:14.9.4.4 GR3e precedes GR3g; kb/Work PB233).
        if (describes) activate.Add(b.Do(b.Call(new MethodRef(self, "DescribeExternals", [], VoidType, false, 0), b.Load(b.ThisAt(self)))));
        activate.Add(b.Do(b.Call(ActivateBody(unit), b.Load(b.ThisAt(self)))));
        members.Add(b.Stamp(new MethodDecl("Activate", [], VoidType, Nullability.Oblivious, false, Visibility.Private, b.Block(activate.ToImmutable()), [], program)));
        run = w.OpenMembers();
        if (describes)
            _oo.EmitExternalDescribes(data, unit.RegistryKey, "public void DescribeExternals()", $"{data.UnitChecking.ExternalCheckMask}", w);
        // The INSTANCE-owned ADDRESS-OF cells (WORKING-STORAGE of a non-recursive program) end when the instance is
        // discarded — an INITIAL program's activation exit, any other program's CANCEL (ISO §2023:8.6.4; ICobolProgram.
        // EndStorage; kb/Work PB1216). Emitted only when the unit owns such a cell (zero scaffolding). §2023:8.6.4 / §2023:8.6.5: the instance's storage ends, and
        // pointers into it are no longer valid (§2023:13.18.5.4 GR4). Each cell is an instance field (CellLifetime.Instance, OoEmitter.EmitPointerBackings).
        var instanceCells = data.CellFieldsOf(CellLifetime.Instance).ToList();
        if (instanceCells.Count > 0 || _owner.Current.Transactions.NeedsEndStorage)
        {
            members.Add(run.Close());
            var storageEnd = RuntimeRefs.Types.StorageEnd;
            var why = b.Load(b.ParamAt(0, "__why", storageEnd));
            var end = ImmutableArray.CreateBuilder<EmitStmt>();
            foreach (string cell in instanceCells)
                end.Add(b.Do(b.Call(RuntimeRefs.StorageCell.End, b.Load(b.FieldAt(b.Load(b.ThisAt(self)), new FieldRef(self, cell, RuntimeRefs.Types.StorageCell, false))), why)));
            // a canceled or returned-INITIAL element's APPLY COMMIT clause (kb/Work PB3338): the transactions' text
            var retire = w.OpenStatements();
            _owner.Current.Transactions.EmitRetire(w);
            if (retire.Close() is { Recording.IsEmpty: false } retired) end.Add(retired);
            members.Add(b.Stamp(new MethodDecl("EndStorage", [b.Stamp(new ParameterDecl("__why", storageEnd, Nullability.Oblivious, null))], VoidType, Nullability.Oblivious,
                false, Visibility.Public, b.Block(end.ToImmutable()), [])));
            run = w.OpenMembers();
        }
        _owner.Current.Transactions.EmitMembers(w);
        _owner.Current.Communication.EmitMembers(w);
        // The implicit CLOSE of a CANCEL (§2023:14.9.5.4 GR9; §1985:X.5.3.4 GR10), which an INITIAL program's return
        // also executes (§2023:14.9.18.4 GR2; §1985:X.5.4.4 GR3). It is THE ONE CLOSE an explicit CLOSE is, reached
        // through SequentialIoEmitter.EmitImplicitClose, so it stores the I-O status as every CLOSE does (kb/Work PB5847).
        members.Add(run.Close());
        var closes = ImmutableArray.CreateBuilder<EmitStmt>();
        foreach (var file in data.Files.Declared)
            // CANCEL closes INTERNAL connectors only (§2023:14.9.5.4 GR9); an EXTERNAL connector persists
            // (GR8 / §2023:13.18.22.4 GR4a). An SD is not a file connector at all — it never registers
            // (the same skip every registration/IO loop takes), so closing it would Require() a
            // name the registry cannot hold. Each CLOSE is the sequential I-O emitter's text, a run inside the node.
            if (!file.IsExternal && !file.IsSortMerge)
            {
                var close = w.OpenStatements();
                _owner.Current.SeqIo.EmitImplicitClose(file);
                closes.Add(close.Close());
            }
        members.Add(b.Stamp(new MethodDecl("CloseFiles", [], VoidType, Nullability.Oblivious, false, Visibility.Public, b.Block(closes.ToImmutable()), [])));
        run = w.OpenMembers();
        // §2023:14.6.13.1.4 #3 for a condition raised at a RUNTIME site: the ABI face of this unit's Format-3
        // selection, so the raise site — which has no statement-level node to hang a dispatch on — reaches
        // the declaratives of the ACTIVATION that is executing (kb/Work PB367b; the activation boundary in
        // ProgramTable installs it). A unit with no F3 machinery emits nothing and takes the interface
        // default's "no qualifying declarative", which is what keeps the zero-scaffolding invariant.
        if (_owner.Current.Ec.UnitHasDispatchFunnel)
            w.Line($"int {RuntimeApi.Access.INonfatalSelectorNonfatalDispatch}(string __ec) => {_owner.Current.Ec.EcDispatchExpr("__ec", "\"\"")};"
                + "   // ISO §2023:14.6.13.1.4 #3 / §2023:14.9.49.4 GR3");
        // A COBOL-85 element's intrinsic argument that breaks its function's argument rules terminates the run unit
        // (§1989:A.2.2 p3: the result is undefined; §1993:p.B-46 allows termination; kb/Work PB6019). The activation
        // boundary installs this for the activation; a later edition emits nothing and raises EC-ARGUMENT-FUNCTION.
        if (unit.IsCobol85Element)
        {
            members.Add(run.Close());
            members.Add(b.Stamp(new PropertyDecl("IsCobol85", flag, Nullability.Oblivious, false, Visibility.Private,
                b.Block(b.Return(b.Constant(flag, true))), program)));
            run = w.OpenMembers();
        }
        if (unit.Children.Count > 0 && ChainHasGlobalUse(unit))
        {
            members.Add(run.Close());
            members.Add(EmitRunGlobalUse(unit, b));
            run = w.OpenMembers();
        }
        // The Format-2 half of §2023:14.9.49.4 GR4 (kb/Work PB369): per visible report, the selector its GENERATE
        // and TERMINATE statements hand the engine. Emitted BEFORE the dispatcher, which emits the statements.
        _owner.Current.ReportWriter.EmitBeforeReportingSelectors(unit, w);
        w.Line();
        members.Add(run.Close());

        // the dispatcher's declarations (kb/Work PB6906); a program with no paragraph has nothing to dispatch: its activation is an empty method
        if (unit.Bound.Paragraphs.Count > 0) members.AddRange(_owner.Current.Dispatch.EmitDispatcher(unit.Bound, w));
        else members.Add(b.Stamp(new MethodDecl("__Activate", [], VoidType, Nullability.Oblivious, false, Visibility.Public, b.Block(), [])));

        // the contained programs, each beginning its own unit, so after this class's members are recorded
        foreach (var child in unit.Children) members.Add(EmitProgramClass(child, w));
        return b.Stamp(new TypeDecl(unit.ClassName, TypeDeclKind.SealedClass, Visibility.Internal, [program], members.ToImmutable(), []));
    }

    private static readonly EmitType VoidType = new PrimitiveType(Primitive.Void);

    /// <summary>The class's own activation, <c>__Activate()</c>, which the dispatcher (or the empty body of a program with no paragraph) declares.</summary>
    private static MethodRef ActivateBody(BoundUnit unit) => new(new ModuleType(QualifiedClassName(unit)), "__Activate", [], VoidType, false, 0);

    /// <summary>The qualified name of <paramref name="u"/>'s program class in the module (<c>Outer.Inner</c>: a contained program's class is nested in its container's).</summary>
    internal static string QualifiedClassName(BoundUnit u) => u.Parent is { } p ? $"{QualifiedClassName(p)}.{u.ClassName}" : u.ClassName;

    /// <summary>True when <paramref name="u"/> or any of its containers declares a FORMAT 1 <c>USE GLOBAL AFTER …</c>
    /// declarative (ISO §2023:14.9.49.4 GR4b — the containment chain a contained program's I-O check walks outward). A
    /// Format-2 <c>USE GLOBAL BEFORE REPORTING</c> is GR4's other half and has its own walk, the per-report selector
    /// (<c>ReportWriterEmitter.EmitBeforeReportingSelectors</c>; kb/Work PB369) — it never reaches an I-O check.</summary>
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
        // edition-invariant — the determination is written there (kb/Work PB344).
        // ⛔ __RunUse CAN NEVER HAND A RESUME ACTION BACK HERE, SO THERE IS NOTHING TO DISCARD (kb/Work PB1160).
        // Every declarative this selector can run is a GLOBAL one (globalOnly). A RESUME written in it is
        // refused (§2023:14.9.33.3 SR2), and a RESUME in a procedure it PERFORMs is executed "within the scope of
        // execution of a global declarative", which ISO §2023:14.9.33.4 GR1 makes "the equivalent of the execution
        // of a CONTINUE statement" — EcEmitter.EmitResume renders that as a no-op while this program's
        // __useActive[global ids] is set, so the action is never produced. That is the rule's REALIZATION; it
        // is not this call site's decision, and a declarative's action is not "discarded by GR1" (the raiser
        // is not what GR1 is about — kb/Work PB368 answered that question, not this one). __IoCheck's LOCAL
        // tier, which does hand the action back, is kb/Work PB141.
        var body = new List<EmitStmt>(UseTierEmitter.EmitScopeTiers(b, decls, File, self,
            i => [b.Do(_dispatchState.RunUseNode(b, self, i, decls[i].Range, _ecState.Active)), b.Return(b.Constant(flag, true))], globalOnly: true));
        if (unit.Parent is { } p && ChainHasGlobalUse(p))
        {
            var outer = new ModuleType(QualifiedClassName(p));
            var walk = b.Call(new MethodRef(outer, "__RunGlobalUse", [str], flag, false, 0), b.Load(b.FieldAt(b.Load(b.ThisAt(self)), new FieldRef(self, "__outer", outer, false))), File());
            body.Add(b.Commented(b.Return(walk), "continue outward (§2023:14.9.49.4 GR4b)"));
        }
        else body.Add(b.Commented(b.Return(b.Constant(flag, false)), "outermost source element reached — no qualifying GLOBAL declarative (GR4b)"));
        return b.Stamp(new MethodDecl("__RunGlobalUse", [b.Stamp(new ParameterDecl("__f", str, Nullability.Oblivious, null))], flag, Nullability.Oblivious, false,
            Visibility.Public, b.Block([.. body]), []));
    }
}
