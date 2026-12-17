// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Lowering.Verbs;


/// <summary>
/// ⛔ THE COMPILER HALF OF THE ASYNCHRONOUS MESSAGING FACILITY (ISO §2023:14.9.38 SEND, §2023:14.9.31 RECEIVE; docs/rearchitecture/DESIGN-message-control.md §4.4, §4.5).
/// Each statement renders ONE call of <c>AsyncMessaging</c> and stores the outcome back through the ordinary channels:
/// <list type="bullet">
/// <item>The message is identifier-1 as a file record is sent: its image, <see cref="RecordAreaImage.Of"/>, and beside it its extent table,
/// <see cref="RecordAreaImage.Extents"/>, decided by the same predicate. A function or method value (SEND's identifier-1 may be one) has no record area and
/// sends its operand text.</item>
/// <item>RECEIVE stores the message by the receiving inverse a READ uses, arm for arm: an out-of-line identifier-1 (a variable-length group, a dynamic-length item)
/// through <see cref="ReadEmitter.EmitOutOfLineInto"/>, any other through <see cref="SequentialIoEmitter.EmitImageInto"/>, left-justified and space-filled as a group
/// move is (§2023:14.9.25.4). data-name-2 takes the length through the ordinary numeric store (<see cref="ArithmeticEmitter.StoreArith"/>) and data-name-1 takes the tag.</item>
/// <item>⛔ THE EXCEPTION CONDITION IS THE RUNTIME'S, THE SELECTION THE SITE'S. <c>AsyncMessaging</c> sets the condition to exist when the statement's own
/// <see cref="IProfiledStatement.CheckingProfile"/> enables it; the site then takes the §2023:14.6.13.1.3 / §2023:14.6.13.1.4 path over the raised name
/// (<see cref="EcEmitter.EmitSelection"/>, the shape of the GOBACK … RAISING pickup, whose name is also chosen at run time) unless the statement's ON EXCEPTION
/// phrase takes it (§2023:14.6.13.1.3 GR1 and §2023:14.6.13.1.4 GR1). Whether the statement is successful, and so which phrase runs, never depends on checking (D-MCS-CHECK, Q8).</item>
/// </list>
/// </summary>
internal sealed class MessagingEmitter(EmitContext ctx, NumericRenderer num, EcState ecState, EcEmitter ec,
    SequentialIoEmitter seqIo, ArithmeticEmitter arith, IStatementSink statements)
{
    private static readonly PrimitiveType Str = new(Primitive.String);
    private static readonly PrimitiveType Flag = new(Primitive.Boolean);
    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly PrimitiveType Long = new(Primitive.Int64);

    /// <summary>SEND Format 1 (§2023:14.9.38.4 GR4 to GR6): the server tag lands in data-name-1 when a server took the message.</summary>
    public void Emit(BoundSendToServer n)
    {
        var tree = ctx.Tree!;
        var b = tree.Builder;
        var w = ctx.Writer;
        using var family = b.Family(EmitFamily.MessagingAndTransactions);
        var m = b.NewLocal($"__msg{ctx.Names.NextEc()}", RuntimeRefs.Types.MessageOutcome);
        var server = n.ServerLiteral is { } literal ? IntrinsicDoors.TransferString(literal, num, "SEND TO") : b.Constant(Str, n.ServerName ?? "");
        var (image, extents, slots) = SentMessage(b, n.From);
        w.Node(b.LocalDecl(m, b.Call(RuntimeRefs.AsyncMessaging.SendToServer, null, server, image, extents, slots, Checking(b, n))));
        // GR6 - the tag of the server run unit and the message sent
        var store = MessagingDoors.Write(w, tree, n.Returning, Read(b, RuntimeRefs.MessageOutcome.get_Tag, m))
            .Select(statement => b.Commented(statement, "§2023:14.9.38.4 GR6 - the tag of the server run unit and the message sent")).ToImmutableArray();
        w.Node(b.If(Read(b, RuntimeRefs.MessageOutcome.get_Successful, m), b.Block(store)));
        EmitOutcome(b, m, n.OnException, n.NotOnException);
    }

    /// <summary>SEND Format 2 (§2023:14.9.38.4 GR7, GR8): answers the requestor data-name-2 identifies.</summary>
    public void Emit(BoundSendResponse n)
    {
        var tree = ctx.Tree!;
        var b = tree.Builder;
        using var family = b.Family(EmitFamily.MessagingAndTransactions);
        var m = b.NewLocal($"__msg{ctx.Names.NextEc()}", RuntimeRefs.Types.MessageOutcome);
        var (image, extents, slots) = SentMessage(b, n.From);
        var raising = n.Raising is { } ecName ? b.Constant(Str, ecName.Name) : b.Constant(Str, null);
        ctx.Writer.Node(b.LocalDecl(m, b.Call(RuntimeRefs.AsyncMessaging.SendResponse, null, MessagingDoors.Read(tree, n.To), image, extents, slots, raising,
            b.Constant(Flag, n.RaisingLast), Checking(b, n))));
        EmitOutcome(b, m, n.OnException, n.NotOnException);
    }

    /// <summary>RECEIVE (§2023:14.9.31.4): the message, its length and its sender land even when the statement is unsuccessful with a message in hand (a reply that
    /// raised, a message longer than identifier-1, §0 Q6, Q7).</summary>
    public void Emit(BoundReceiveMessage n)
    {
        var tree = ctx.Tree!;
        var b = tree.Builder;
        var w = ctx.Writer;
        using var family = b.Family(EmitFamily.MessagingAndTransactions);
        var m = b.NewLocal($"__msg{ctx.Names.NextEc()}", RuntimeRefs.Types.MessageOutcome);
        var waitCtor = RuntimeRefs.MessageWait.New;
        EmitExpr Wait(MessageWaitKind kind, EmitExpr seconds) => b.New(waitCtor, b.Constant(waitCtor.ParameterTypes[0], (int)kind), seconds);
        var wait = n.Wait switch
        {
            ReceiveWait.Poll => Wait(MessageWaitKind.MessageReceived, b.Constant(Long, 0L)),
            ReceiveWait.Seconds => Wait(MessageWaitKind.Seconds, MessagingDoors.Interval(b, num.Render(n.Seconds!, ReceiverContext.None))),
            _ => Wait(MessageWaitKind.Forever, b.Constant(Long, 0L)),
        };
        // GR3: a message longer than identifier-1's capacity is EC-MCS-MESSAGE-LENGTH. An elementary message tag is its 8 positions (DOC-A.1-212, the token image of
        // a message tag); one that holds an OCCURS DYNAMIC table has no allocated maximum (its capacity is the implementor's maximum, §2023:8.5.1.9.1, which
        // RecordLayout.MaxRecordSize leaves out as no record holds one), so no message is too long for it.
        bool unbounded = !SlotWindow.CarriedBySlot(n.Into.Item) && DataItem.SelfAndDescendantsOf(n.Into.Item).Any(i => i.IsDynamicTable);
        int capacity = SlotWindow.CarriedBySlot(n.Into.Item) ? n.Into.Item.ByteWidth
            : unbounded ? AsyncMessaging.UnboundedCapacity
            : RecordLayout.MaxRecordSize(n.Into.Item);
        w.Node(b.LocalDecl(m, b.Call(RuntimeRefs.AsyncMessaging.Receive, null, MessagingDoors.Read(tree, n.From), b.Constant(Int, capacity), wait, Checking(b, n))));
        var received = ImmutableArray.CreateBuilder<EmitStmt>();
        EmitExpr Image() => Read(b, RuntimeRefs.MessageOutcome.get_Image, m);
        EmitExpr Slots() => Read(b, RuntimeRefs.MessageOutcome.get_Slots, m);
        // §2023:14.9.31.4 GR1b: "The content of identifier-1 is the content of the message" - the sender's storage positions, verbatim, stored as a record area is
        // (a tag's positions decode as a file record's do, DOC-A.1-212). An elementary tag is its 8 positions of the message.
        if (RecordLayout.IsOutOfLineRecord(n.Into.Item) && !SlotWindow.CarriedBySlot(n.Into.Item))
            received.AddRange(StatementDoor.Capture(w, b, () => seqIo.Read.EmitOutOfLineInto(n.Into, EmitHole.Text(Image()),
                EmitHole.Text(Read(b, RuntimeRefs.MessageOutcome.get_Extents, m)), fixedForm: false)));
        else if (!SlotWindow.CarriedBySlot(n.Into.Item))
            received.Add(seqIo.EmitImageInto(n.Into, EmitHole.Text(Image()), storesIntoOwnItem: false));
        else
            received.AddRange(MessagingDoors.Write(w, tree, n.Into, b.Call(RuntimeRefs.AsyncMessaging.TagOf, null, Image(), Slots())));
        // "The slots follow" (design section 4.4): a token names a tag of the SENDING run unit, so each tag the store decoded is resolved against the
        // slots the message carries beside its image (AsyncMessaging.Resolved), position for position, and the vector is stored back.
        if (MessagingEmitterFacts.HoldsTags(n.Into))
            received.AddRange(MessagingDoors.WriteGroupLeaves(w, tree, n.Into,
                b.Call(RuntimeRefs.AsyncMessaging.Resolved, null, MessagingDoors.ImagedGroupLeaves(b, n.Into), Slots())));
        // §2023:14.6.11 GR7: the run unit's end answers an unanswered message with spaces of identifier-1's size, and an area with no allocated maximum has the
        // size the store just recreated it to (its dynamic tables at the message's occurrences, raised to each FROM minimum), which only its current image states.
        if (unbounded)
            received.Add(b.Do(b.Call(RuntimeRefs.AsyncMessaging.Received, null, Read(b, RuntimeRefs.MessageOutcome.get_Tag, m),
                b.Call(RuntimeRefs.String.get_Length, RecordAreaImage.Expr(tree, n.Into, transfer: true)))));
        w.Node(b.If(b.IsNull(Image(), negated: true), b.Block(received.ToImmutable())));
        // GR3 - "the length ... of the message received", when the message carries one (a long? the outcome holds)
        var held = b.NewLocal($"{m.Name}held", RuntimeRefs.MessageOutcome.get_Length.Definition.ReturnType);
        var length = b.NewLocal($"{m.Name}len", Long);
        var lengthStore = StatementDoor.Capture(w, b, () => arith.StoreArith(n.Length, new NumX(b.Load(b.LocalAt(length)), 0), CobolRounding.Truncation));
        // the pattern variable's slot comes before the copy the test makes of the value, as the compiler allocates them for `is { } length`
        w.Node(b.LocalDecl(length));
        w.Node(b.LocalDecl(held, Read(b, RuntimeRefs.MessageOutcome.get_Length, m)));
        w.Node(b.If(b.Call(RuntimeRefs.Nullable_1.get_HasValue.On(Long), b.AddressOf(b.LocalAt(held))),
            b.Block([b.Do(b.Store(b.LocalAt(length), b.Call(RuntimeRefs.Nullable_1.GetValueOrDefault.On(Long), b.AddressOf(b.LocalAt(held))))), .. lengthStore])));
        // GR1 a) - the tag of the requestor whose message this is
        var tag = MessagingDoors.Write(w, tree, n.From, Read(b, RuntimeRefs.MessageOutcome.get_Tag, m)).Select(store => b.Commented(store, "GR1 a) - the tag of the requestor whose message this is")).ToImmutableArray();
        w.Node(b.If(b.Unary(UnaryOp.Not, b.Call(RuntimeRefs.MessageTag.get_IsNull, Read(b, RuntimeRefs.MessageOutcome.get_Tag, m))), b.Block(tag)));
        EmitOutcome(b, m, n.OnException, n.NotOnException);
    }

    /// <summary>The image, the extent table and the slots of identifier-1 as the message (design section 4.4): a record area's, or a value's operand text.</summary>
    private (EmitExpr Image, EmitExpr Extents, EmitExpr Slots) SentMessage(EmitBuilder b, BoundOperand from)
    {
        var tree = ctx.Tree!;
        if (from is BoundFieldOperand { Place: var place })
        {
            // A strongly-typed group holding a message tag sends its transfer image (DataItem.TransferImageCapable): the sender's storage positions, a tag's as its token,
            // and beside the image a slot for each tag its token names, which the receiver resolves the positions it receives against (design section 4.4).
            var image = place.Item.IsGroup && !place.ImageCapable && place.TransferImageCapable
                ? MessagingDoors.StorageImage(tree, place, "SEND FROM", transfer: true)
                : RecordAreaImage.Expr(tree, place, transfer: true);   // a variable-length group holding a tag: its one-way current-extent image
            var slots = MessagingEmitterFacts.HoldsTags(place) ? b.Call(RuntimeRefs.AsyncMessaging.SlotsOf, null, b.Convert(MessagingDoors.GroupLeaves(tree, place), new PrimitiveType(Primitive.Object), ConversionKind.Reference))
                : SlotWindow.CarriedBySlot(place.Item) ? b.Call(RuntimeRefs.AsyncMessaging.SlotsOf, null, b.Convert(MessagingDoors.Read(tree, place), new PrimitiveType(Primitive.Object), ConversionKind.Box))   // an elementary tag: its 8 token positions, the tag beside them
                : EmptySlots(b);
            return (image, MessagingDoors.Extents(b, place) ?? b.Constant(RuntimeRefs.Types.RecordExtents, null), slots);
        }
        return (IntrinsicDoors.TransferString(from, num, "SEND FROM"), b.Constant(RuntimeRefs.Types.RecordExtents, null), EmptySlots(b));
    }

    private static EmitExpr EmptySlots(EmitBuilder b) => b.Call(new MethodInstance(RuntimeRefs.Array.Empty, [RuntimeRefs.Types.MessageSlot]), null);

    private static EmitExpr Read(EmitBuilder b, MethodTarget property, Local outcome) => b.Call(property, b.Load(b.LocalAt(outcome)));

    private static EmitExpr Checking(EmitBuilder b, IProfiledStatement n) => b.Constant(Str, n.CheckingProfile.Encoded);

    /// <summary>The raise (when the runtime set a condition), then the phrase pair chosen by the outcome (§0 Q8).</summary>
    private void EmitOutcome(EmitBuilder b, Local m, IReadOnlyList<BoundStatement>? onException, IReadOnlyList<BoundStatement>? notOnException)
    {
        var w = ctx.Writer;
        // §2023:14.6.13.1.4 GR3: a nonfatal condition a USE declarative or WHEN handled on a statement that then completes does not run its NOT phrase - the statement's
        // selection result decides, as SequentialIoEmitter.EmitNotPhrase's gate does for the I-O statements.
        // Only the selection below can handle a condition, and it runs only when the statement has no ON EXCEPTION phrase.
        bool gated = ecState.Active && notOnException is not null && onException is null;
        var handled = b.NewLocal($"{m.Name}handled", Flag);
        if (gated) w.Node(b.LocalDecl(handled, b.Constant(Flag, false)));
        if (ecState.Active)
        {
            // §2023:14.6.13.1.3 GR1 / §2023:14.6.13.1.4 GR1: a conditional phrase without the NOT phrase takes the condition; otherwise the selection runs over the
            // name the message control system chose, and Table 13's fatality - known only at run time - decides the default.
            var name = b.NewLocal($"{m.Name}name", Str);
            var body = ImmutableArray.CreateBuilder<EmitStmt>();
            if (onException is null)
            {
                body.AddRange(StatementDoor.Capture(w, b, () =>
                {
                    string r = ec.EmitSelection(name.Name,
                        EcEmitter.FatalTermination(name.Name, $"{m.Name}.Detail ?? ({name.Name} + \" was set to exist by a message control statement and not resumed (ISO 14.6.13.1.3 5)/7))\")"),
                        fatalWhen: $"{m.Name}.RaisedFatal");
                    if (gated) w.Node(b.Do(b.Store(b.LocalAt(handled), b.Call(RuntimeRefs.DispatchResult.RanAHandler, null, MessagingDoors.Number(b, r)))));
                }));
            }
            // else: the statement's ON EXCEPTION phrase takes the condition (§2023:14.6.13.1.3 1); §2023:14.6.13.1.4 1))
            w.Node(b.If(b.IsPattern(Read(b, RuntimeRefs.MessageOutcome.get_Raised, m), b.PropertyPattern(), name), b.Block(body.ToImmutable())));
        }
        var notPhrase = new NotPhraseNodes(Read(b, RuntimeRefs.MessageOutcome.get_Successful, m), ComplementsPhrase: true, gated ? b.Unary(UnaryOp.Not, b.Load(b.LocalAt(handled))) : null);
        foreach (var statement in ConditionalPhrase.Pair(w, b, statements, b.Unary(UnaryOp.Not, Read(b, RuntimeRefs.MessageOutcome.get_Successful, m)), onException, notOnException, notPhrase))
            w.Node(statement);
    }
}

/// <summary>What the message area holds, which SEND and RECEIVE both ask.</summary>
internal static class MessagingEmitterFacts
{
    /// <summary>Does the message area hold message tags - a group with a message-tag member (SEND SR3 and RECEIVE SR2 leave no other slot class in it)? An elementary tag is
    /// the other case, its own one slot.</summary>
    public static bool HoldsTags(Place area) => area.Item.IsGroup && SlotWindow.MembersOf(area.Item).Any();
}
