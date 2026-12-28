// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.DataDivision;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// The pointer statements and the address-identifiers as emit-tree nodes (ISO §2023:14.9.39 Formats 7, 8, 9, 10 and 17, §2023:14.9.3, §2023:14.9.15, §2023:8.4.3.11 and
/// §2023:8.4.3.13; the PointersAndAllocation family). Every pointer value is the one <c>ManagedPointer</c>, <c>ProgramPointer</c> or
/// <c>FunctionPointer</c> carrier; every runtime rule lives in <c>CobolPtr</c> (UpBy, Allocate, Free) and <c>ProgramTable</c> (EntryOf, FunctionAddressOf): the nodes only wire
/// places to those members. A place reads and stores through <see cref="PlaceTree"/>.
/// </summary>
internal sealed partial class PtrEmitter(EmitContext ctx, NumericRenderer num, EcState ecState, ConditionRaiseEmitter raises, ReceiverBracketEmitter brackets, ArgumentFacts arguments)
{
    private static readonly PrimitiveType Bool = new(Primitive.Boolean);
    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly PrimitiveType Long = new(Primitive.Int64);
    private static readonly PrimitiveType Char = new(Primitive.Char);
    private static readonly PrimitiveType Text = new(Primitive.String);
    private static readonly EmitType Pointer = RuntimeRefs.Types.ManagedPointer;

    private TreeEmission Tree => ctx.Tree ?? throw new InvalidOperationException("internal: a pointer operand stands in a unit that lowers no tree");

    private EmitBuilder B => Tree.Builder;

    private bool Checking(string ecName) => ecState.Checks(ecName);

    /// <summary>A construct the compiler gives no pointer value: <c>NotImplemented.Value&lt;ManagedPointer&gt;(feature)</c>, which fails loud when it is reached.</summary>
    private EmitExpr LoudPointer(string feature) => new NumNodes(B).Loud(Pointer, feature);

    // ── The address-identifiers ─────────────────────────────────────────────────────────────────

    /// <summary>The value of <c>ADDRESS OF identifier</c> (§2023:8.4.3.11.4 GR1): a BASED item's value is its implicit data-address pointer (§2023:8.6.5), a subordinate's the base
    /// displaced by its class offset (<c>CobolPtr.Within</c>, whose GR18 null trap answers the address of a child of an unallocated based record); every other cell-backed class (an
    /// ADDRESS-OF-forced record, an EXTERNAL record over the run unit's <c>ExternalTable</c> cell, a contained program's bridge to its container's cell) a window
    /// <c>CobolPtr.Within</c> the cell its class names (<c>RedefinesClass.BackingCellClrName</c>) at the item's offset. A subscripted operand addresses the occurrence: the class
    /// offset plus the binder's occurrence displacement, the occurrences lying end to end in the one cell image; a bit item's offset and displacement are in bits
    /// (§2023:8.5.1.6.3: its occurrences share bytes) and their sum divides by eight, exactly, by its SR4 b) alignment proof. A reference-modified operand's address is its leftmost position's
    /// (over §2023:8.4.3.3.4 GR5): the checked zero-based position, tested against identifier-1's CURRENT size, times the storage width of a position (a
    /// bit position is a bit). An occurrence out of range, checking off, has no storage and its address is NULL (D-FATAL-UNCHECKED). An ANY LENGTH item
    /// is reached through its carrier, and its address is that of the area it occupies, its argument's or its own record's (<see cref="ArgumentFacts.ArgumentAreaNode"/>, §2023:14.2.3 GR8,
    /// GR9). The bind pass guaranteed cell backing of every other item, so the fall-through is a loud guard.</summary>
    public EmitExpr AddressOf(BoundAddressOf a)
    {
        var b = B;
        var places = Tree.Places;
        using var family = b.Family(EmitFamily.PointersAndAllocation);
        var item = a.Item;
        DataItem root = item.Root;
        if (item is { IsAnyLength: true, ResidentCarrier: not null } && a.Written is { } held)
        {
            Place addressed = a.RefMod is { Spec: var spec } ? new RefModPlace(held, spec.Start, spec.Length) { AllowZeroLength = spec.AllowZeroLength } : held;
            if (arguments.ArgumentAreaNode(addressed) is { } area)
                return b.Call(RuntimeRefs.CobolPtr.Within_ManagedPointer_Int64, null, b.Convert(area, Pointer, ConversionKind.Reference), b.Constant(Long, 0L));
        }
        if (root.Class is not { } cls) return LoudPointer($"ADDRESS OF '{item.CobolName}' without cell storage");
        EmitExpr Offset()
        {
            bool bits = BitLayout.IsBitItem(item) && (a.OccursDisplacement is not null || a.RefMod is not null);
            var offset = places.LongPositionOf(new PositionOffset(new PositionConstant(bits ? item.ClassBitOffset : item.ClassOffset), a.OccursDisplacement ?? []));
            if (a.RefMod is not { } rm) return bits ? b.Binary(BinaryOp.Divide, offset, WidenedInt(BitLayout.BitsPerCharacter)) : offset;
            var size = rm.CurrentExtent is { } odo ? places.CurrentPositions(odo) : b.Constant(Int, rm.Positions ?? int.MaxValue);
            var position = b.Convert(places.RefModStartOffset(rm.Spec, size), Long, ConversionKind.NumericWiden);
            if (bits) return b.Binary(BinaryOp.Divide, b.Binary(BinaryOp.Add, offset, position), WidenedInt(BitLayout.BitsPerCharacter));
            return b.Binary(BinaryOp.Add, offset, rm.UnitBits == BitLayout.BitsPerCharacter ? position
                : b.Binary(BinaryOp.Multiply, position, WidenedInt(rm.UnitBits / BitLayout.BitsPerCharacter)));
        }
        // ADDRESS OF a formal parameter is a REFERENCE to it, wherever the address-identifier stands: what the class is reached through, its data-address pointer or its cell, is
        // read through the parameter's omitted-argument guard (§2023:14.9.4.4 GR12, §2023:8.4.3.2.4 GR8, §2023:14.9.23.4 GR10; docs/conformance D-OMITTED-ADDRESS).
        if (cls.BasedPointerField is { } addr)
        {
            EmitExpr based = b.Load(places.PointerFieldPlace(addr));
            if (OmittedFormalGuard.Of(root) is { } formal) based = places.OmittedChecked(based, formal);
            return item.ClassOffset == 0 && ReferenceEquals(item, root) && a.OccursDisplacement is null && a.RefMod is null
                ? based
                : b.Call(RuntimeRefs.CobolPtr.Within_ManagedPointer_Int64, null, based, Offset());
        }
        if (cls.IsCellBacked && PlaceBuilder.BuildCellPath(cls) is { } path)
            return b.Call(RuntimeRefs.CobolPtr.Within_StorageCell_Int64, null, places.PathValue(path, AccessDir.Sending), Offset());
        return LoudPointer($"ADDRESS OF '{item.CobolName}' — unrecognized cell backing");
    }

    /// <summary>An <c>int</c> constant as the <c>long</c> a position's arithmetic takes (it prints as the bare digits).</summary>
    private EmitExpr WidenedInt(int value) => B.Convert(B.Constant(Int, value), Long, ConversionKind.NumericWiden);

    /// <summary>The one value of a §2023:8.4.3.13 program-address-identifier: the program named by literal-1 / program-prototype-name-1's externalized name, or by the run-time
    /// CONTENT of identifier-1 (§2023:8.4.3.13.4 GR1a), located through the run-unit program table. GR4's miss is EC-PROGRAM-NOT-FOUND with the predefined NULL as the value;
    /// <paramref name="callArgument"/> selects the CALL argument's delivery (<c>ProgramAddresses.EntryOfArgument</c>, §2023:14.9.4.4 GR3a: the CALL's own pre-transfer failure) over the
    /// ordinary operand's (<c>EntryOfOperand</c>, the fatal in-statement raise), and the checking state is this statement's compile-time TURN state.</summary>
    public EmitExpr ProgramAddress(BoundProgramAddress pa, bool callArgument)
    {
        var b = B;
        using var family = b.Family(EmitFamily.PointersAndAllocation);
        var entry = callArgument ? RuntimeRefs.ProgramAddresses.EntryOfArgument : RuntimeRefs.ProgramAddresses.EntryOfOperand;
        return b.Call(entry, RunUnitNodes.Addresses(b), UnitName(pa.NameLiteral, pa.NamePlace), b.Constant(Bool, Checking("EC-PROGRAM-NOT-FOUND")));
    }

    /// <summary>The one value of a §2023:8.4.3.12 function-address-identifier, the twin of <see cref="ProgramAddress"/>: GR4's miss is EC-FUNCTION-NOT-FOUND with the predefined NULL
    /// as the value, delivered as the CALL's own pre-transfer failure for a CALL argument and as the fatal in-statement raise for any other operand.</summary>
    public EmitExpr FunctionAddress(BoundFunctionAddress fa, bool callArgument)
    {
        var b = B;
        using var family = b.Family(EmitFamily.PointersAndAllocation);
        var address = callArgument ? RuntimeRefs.ProgramAddresses.FunctionAddressOfArgument : RuntimeRefs.ProgramAddresses.FunctionAddressOfOperand;
        return b.Call(address, RunUnitNodes.Addresses(b), FunctionName(fa), b.Constant(Bool, Checking("EC-FUNCTION-NOT-FOUND")));
    }

    /// <summary>The name a function-address-identifier locates its function by: <see cref="UnitName"/>, and for identifier-1 (§2023:8.4.3.12.4 GR1 a) the externalized name the
    /// REPOSITORY paragraph gives the function-prototype-name its content is, when that is another word.</summary>
    private EmitExpr FunctionName(BoundFunctionAddress fa)
    {
        var b = B;
        var name = UnitName(fa.NameLiteral, fa.NamePlace);
        return fa.RenamedPrototypes.Count == 0 ? name
            : b.Call(RuntimeRefs.ExternalizedNames.OfFunctionPrototype, null, name, b.ArrayInit(Text, [.. fa.RenamedPrototypes.Select(n => (EmitExpr)b.Constant(Text, n))]));
    }

    /// <summary>The value of an address-identifier operand (§2023:8.4.3.1.2 identifier Format 9), any arm: a <c>ManagedPointer</c> for the data arm, a <c>ProgramPointer</c> for the
    /// program arm, a <c>FunctionPointer</c> for the function arm. <paramref name="callArgument"/> is <see cref="ProgramAddress"/>'s: how a miss is delivered.</summary>
    public EmitExpr AddressOperand(BoundAddressOperand a, bool callArgument = false) =>
        a.Data is { } da ? AddressOf(da) : a.Function is { } fa ? FunctionAddress(fa, callArgument) : ProgramAddress(a.Program!, callArgument);

    /// <summary>The one name an address-identifier locates a unit by (§2023:8.4.3.12.4 GR1 and §2023:8.4.3.13.4 GR1, the vendor <c>TO ENTRY</c> identifier read the same way): the
    /// literal, or "the content of the data item referenced by identifier-1", formed in the compiled program's edition spelling (<c>ExternalizedNames.FormInEdition</c>; at 2023 the
    /// content as it is), as a literal naming the same program is. The content is the item's characters, never its typed read: SR1 admits an alphanumeric or national GROUP item
    /// (§2023:8.5.2.1), whose value is its characters (<see cref="PlaceTree.SendingGroupValue"/>, §2023:13.18.29.4 GR2b and GR3); a reference-modified item's slice is its read
    /// (§2023:8.4.3.3.4 GR6), an elementary item held in its own string field its read, and an item stored as its image the image (<see cref="OperandCharacters.FieldImage"/>).</summary>
    internal EmitExpr UnitName(string? literal, Place? place)
    {
        var b = B;
        if (literal is not null) return b.Constant(Text, literal);
        var places = Tree.Places;
        var name = place ?? throw new InvalidOperationException("internal: an address-identifier names its unit by neither a literal nor an identifier");
        EmitExpr? characters = name switch
        {
            RefModPlace slice => places.TryRead(slice, out var read) ? read : null,
            { Item.IsGroup: true } group => PlaceTree.TryBuild(() => places.SendingGroupValue(group), out var value) ? value : null,
            _ => PlaceFacts.HoldsItsCharacters(name) && places.TryRead(name, out var read) ? read : null,
        };
        if (characters is not { Type: PrimitiveType { Kind: Primitive.String } }) characters = new OperandCharacters(num).FieldImage(name);
        int level = ctx.Data.DialectLevel;
        return CobolNames.HasEditionSpelling(level) ? b.Call(RuntimeRefs.ExternalizedNames.FormInEdition, null, characters, b.Constant(Int, level)) : characters;
    }

    // ── SET Formats 7, 8, 9 and 17: a handle copied ─────────────────────────────────────────────

    /// <summary>The kind of handle a pointer-format SET copies: it decides the family whose scope the nodes stand in, the runtime's NULL constant and the stem of the local a
    /// several-receiver statement evaluates the sender into (<see cref="NameStems.SetPointerOnce"/> and its siblings).</summary>
    internal enum HandleKind { DataPointer, ProgramPointer, FunctionPointer, MessageTag }

    /// <summary>One receiver of a handle copy: an identifier (<paramref name="Item"/>), or for a data pointer the BASED item whose implicit data-address pointer <c>ADDRESS OF
    /// data-name-1</c> names (<paramref name="Based"/>, §2023:14.9.39.4 GR13).</summary>
    internal readonly record struct HandleReceiver(Place? Item, DataItem? Based);

    /// <summary><c>SET receiver… TO {NULL | sender}</c> over data pointers (Format 7), function pointers (Format 8: TO NULL, and the compiler's own copy; a pointer sender of
    /// the program is <see cref="EmitFunctionPointerCopy"/>'s), program pointers (Format 9) and a message tag (Format 17). GR16 gives the address of a program-pointer no
    /// condition. The
    /// sender is one operand outside the printed repetition, so it is evaluated once (§2023:14.9.39.4 GR12: "the address identified by identifier-6 is stored in each data item
    /// referenced by identifier-5 in the order specified"; GR13 says the same of the based data-name-1 spelling, which may be mixed with it, and GR14 and GR16 of function and
    /// program pointers): with several receivers into a local ahead of every store. A receiver's "Item identification of the data item referenced by identifier-5 is done
    /// immediately before" its value is changed (GR12), after the stores before it (<see cref="Stored"/>), so with one receiver that identifies at run time beside a sender that does, the sender is evaluated first
    /// (<see cref="PlaceIdentification.SenderFirst(EmitBuilder, bool, BoundOperand, Place, EmitExpr, EmitType, Func{EmitExpr, EmitStmt?})"/>). A TO NULL sender (<paramref name="sender"/>
    /// null) is the runtime's NULL constant. The message tag's general rules have no identification clause: a message tag is a plain value, stored in place.</summary>
    public ImmutableArray<EmitStmt> EmitHandleCopy(HandleKind kind, IReadOnlyList<HandleReceiver> receivers, BoundOperand? sender)
    {
        var tree = Tree;
        var b = tree.Builder;
        using var family = b.Family(kind == HandleKind.MessageTag ? EmitFamily.MessagingAndTransactions : EmitFamily.PointersAndAllocation);
        var nullRef = kind switch
        {
            HandleKind.DataPointer => RuntimeRefs.ManagedPointer.Null,
            HandleKind.ProgramPointer => RuntimeRefs.ProgramPointer.Null,
            HandleKind.FunctionPointer => RuntimeRefs.FunctionPointer.Null,
            _ => RuntimeRefs.MessageTag.Null,
        };
        var value = sender switch
        {
            null => b.Load(b.FieldAt(null, nullRef)),
            BoundAddressOperand { Data: { } address } => AddressOf(address),
            BoundFieldOperand field => tree.Places.Read(field.Place),
            _ => throw new InvalidOperationException($"internal: a pointer SET has no sender of the form {sender.GetType().Name}"),
        };
        ImmutableArray<EmitStmt> Store(HandleReceiver r, EmitExpr v) => r.Based is { } based ? [SetAddressOfBased(based, v)] : Stored(r.Item!, () => v);
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        if (sender is not null && kind != HandleKind.MessageTag && (receivers.Count > 1 || receivers is [{ Item: { } sole }] && brackets.HasBrackets(sole)))
        {
            var stem = kind switch { HandleKind.DataPointer => NameStems.SetPointerOnce, HandleKind.ProgramPointer => NameStems.SetProgramPointerOnce, _ => NameStems.SetFunctionPointerOnce };
            var once = b.NewLocal(ctx.Names.Next(stem), value.Type);
            body.Add(b.LocalDecl(once, value));
            foreach (var r in receivers) body.AddRange(Store(r, b.Load(b.LocalAt(once))));
            return body.ToImmutable();
        }
        if (sender is not null && kind != HandleKind.MessageTag && receivers is [{ Item: { } only }])
            return [PlaceIdentification.SenderFirst(b, true, sender, only, value, value.Type, v => tree.Places.Write(only, v))!];
        foreach (var r in receivers) body.AddRange(Store(r, value));
        return body.ToImmutable();
    }

    /// <summary>One receiver of a pointer-format SET stored: "Item identification of the data item referenced by identifier-5 is done immediately before the value of that data
    /// item is changed" (§2023:14.9.39.4 GR12; GR14, GR16 and GR20 say it of the other formats), so what identifies the receiver, a subscript lowered to a temporary, a
    /// function activation in one or an object property's accessors, runs at its own store (<see cref="ReceiverBracketEmitter"/>) and reads what the stores before it left.
    /// <paramref name="value"/> is built inside that bracket: UP BY and DOWN BY read the receiver itself.</summary>
    private ImmutableArray<EmitStmt> Stored(Place receiver, Func<EmitExpr> value) =>
        brackets.Receive(receiver, null, () => [Tree.Places.Write(receiver, value())]);

    /// <summary>One <c>ADDRESS OF data-name-1</c> receiver of a SET Format 7 (§2023:14.9.39.4 GR13): the based item's implicit data-address pointer (§2023:8.6.5) takes the address
    /// VALUE, a snapshot, never live tracking. A NULL sender is SR19's TO NULL, which disassociates the item (§2023:13.18.5.4 GR2's initial state).</summary>
    private EmitStmt SetAddressOfBased(DataItem based, EmitExpr value)
    {
        var b = B;
        if (based.Class?.BasedPointerField is not { } addr)
            return EmitText.LoudStmt(b, $"SET ADDRESS OF '{based.CobolName}' — the based item has no pointer bridge ({based.Class?.RejectReason ?? "unclassified"})");
        return b.Do(b.Store(Tree.Places.PointerFieldPlace(addr), ChangedAddress(based.Class, addr, value)));
    }

    /// <summary>The address <paramref name="value"/> on its way into the based item's pointer <paramref name="addr"/>. Where checking for EC-FLOW-APPLY-COMMIT is enabled it
    /// passes the run unit's question of §2023:12.4.6.3.4 GR6, whether the item that moves away is subject to commit and rollback (<c>TransactionControl.ChangeAddress</c>).
    /// Both statements that give a based item another address come here: SET ADDRESS OF, and ALLOCATE of the item. FREE ends the storage and moves nothing.</summary>
    private EmitExpr ChangedAddress(RedefinesClass based, string addr, EmitExpr value) => !Checking("EC-FLOW-APPLY-COMMIT") ? value
        : B.Call(RuntimeRefs.CobolFile.ChangeAddress, null, B.Load(Tree.Places.PointerFieldPlace(addr)), B.Constant(Int, based.Width), value);

    // ── SET Format 10: a pointer moved by an amount ─────────────────────────────────────────────

    /// <summary><c>SET pointer… {UP|DOWN} BY n</c> (§2023:14.9.39 Format 10): the amount evaluates once, then each pointer moves by n character positions (GR20). Every rule over the
    /// statement lives in the runtime's <c>CobolPtr</c>: GR18's NULL trap, GR19's integrality test on the amount (EC-SIZE-ADDRESS) and GR20's range test on the resulting address
    /// (EC-RANGE-PTR).
    /// <para>Three lanes, the shape of the SET landing's (<see cref="SetNodes"/>) by construction: a NATIVE-FLOAT amount keeps its <c>double</c> so the integrality test runs on the double
    /// (<c>UpByAmountReal</c>), an SDIDI amount keeps its <c>CobolDec</c> so the test runs on its own exponent (<c>UpByAmountDec</c>), and every other amount arrives as its exact scaled
    /// <c>Int128</c> with its scale (<c>UpByAmount</c>). A fourth lane narrowing to <c>long</c> would wrap the magnitude GR20 rejects: <c>SET P UP BY 18446744073709551618</c> would
    /// displace by 2. DOWN is a flag, never a negated amount, which at the carrier's boundary would be the overflow the guard exists to catch. The amount
    /// lands through the numeric renderer's one landing (<see cref="NumericRenderer.LandedAmount"/>).</para></summary>
    public ImmutableArray<EmitStmt> EmitSetPointerUpDown(BoundSetPointerUpDown s)
    {
        var tree = Tree;
        var b = tree.Builder;
        using var family = b.Family(EmitFamily.PointersAndAllocation);
        NumX x = num.LandedAmount(num.Render(s.Amount, ReceiverContext.None));
        var amount = x.Carrier is SdidiCarrier or Binary64Carrier ? x.Node
            : NumValue.Widened(b, x.Node) ?? throw new InvalidOperationException($"internal: a SET pointer amount of the carrier {EmitTypeText.Format(x.Node.Type)} has no Int128 widening");
        var by = b.NewLocal(ctx.Names.Next(NameStems.PointerAmount), amount.Type);
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        body.Add(b.LocalDecl(by, amount));
        foreach (var t in s.Targets)
        {
            body.AddRange(Stored(t, () =>
            {
                var current = tree.Places.Read(t);
                var amountBy = b.Load(b.LocalAt(by));
                var down = b.Constant(Bool, s.Down);
                return x.Carrier is SdidiCarrier ? b.Call(RuntimeRefs.CobolPtr.UpByAmountDec, null, current, amountBy, down)
                    : x.Carrier is Binary64Carrier ? b.Call(RuntimeRefs.CobolPtr.UpByAmountReal, null, current, amountBy, down)
                    : b.Call(RuntimeRefs.CobolPtr.UpByAmount, null, current, amountBy, b.Constant(Int, x.Scale), down);
            }));
        }
        return body.ToImmutable();
    }

    // ── ALLOCATE and FREE ───────────────────────────────────────────────────────────────────────

    /// <summary>ALLOCATE (§2023:14.9.3). Form 1: a fresh cell of ⌈expr⌉ characters (GR1: a fractional request rounds UP; GR2: ≤ 0 yields NULL, no condition) delivered to RETURNING.
    /// Form 2: the BASED item's implicit pointer takes a cell of its template width (GR3, GR4b), RETURNING also set when present (GR4a), every pointer member of the record seeded with
    /// the NULL image (GR9: a null pointer's storage image is the zero address, DOC-A.1-216). A message tag is of neither class GR9 initializes to null, so it is one of "the other
    /// data items" and takes the fill where an INITIALIZE clause specifies one; where none does its content is undefined and it is seeded NULL too. The form-2 INITIALIZED effect (GR7) is not built here: the binder lowers it to the
    /// spec's own INITIALIZE expansion, sequenced after this statement. The fill is binary zeros under INITIALIZED (GR6), else the OPTIONS INITIALIZE clause's fill character
    /// (GR8, GR9; <see cref="InitialStateBackground.AllocateFill"/>).
    /// <para>GR1's round-UP per lane: the scaled lane's is <see cref="NumericRenderer.AlignRoundedUpNode"/>, the one place §2023:14.9.3.4 GR1 and §2023:14.7.9.3 GR1 (the standard's
    /// only two "rounded up to the next whole number" clauses) are written; the SDIDI lane stays inside <c>CobolPtr.AllocateDec</c> so a fraction 1E-20 above an integer still rounds
    /// up and a request past Int128 is GR5's storage-not-available; the native-float lane stays inside <c>CobolPtr.AllocateReal</c>, which fuses the ceiling with GR2 and the
    /// not-available outcomes (a <c>(long)(double)</c> cast would truncate 2.5 to 2). The size travels as the full Int128: a narrowing would wrap a 20-digit request into a small valid
    /// allocation.</para></summary>
    public ImmutableArray<EmitStmt> EmitAllocate(BoundAllocate s)
    {
        var tree = Tree;
        var b = tree.Builder;
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        using var family = b.Family(EmitFamily.PointersAndAllocation);
        var fill = b.Constant(Char, s.Initialized ? '\0' : _background.AllocateFill());
        var notAvail = b.NewLocal(ctx.Names.Next(NameStems.NotAvailable), Bool);
        body.Add(b.LocalDecl(notAvail));
        EmitExpr Out() => b.AddressOf(b.LocalAt(notAvail), EmitRefKind.Out);
        if (s.Based is { } based)
        {
            if (based.Class?.BasedPointerField is not { } addr || based.Class is not { } cls)
            {
                // Unreachable from a compiled program: bind-time COBOL1695 rejects it first.
                body.Add(EmitText.LoudStmt(b, $"ALLOCATE '{based.CobolName}' — the based item has no pointer bridge ({based.Class?.RejectReason ?? "unclassified"})"));
                return body.ToImmutable();
            }
            var width = b.Convert(b.Constant(Int, cls.Width), new PrimitiveType(Primitive.Int128), ConversionKind.UserDefined, false, RuntimeRefs.Int128.op_Implicit_Int32);
            var nullImages = SlotWindow.TokenImageOffsetsOf(based, messageTags: !_background.AllocateFillIsSpecified).ToImmutableArray();
            var seeds = nullImages.IsEmpty ? b.Default(NullImageSpan) : (EmitExpr)b.SpanInit(Int, [.. nullImages.Select(o => (EmitExpr)b.Constant(Int, o))]);
            body.Add(b.Commented(b.Do(b.Store(tree.Places.PointerFieldPlace(addr), ChangedAddress(cls, addr, b.Call(RuntimeRefs.CobolPtr.Allocate, null, width, fill, Out(), seeds)))),
                "ALLOCATE based-item (ISO §2023:14.9.3.4 GR3/GR4b/GR9)"));
            if (s.Returning is { } returning)
                body.Add(tree.Places.Write(returning, b.Load(tree.Places.PointerFieldPlace(addr))));   // GR4a: the RETURNING pointer also receives the address
            body.AddRange(StorageNotAvail(notAvail));   // GR5c: data-name-2 and the based address already hold NULL
            return body.ToImmutable();
        }
        NumX x = num.LandedAmount(num.Render(s.Chars!, ReceiverContext.None));   // an SDIDI keeps its own exponent: GR1 rounds its fraction up, GR5 answers its magnitude
        EmitExpr allocated = x.Carrier is Binary64Carrier ? b.Call(RuntimeRefs.CobolPtr.AllocateReal, null, x.Node, fill, Out())
            : x.Carrier is SdidiCarrier ? b.Call(RuntimeRefs.CobolPtr.AllocateDec, null, x.Node, fill, Out())
            : b.Call(RuntimeRefs.CobolPtr.Allocate, null, NumValue.Widened(b, NumericRenderer.AlignRoundedUpNode(x))
                ?? throw new InvalidOperationException("internal: an ALLOCATE size has no Int128 widening"), fill, Out(), b.Default(NullImageSpan));
        if ((Checking("EC-BOUND-SUBSCRIPT") || Checking("EC-BOUND-REF-MOD")) && ItemIdentification.IdentifiesAtRunTime(s.Returning!))
        {
            // the size is identified before data-name-2 (§2023:14.6.4 GR7), and a store evaluates its receiver's subscript first
            var address = b.NewLocal(ctx.Names.Next(NameStems.IntermediateEntry), allocated.Type);
            body.Add(b.LocalDecl(address, allocated));
            allocated = b.Load(b.LocalAt(address));
        }
        body.Add(tree.Places.Write(s.Returning!, allocated));
        body.AddRange(StorageNotAvail(notAvail));
        return body.ToImmutable();
    }

    /// <summary>The <c>ReadOnlySpan&lt;int&gt;</c> of pointer-member positions <c>CobolPtr.Allocate</c> seeds with the NULL image.</summary>
    private static readonly EmitType NullImageSpan = RuntimeRefs.CobolPtr.Allocate.ParameterTypes[^1];

    /// <summary>The GR5c raise: storage not available, the nonfatal EC-STORAGE-NOT-AVAIL, raised only when its checking is enabled (§2023:14.6.13.1.4: an unchecked nonfatal
    /// condition is not raised). GR5a and b need nothing here: the runtime already returned NULL into every address the statement assigns.</summary>
    private ImmutableArray<EmitStmt> StorageNotAvail(Local notAvail)
    {
        if (!Checking("EC-STORAGE-NOT-AVAIL")) return [];
        var b = B;
        return [b.If(b.Load(b.LocalAt(notAvail)), b.Block(Raise("EC-STORAGE-NOT-AVAIL", "§2023:14.9.3.4 GR5c — set to exist (nonfatal)")))];
    }

    /// <summary>The statements of <see cref="ConditionRaiseEmitter.RaiseCondition"/> for <paramref name="ecName"/>, to stand inside the raise site's own test.</summary>
    private ImmutableArray<EmitStmt> Raise(string ecName, string why, Func<EmitExpr>? detail = null) => raises.RaiseCondition(ecName, why, detail);

    /// <summary>The shared §2023:14.6.2.3.2 background resolver, held once rather than constructed per ALLOCATE: it caches the section-root sets it may need.</summary>
    private readonly InitialStateBackground _background = new(ctx);

    /// <summary>FREE (§2023:14.9.15.4 GR1, GR2: per operand, left to right): <c>CobolPtr.Free</c> runs the three-way of GR1 and stores the pointer back; the nonfatal
    /// EC-STORAGE-NOT-ALLOC (GR1c) is raised only when its checking is enabled (§2023:14.6.13.1.4: an unchecked nonfatal condition is not raised), and then the selection runs: a
    /// nonfatal condition with no handler, RESUME NEXT or a completed declarative continues (§2023:14.6.13.1.4 3), 4)).</summary>
    public ImmutableArray<EmitStmt> EmitFree(BoundFree s)
    {
        var tree = Tree;
        var b = tree.Builder;
        using var family = b.Family(EmitFamily.PointersAndAllocation);
        bool checkNotAlloc = Checking("EC-STORAGE-NOT-ALLOC");
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        foreach (var op in s.Operands)
        {
            var notAlloc = b.NewLocal(ctx.Names.Next(NameStems.NotAllocated), Bool);
            body.Add(b.LocalDecl(notAlloc));
            var freed = b.Call(RuntimeRefs.CobolPtr.Free, null, tree.Places.Read(op), b.AddressOf(b.LocalAt(notAlloc), EmitRefKind.Out));
            body.Add(tree.Places.Write(op, freed));
            if (checkNotAlloc)
                body.Add(b.If(b.Load(b.LocalAt(notAlloc)), b.Block(Raise("EC-STORAGE-NOT-ALLOC", "§2023:14.9.15.4 GR1c — nonfatal (§2023:14.6.13.1.1)"))));
        }
        return body.ToImmutable();
    }

    // ── SET Format 8: the screen of a function address ──────────────────────────────────────────

    /// <summary><c>SET function-pointer… TO function-pointer</c> (§2023:14.9.39.2 Format 8), written or implicit (§2023:14.9.20.4 GR4's SET of an INITIALIZE): the sender is
    /// evaluated once and its address screened and stored (<see cref="ScreenedStores"/>). A function-pointer's content is not an address of its prototype's signature by
    /// construction: its positions are storage a program can write through a based item, a redefinition or a group (§2023:13.18.60.4 GR26 is a rule of the program, and
    /// §2023:14.9.39.4 GR14 is its detection).</summary>
    public ImmutableArray<EmitStmt> EmitFunctionPointerCopy(IReadOnlyList<Place> receivers, Place sender)
    {
        var b = B;
        using var family = b.Family(EmitFamily.PointersAndAllocation);
        int id = ctx.Names.Ordinal(NameSequence.Pointer);
        var sent = b.NewLocal(ctx.Names.Next(NameStems.SetFunctionPointerOnce), RuntimeRefs.Types.FunctionPointer);
        return [b.LocalDecl(sent, Tree.Places.Read(sender)), .. ScreenedStores(sent, id, SignatureOf([sender, .. receivers]), receivers)];
    }

    /// <summary>The signature of the function-prototype "referenced in the definition of identifier-13" (§2023:14.9.39.4 GR14), as the identity a registered function states
    /// (<c>ProgramTable.FunctionSignatureMatches</c>): the first of <paramref name="pointers"/>, the sender and then its receivers, whose prototype is known. A returned item
    /// has a description without one, and §2023:14.9.39.3 SR20 gives the receivers the same signature. Null when none is known: any function then answers.</summary>
    private static string? SignatureOf(IEnumerable<Place> pointers) =>
        pointers.Select(p => PointerRestrictions.SignatureRestriction(p.Item)).FirstOrDefault(s => s is not null);

    /// <summary>The one screen of §2023:14.9.39.4 GR14 around the stores of a SET: an address that is neither NULL nor the address of a function of
    /// the signature <paramref name="signature"/> sets EC-FUNCTION-PTR-INVALID, "no data items are changed, and the execution of the SET statement is terminated". The
    /// store-skip is not checking-gated: the standard names the outcome, so it holds whether or not the condition is checked (docs/conformance D-ADDRNF); only the raise is.
    /// <para>The raise is the throw every condition of an operand makes, which the guard of the statement selects a declarative for (<see cref="EcCheckingEmitter.Gates"/>): a
    /// RESUME AT NEXT STATEMENT ends that statement. For an INITIALIZE it is the implicit INITIALIZE of one identifier-1, and "processing resumes at the next implicit
    /// INITIALIZE statement, if any" (§2023:14.9.20.4 GR3), as after a condition of its implicit MOVE: the elementary items that remain are not initialized.</para></summary>
    private ImmutableArray<EmitStmt> ScreenedStores(Local address, int id, string? signature, IReadOnlyList<Place> receivers)
    {
        var b = B;
        var bad = b.NewLocal(NameStems.FunctionPointerBad.At(id), Bool);
        var matches = b.Call(RuntimeRefs.ProgramAddresses.FunctionSignatureMatches, RunUnitNodes.Addresses(b), b.Load(b.LocalAt(address)), b.Constant(Text, signature));
        var declared = b.Commented(b.LocalDecl(bad, b.Unary(UnaryOp.Not, matches)), "§2023:14.9.39.4 GR14 / §2023:13.18.60.4 GR26");
        var stores = b.Block([.. receivers.SelectMany(t => Stored(t, () => b.Load(b.LocalAt(address))))]);
        var good = b.Unary(UnaryOp.Not, b.Load(b.LocalAt(bad)));
        return [declared, Checking(InvalidFunctionPointer)
            ? b.If(good, stores, b.Block(b.Throw(b.Call(RuntimeRefs.ProgramAddresses.InvalidFunctionPointer, RunUnitNodes.Addresses(b)))))
            : b.If(good, stores)];
    }

    /// <summary>§2023:14.9.39.4 GR14's exception condition.</summary>
    private const string InvalidFunctionPointer = "EC-FUNCTION-PTR-INVALID";

    /// <summary>The value of a function-pointer argument that is SET into the record the activating element allocates (§2023:14.2.3 GR9 and GR10): <paramref name="value"/>
    /// through the same rule in expression form, <c>ProgramAddresses.SentFunctionPointer</c>. The condition ends the statement before the activation.</summary>
    /// <param name="signature">The signature of the prototype the argument is restricted to, a data item's or a function-address-identifier's (§2023:8.4.3.12.4 GR3).</param>
    /// <param name="value">The address.</param>
    internal EmitExpr SentFunctionPointer(string? signature, EmitExpr value) =>
        B.Call(RuntimeRefs.ProgramAddresses.SentFunctionPointer, RunUnitNodes.Addresses(B), value, B.Constant(Text, signature), B.Constant(Bool, Checking(InvalidFunctionPointer)));

    /// <summary><paramref name="argument"/>, a <c>CobolArg</c> that holds the address of a function located at run time, with what the activation needs to perform the SET that fills the
    /// parameter's record: whether the statement checks §2023:14.9.39.4 GR14's condition (<c>CobolArg.LocatedFunctionChecking</c>).</summary>
    internal EmitExpr SentByActivation(EmitExpr argument) =>
        B.CloneWith(argument, B.PropertyInit(RuntimeRefs.CobolArg.LocatedFunctionChecking,
            B.New(RuntimeRefs.Nullable_1.New.On(Bool), B.Constant(Bool, Checking(InvalidFunctionPointer)))));

    // ── SET Formats 9 and 8: a pointer to a unit located by name ────────────────────────────────

    /// <summary><c>SET program-pointer… TO ENTRY {literal | identifier}</c> (§2023:14.9.39 Format 9 with the address-identifier of §2023:8.4.3.13): the named outermost program is
    /// located once through <c>ProgramAddresses.EntryOf</c>, its name read once so the lookup and the miss's message name the same content, and the result is stored into each
    /// receiver in order (§2023:14.9.39.4 GR16). Not locatable is GR4: the value is the NULL program address, which is stored, and EC-PROGRAM-NOT-FOUND is set to exist. The
    /// condition is fatal (Table 13): with checking enabled it is raised (<see cref="ConditionRaiseEmitter.RaiseCondition"/>, its detail the miss's reason as the CALL arm gives it), and
    /// unless a declarative or WHEN phrase RESUMEs the run unit terminates abnormally (§2023:14.6.13.1.3 5), 7)). With checking off §2023:14.6.13.1.3 8) leaves continuation to
    /// the implementor; this one continues with the NULL value.</summary>
    public ImmutableArray<EmitStmt> EmitSetEntry(BoundSetEntry s)
    {
        var tree = Tree;
        var b = tree.Builder;
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        using var family = b.Family(EmitFamily.PointersAndAllocation);
        int id = ctx.Names.Ordinal(NameSequence.Pointer);
        var name = b.NewLocal(NameStems.ProgramPointerName.At(id), Text);
        var notFound = b.NewLocal(NameStems.ProgramPointerNotFound.At(id), Bool);
        var located = b.NewLocal(NameStems.ProgramPointerEntry.At(id), RuntimeRefs.Types.ProgramPointer);
        body.Add(b.LocalDecl(name, UnitName(s.NameLiteral, s.NamePlace)));
        body.Add(b.LocalDecl(notFound));
        body.Add(b.Commented(b.LocalDecl(located, b.Call(RuntimeRefs.ProgramAddresses.EntryOf, RunUnitNodes.Addresses(b), b.Load(b.LocalAt(name)), b.AddressOf(b.LocalAt(notFound), EmitRefKind.Out))),
            "SET … TO ENTRY (ISO §2023:8.4.3.13.4 GR1/GR4)"));
        foreach (var t in s.Targets)
            body.AddRange(Stored(t, () => b.Load(b.LocalAt(located))));
        if (Checking("EC-PROGRAM-NOT-FOUND"))
            body.Add(b.If(b.Load(b.LocalAt(notFound)), b.Block(Raise("EC-PROGRAM-NOT-FOUND", "§2023:8.4.3.13.4 GR4 — set to exist",
                () => b.Call(RuntimeRefs.ProgramAddresses.AddressNotLocated, RunUnitNodes.Addresses(b), b.Load(b.LocalAt(name)), b.Constant(Bool, false))))));
        return body.ToImmutable();
    }

    /// <summary><c>SET function-pointer… TO ADDRESS OF FUNCTION {function-prototype-name-1 | identifier-1}</c> (§2023:14.9.39.2 Format 8 with the address-identifier of
    /// §2023:8.4.3.12): the function is located once through <c>ProgramAddresses.FunctionAddressOf</c> (§2023:8.4.3.12.4 GR1 and GR2, the externalized function-name,
    /// which for identifier-1's content is the one the REPOSITORY paragraph gives the function-prototype-name it holds), screened, and
    /// stored into each receiver. The <see cref="EmitSetEntry"/> twin, with a second screen:
    /// <list type="number">
    /// <item>§2023:8.4.3.12.4 GR4: not locatable, EC-FUNCTION-NOT-FOUND is set to exist and "the value of the address-identifier is the predefined address NULL". The value is
    /// defined, so the store still happens, and the raise is checking-gated; the condition is fatal (Table 13).</item>
    /// <item>§2023:14.9.39.4 GR14: located but of a different signature, EC-FUNCTION-PTR-INVALID, "no data items are changed, and the execution of the SET statement is terminated".
    /// The screen is the one a function-pointer sender gets (<see cref="ScreenedStores"/>). It runs only when the receivers' prototype has a compile-time signature
    /// (<see cref="BoundSetFunctionAddress.Signature"/>): with none there is nothing for "the same signature" to name, and a located function is a function.</item>
    /// </list></summary>
    public ImmutableArray<EmitStmt> EmitSetFunctionAddress(BoundSetFunctionAddress s)
    {
        var tree = Tree;
        var b = tree.Builder;
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        using var family = b.Family(EmitFamily.PointersAndAllocation);
        int id = ctx.Names.Ordinal(NameSequence.Pointer);
        var name = b.NewLocal(NameStems.FunctionPointerName.At(id), Text);
        var notFound = b.NewLocal(NameStems.FunctionPointerNotFound.At(id), Bool);
        var located = b.NewLocal(NameStems.FunctionPointerAddress.At(id), RuntimeRefs.Types.FunctionPointer);
        body.Add(b.LocalDecl(name, FunctionName(s.Address)));
        body.Add(b.LocalDecl(notFound));
        body.Add(b.Commented(b.LocalDecl(located, b.Call(RuntimeRefs.ProgramAddresses.FunctionAddressOf, RunUnitNodes.Addresses(b), b.Load(b.LocalAt(name)), b.AddressOf(b.LocalAt(notFound), EmitRefKind.Out))),
            "ADDRESS OF FUNCTION (ISO §2023:8.4.3.12.4 GR1/GR2)"));
        body.AddRange(s.Signature is { } signature
            ? ScreenedStores(located, id, signature, s.Targets)
            : s.Targets.SelectMany(t => Stored(t, () => b.Load(b.LocalAt(located)))));   // located or NULL, and no signature to compare
        if (Checking("EC-FUNCTION-NOT-FOUND"))
            body.Add(b.If(b.Load(b.LocalAt(notFound)), b.Block(Raise("EC-FUNCTION-NOT-FOUND", "§2023:8.4.3.12.4 GR4 — set to exist (fatal)",
                () => b.Call(RuntimeRefs.ProgramAddresses.AddressNotLocated, RunUnitNodes.Addresses(b), b.Load(b.LocalAt(name)), b.Constant(Bool, true))))));
        return body.ToImmutable();
    }
}
