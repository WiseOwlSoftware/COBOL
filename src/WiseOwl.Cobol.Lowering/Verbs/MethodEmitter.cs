// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.DataDivision;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// ⛔ ONE METHOD DEFINITION AS A C# METHOD (ISO §2023:11.7; deep-dive D3/D6/D7/D8): its signature by the one method ABI (<see cref="OoSignatureNodes"/>), its activation (the match, the
/// stack, the external items, the module frame, the LINKAGE and LOCAL-STORAGE roots as locals), its statements in a dispatcher of its own, and what it hands back. One instance per
/// class half, over the half's collaborators.
/// </summary>
internal sealed class MethodEmitter(EmitContext ctx, PlaceTable places, MethodBoundary boundary, MethodSlotEmitter slots, ResultLengthNodes lengths, ConditionRaiseEmitter raises, SequentialIoEmitter seqIo,
    ClauseSubscriptMembers clauseSubscripts, ReportWriterEmitter reportWriter, DispatchEmitter dispatcher, DeclarativeDispatchEmitter declaratives, DispatchState dispatch, EcState ecState)
{
    private static readonly PrimitiveType Str = new(Primitive.String);
    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly PrimitiveType Bool = new(Primitive.Boolean);
    private static readonly PrimitiveType Long = new(Primitive.Int64);

    /// <summary>
    /// Emit one METHOD-ID as a real typed C# method (slice 2 — deep-dive D3/D6/D7/D8): every formal arrives as its
    /// argument's carrier, area and presence flag (<see cref="OoSignatureNodes"/>) and OCCUPIES the argument's storage
    /// (§2023:14.2.3 GR8) — a resident formal through its carrier, an area formal laid over the argument's
    /// cell; the other LINKAGE/LOCAL-STORAGE roots are locals (LOCAL-STORAGE re-initializes each activation, §2023:8.6.4), the
    /// method's paragraph slice is a LOCAL-FUNCTION dispatcher (<c>__MDispatch</c> — it captures the locals by
    /// reference, so PERFORM recursion and the implicitly-RECURSIVE method rule, §12032/:12032, are structural), and
    /// the RETURNING local is the C# return value (§2023:14.9.23.4 GR8). D7: <c>virtual</c> by default. The exit-bounded
    /// slice is the trap-#4 guard.
    /// </summary>
    /// <para>With <paramref name="superTarget"/> the body renders under that NON-virtual name instead, a SUPER TARGET
    /// (<see cref="OoClassSymbol.SuperTargets"/>), and the method's slot is <see cref="MethodSlotEmitter.SuperTargetSlot"/>.</para>
    public MethodDecl EmitMethod(BoundProgram bound, OoMethodSymbol m, BoundMethod boundMethod, DataEmitter fields, MethodRecord? record,
        string? superTarget = null)
    {
        var tree = ctx.Tree!;
        string name = superTarget ?? m.ClrName;
        // The method's declaration (kb/Work PB7251 wave D): the one method ABI's signature (OoSignatureNodes), its slot in the type (SlotOf; a SUPER target is a direct,
        // non-virtual method), and with the method's repository record its attributes (DESIGN-external-repository §6.2).
        var (slot, overridden) = superTarget is null ? slots.SlotOf(m) : (MethodSlot.Direct, (MethodRef?)null);
        if (m.PropertySubject is { } subject) return Accessor(subject, m, slot, overridden, name, record, matches: superTarget is null);
        // The body is nodes of the object-oriented statements family (kb/Work PB7003), and of each family its statements and selection machinery build.
        var b = tree.Builder;
        using var family = b.Family(EmitFamily.ObjectOrientedStatements);
        var parameters = OoSignatureNodes.Parameters(b, m, record);
        // The body reads and stores the method's parameters as locals, one per parameter (Closures.Body makes them the parameters).
        var parameterLocals = parameters.Select(p => b.NewLocal(p.Name, p.Type)).ToImmutableArray();
        tree.Places.DeclareParameters(parameterLocals);   // a place of the body reads a formal's presence, and the area a forwarded formal passes on, by name
        EmitExpr Parameter(int index) => b.Load(b.LocalAt(parameterLocals[index]));
        int FormalIndex(OoFormal f)
        {
            for (int i = 0; i < m.Binding!.Formals.Count; i++)
                if (ReferenceEquals(m.Binding!.Formals[i], f)) return i;
            throw new InvalidOperationException($"OO method: '{f.Item.CobolName}' is no formal of '{m.Name}'");
        }
        // A trailing parameter is found by its name: which of the others follow it depends on the method.
        EmitExpr Trailing(string name) => Parameter(OoSignatureNodes.TrailingIndex(parameters, name));
        EmitExpr Carrier(OoFormal f) => Parameter(3 * FormalIndex(f));
        EmitExpr Area(OoFormal f) => Parameter(3 * FormalIndex(f) + 1);
        EmitExpr Omitted(OoFormal f) => Parameter(3 * FormalIndex(f) + 2);
        EmitExpr Present(OoFormal f) => b.Unary(UnaryOp.Not, Omitted(f));
        EmitExpr CarrierValue(OoFormal f) => b.Call(RuntimeRefs.ManagedPointer_1.get_Value.On(OoSignatureNodes.FormalCrossingType(f.Item)), Carrier(f));
        // A variable-length group's carrier has the length the invoking element gave it, which this method's may differ from (§2023:9.3.8.2.3).
        EmitStmt StoreCarrier(OoFormal f, EmitExpr value) => OoSignatureNodes.VarGroupCarried(f.Item) ? b.Do(b.Call(RuntimeRefs.VarGroupConversion.StoreBack, null, Carrier(f), value)) : b.Do(b.Call(RuntimeRefs.ManagedPointer_1.set_Value.On(OoSignatureNodes.FormalCrossingType(f.Item)), Carrier(f), value));
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        // ⛔ THE METHOD IS ITS OWN SOURCE ELEMENT: its declaratives, handlers,
        // automatic propagation, header RAISING census and formals are in force for its whole body, over the class half's,
        // and the end of this block restores the half's by construction (ElementEmissionScope.OfMethod).
        using var methodElement = ctx.EnterElement(ElementEmissionScope.OfMethod(ctx.Element, m, boundMethod, bound));
        // The names as their METHOD-ID and CLASS-ID paragraphs write them: what MODULE-NAME returns, as it returns a program's
        // PROGRAM-ID (§2023:15.65.4 RV4; docs/CONFORMANCE.md DOC-A.1-135).
        var methodName = b.Constant(Str, m.Name);
        var className = b.Constant(Str, m.Owner.Name);
        // GR7b's other half first: the method the object's class binds is this one, or no method is found (§2023:9.3.6 6)).
        if (superTarget is null) body.AddRange(slots.Matched(b, m, () => Trailing(OoSignatureNodes.InvocationParam)));
        // §2023:14.9.23.4 GR7b: "If the method is not found or the resources necessary to execute the
        // method are not available, the EC-OO-METHOD exception condition is set to exist, the method invocation is not
        // successful" — the resource is the stack the activation needs (ActivationStack), asked first, as GR7 b)
        // precedes d). Here, in the body, for the reason the frame push below is: a method is reached by a typed direct
        // call, by __CobolInvoke and by an inline invocation, and this is the one place all three pass through.
        body.Add(b.Commented(b.Do(b.Call(RuntimeRefs.ActivationStack.RequireForMethod, null, methodName, className)), "§2023:14.9.23.4 GR7 b) — the activation's stack"));
        // §2023:14.9.23.4 GR7d BEFORE e): the external items are checked as part of the ACTIVATION ATTEMPT, so a
        // violation leaves before control is transferred — no module-stack frame, no storage seeded, no statement
        // run ("the method invocation is not successful").
        if (ExternalDescriptionEmitter.MethodExternalCheck(ctx, b, m) is { } extCheck)
            body.Add(b.Commented(b.Do(extCheck), "§2023:14.9.23.4 GR7 d) — the method activation's §2023:14.8.4 external-item check"));
        // ⛔ THE METHOD IS A RUNTIME ELEMENT AND MUST APPEAR ON THE MODULE-NAME STACK.
        // §2023:15.65.4 RV5 names the four activation mechanisms outright — "This may be by a CALL statement, an
        // INVOKE statement, a function reference, or an inline invocation" — so inside a method ACTIVATING returns the
        // invoker, CURRENT the class and STACK the full chain.
        // The push is HERE, not at the INVOKE site, because a method is reached by a typed direct call, by the
        // universal __CobolInvoke switch, and by an inline invocation — one mechanism, not three arms.
        // Frame = (method name, declaring class as the compilation unit's outermost element, not nested), so
        // r7 CURRENT yields the class, r5 ACTIVATING the invoker, and r9 STACK the full chain.
        var stack = b.NewLocal("__ms", RuntimeRefs.Types.ModuleStack);
        EmitExpr Stack() => b.Load(b.LocalAt(stack));
        body.Add(b.LocalDecl(stack, b.Call(RuntimeRefs.CobolModule.get_Stack, null)));
        body.Add(b.Commented(b.Do(b.Call(RuntimeRefs.ModuleStack.PushMethod, Stack(), methodName, className,
                b.Constant(new PrimitiveType(Primitive.Int32), ctx.Data.DialectLevel))),
            "§2023:15.65.4 RV5 — INVOKE is an activation; §2023:8.6.6: a method is always recursive"));
        // ⛔ THE METHOD'S OWN OPTIONS AND LOCAL-STORAGE ROOTS GOVERN ITS LOCAL-STORAGE INITIAL STATE:
        // §2023:13.6.4 GR2 sends LOCAL-STORAGE to §2023:11.9.10, whose GR2 applies the OPTIONS INITIALIZE clause of the source
        // element — this method's own OPTIONS paragraph, else the class's (§2023:11.9.4 GR1) — to "the storage allocated
        // for" the sections it names. The class half's data model carries the class-level clause only and no method
        // roots, so both are swapped in for EVERY initializer of the activation — the cell seeds below (an ADDRESS-OF-taken record's cell has no other
        // initializer), the LOCAL-STORAGE locals and the method body (the options scope is closed after the body, the activation roots after the locals).
        var methodOptions = m.MethodOptions is { } own ? ctx.Options.Push(own) : (Scoped<OptionsModel>.RestoreScope?)null;
        var savedActivationRoots = ctx.ActivationLocalRoots;
        ctx.ActivationLocalRoots = m.Binding!.LocalRoots;
        // The per-ACTIVATION data-pointer members: save the activator's, start this activation
        // fresh, and restore in the activation's finally — so a recursive INVOKE on the same object neither
        // inherits nor clobbers its caller's based address or LOCAL-STORAGE cell (§2023:8.6.4; §2023:8.6.5).
        var ptrSeeds = ObjectCellEmitter.ActivationPointerSeeds(ctx, b, tree.Self, ctx.Data, [.. m.Binding!.LocalRoots, .. m.Binding!.LinkageRoots, .. m.Binding!.Temporaries]).ToList();
        var (ptrEntry, ptrExit) = ActivationPointerSeed.Around(b, ptrSeeds);
        body.AddRange(ptrEntry);
        // An AREA formal's carrier is its class's data-address pointer, one of the seeds above (FormalCarrier.AreaPointerName).
        EmitPlace AreaPointer(OoFormal f) => (ptrSeeds.FirstOrDefault(s => s.Member.Name == f.AreaPointerClrName)
            ?? throw new InvalidOperationException($"OO method: the area formal '{f.Item.CobolName}' has no per-activation data-address pointer '{f.AreaPointerClrName}'")).At(b);
        EmitExpr Fresh(OoFormal f) => b.Unary(UnaryOp.Not, new ConditionNodes(b).ReferenceEquals(b.Load(AreaPointer(f)), Area(f)));
        // The ACTIVATION's nonfatal selector (the method twin of ProgramTable's install): a
        // condition raised at a RUNTIME site while this method executes selects over THIS method's declaratives
        // (§2023:14.9.49.4 GR4a), never its invoker's. Installed on the method's own frame where its selection is in
        // scope (below); the frame's pop in the activation's finally hands back the invoker's. Only an
        // EC-model group raises through it.
        bool nfInstall = ecState.Active && (m.Binding!.EntryPc <= m.Binding!.EndPc || boundMethod.Declaratives.Count > 0);
        // The activation: its storage, its statements, its copy-out and its RETURNING delivery, in a try whose finally ends it.
        var activation = ImmutableArray.CreateBuilder<EmitStmt>();
        if (ctx.Data.Configuration.Classification is { } cls)
            // The class's CHARACTER CLASSIFICATION, resolved at THIS method's activation (ISO §2023:12.3.6.4 GR8; §2023:14.6.6 GR2 —
            // a method is a runtime element) into a local the method's dispatch local function captures.
            activation.Add(ObjectComputerEmit.ClassificationLocal(tree, cls));
        // The temporaries the method's statements hold values in: this activation's own, so an activation a statement starts, of this method included, leaves them alone (§2023:9.3.4).
        activation.AddRange(fields.TemporaryLocals(m.Binding!.Temporaries));
        // LINKAGE roots → locals: a formal seeds from its parameter (copy-in; the copy-out below realizes
        // the BY REFERENCE write-through at the method boundary); the RETURNING item and unattached
        // entries start at their initial state (§2023:14.2.3 GR6 — callee-allocated). An OMITTED formal
        // (its presence flag true — §2023:14.9.23.4 GR9) has no argument to copy in: its local starts at its
        // initial state instead, and §2023:14.9.23.4 GR10 makes any content a reference observes undefined.
        foreach (var root in m.Binding!.LinkageRoots)
        {
            // A Tier-A (alias) view root forwards to its canonical's field — no local (symmetry with
            // BuildPhysicals; DESIGN §4.1; M2-OO-1h review C).
            if (root.IsAliasView) continue;
            var formal = m.Binding!.Formals.FirstOrDefault(f => ReferenceEquals(f.Item, root));
            // ⛔ A FORMAL OCCUPIES ITS ARGUMENT'S STORAGE (ISO §2023:14.2.3 GR8: "If the argument is passed by reference, the
            // activated runtime element operates as if the formal parameter occupies the same storage area as the
            // argument", the method arm). A RESIDENT formal reads and writes through the argument's
            // carrier on every access (its local IS the carrier, OoFormal.Carrier); an AREA formal's description is laid
            // over the argument's own cell, so a second formal passed the same argument, the activating element's own
            // references and a callback all see every store at once. Only an argument with no cell area (BY CONTENT,
            // a BY VALUE formal, storage that is not a cell) gives an area formal a fresh cell, filled here from the
            // carrier and, BY REFERENCE, stored back at return.
            if (formal is { CarrierResident: true })
            {
                var (rType, rInit) = fields.RootDeclNode(root);
                var crossing = OoSignatureNodes.FormalCrossingType(root);
                // An ACTIVE-CLASS formal crosses as the universal type and is viewed as the containing class — GR22 e) guarantees the invoker's class is that class or a
                // subclass.
                var adopt = OoSignatureNodes.IsActiveClassFormal(root)
                    ? CarrierView.Over(b, rType, b.Convert(CarrierValue(formal), rType, ConversionKind.Reference),
                        StoreCarrier(formal, b.Convert(CarrierView.Parameters(b, rType).Written, crossing, ConversionKind.Reference)))
                    : EmitTypeText.Same(rType, crossing) ? Carrier(formal)
                    // a formal this method stores in another form than it crosses in: its local views the argument's carrier through the conversion
                    : CarrierView.Over(b, rType, boundary.NumericAs(root, CarrierValue(formal), rType),
                        StoreCarrier(formal, boundary.NumericAs(root, CarrierView.Parameters(b, rType).Written, crossing)));
                // An OMITTED formal (§2023:14.9.23.4 GR9) has no argument: its storage starts at its initial state,
                // which an unchecked reference reads (GR10 leaves it undefined — the documented leniency).
                activation.Add(RootLocal(b, LocalRootSegment.CarrierPointerTo(formal.Carrier, root, null),
                    b.Conditional(Omitted(formal), b.Call(RuntimeRefs.ManagedPointer_1.Cell.On(rType), null, rInit), adopt),
                    $"LINKAGE formal {root.CobolName} — the argument's carrier, per-access (§2023:14.2.3 GR8)"));
                continue;
            }
            if (formal is { IsArea: true })
            {
                var (shape, fresh) = fields.AreaFormalShape(b, root);
                var crossing = OoSignatureNodes.FormalCrossingType(root);
                activation.Add(b.Commented(b.Do(b.Store(AreaPointer(formal), b.Convert(b.Call(RuntimeRefs.CobolArgAdapt.Area_CellPointer_Boolean_Int32_GroupAtomArray_Func_StorageCell, null,
                        formal.ByValue ? b.Constant(new NullableType(RuntimeRefs.Types.CellPointer), null) : Area(formal), Present(formal), b.Constant(Int, root.Class!.Width), shape, fresh),
                    RuntimeRefs.Types.ManagedPointer, ConversionKind.Reference, isImplicit: true))),
                    $"LINKAGE formal {root.CobolName} — laid over the argument's area (§2023:14.2.3 GR8)"));
                // no area to share: the fresh cell takes the argument's value (§2023:14.2.3 GR9 / GR10) …
                var filled = ImmutableArray.CreateBuilder<EmitStmt>();
                filled.Add(boundary.Store(root, MethodRootPlace(root), CarrierValue(formal)));
                // …and, BY REFERENCE, records from then on the receiving references made through it, which a view
                // over storage a store can grow takes back at return (ManagedPointer.Watch).
                if (!formal.ByValue) filled.Add(b.Do(b.Call(RuntimeRefs.ManagedPointer_1.Watch.On(crossing), Carrier(formal), b.Load(AreaPointer(formal)))));
                activation.Add(b.Commented(b.If(b.Logical(LogicalOp.AndAlso, Present(formal), Fresh(formal)), b.Block(filled.ToImmutable())),
                    "no area to share: the fresh cell takes the argument's value (§2023:14.2.3 GR9 / GR10)"));
                continue;
            }
            // The root's storage: the one character area of its REDEFINES class (declared with the class's canonical member; every other member is a window over it, for
            // one §2023:13.18.44 storage area is one local); the per-activation cell ActivationPointerSeeds re-seeded with the initial image, declared there; else its own local.
            if (MethodBackingDecl(fields, root) is { } backing)
                activation.Add(RootLocal(b, LocalRootSegment.ForArea(backing.Local, null), SeedNodes.Area(b, backing.Init), $"LINKAGE Tier-B REDEFINES backing for {root.CobolName}"));
            else if (root.Class is not { Tier: RedefinesTier.StringCanonical })
            {
                var ownStorage = LocalRootSegment.ForField(ActivationLocalOf(root), root);
                if (formal is null && root is { IsAnyLength: true, Pic: { } anyPic })
                    // An ANY LENGTH RETURNING item starts as n repetitions of its picture symbol, n being the activator's
                    // receiver length (§2023:13.18.2.4 GR1b) — OoSignatureNodes's trailing parameter.
                    activation.Add(RootLocal(b, ownStorage, b.New(RuntimeRefs.String.New_Char_Int32, b.Constant(new PrimitiveType(Primitive.Char), ActivatedFormalEmitter.AnyLengthFillChar(anyPic)),
                            Trailing(OoSignatureNodes.RetLenParam)),
                        $"LINKAGE {root.CobolName} (ANY LENGTH RETURNING — n is the activator's, §2023:13.18.2.4 GR1 b))"));
                else
                    activation.Add(RootLocal(b, ownStorage, fields.RootDeclNode(root).Init, $"LINKAGE {root.CobolName} (§2023:14.2.3 GR6)"));
            }
            // A present formal takes its argument's value into that storage, whichever it is; an omitted one keeps the initial state (§2023:14.9.23.4 GR9, GR10).
            if (formal is not null)
                activation.Add(b.Commented(b.If(Present(formal), b.Block(boundary.Store(root, MethodRootPlace(root), CarrierValue(formal)))),
                    $"LINKAGE formal {root.CobolName} (BY REFERENCE copy-in, §2023:14.2.3 GR8)"));
        }
        foreach (var root in m.Binding!.LocalRoots)
        {
            if (root.IsAliasView) continue;   // Tier-A view → no local (review C)
            if (MethodBackingDecl(fields, root) is { } backing)   // Tier-B canonical → the character area local (M2-OO-1h step 3)
            {
                activation.Add(RootLocal(b, LocalRootSegment.ForArea(backing.Local, null), SeedNodes.Area(b, backing.Init),
                    $"LOCAL-STORAGE Tier-B REDEFINES backing for {root.CobolName} (§2023:8.6.4)"));
                continue;
            }
            if (root.Class is { Tier: RedefinesTier.StringCanonical }) continue;   // a view — a window over the backing, no local
            activation.Add(RootLocal(b, LocalRootSegment.ForField(ActivationLocalOf(root), root), fields.RootDeclNode(root).Init,
                $"LOCAL-STORAGE {root.CobolName} — re-initialized each activation (§2023:8.6.4)"));
        }
        ctx.ActivationLocalRoots = savedActivationRoots;
        // A method LOCAL/LINKAGE table's INDEXED BY cell is a per-activation local (§2023:8.6.4; M2-OO-1h step 4) —
        // the method's own cell (§2023:11.7.4 GR5), reset to 1 each activation, never the shared class index field.
        foreach (var root in m.Binding!.LocalRoots.Concat(m.Binding!.LinkageRoots))
            foreach (var idx in IndexDeclaration.Under(root))
            {
                var cell = b.NewLocal(idx.Cell, Long);
                tree.Places.Declare(new IndexCellLocal(idx.Cell), cell);
                activation.Add(b.Commented(b.LocalDecl(cell, b.Constant(Long, 1L)), $"INDEX-NAME {idx.Name} (LOCAL/LINKAGE table cell, §2023:8.6.4)"));
            }
        // ⛔ THE METHOD IS ITS OWN SELECTION SCOPE (design SSOT §9.10). §2023:14.9.49.4 GR3 selects
        // over "the USE statements in the source element" and GR4 a) makes that the element containing the
        // raising statement — this method. So the per-unit selection state is set to THIS method's for the
        // duration of its body and restored after: its USE declaratives (§2023:14.2.2 SR10 admits them in a method
        // definition) and/or its Format-3 PERFORM handlers (whose pc-ranges were appended to the class pc space;
        // F3HandlerBasePc is the CLASS handler base, HandlerUseId = DeclCount + (pc − base)). A method with
        // neither keeps no selection machinery.
        var mDecls = boundMethod.Declaratives;
        bool methodF3 = m.Binding!.HandlerCount > 0;
        bool methodSelects = methodF3 || mDecls.Count > 0;
        // BY REFERENCE copy-out (§2023:14.2.3 GR8). A Tier-B REDEFINES canonical's storage IS its character area (a
        // width-correct image), not the suppressed root struct — MethodBoundaryValue reads that.
        var copyOut = new List<EmitStmt>();
        foreach (var f in m.Binding!.Formals)
        {
            // A BY VALUE formal is a detached copy: "stores must never reach the caller" (§2023:14.2.3 GR10), so there is
            // no copy-out — the activator's slot is a temporary it discards. A RESIDENT formal has
            // nothing to copy: every store already went through the argument's carrier.
            if (f.ByValue || f.CarrierResident) continue;
            // An AREA formal laid over its argument's own cell has no copy; one that took a fresh cell stores it back.
            // No copy-out for an omitted formal: there is no argument, and the caller's slot is a placeholder.
            copyOut.Add(f.IsArea
                ? b.Commented(b.If(b.Logical(LogicalOp.AndAlso, Present(f), Fresh(f)), b.Block(StoreCarrier(f, boundary.Value(f.Item, MethodRootPlace(f.Item), "OO method BY REFERENCE copy-out")))),
                    "BY REFERENCE store-back of a fresh area (§2023:14.2.3 GR8)")
                : b.Commented(b.If(Present(f), b.Block(StoreCarrier(f, boundary.Value(f.Item, MethodRootPlace(f.Item), "OO method BY REFERENCE copy-out")))),
                    "BY REFERENCE copy-out of a formal whose area no cell carries (see DataBinder.CellCanCarry)"));
        }
        if (m.Binding!.EntryPc <= m.Binding!.EndPc || mDecls.Count > 0)
        {
            // The method's slice of the class's one pc space, as the LOCAL FUNCTION __MDispatch (kb/Work PB6907; it captures the locals
            // above by reference — zero allocation for direct calls). The slice opens at the method's
            // declarative sections (DeclStartPc), entered only through the method's own __RunUse.
            // The method's GR4 a) USE BEFORE REPORTING selectors — declared BEFORE the dispatch
            // local function whose GENERATE/TERMINATE statements capture the cached-delegate slot.
            // The machinery's local functions are named first (DispatchState.MethodUse): the report selectors call __RunUse, the selectors call one another, and
            // the statements of __MDispatch call them, each through DispatchState.UseMachineryCall.
            var mdispatch = b.NewLocalFunction("__MDispatch", Int);
            bool methodIoChecked = mDecls.Count > 0 && bound.Ec is { HasIoChecked: true };
            using var methodUse = methodSelects ? dispatch.EnterMethodUse(declaratives.MethodUseFunctions(b, mDecls, methodIoChecked, methodF3)) : null;
            // the method's cached LINAGE readers are its locals, declared before the local functions that capture them (CS0841)
            int linageReadersAt = activation.Count;
            seqIo.Registration.EnterMethodLinageReaders();
            clauseSubscripts.EnterMethod();   // a clause operand's evaluated subscript is a local function of the method
            // the selection machinery's local functions and __MDispatch, in order
            activation.AddRange(reportWriter.EmitMethodBeforeReportingSelectors(mDecls));
            if (methodSelects)
                // The ONE selection-machinery emitter, as LOCAL FUNCTIONS of this method (they call the local
                // __MDispatch and capture the method's data). __useActive is sized to the declaratives plus the
                // CLASS total handler count (the ONE HandlerUseId formula). ⛔ EMITTED BEFORE __MDispatch, as a
                // program's machinery is emitted before its __Dispatch: the guard array is a LOCAL here, and C#
                // refuses a local function body that names a local declared after it (CS0841) — a format 1 SORT
                // in the method's body registers it for §2023:14.9.40.4 GR17 (SortEmitter.HasEcModelDeclaratives).
                // The local functions themselves may reference __MDispatch before its declaration.
                activation.AddRange(declaratives.EmitMethodUseMachinery(mDecls,
                    methodF3 && bound.F3HandlerBasePc is int cb ? bound.Paragraphs.Count - cb : 0,
                    hasIoChecked: methodIoChecked, hasF3Perform: methodF3, new DeclarativeDispatchEmitter.LocalUse(b, mdispatch)));
            var dispatchBody = methodF3
                ? dispatcher.EmitDispatchMethod(bound, b, m.Binding!.DeclStartPc, m.Binding!.EndPc, inMethod: true,
                    m.Binding!.HandlerStartPc, m.Binding!.HandlerStartPc + m.Binding!.HandlerCount - 1, mdispatch)
                : dispatcher.EmitDispatchMethod(bound, b, m.Binding!.DeclStartPc, m.Binding!.EndPc, inMethod: true, dispatchFunction: mdispatch);
            activation.InsertRange(linageReadersAt, seqIo.Registration.TakeMethodLinageReaders(b));
            activation.AddRange(clauseSubscripts.TakeMethodFunctions(b));   // after every local they read (CS0841)
            // int __MDispatch(int __startPc, int __exitPc, bool __direct = false): the default serves a call that states no direct return (__RunUse's)
            activation.Add(b.LocalFunctionDecl(mdispatch,
                [
                    b.Stamp(new ParameterDecl("__startPc", Int, Nullability.Oblivious, null)), b.Stamp(new ParameterDecl("__exitPc", Int, Nullability.Oblivious, null)),
                    b.Stamp(new ParameterDecl(DispatchState.DirectParam, Bool, Nullability.Oblivious, b.Constant(Bool, false))),
                ], dispatchBody));
            dispatch.BeforeReportingSelectors.Clear();   // the selectors are this method's locals — no other unit's statement may name them
            // The ACTIVATION boundary's checking scope (the INVOKE twin of ProgramTable.CallProgram):
            // the method's statements are its own source text (§2023:7.3.25.4 GR6), so they start from all-off whatever
            // guard the INVOKE ran under, and the activator's flags come back on return. Taken HERE, after
            // __CobolInvoke's §2023:14.9.23.4 GR7c check has read the activator's EC-OO-UNIVERSAL half.
            var baseline = b.NewLocal("__ckM", RuntimeRefs.Types.CheckingFlags);
            activation.Add(b.Commented(CheckingScopeEmitter.PushedBaseline(b, baseline), "the method's checking baseline (§2023:7.3.25.4 GR6)"));
            EmitStmt Restore() => CheckingScopeEmitter.RestoredChecking(b, baseline);
            if (nfInstall)
            {
                // the selector over this method's declaratives: the EC funnel's selection over the raised name and no file, or none
                EmitExpr selector = b.Load(b.FieldAt(null, RuntimeRefs.NonfatalSelectorFn.None));
                if (raises.UnitHasDispatchFunnel)
                {
                    var ecName = b.Stamp(new ParameterDecl("__ec", Str, Nullability.Oblivious, null));
                    var select = raises.EcDispatchNode(b, ctx.RequiredTree("MethodEmitter: a method's nonfatal selector").Self, b.Load(b.ParamAt(0, "__ec", Str)), b.Constant(Str, ""));
                    selector = b.New(RuntimeRefs.NonfatalSelectorFn.New,
                        b.Lambda(null, [ecName], b.Block(b.Return(select)), new GenericInstance(RuntimeRefs.Types.Func_2, [Str, Int]), isStatic: false));
                }
                activation.Add(b.Commented(b.Do(b.Call(RuntimeRefs.ModuleStack.InstallSelector, Stack(),
                        b.Convert(selector, RuntimeRefs.ModuleStack.InstallSelector.ParameterTypes[0], ConversionKind.Reference))),
                    "this method's USE selection for a runtime-site nonfatal raise (§2023:14.9.49.4 GR4 a))"));
            }
            // No frame-stack floor here: the method's ModuleStack push is the boundary the exception-checking
            // PERFORM's WHEN frames stop at, for EVERY method (ExceptionEngine.RunTopFrame).
            // the activation runs the method's statements through its local function __MDispatch, as a direct call (its __direct argument true)
            EmitStmt Run() => b.Do(b.CallLocal(mdispatch, b.Constant(Int, m.Binding!.EntryPc), b.Constant(Int, m.Binding!.EndPc), b.Constant(Bool, true)));
            const string returnsHere = "GOBACK / falling off the last paragraph returns HERE (§2023:14.9.18.4 GR4; deep-dive D8)";
            if (copyOut.Count == 0)
                activation.Add(b.Commented(b.Try(b.Block(Run()), [b.Catch(RuntimeRefs.Types.MethodReturn, null, null, b.Block())], b.Block(Restore())), returnsHere,
                    CommentPlacement.OwnLine));
            else
            {
                // ⛔ THE ACTIVATION ENDS TWO WAYS THAT OWE THE COPY-OUT (the CALL twin is
                // ProgramEmitter's): it returns, or a USE procedure that did not complete normally terminated the
                // format 1 SORT whose range invoked it (§2023:14.9.40.4 GR17), whose signal unwinds it to the statement's
                // landing — after which the invoker resumes, and the method's stores through a copied BY REFERENCE
                // formal must reach it (§2023:14.2.3 GR8). A condition that terminates the run unit owes nothing.
                var ended = b.NewLocal("__ended", Bool);
                EmitStmt Ended() => b.Do(b.Store(b.LocalAt(ended), b.Constant(Bool, true)));
                activation.Add(b.Commented(b.LocalDecl(ended, b.Constant(Bool, false)), "returned, or ended with a terminated SORT's range (§2023:14.9.40.4 GR17)"));
                activation.Add(b.Commented(b.Try(b.Block(Run(), Ended()),
                    [
                        b.Catch(RuntimeRefs.Types.MethodReturn, null, null, b.Block(Ended())),
                        // the filter declines (never runs): the signal goes on
                        b.Catch(RuntimeRefs.Types.SortTerminationSignal, null,
                            b.Call(RuntimeRefs.SortTerminationSignal.EndsActivation, null, b.AddressOf(b.LocalAt(ended))), b.Block(b.Rethrow())),
                    ],
                    b.Block(Restore(), b.If(b.Load(b.LocalAt(ended)), b.Block([.. copyOut])))), returnsHere, CommentPlacement.OwnLine));
                copyOut.Clear();   // stored back above, whichever way the activation ended
            }
        }
        // The method's own OPTIONS govern its WHOLE body, not only its LOCAL-STORAGE initializers (ISO §2023:11.9.4 GR1: the
        // clauses of a method's OPTIONS paragraph apply to that source element): the renderers read the
        // arithmetic mode and the intermediate rounding from the emitter's scoped override while the dispatch above
        // renders the statements. An emission error abandons the whole compile, so no finally is owed.
        methodOptions?.Dispose();
        // A method with no statements to run has no dispatch, so its copy-out is the plain store-back here.
        activation.AddRange(copyOut);
        // RETURNING (§2023:14.9.23.4 GR8) — a Tier-B REDEFINES canonical returns its character area, as above. A method whose C# return type is not its RETURNING item's
        // crossing type (an object reference of an overriding method, OoSignatureNodes.ReturnProjection) converts at the return.
        if (m.Binding!.Returning is { } r)
        {
            var result = boundary.Value(r, MethodRootPlace(r), "OO method RETURNING delivery");
            var projected = OoSignatureNodes.ReturnProjection(m);
            activation.AddRange(lengths.AnswerLength(r, () => Trailing(OoSignatureNodes.ResultLengthParam)));
            activation.Add(b.Commented(b.Return(EmitTypeText.Same(projected, OoSignatureNodes.CrossingType(r)) ? result : b.Convert(result, projected, ConversionKind.Reference)),
                "the invocation result (§2023:14.9.23.4 GR8)"));
        }
        // The activation's finally covers every exit — the RETURNING `return` above, a GOBACK's return (direct, or MethodReturn), and an
        // exception propagating to the invoker — or the stack leaks a frame and every later MODULE-NAME reads one element too deep.
        // This activation's cells end BEFORE the activator's are restored (§2023:8.6.4 / §2023:8.6.5): a pointer
        // taken into the method's LOCAL-STORAGE is not a valid address once the method returns.
        var ending = ImmutableArray.CreateBuilder<EmitStmt>();
        ending.AddRange(ptrExit);
        ending.Add(b.Do(b.Call(RuntimeRefs.ModuleStack.Pop, Stack())));
        body.Add(b.Commented(b.Try(b.Block(activation.ToImmutable()), [], b.Block(ending.ToImmutable())),
            "§2023:15.65.4 — the activation ends with the method, and its frame's facts with it (kb/Work PB6294)", CommentPlacement.OwnLine));
        return Declared(b, m, slot, overridden, name, record, parameters, b.Block(Closures.Body(parameterLocals, body.ToImmutable())));
    }

    /// <summary>The method's declaration: the one method ABI's signature (<see cref="OoSignatureNodes"/>), its slot in the type (<see cref="MethodSlotEmitter.SlotOf"/>; a SUPER target is a direct,
    /// non-virtual method), and with the method's repository <paramref name="record"/> its attributes (DESIGN-external-repository §6.2).</summary>
    private static MethodDecl Declared(EmitBuilder b, OoMethodSymbol m, MethodSlot slot, MethodRef? overridden, string name, MethodRecord? record, ImmutableArray<ParameterDecl> parameters, Block body)
    {
        using var unitFamily = b.Family(EmitFamily.ObjectOrientedUnits);
        var (returns, nullability) = OoSignatureNodes.Return(m);
        return OoSignatureNodes.WithRecord(b, b.Stamp(new MethodDecl(name, parameters, returns, nullability, false, Visibility.Public, body, []))
            with { Slot = slot, Overridden = overridden, Comments = [b.Stamp(new Comment($"METHOD-ID {m.Name} (ISO §2023:11.7)", CommentPlacement.OwnLine))] }, record);
    }

    /// <summary>A PROPERTY-clause-synthesized accessor (D-P1) of <paramref name="subject"/>: a DIRECT field body, because identical descriptions make the spec's implicit MOVE a straight
    /// copy (§2023:13.18.42.4 GR1/GR2). ⛔ THROUGH THE SUBJECT'S PLACE, never its C# name: a subject whose record is cell-backed (an ADDRESS OF target) or a Tier-B REDEFINES window has
    /// NO field of its own, its storage being a window over the class backing. <paramref name="matches"/> is whether the member is the method's slot, whose invocation is asked whether
    /// it matches.</summary>
    private MethodDecl Accessor(DataItem subject, OoMethodSymbol m, MethodSlot slot, MethodRef? overridden, string name, MethodRecord? record, bool matches)
    {
        var tree = ctx.Tree!;
        var checks = tree.Builder;   // the unit's builder, whose places the subject's read and write build
        using var family = checks.Family(EmitFamily.ObjectOrientedStatements);
        tree.Places.DeclareParameters([]);   // an accessor reads its one formal itself, never a formal's presence or area
        var subjPlace = places.Of(subject)
            ?? throw new InvalidOperationException($"OO method: the PROPERTY subject '{subject.CobolName}' resolved to no place");
        var parameters = OoSignatureNodes.Parameters(checks, m, record);
        var accessor = ImmutableArray.CreateBuilder<EmitStmt>();
        // An accessor is a method activation too (§2023:14.9.23.4 GR7d) — its external-item check precedes its body.
        if (matches) accessor.AddRange(slots.Matched(checks, m, () => ForwardingNodes.InvocationOf(checks, parameters)));
        if (ExternalDescriptionEmitter.MethodExternalCheck(ctx, checks, m) is { } check) accessor.Add(checks.Do(check));
        if (m.Accessor == 'G')
            // PROPERTY GET (§2023:13.18.42.4 GR1): the subject's value, in the form a method written with this returning item gives it
            accessor.Add(checks.Return(boundary.Value(subject, subjPlace, "PROPERTY GET")));
        else
        {
            // The setter's one formal (§2023:11.7.3 SR7) crosses through the SAME signature builder as every method, so a PROPERTY SET that overrides or implements a written
            // SET method cannot drift from it.
            var formal = m.Binding!.Formals[0];
            var crossing = OoSignatureNodes.FormalCrossingType(formal.Item);
            EmitExpr value = checks.Call(RuntimeRefs.ManagedPointer_1.get_Value.On(crossing), checks.Load(checks.ParamAt(0, formal.ParamName, parameters[0].Type)));
            // PROPERTY SET (GR2): the subject receives the formal's value, through the subject's place
            accessor.Add(boundary.Store(subject, subjPlace, value));
        }
        return Declared(checks, m, slot, overridden, name, record, parameters, checks.Block(accessor.ToImmutable()));
    }

    /// <summary>⛔ THE ONE PLACE OF A METHOD BOUNDARY ROOT, whichever storage the activation gives it, so the boundary's read and store
    /// (<see cref="MethodBoundary.Value"/>, <see cref="MethodBoundary.Store"/>) ask the place, never the storage behind it.
    /// <para>A root of a REDEFINES class's backing or of a cell is a window over that storage at the root's own extent and coding: the
    /// place the statements of the method read and store it through. The backing itself is not the item: it holds the bytes of the whole class
    /// (§2023:13.18.44.3 SR8 lets a level-01 redefinition be wider), two a national position and eight boolean positions a byte.</para>
    /// <para>Any other root is a C# LOCAL of its own (§2023:8.6.4: a new one each activation), an <see cref="AccessPath"/> of one
    /// <see cref="LocalRootSegment"/> over the root's identity (<see cref="DataItem.ActivationLocal"/>). It is never an
    /// <c>OdoGroupPlace</c>: a method boundary carries the FULL allocation (§2023:14.2.3 GR8), as <c>BoundaryImages.BoundaryImage</c>
    /// derives for CALL.</para></summary>
    private Place MethodRootPlace(DataItem root) =>
        root.Class is { Tier: RedefinesTier.StringCanonical }
            ? places.Of(root) ?? throw new InvalidOperationException($"OO method: the LINKAGE root '{root.CobolName}' resolved to no place")
            : new MemberPlace(new AccessPath([LocalRootSegment.ForField(ActivationLocalOf(root), root)]), root);

    /// <summary>The declaration of the local a method activation holds one of its roots in (<see cref="PlaceTree.DeclareRoot"/>), so the places of the method's body that start
    /// at it build: <paramref name="init"/> is its initial value.</summary>
    private EmitStmt RootLocal(EmitBuilder b, LocalRootSegment root, EmitExpr init, string comment) =>
        b.Commented(b.LocalDecl(ctx.Tree!.Places.DeclareRoot(root), init), comment);

    /// <summary>The local that holds a METHOD root's own storage, the identity <c>OoDataBinder.BindMethodData</c> gave it
    /// (ISO §2023:8.6.4). Its declaration and every read go through <see cref="PlaceTree.DeclareRoot"/>, so they cannot name two locals.</summary>
    private static MethodLocal ActivationLocalOf(DataItem root) =>
        root.ActivationLocal ?? throw new InvalidOperationException(
            $"OO method: the data root '{root.CobolName}' carries no activation local (OoDataBinder.BindMethodData sets one on every method root)");

    /// <summary>The declaration of a METHOD Tier-B REDEFINES canonical's character area local, or null when <paramref name="root"/> is no such canonical
    /// (<see cref="DataEmitter.MethodRedefinesBackingDeclNode"/>): the class's local identity (<see cref="RedefinesClass.BackingLocal"/>), the identity every access path to the
    /// backing starts at, and its initial image.</summary>
    private static (MethodLocal Local, EmitExpr Init)? MethodBackingDecl(DataEmitter fields, DataItem root) =>
        fields.MethodRedefinesBackingDeclNode(root) is { } decl
            ? root.Class?.BackingLocal is { } backing ? (backing, decl.Init)
                : throw new InvalidOperationException($"OO method: the Tier-B canonical '{root.CobolName}' declares a backing local its class has no identity for")
            : null;
}
