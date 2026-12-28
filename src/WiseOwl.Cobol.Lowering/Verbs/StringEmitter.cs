// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Lowering.Verbs;


/// <summary>The STRING / UNSTRING verb emitter: both statements as emit-tree nodes of the <see cref="EmitFamily.StringHandling"/> family, built from
/// <see cref="OperandCharacters"/> for every operand (an operand's characters, §2023:14.9.43.4 GR3a, §2023:14.9.48.4 GR11), <see cref="PlaceTree"/> for every store and <c>RuntimeRefs</c> for every runtime call. Each statement
/// returns its nodes; a phrase body or an implicit MOVE is the statements its own emitter returns, placed where it runs.</summary>
internal sealed class StringEmitter(EmitContext ctx, NumericRenderer num, NumericStoreEmitter numericStore, EcState ecState, ConditionRaiseEmitter raises, MoveEmitter move,
    ReceiverBracketEmitter brackets, IStatementSink statements, OperandCharacters chars)
{
    private static readonly PrimitiveType Text = new(Primitive.String);
    private static readonly PrimitiveType Char = new(Primitive.Char);
    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly PrimitiveType Long = new(Primitive.Int64);
    private static readonly PrimitiveType Wide = new(Primitive.Int128);
    private static readonly PrimitiveType Bool = new(Primitive.Boolean);
    private static readonly ArrayType Characters = new(Char);

    /// <summary>STRING (ISO §2023:14.9.43): the transfers go into the receiver where it stands when its characters can be stored in
    /// place (<see cref="PlaceTree.StringReceiver"/>); otherwise the receiver's character image is materialized into one working <c>char[]</c>
    /// buffer (its current content, GR7 preserves every position the transfer does not touch; there is no space filling),
    /// each sending operand transfers into it in place via <c>StringTransfer</c> in statement order (GR3), and the
    /// final image becomes a string once and stores back through the receiver's own store path (one buffer per
    /// statement: a transfer that rebuilt the whole receiver per sending operand would cost O(k·n)). An operand that can occupy identifier-3's storage
    /// (GR10, Annex A.2 item 60, undefined) is read at its transfer from the storage the earlier transfers stored into,
    /// as libcob <c>cob_string_append</c> does (D-STR1, D-STR2, docs/conformance), after being identified up front
    /// like every operand (§2023:14.6.4 GR7); every other operand, a function-identifier included (D-STR4), is read once, up front. The pointer initializes from the POINTER item
    /// (GR4) or 1 (GR5), advances only with the per-character moves (GR6, the runtime kernel), and writes back,
    /// before the overflow phrases run, which may inspect it, only when the phrase was written. The overflow flag
    /// is latched across sendings by the kernel (GR8a) and dispatches ON / NOT ON OVERFLOW per GR8c/GR8e/GR9; under
    /// enabled checking the EC-OVERFLOW-STRING condition is raised first (GR8b, <see cref="EmitOverflow"/>).</summary>
    public ImmutableArray<EmitStmt> EmitString(BoundStringStmt s)
    {
        var b = ctx.NodeBuilder;
        using var family = b.Family(EmitFamily.StringHandling);
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        // The same identification for an object-property identifier-3 / identifier-4 (its object and,
        // for the read pointer, its GET) before the first operation; each SET follows that receiver's own store.
        body.AddRange(brackets.Identify(s.Into, s.Pointer));
        int id = ctx.Names.Ordinal(NameSequence.StringUnstring);
        var ptr = b.NewLocal(NameStems.StringPointer.At(id), Long);
        var ptr0 = b.NewLocal(NameStems.StringPointerAtStart.At(id), Long);
        var ovf = b.NewLocal(NameStems.StringOverflow.At(id), Bool);
        var acc = b.NewLocal(NameStems.StringInto.At(id), Characters);
        EmitExpr Load(Local l) => b.Load(b.LocalAt(l));
        // The operands are read in the order they are written. The statement's identification (bound ahead of it) holds each operand's
        // subscript and reference-modifier values, but the range tests that raise EC-BOUND-SUBSCRIPT / EC-BOUND-REF-MOD run
        // where the operand is READ, so the order of the reads is the order of identification §2023:14.6.4 GR7 fixes: "the
        // identifiers within a statement are evaluated in left to right order as the first operation of the execution of
        // that statement", and §2023:14.9.49.4 GR11 selects the declarative by the first condition in that order. Each sending
        // operand and delimiter that identifies at run time is therefore read here, in statement order, before
        // identifier-3 is read and before the POINTER item's value is taken. The transfers change only the working image,
        // so a value read here is the value the transfer would have read, except where an operand can occupy
        // identifier-3's storage (§2023:14.9.43.4 GR10): that operand is read again at its own transfer (D-STR1, D-STR2
        // below). A function is never such an operand: its result is a temporary item (§2023:8.4.3.2.4 GR1), evaluated once
        // here (D-STR4). The first sending follows no store, so it is never such an operand.
        // The content of a sending operand is referenced at its turn, not at its identification. §2023:14.9.43.4 GR3 processes the
        // sending operands in sequence and GR8 a) moves "no further data" once the position is outside identifier-3, so an operand
        // after that point is never referenced and §2023:14.6.13.2's last paragraph applies: "If the content of a sending operand is not
        // referenced by a given execution of a statement, any incompatible data in that operand is not detected." The read here takes the
        // characters unchecked (SendingRef.NotReferenced) where the statement checks content, and the check follows at the turn (Checks).
        var sendings = new List<StringSending>(s.Sendings.Count);
        foreach (var snd in s.Sendings)
        {
            // GR3a: the sender's CONTENT transfers per the alphanumeric-to-alphanumeric move mechanics, its raw
            // character image (a numeric sender contributes its sign-carrying zoned image), not a converted value.
            // GR2: a figurative literal-1 / literal-2 is a one-character item of identifier-3's usage, so its
            // HIGH-/LOW-VALUE comes from that usage's program collating sequence (§2023:8.3.3.6.4 GR6).
            var rereads = new List<(Local Local, EmitExpr Read)>();
            var checks = new List<(Local Local, EmitExpr Read)>();
            // The first sending follows no store of the statement, so nothing can reach its operands (GR10 needs a transfer
            // that stored before the operand is read): it is always read once, in order.
            bool first = sendings.Count == 0;
            body.AddRange(ReadOperand(b, snd.Value, NameStems.StringSending.At(id, sendings.Count), s, first, rereads, checks, out var src));
            EmitExpr delim;
            if (snd.BySize || snd.Delimiter is null) delim = b.Constant(Text, null);
            else body.AddRange(ReadOperand(b, snd.Delimiter, NameStems.StringDelimiter.At(id, sendings.Count), s, first, rereads, checks, out delim));
            bool reachable = !first && (ReadsStorageOf(snd.Value, s.Into) || (!snd.BySize && snd.Delimiter is { } d && ReadsStorageOf(d, s.Into)));
            sendings.Add(new StringSending(src, delim, reachable, rereads, checks));
        }
        // A dynamic-length identifier-3 (determination D-DL2, docs/conformance/3): GR6 and
        // GR8 are written over"the number of character positions in the data item referenced by identifier-3",
        // which for a dynamic-length receiver is its maximum size (ReceivingStore.DynamicReceivingSize); the
        // current length would make an empty item unwritable (every character an overflow). The working image is the
        // current content widened to that size with spaces (the characters §2023:14.9.39.4 GR39 gives any position a
        // dynamic-length item grows by) so GR7's "all other portions ... will contain data that was present
        // before" holds for every position the content already had. The new length is §2023:8.5.1.10.4's "length of
        // new content": the old content's, extended through the last position this execution wrote.
        // Place.DescribedItem is the one "whole item's description" question (§2023:8.4.3.3.4 GR5): a reference-modified
        // identifier-3 denotes no item, and §2023:8.5.1.10.4 makes it a fixed-length item of the current length.
        bool dynInto = s.Into.DescribedItem is { IsDynamicLength: true };
        var old = b.NewLocal(NameStems.StringOld.At(id), Text);
        // A receiver whose characters are in an area, or are a formal's, is stored in place: each transfer costs its own characters (PlaceTree.StringReceiver). Any other
        // receiver is read into the working image and stored back once.
        var inPlace = dynInto ? null : Places.StringReceiver(s.Into, NameStems.StringInto.At(id));
        // identifier-3 is "the receiving operand" (§2023:14.9.43.3 SR10) although its untouched positions are read below (GR7)
        body.AddRange(Places.ReferenceElements([s.Into], AccessDir.Receiving));
        // D-STR3: the pointer is stored last, so a sending operand or delimiter in its storage holds the characters the earlier transfers wrote. The store ahead of a checked read,
        // which lets a declarative see the pointer, is made only where no operand of the statement can read it.
        bool pointerSeenByDeclaratives = s.Pointer is { } position && !new StorageOverlap.Operands(
            s.Sendings.SelectMany(x => new[] { x.Value, x.Delimiter }).OfType<BoundFieldOperand>().Select(f => f.Place)).MayShareStorage(position);
        // Identifier-3 is stored once, so an object-property identifier-3 has its SET after that store
        // (ReceiverBracketEmitter.Receive), and not after the statement's ON OVERFLOW phrase bodies.
        body.AddRange(brackets.Receive(s.Into, null, () =>
        {
            var into = ImmutableArray.CreateBuilder<EmitStmt>();
            if (dynInto)
            {
                into.Add(b.LocalDecl(old, ReadReceiverImage(b, s.Into)));
                into.Add(b.LocalDecl(acc, b.Call(RuntimeRefs.String.ToCharArray, b.Call(RuntimeRefs.String.PadRight, Load(old),
                    b.Constant(Int, ReceivingStore.DynamicReceivingSize(s.Into.Item))))));
            }
            else if (inPlace is not null) into.AddRange(inPlace.Declared);
            else
                into.Add(b.LocalDecl(acc, b.Call(RuntimeRefs.String.ToCharArray, ReadReceiverImage(b, s.Into))));
            // The POINTER item is identifier-4, written after identifier-3, so its value is taken after identifier-3 is
            // read (the order above). ReceiverBracketEmitter.Receive emits this body inline, so the locals stay in scope
            // for the store-back below.
            into.Add(b.LocalDecl(ptr, s.Pointer is { } p0
                ? PointerValue(b, p0)                                                // GR4: the user's initial value (by VALUE; saturating)
                : b.Constant(Long, 1L)));                                           // GR5: implicit pointer of 1
            into.Add(b.LocalDecl(ptr0, Load(ptr)));   // the starting pointer: GR6 changes the POINTER item only when a character moves
            into.Add(b.LocalDecl(ovf, b.Constant(Bool, false)));
            EmitStmt StoreImage()
            {
                if (dynInto)
                {
                    // GR6 advances the pointer once per character moved, so a moved character's position is below the
                    // final pointer: the content reaches position ptr-1 exactly when anything moved (ptr != its start).
                    var length = b.Conditional(b.Binary(BinaryOp.NotEqual, Load(ptr), Load(ptr0)),
                        b.Call(RuntimeRefs.Math.Max_Int32_Int32, null, b.Call(RuntimeRefs.String.get_Length, Load(old)),
                            b.Convert(b.Binary(BinaryOp.Subtract, Load(ptr), b.Constant(Long, 1L)), Int, ConversionKind.NumericNarrowUnchecked)),
                        b.Call(RuntimeRefs.String.get_Length, Load(old)));
                    return WriteCharacters(b, s.Into, b.New(RuntimeRefs.String.New_CharArray_Int32_Int32, Load(acc), b.Constant(Int, 0), length));
                }
                return WriteImage(b, s.Into, b.New(RuntimeRefs.String.New_CharArray, Load(acc)));
            }
            for (int k = 0; k < sendings.Count; k++)
            {
                // D-STR1/D-STR2 (GR10 leaves an operand sharing identifier-3's storage undefined):
                // the statement runs IN PLACE, as libcob does, each sending operand and delimiter is read when its
                // transfer begins, so the image the earlier transfers built is stored first and the reachable operands
                // are read from it. The first transfer follows no store; an operand no store can reach keeps the
                // single up-front read and emits none of this.
                if (k > 0 && sendings[k].ReadsReceiver)
                {
                    if (inPlace is null) into.Add(StoreImage());
                    foreach (var (local, read) in sendings[k].Rereads) into.Add(b.Do(b.Store(b.LocalAt(local), read)));
                }
                if (sendings[k].Checks.Count > 0)
                {
                    // The operand's turn, when a character of it can be moved (GR8): the checked read of its content. The characters moved so far, and the
                    // pointer they advanced (GR6), are stored first, so a declarative the check runs sees the statement as it stands (the pointer unless an
                    // operand reads its storage). An object property's SET still follows the one store its bracket makes.
                    var turn = ImmutableArray.CreateBuilder<EmitStmt>();
                    if (k > 0)
                    {
                        if (inPlace is null && !sendings[k].ReadsReceiver) turn.Add(StoreImage());
                        if (pointerSeenByDeclaratives && s.Pointer is { } moved)
                            turn.Add(b.If(b.Binary(BinaryOp.NotEqual, Load(ptr), Load(ptr0)),
                                b.Block(numericStore.StoreArith(moved, new NumX(Load(ptr), 0), CobolRounding.Truncation))));
                    }
                    foreach (var (local, read) in sendings[k].Checks) turn.Add(b.Do(b.Store(b.LocalAt(local), read)));
                    into.Add(b.If(b.Call(RuntimeRefs.CobolStringOps.StringAccepts, null, inPlace?.Size ?? b.ArrayLength(Load(acc)), Load(ptr), Load(ovf)), b.Block(turn.ToImmutable())));
                }
                ImmutableArray<EmitExpr> sending = [sendings[k].Source, sendings[k].Delimiter, b.AddressOf(b.LocalAt(ptr)), b.AddressOf(b.LocalAt(ovf))];
                into.Add(inPlace?.Transfer(sending) ?? b.Do(b.Call(RuntimeRefs.CobolStringOps.StringTransfer, null, [Load(acc), .. sending])));
            }
            if (inPlace is null) into.Add(StoreImage());
            return into.ToImmutable();
        }));
        // GR6: the pointer item changes only as characters move. Storing it back unconditionally would rewrite an
        // unchanged pointer through its host carrier (a value past long arrives saturated), so it is
        // stored only when it moved, and a pointer that overflowed before any transfer keeps its exact value.
        // An object-property pointer is SET with its store, so the overflow phrases read the new value.
        if (s.Pointer is { } p)
        {
            var store = brackets.Receive(p, null, () => numericStore.StoreArith(p, new NumX(Load(ptr), 0), CobolRounding.Truncation));
            body.Add(b.If(b.Binary(BinaryOp.NotEqual, Load(ptr), Load(ptr0)), b.Block(store)));
        }
        body.AddRange(EmitOverflow(b, () => Load(ovf), "EC-OVERFLOW-STRING", s.OnOverflow, s.NotOnOverflow));   // GR8b
        return body.ToImmutable();
    }

    /// <summary>The POINTER item's value as the host <c>long</c> a pointer starts from (GR4 / GR11a): the item by VALUE, saturating, as <c>CobolNum.Position</c> narrows it.</summary>
    private EmitExpr PointerValue(EmitBuilder b, Place pointer) =>
        new NumNodes(b).HostInt64(NumericRenderer.AlignNode(num.AsNum(new BoundFieldOperand(pointer), ReceiverContext.None), 0));

    /// <summary>STRING's in-order read of one sending operand or delimiter: the <paramref name="read"/> is evaluated into
    /// <paramref name="local"/> at this point of the statement when the operand identifies at run time
    /// (<see cref="ItemIdentification.IdentifiesAtRunTime(BoundOperand)"/>), so its range tests run in statement order, or when its own turn reads it again
    /// (<paramref name="readAgain"/>); a literal or figurative constant evaluates nothing and stays inline. It returns the local's declaration, and the operand's value through
    /// <paramref name="value"/>.</summary>
    private ImmutableArray<EmitStmt> ReadInOrder(EmitBuilder b, BoundOperand operand, EmitExpr read, string name, bool readAgain, out EmitExpr value, out Local? local)
    {
        local = null;
        value = read;
        if (!readAgain && !ItemIdentification.IdentifiesAtRunTime(operand)) return [];
        local = b.NewLocal(name, Text);
        var declaration = b.LocalDecl(local, read);
        value = b.Load(b.LocalAt(local));
        return [declaration];
    }

    /// <summary>One sending operand's or delimiter's characters for <c>StringTransfer</c>: its one rendering
    /// (<see cref="OperandCharacters.AsString"/>, in the receiver's character category). Every operand is read once, in statement
    /// order (<see cref="ReadInOrder"/>, §2023:14.6.4 7). A data-item reference of a later sending that can occupy
    /// identifier-3's storage (<see cref="ReadsStorageOf"/>) adds its (local, rendering) pair to <paramref name="rereads"/>,
    /// which the emitter assigns again when the operand's own transfer begins (D-STR1, D-STR2). A FUNCTION never does
    /// (D-STR4): a function-identifier "references a temporary data item whose value is determined when the
    /// function is referenced at runtime" (§2023:8.4.3.2.4 GR1), so no transfer can store into it and §2023:14.9.43.4 GR10's overlap
    /// never reaches it; it is evaluated once, with the statement's other identifiers (§2023:14.6.4 GR7), whatever its
    /// arguments are, FUNCTION RANDOM and a user-defined function included. A data item whose content the statement checks
    /// (<see cref="ChecksContent"/>) is read here unchecked and adds its (local, checked rendering) pair to
    /// <paramref name="checks"/>, which the emitter assigns at the operand's turn.</summary>
    private ImmutableArray<EmitStmt> ReadOperand(EmitBuilder b, BoundOperand operand, string name, BoundStringStmt s, bool first, List<(Local Local, EmitExpr Read)> rereads,
        List<(Local Local, EmitExpr Read)> checks, out EmitExpr value)
    {
        bool checkedAtTurn = ChecksContent(operand);
        var read = chars.AsString(operand, sending: checkedAtTurn ? SendingRef.NotReferenced : SendingRef.Normal, category: s.CharacterCategory);
        var declared = ReadInOrder(b, operand, read, name, checkedAtTurn, out value, out var local);
        if (!first && ReadsStorageOf(operand, s.Into) && local is not null) rereads.Add((local, read));
        if (checkedAtTurn) checks.Add((local!, chars.AsString(operand, category: s.CharacterCategory)));
        return declared;
    }

    /// <summary>Does this statement check the content of the data item <paramref name="operand"/> (§2023:14.6.13.2 rules 1 to 3): an item of category numeric or
    /// boolean, where checking for the rule's exception condition is on?</summary>
    private bool ChecksContent(BoundOperand operand) =>
        operand is BoundFieldOperand { Place: var p }
        && (p is RefModPlace window ? window.Category : p.Item.Pic?.Category) is PicCategory.Numeric or PicCategory.Boolean
        && (ecState.Checks("EC-DATA-INCOMPATIBLE") || ecState.Checks("EC-DATA-NOT-FINITE"));

    /// <summary>Can a transfer of this STRING reach this operand? (§2023:14.9.43.4 GR10, Annex A.2 item
    /// 60). Identifier-3 is the one place a STRING stores before it ends (the POINTER item is stored last, after every
    /// transfer), so an operand needs the in-place read exactly when it is a data-item reference
    /// <see cref="StorageOverlap.MayShareStorage"/> cannot prove disjoint from identifier-3. A literal and a figurative
    /// constant read no storage, and a function's result is a temporary item that no transfer stores into
    /// (§2023:8.4.3.2.4 GR1; D-STR4). The one decision: the emitter asks here and derives nothing from a
    /// record walk.</summary>
    private static bool ReadsStorageOf(BoundOperand operand, Place receiver)
        => operand is BoundFieldOperand f && StorageOverlap.MayShareStorage(f.Place, receiver);

    /// <summary>One sending (identifier/literal-1 with its DELIMITED BY phrase) as <c>StringTransfer</c> takes it:
    /// <paramref name="Source"/> and <paramref name="Delimiter"/> are the characters (a local or the inline rendering,
    /// <c>null</c> for DELIMITED BY SIZE); <paramref name="ReadsReceiver"/> says some operand of it may share
    /// identifier-3's storage, and <paramref name="Rereads"/> are the locals to assign again at its transfer;
    /// <paramref name="Checks"/> are the locals whose content is checked at its turn.</summary>
    private sealed record StringSending(EmitExpr Source, EmitExpr Delimiter, bool ReadsReceiver, IReadOnlyList<(Local Local, EmitExpr Read)> Rereads,
        IReadOnlyList<(Local Local, EmitExpr Read)> Checks);

    /// <summary>UNSTRING (ISO §2023:14.9.48): the sender's image and the delimiter values are read at initiation and
    /// again before each later receiving area wherever a store of the statement can reach them (operand overlap is
    /// undefined, GR18, the in-place model of docs/conformance D-UNS1/D-UNS2, <see cref="LiveReads"/>), the
    /// pointer initializes from the POINTER item or 1 (GR11a; at <c>--std 85</c> a statement with no POINTER phrase has no
    /// pointer to test, §1985:VI.6.27.4 GR17a is the phrase's alone) and the TALLYING item receives its content at the
    /// end plus the count of receiving areas acted upon (GR14, the statement adds to it; D-UNS3). An initiation pointer
    /// outside [1, size(sender)] is the GR15a overflow and terminates the operation before any transfer (GR16a); otherwise each receiving area gets
    /// one <c>UnstringExtract</c> (GR11b-f), its result stored per the MOVE rules (GR11c, so two
    /// contiguous delimiters space-fill an alphanumeric receiver and zero-fill a numeric one, GR8), an ALL
    /// delimiter's repeats consumed after that INTO store (GR7; <see cref="EmitAllRun"/>), DELIMITER IN /
    /// COUNT IN stored per GR11d/e, and the tally bumped, all skipped when the sender was already exhausted
    /// (GR11g: that receiver is not acted upon; exhaustion is not overflow, GR15). After the receivers, unexamined
    /// sender characters with every receiver acted upon raise the GR15b overflow. Pointer/tally write back before
    /// the ON / NOT ON OVERFLOW dispatch (GR16c/GR16e/GR17), where under enabled checking EC-OVERFLOW-UNSTRING is raised first
    /// (GR16b). A zero-length identifier-1 ends the statement first of all (GR2, from 2002), outside every one of those steps.</summary>
    public ImmutableArray<EmitStmt> EmitUnstring(BoundUnstringStmt s)
    {
        var b = ctx.NodeBuilder;
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        using var family = b.Family(EmitFamily.StringHandling);
        // §2023:14.6.4 GR7: every identifier of the statement is identified once, left to right, as its first operation:
        // §2023:14.9.48.4 states no other timing, so `UNSTRING S INTO I UE(I)` stores into UE(1), the
        // occurrence I named before the first store changed it. The binder did it (BoundIdentify precedes the statement).
        // An object-property receiver is identified with the others (its object, and the GET of a read
        // POINTER or TALLYING item) before the first operation; each SET follows that receiver's own store. A receiving area the
        // statement never reaches keeps its identification and is not SET.
        body.AddRange(brackets.Identify([.. s.Receivers.SelectMany(r => new[] { r.Target, r.DelimiterIn, r.CountIn }), s.Pointer, s.Tallying]));
        int id = ctx.Names.Ordinal(NameSequence.StringUnstring);
        // A sender whose characters are in an area, or are a formal's, is examined where it stands: the statement costs what it examines (PlaceTree.UnstringSender). Any other
        // sender is read as a string.
        var src = b.NewLocal(NameStems.UnstringSending.At(id), SenderInPlace(s) is null ? Text : RuntimeRefs.Types.UnstringSender);
        // an operand (may be a function)
        body.Add(b.LocalDecl(src, SenderValue(s)));
        // §2023:14.9.48.4 GR2: "If the data item referenced by identifier-1 is a zero-length item, execution
        // of the UNSTRING statement terminates immediately.": before any initiation test, so the GR15 a) overflow
        // (a pointer of 1 is past a zero-length sender) is never evaluated, EC-OVERFLOW-UNSTRING is never set, and
        // neither the ON nor the NOT ON OVERFLOW imperative runs (GR17 acts "after completion of the transfer of
        // data", and none takes place); the pointer and the tally are untouched. The rest of the statement is this
        // guard's scope.
        // §1985:VI.6.27.4 has no such rule (GR17a makes a written pointer of 1 past a size of 0 an overflow), so the guard is the
        // 2002+ rule's alone (DialectBehaviors.UnstringZeroLengthSenderTerminates); at 85 a statement with no
        // POINTER phrase from a sender of size 0 is no overflow and its first transfer happens (below).
        var rest = EmitUnstringBody(b, s, id, src);
        if (DialectBehaviors.IsActive(DialectBehavior.UnstringZeroLengthSenderTerminates, ctx.Data.DialectLevel))
            body.Add(b.If(b.Binary(BinaryOp.NotEqual, SenderLength(b, src), b.Constant(Int, 0)), b.Block(rest)));
        else
            body.AddRange(rest);
        return body.ToImmutable();
    }

    /// <summary>UNSTRING after the zero-length guard: the delimiters, the pointer, the receiving areas, the pointer and tally write-back and the overflow phrases.</summary>
    private ImmutableArray<EmitStmt> EmitUnstringBody(EmitBuilder b, BoundUnstringStmt s, int id, Local src)
    {
        using var family = b.Family(EmitFamily.StringHandling);
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        var dels = b.NewLocal(NameStems.UnstringDelimiters.At(id), new ArrayType(Text));
        var alls = b.NewLocal(NameStems.UnstringAll.At(id), new ArrayType(Bool));
        var ptr = b.NewLocal(NameStems.UnstringPointer.At(id), Long);
        var ptr0 = b.NewLocal(NameStems.UnstringPointerAtStart.At(id), Long);
        var tly = b.NewLocal(NameStems.UnstringTally.At(id), Wide);
        var ovf = b.NewLocal(NameStems.UnstringOverflow.At(id), Bool);
        var nodes = new NumNodes(b);
        EmitExpr Load(Local l) => b.Load(b.LocalAt(l));
        EmitExpr Length64() => b.Convert(SenderLength(b, src), Long, ConversionKind.NumericWiden);
        bool hasAll = s.Delimiters.Any(d => d.All);
        if (s.Delimiters.Count > 0)
        {
            // GR10: applied in statement order (the kernel's earliest-match-then-first-listed scan); a figurative
            // is its single character (GR7), a NATIONAL literal when identifier-1 is national, so its HIGH-/LOW-VALUE
            // is the national sequence's (§2023:8.3.3.6.4 GR6); a field delimiter is its full content,
            // trailing spaces included (GR9: the delimiter is the content of the item, so it is never trimmed).
            body.Add(b.LocalDecl(dels, b.ArrayInit(Text, [.. s.Delimiters.Select(d => DelimiterText(s, d))])));
            // GR7: which listed delimiters carry the ALL phrase; read only where a repeat run can follow a match.
            if (hasAll) body.Add(b.LocalDecl(alls, b.ArrayInit(Bool, [.. s.Delimiters.Select(d => (EmitExpr)b.Constant(Bool, d.All))])));
        }
        else
            body.Add(b.LocalDecl(dels, b.Call(new MethodInstance(RuntimeRefs.Array.Empty, [Text]), null)));
        body.Add(b.LocalDecl(ptr, s.Pointer is { } p0
            ? PointerValue(b, p0)                                                    // GR11a / GR12: user-initialized (by VALUE; saturating)
            : b.Constant(Long, 1L)));                                                // GR11a: leftmost position
        body.Add(b.LocalDecl(ptr0, Load(ptr)));
        // GR14: the receiving areas acted upon are counted here (exact: a count is summed, never narrowed) and
        // added to the TALLYING item's content when the statement ends (D-UNS3), so an INTO or COUNT IN store into
        // the TALLYING item is part of the sum, libcob's cob_unstring_tallying after the last cob_unstring_into.
        body.Add(b.LocalDecl(tly, nodes.W(b.Constant(Int, 0))));
        body.Add(b.LocalDecl(ovf, b.Constant(Bool, false)));
        var live = LiveReads.Of(s);

        // §1985:VI.6.27.4 GR17a is the POINTER phrase's: "the value in the data item referenced by identifier-7 is less than 1 or
        // greater than the size of the data item referenced by identifier-1" has no identifier-7 to test when the phrase is
        // absent, and GR13a only starts the examination "with the leftmost character position". Without a
        // POINTER phrase the sender of size 0 at --std 85 therefore starts the first transfer of GR13 (UnstringExtract's
        // `initiating`) and GR17b finds no unexamined character; from 2002 the GR2 guard above already ended the statement,
        // and a non-empty sender holds the implicit position 1, so the test could never fire.
        ImmutableArray<EmitStmt> Receivers()
        {
            using var inner = b.Family(EmitFamily.StringHandling);
            var areas = ImmutableArray.CreateBuilder<EmitStmt>();
            // GR11 b)'s examination size is read only when it can govern: with no DELIMITED phrase, or when every
            // delimiter is an IDENTIFIER, GR9: "When neither literal-1 nor literal-2 is specified and all data items
            // referenced by identifier-2 and identifier-3 are zero-length items, it is as if the DELIMITED phrase
            // were not specified". A literal delimiter is never zero-length (SR1), so one of them settles it; an
            // identifier is a data item OR a function-identifier (§2023:8.4.3.1.2), and either may be zero-length.
            bool sizeCanGovern = s.Delimiters.All(d => d.Value is BoundFieldOperand or BoundComputedOperand);
            for (int k = 0; k < s.Receivers.Count; k++)
                areas.AddRange(EmitReceivingArea(b, s, id, k, src, dels, alls, ptr, tly, live, hasAll, sizeCanGovern));
            // unexamined characters remain (ISO §2023:14.9.48.4 GR15b)
            areas.Add(b.If(b.Binary(BinaryOp.LessOrEqual, Load(ptr), Length64()), b.Block(b.Do(b.Store(b.LocalAt(ovf), b.Constant(Bool, true))))));
            return areas.ToImmutable();
        }
        var receivers = Receivers();
        if (s.Pointer is not null)
            body.Add(b.If(b.Logical(LogicalOp.OrElse, b.Binary(BinaryOp.Less, Load(ptr), b.Constant(Long, 1L)), b.Binary(BinaryOp.Greater, Load(ptr), Length64())),
                b.Block(b.Do(b.Store(b.LocalAt(ovf), b.Constant(Bool, true)))),                    // GR15a; GR16a terminates: no transfer
                b.Block(receivers)));
        else
            body.AddRange(receivers);

        // GR14 / D-UNS3: the TALLYING item's content now (after every INTO and COUNT IN store) plus the count of areas
        // acted upon; without an overlap that is "its value at the beginning plus the count". Stored before the pointer
        // so that, when both name one item, the pointer is the last value stored (D-UNS3; libcob cob_unstring_finish).
        if (s.Tallying is { } t)
            body.AddRange(brackets.Receive(t, null, () => numericStore.StoreSum(t, "+", new NumX(Load(tly), 0))));
        // GR13: stored only when the pointer moved (as in STRING), so a pointer that
        // was out of range before any examination keeps its exact value.
        if (s.Pointer is { } p)
        {
            var store = brackets.Receive(p, null, () => numericStore.StoreArith(p, new NumX(Load(ptr), 0), CobolRounding.Truncation));
            body.Add(b.If(b.Binary(BinaryOp.NotEqual, Load(ptr), Load(ptr0)), b.Block(store)));
        }
        body.AddRange(EmitOverflow(b, () => Load(ovf), "EC-OVERFLOW-UNSTRING", s.OnOverflow, s.NotOnOverflow));   // GR16b
        return body.ToImmutable();
    }

    /// <summary>One receiving area of an UNSTRING: its examination, its INTO, ALL-run, DELIMITER IN and COUNT IN stores and its tally (GR11).</summary>
    private ImmutableArray<EmitStmt> EmitReceivingArea(EmitBuilder b, BoundUnstringStmt s, int id, int k, Local src, Local dels, Local alls, Local ptr, Local tly, LiveReads live,
        bool hasAll, bool sizeCanGovern)
    {
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        var r = s.Receivers[k];
        var count = b.NewLocal(NameStems.UnstringCount.At(id, k), Long);
        var field = b.NewLocal(NameStems.UnstringField.At(id, k), Text);
        var delimiter = b.NewLocal(NameStems.UnstringDelimiter.At(id, k), Text);
        var matched = b.NewLocal(NameStems.UnstringDelimiterIndex.At(id, k), Int);   // the matched delimiter's position in the list, −1 for none
        EmitExpr Load(Local l) => b.Load(b.LocalAt(l));
        // GR11 b): "the size of the current receiving area", a property of the receiver at execution (an
        // ANY LENGTH formal's argument length, a reference modifier's evaluated length), asked of the one
        // receiving-size reader (not a binder integer, which would be 1 for ANY LENGTH and would leave a
        // reference-modified receiver unimplemented).
        var size = sizeCanGovern ? ReceivingStore.ExaminationSize(b, Places, r.Target) : b.Constant(Int, 0);
        // D-UNS1 / D-UNS2 (GR18; A.2 item 61): an operand a store of this statement can reach is read again
        // before every receiving area after the first, so it is seen as the previous area's INTO, DELIMITER IN
        // and COUNT IN stores left it. The first area needs none: nothing has been stored yet.
        if (k > 0) body.AddRange(EmitReread(b, live, s, src, dels));
        // The count is declared first, ahead of the out values, in the method's locals.
        body.Add(b.LocalDecl(count));
        body.Add(b.LocalDecl(field));
        body.Add(b.LocalDecl(delimiter));
        body.Add(b.LocalDecl(matched));
        ImmutableArray<EmitExpr> examination = [Load(dels), size, b.AddressOf(b.LocalAt(ptr)), b.AddressOf(b.LocalAt(field), EmitRefKind.Out),
            b.AddressOf(b.LocalAt(delimiter), EmitRefKind.Out), b.AddressOf(b.LocalAt(matched), EmitRefKind.Out), b.Constant(Bool, k == 0)];
        body.Add(b.Do(b.Store(b.LocalAt(count), b.Convert(OnSender(b, src, RuntimeRefs.CobolStringOps.UnstringExtract, RuntimeRefs.UnstringSender.Extract, examination),
            Long, ConversionKind.NumericWiden, isImplicit: true))));
        // −1: not acted upon (GR11g)
        ImmutableArray<EmitStmt> Acted()
        {
            using var inner = b.Family(EmitFamily.StringHandling);
            var area = ImmutableArray.CreateBuilder<EmitStmt>();
            // GR11 c): the examined characters are the conceptual elementary item, moved "according to
            // the rules for the MOVE statement", by the bound MOVE, never a private copy of its rules.
            area.Add(WriteCharacters(b, s.Examined, Load(field)));
            if (r.ZeroFill is { } zero)
            {
                // GR8: two contiguous delimiters zero-fill a NUMERIC receiver (the MOVE rules would give
                // the zero-length sender's SPACE, §2023:14.9.25.4 GR1/GR2).
                var zeroed = move.Emit(zero);
                var stored = move.Emit(r.Store);
                area.Add(b.If(b.Binary(BinaryOp.Equal, Load(count), b.Constant(Long, 0L)), b.Block(zeroed), b.Block(stored)));
            }
            else
                area.AddRange(move.Emit(r.Store));
            if (hasAll) area.AddRange(EmitAllRun(b, live, s, src, dels, alls, ptr, matched));
            if (r.DelimiterStore is { } ds)
            {
                // GR11 d): the delimiting characters, the same conceptual-item shape; an end-of-data
                // delimiting condition leaves them empty, which the MOVE rules space-fill (GR1/GR2).
                // D-UNS2: an identifier delimiter an INTO store reached is moved as it now stands.
                area.AddRange(EmitDelimiterReread(b, live, s, matched, delimiter));
                area.Add(WriteCharacters(b, s.Delimiting!, Load(delimiter)));
                area.AddRange(move.Emit(ds));
            }
            if (r.CountIn is { } ci) area.AddRange(brackets.Receive(ci, null, () => numericStore.StoreArith(ci, new NumX(Load(count), 0), CobolRounding.Truncation)));   // GR11e
            // GR14: per receiver acted upon
            area.Add(b.Do(b.Store(b.LocalAt(tly), new NumNodes(b).Add(Load(tly), b.Constant(Int, 1)))));
            return area.ToImmutable();
        }
        var acted = Acted();
        body.Add(b.If(b.Binary(BinaryOp.GreaterOrEqual, Load(count), b.Constant(Long, 0L)), b.Block(acted)));
        return body.ToImmutable();
    }

    /// <summary>The sender (GR11): where its characters stand when they can be examined there (<see cref="SenderInPlace"/>), else its character image (a field's raw image;
    /// an operand, which may be a function). The one rendering of identifier-1, used at initiation and at every re-read.</summary>
    private EmitExpr SenderValue(BoundUnstringStmt s) => SenderInPlace(s) ?? chars.AsString(s.Source);

    private EmitExpr? SenderInPlace(BoundUnstringStmt s) => s.Source is BoundFieldOperand f ? Places.UnstringSender(f.Place) : null;

    /// <summary>The size of the sender in the local <paramref name="src"/>, a string or an <c>UnstringSender</c>.</summary>
    private static EmitExpr SenderLength(EmitBuilder b, Local src) =>
        src.Type == Text ? b.Call(RuntimeRefs.String.get_Length, b.Load(b.LocalAt(src))) : b.Call(RuntimeRefs.UnstringSender.get_Length, b.AddressOf(b.LocalAt(src)));

    /// <summary>The kernel of an examination over the sender in <paramref name="src"/>: <paramref name="ofString"/>, or the <c>UnstringSender</c>'s own.</summary>
    private static EmitExpr OnSender(EmitBuilder b, Local src, MethodRef ofString, MethodRef inPlace, ImmutableArray<EmitExpr> arguments) =>
        src.Type == Text ? b.Call(ofString, null, [b.Load(b.LocalAt(src)), .. arguments]) : b.Call(inPlace, b.AddressOf(b.LocalAt(src)), [.. arguments]);
    /// <summary>One delimiter's value (GR7 / GR9 / GR10): a figurative takes the program collating sequence of
    /// identifier-1's category (§2023:8.3.3.6.4 GR6). The one rendering, as <see cref="SenderValue"/>.</summary>
    private EmitExpr DelimiterText(BoundUnstringStmt s, BoundUnstringDelimiter d) => chars.AsString(d.Value, category: s.CharacterCategory);

    /// <summary>Which operands of an UNSTRING are read again while it runs (ISO §2023:14.9.48.4 GR18,
    /// Annex A.2 item 61; docs/conformance D-UNS1 and D-UNS2). The standard leaves an UNSTRING whose identifier-1,
    /// -2 or -3 shares storage with identifier-4, -5 or -6 undefined, and WiseOwl COBOL follows GnuCOBOL: the
    /// statement runs in place. The operands a store of the statement can reach are exactly the sender and the
    /// identifier delimiters; the stores are the receiving areas, the DELIMITER IN items and the COUNT IN items (the
    /// POINTER and TALLYING items are stored after the last area and cannot steer it). A literal, a figurative or a
    /// function result is never in a store's reach. <see cref="StorageOverlap.MayShareStorage"/> is the one decision, so an
    /// UNSTRING whose operands are disjoint renders no re-read at all.</summary>
    /// <param name="Sender">identifier-1 is a field some store can reach.</param>
    /// <param name="Delimiters">The positions, in the DELIMITED BY list, of the identifier delimiters some store can reach.</param>
    private sealed record LiveReads(bool Sender, IReadOnlyList<int> Delimiters)
    {
        public static LiveReads Of(BoundUnstringStmt s)
        {
            var stores = s.Receivers.SelectMany(r => new[] { r.Target, r.DelimiterIn, r.CountIn })
                .OfType<Place>().ToList();
            bool Reached(BoundOperand o) =>
                o is BoundFieldOperand f && stores.Any(t => StorageOverlap.MayShareStorage(f.Place, t));
            return new LiveReads(
                Reached(s.Source),
                [.. Enumerable.Range(0, s.Delimiters.Count).Where(i => Reached(s.Delimiters[i].Value))]);
        }
    }

    /// <summary>Re-read the reachable sender and identifier delimiters into the working locals the examination of
    /// the next receiving area runs over (D-UNS1, D-UNS2). A fixed-length item re-reads at its initiation size; a
    /// variable-length sender (OCCURS DEPENDING ON, dynamic length) is re-read at its CURRENT extent.</summary>
    private ImmutableArray<EmitStmt> EmitReread(EmitBuilder b, LiveReads live, BoundUnstringStmt s, Local src, Local dels)
    {
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        if (live.Sender) body.Add(b.Do(b.Store(b.LocalAt(src), SenderValue(s))));
        foreach (int i in live.Delimiters) body.Add(b.Do(b.Store(DelimiterSlot(b, dels, i), DelimiterText(s, s.Delimiters[i]))));
        return body.ToImmutable();
    }

    private static EmitPlace DelimiterSlot(EmitBuilder b, Local dels, int i) => b.ElementAt(b.Load(b.LocalAt(dels)), b.Constant(Int, i));

    /// <summary>GR7's ALL run, consumed after the receiving area's INTO store and before its DELIMITER IN and COUNT IN
    /// stores (D-UNS2, libcob <c>cob_unstring_into</c>: <c>cob_memcpy</c> into the receiving area, then the loop that
    /// skips the delimiter's repeats against the delimiter item's own storage, then the DELIMITER IN and COUNT IN
    /// moves). The sender and the matched delimiter are read again first where a store of the statement can reach
    /// them, so the run is measured over what the INTO store left; an UNSTRING whose operands are disjoint, or whose
    /// delimiters are literals, renders the bare kernel call and nothing else. <paramref name="matched"/> names
    /// the local holding the matched position (<c>CobolStringOps.UnstringExtract</c>'s <c>matched</c>).</summary>
    private ImmutableArray<EmitStmt> EmitAllRun(EmitBuilder b, LiveReads live, BoundUnstringStmt s, Local src, Local dels, Local alls, Local ptr, Local matched)
    {
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        if (live.Sender) body.Add(b.Do(b.Store(b.LocalAt(src), SenderValue(s))));
        foreach (int i in live.Delimiters.Where(i => s.Delimiters[i].All))
            body.Add(b.If(b.Binary(BinaryOp.Equal, b.Load(b.LocalAt(matched)), b.Constant(Int, i)),
                b.Block(b.Do(b.Store(DelimiterSlot(b, dels, i), DelimiterText(s, s.Delimiters[i]))))));
        body.Add(b.Do(OnSender(b, src, RuntimeRefs.CobolStringOps.UnstringSkipRun, RuntimeRefs.UnstringSender.SkipRun,
            [b.Load(b.LocalAt(dels)), b.Load(b.LocalAt(alls)), b.Load(b.LocalAt(matched)), b.AddressOf(b.LocalAt(ptr))])));
        return body.ToImmutable();
    }

    /// <summary>DELIMITER IN receives the matched identifier delimiter's content after the INTO store (D-UNS2,
    /// libcob <c>cob_unstring_into</c>: the delimiting characters are copied from the delimiter item's own storage
    /// once the receiving area has been written), so when an INTO store reached it the live content replaces the
    /// occurrence the examination matched. <paramref name="matched"/> names the local holding the matched
    /// position (<c>CobolStringOps.UnstringExtract</c>'s <c>matched</c>, −1 for an end-of-sender examination, which stays empty).</summary>
    private ImmutableArray<EmitStmt> EmitDelimiterReread(EmitBuilder b, LiveReads live, BoundUnstringStmt s, Local matched, Local delimiter) =>
        [.. live.Delimiters.Select(i => (EmitStmt)b.If(b.Binary(BinaryOp.Equal, b.Load(b.LocalAt(matched)), b.Constant(Int, i)),
            b.Block(b.Do(b.Store(b.LocalAt(delimiter), DelimiterText(s, s.Delimiters[i]))))))];

    /// <summary>The shared ON / NOT ON OVERFLOW dispatch (STRING GR8c/8e/GR9; UNSTRING GR16c/16e/GR17): the ON
    /// imperative runs exactly when the flag is set, the NOT imperative exactly when it is not; with neither
    /// phrase the (nonfatal) condition lets execution continue, §2023:14.6.13.1.4. Under enabled EC-OVERFLOW checking
    /// (>>TURN, §2023:7.3.25) the raise (status + the no-phrase F3 selection) precedes the phrase branch: STRING
    /// GR8b / UNSTRING GR16b via the <see cref="ConditionRaiseEmitter"/> overflow emission.</summary>
    private ImmutableArray<EmitStmt> EmitOverflow(EmitBuilder b, Func<EmitExpr> flag, string ecName, IReadOnlyList<BoundStatement>? onOverflow, IReadOnlyList<BoundStatement>? notOnOverflow)
    {
        var raised = raises.EmitOverflow(flag(), ecName, hasPhrase: onOverflow is not null);
        return [.. raised, .. ConditionalPhrase.ComplementaryPair(b, statements, flag, onOverflow, notOnOverflow)];
    }

    /// <summary>The character image of the STRING receiver, in the direction its store takes (§1985:VI.5.8.4 GR3b; §2023:13.18.38.4 GR8b):
    /// a group holding an OCCURS DEPENDING ON table whose object lies inside the group is a receiving item of its maximum
    /// length, so the image read here is as long as the one <see cref="WriteImage"/> stores. Identifier-3 is a receiving operand, whose
    /// content no rule of §2023:14.6.13.2 checks (its NOTE 2).</summary>
    private EmitExpr ReadReceiverImage(EmitBuilder b, Place p) =>
        p is OdoGroupPlace ? Places.ReceivingGroupValue(p) : chars.AsString(new BoundFieldOperand(p), sending: SendingRef.NotReferenced);

    /// <summary>Store the character <paramref name="image"/> into the conceptual dynamic-length item <paramref name="p"/> (<c>CobolDynString.Store</c>: a dynamic-length
    /// receiver replaces its content, truncating on the right at its maximum size and padding nothing, §2023:8.5.1.10.4).</summary>
    private EmitStmt WriteCharacters(EmitBuilder b, Place p, EmitExpr image)
    {
        if (!p.Item.IsDynamicLength)
            throw new InvalidOperationException($"'{p.Item.CobolName ?? "FILLER"}' is a conceptual character item and must be dynamic-length (§2023:14.9.48.4 GR11 c, §2023:14.9.43.4 GR6)");
        return Write(p, b.Call(RuntimeRefs.CobolDynString.Store, null, image, b.Constant(Int, p.Item.DynMaxSize)));
    }

    /// <summary>Store a full-width character image back into the STRING receiver, preserving its storage shape
    /// (§2023:14.9.43.4 GR7, the image already carries the untouched positions): a character-image group distributes
    /// via <c>FromImage</c>; a Tier-B view / reference window splices through its own <c>Write</c>; an
    /// alphanumeric, NATIONAL, USAGE DISPLAY boolean or image-stored receiver (a numeric item of usage display or
    /// national, which SR1 admits and which holds the characters GR6 moves into it) assigns the image directly
    /// (same width by construction, a national elementary item is a string of national character positions, and
    /// §2023:14.9.43.4 GR3a moves "national-to-national" with no space fill, GR7 keeping every position not written; a
    /// display boolean item is a string of '0' / '1' characters).</summary>
    private EmitStmt WriteImage(EmitBuilder b, Place p, EmitExpr image)
    {
        // A reference-modified identifier-3 is the elementary alphanumeric unique item of §2023:8.4.3.3.4 GR6: the
        // updated image splices into it (over a GROUP inner it must not fall into the group arm).
        if (p is RefModPlace) return Write(p, image);
        // A group identifier-3 (§2023:14.9.43.4 GR3a, the alphanumeric MOVE rules): the one group-image store.
        // The one group value writer, in the alphabet the image was read in (PlaceTree.SendingGroupValue): a national group (class
        // national, so legal here by SR1) takes its national positions, never its byte image.
        if (p.Item.IsGroup) return Places.WriteGroupValue(p, image, "STRING INTO group", AccessDir.Receiving);
        // Every other receiver SR1 and SR5 leave legal is a string of character positions, alphanumeric, national,
        // USAGE DISPLAY boolean (a string of '0' / '1' characters, ReceivingStore.StorageArea: "display boolean ...
        // stores the characters as they are") or a numeric item of usage display or national, which holds its
        // character image (UsageCollectionPass makes the elementary identifier-3 a character channel, so StorageFormPass
        // promotes it: GR6 moves characters and GR7 changes only the positions written, so a decoded value would lose
        // the non-digit characters and the untouched positions' content), and the image stores
        // through its own writer. There is no loud arm:
        // every receiver SR1 refuses (a COMP, PACKED, INDEX, POINTER or BIT item), SR5 refuses (an edited item) or
        // SR4 refuses (a reference-modified one) is rejected at bind time (StringUnstringBinder.BindString), so a loud
        // stage here could only fire on legal source and mislabel it an SR1 violation (as the national
        // and the USAGE DISPLAY boolean receiver would).
        // The characters a USAGE DISPLAY boolean receiver takes are converted to boolean positions first ('1' to one,
        // every other character to zero, D-B5), exactly as a MOVE's are. The authority is D-B5, not
        // GR3 a): that rule transfers the characters "in accordance with the MOVE statement rules for
        // alphanumeric-to-alphanumeric moves" (which do not convert), so the conversion of content the standard leaves
        // undefined (§2023:14.6.13.2 GR1) is the implementor's choice, made once for every store into a boolean item. The
        // image carries every untouched position (GR7), already boolean, so converting the whole image changes only
        // what this statement wrote.
        return Write(p, p.Item.OperandPic is { Category: PicCategory.Boolean } ? b.Call(RuntimeRefs.CobolBool.FromCharacters, null, image) : image);
    }

    /// <summary>The store of <paramref name="value"/> into <paramref name="p"/> (<see cref="PlaceTree.Write"/>).</summary>
    private EmitStmt Write(Place p, EmitExpr value) => Places.Write(p, value);

    /// <summary>The places of the unit's emit tree.</summary>
    private PlaceTree Places => ctx.RequiredTree("STRING and UNSTRING").Places;
}
