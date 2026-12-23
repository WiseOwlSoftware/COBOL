// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// ⛔ <b>THE ONE PLACE A RECEIVER'S OBJECT-PROPERTY ACCESSORS ARE PLACED</b>. A statement whose binder
/// CLAIMED its receivers (<c>ProcedureBindState.ClaimInterleavedReceiver</c>) places each claimed receiver's
/// <see cref="ReceiverBracket"/> — identifier-3's evaluation into the identified-object temporary and the §2023:8.4.3.9.4 GR1
/// GET (the OPEN steps), the GR2 SET (the CLOSE steps) — where the statement's own rules identify and store that receiver,
/// and nowhere else. Two timings exist, and each statement's emitter states which is its own:
/// <list type="bullet">
///   <item><b>Identified as it is stored</b> — <see cref="Receive"/> opens the bracket just before the receiver's
///     access-and-store and closes it just after: ISO §2023:14.7.7 GR4b) ("Item identification for the receiving data items is
///     done as each data item is accessed"), §2023:14.9.25.4 GR1 (MOVE, so every implicit move), §2023:14.9.39.4 GR2 (SET), the
///     PERFORM VARYING induction variable (§2023:14.9.28.4 GR12).</item>
///   <item><b>Identified at the start of the statement</b> — <see cref="Identify"/> opens the brackets of the statement's
///     receivers before its first operation (§2023:14.6.4 GR7, the default: STRING, UNSTRING, CALL), and the receiver's store is then
///     closed by <see cref="Receive"/> (which does not open it twice) or, for a statement whose receivers are all stored
///     at one moment, by <see cref="Settle"/>. The SET then still runs before the statement's own phrase bodies (ON
///     OVERFLOW, ON EXCEPTION), which may read the property.</item>
/// </list>
/// <para>A size error ends the receiver's participation: §2023:14.7.7 GR4b leaves "only that data item … unchanged", so the
/// SET does not run for a receiver whose store raised one (<paramref name="sizeErrorFlag"/>, the statement's flag).</para>
/// <para>⛔ THE SAME PLACEMENT SERVES A DATA-ITEM RECEIVER WHOSE IDENTIFICATION EVALUATES SOMETHING: a subscript or
/// reference modifier lowered to a §2023:15.4 temporary is that receiver's bracket, keyed on its written reference
/// (<see cref="WrittenReceiverKey"/>) and opened by the same <see cref="Receive"/>, so a statement that identifies the receiver
/// as it stores it (MOVE, the arithmetic statements, READ / RETURN … INTO) evaluates the subscript after the earlier stores of
/// the statement and, for INTO, after the record has been read.</para>
/// <para>The scope is opened by <see cref="StatementEmitter"/> for a <see cref="BoundReceiverBrackets"/> and CLOSED
/// loudly: a claimed bracket no <see cref="Receive"/> or <see cref="Settle"/> placed means an emitter forgot the call, and
/// a dropped GET or SET would be a silent wrong answer.</para>
/// </summary>
internal sealed class ReceiverBracketEmitter(EmitContext ctx, IStatementSink statements)
{
    private sealed class Scope(IReadOnlyList<ReceiverBracket> brackets)
    {
        public IReadOnlyList<ReceiverBracket> Brackets { get; } = brackets;
        /// <summary>Brackets whose OPEN steps <see cref="Identify"/> emitted at the statement's start.</summary>
        public HashSet<ReceiverBracket> Opened { get; } = [];
        /// <summary>Brackets whose CLOSE steps were placed.</summary>
        public HashSet<ReceiverBracket> Placed { get; } = [];
    }

    private readonly Stack<Scope> _scopes = new();

    /// <summary>Lower <paramref name="node"/>'s inner statement with its brackets standing, and fail the compilation if any
    /// bracket was never placed.</summary>
    public Lowered Emit(BoundReceiverBrackets node)
    {
        var scope = new Scope(node.Brackets);
        _scopes.Push(scope);
        Lowered lowered;
        bool completed = false;
        try
        {
            lowered = statements.EmitStatement(node.Inner);
            completed = true;
        }
        finally { _scopes.Pop(); }
        if (completed && node.Brackets.FirstOrDefault(b => !scope.Placed.Contains(b)) is { } unplaced)
            throw new InvalidOperationException(
                $"internal error: {unplaced.Receiver.Face} was claimed by its statement's binder "
                + "but no receiver store placed its steps (ReceiverBracketEmitter.Receive / Settle); lowering the statement "
                + "would drop its accessors or its identification");
        return lowered;
    }

    /// <summary>Whether any bracket the statement being emitted stands in has CLOSE steps: <see cref="Receive(Place, Local?, Func{ImmutableArray{EmitStmt}}, bool, Func{ImmutableArray{EmitStmt}, ImmutableArray{EmitStmt}}?)"/> then gates them on the
    /// statement's size-error flag (§2023:14.7.7 GR4b), so the arithmetic statement must declare one. Conservative over the enclosing
    /// statements' brackets, which only costs a flag the statement did not need.</summary>
    public bool ClosesAfterStore => _scopes.Any(s => s.Brackets.Any(b => b.Close.Count > 0));

    /// <summary>The statement identifies its receivers as its first operation (ISO §2023:14.6.4 GR7): the OPEN steps of the
    /// brackets of <paramref name="receivers"/>, placed now, in the order given (the statement's left-to-right order), so a later
    /// change to a subscript of identifier-3 — an earlier receiver of the same statement, a BY REFERENCE argument — does not
    /// move the receiver. A receiver that is no claimed object property (a data item, null for an absent phrase) has
    /// nothing to open. The receivers are named, never "every bracket in scope": a statement nested in another's phrase
    /// body runs inside that statement's scope, whose brackets are not its own.</summary>
    public ImmutableArray<EmitStmt> Identify(params IEnumerable<Place?> receivers)
    {
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        foreach (var receiver in receivers)
            if (receiver is not null)
                foreach (var (scope, bracket) in Find(receiver))
                    if (scope.Opened.Add(bracket))
                        body.AddRange(Steps([.. bracket.Open, .. bracket.Fetch]));
        return body.ToImmutable();
    }

    /// <summary>The bracket steps <paramref name="steps"/>, lowered in order as the one sequence they are: an accessor's invocation reads the identification its own step declared ahead of
    /// it, from inside a lambda when the argument is a table-bearing leaf vector (§2023:14.9.23.4 GR7a), so the sequence is the capture frame of both. It is a frame of its own,
    /// never the enclosing statement's, because a store may place the steps in a block that frame does not declare (<see cref="PlaceIdentification.OutsideFrame"/>).</summary>
    private ImmutableArray<EmitStmt> Steps(IReadOnlyList<BoundStatement> steps) =>
        steps.Count == 0 ? [] : PlaceIdentification.OutsideFrame(ctx.Tree, () => statements.EmitStatement(new BoundSequence(steps))).Statements;

    /// <summary>One receiver's access-and-store (<paramref name="store"/>) with its object-property accessors around
    /// it, when it has any: the OPEN steps first unless <see cref="Identify"/> already placed them, the CLOSE steps after.
    /// <paramref name="sizeErrorFlag"/> is the statement's size-error flag variable while size errors are being checked,
    /// else null. <paramref name="storesOnly"/> says the operation does not read the receiver, so a property the statement reads in another
    /// operation is not fetched for this one (<see cref="ReceiverBracket"/>).
    /// <paramref name="around"/> is what a statement with a SIZE ERROR phrase puts around the accessors' statements
    /// (<see cref="OperandIdentificationPhase.Identifying"/>).</summary>
    public ImmutableArray<EmitStmt> Receive(Place receiver, Local? sizeErrorFlag, Func<ImmutableArray<EmitStmt>> store, bool storesOnly = false,
        Func<ImmutableArray<EmitStmt>, ImmutableArray<EmitStmt>>? around = null)
    {
        ImmutableArray<EmitStmt> Accessors(IReadOnlyList<BoundStatement> steps) => around is null ? Steps(steps) : around(Steps(steps));
        var found = Find(receiver);
        if (found.Count == 0) return store();
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        foreach (var (scope, bracket) in found)
        {
            if (!scope.Opened.Contains(bracket))
                body.AddRange(Accessors(storesOnly ? bracket.Open : [.. bracket.Open, .. bracket.Fetch]));
            scope.Placed.Add(bracket);
        }
        // The brackets nest: the first found opened first, so it closes last.
        var close = found.AsEnumerable().Reverse().SelectMany(f => f.Bracket.Close).ToList();
        if (close.Count == 0)
        {
            body.AddRange(store());
            return body.ToImmutable();
        }
        if (sizeErrorFlag is null)
        {
            body.AddRange(store());
            body.AddRange(Accessors(close));
            return body.ToImmutable();
        }
        // The flag accumulates over the statement's receivers; this receiver's own outcome needs it clear around its store.
        var b = ctx.NodeBuilder;
        using var family = b.Family(EmitFamily.IfAndEvaluate);
        var bracketBool = new PrimitiveType(Primitive.Boolean);
        var prior = b.NewLocal(ctx.Names.Next(NameStems.ReceiverBracket), bracketBool);
        EmitExpr Flag() => b.Load(b.LocalAt(sizeErrorFlag));
        body.Add(b.LocalDecl(prior, Flag()));
        body.Add(b.Do(b.Store(b.LocalAt(sizeErrorFlag), b.Constant(bracketBool, false))));
        body.AddRange(store());
        body.Add(b.If(b.Unary(UnaryOp.Not, Flag()), b.Block(Accessors(close))));
        body.Add(b.Do(b.Store(b.LocalAt(sizeErrorFlag), b.Binary(BinaryOp.Or, Flag(), b.Load(b.LocalAt(prior))))));
        return body.ToImmutable();
    }

    /// <summary>Whether <paramref name="receiver"/>'s store has object-property accessors around it (<see cref="Receive(Place, Local?, Func{ImmutableArray{EmitStmt}}, bool, Func{ImmutableArray{EmitStmt}, ImmutableArray{EmitStmt}}?)"/> would
    /// return statements for it): a converted store that cannot place them keeps the text (kb/Work PB6874).</summary>
    public bool HasBrackets(Place receiver) => Find(receiver).Count > 0;

    /// <summary><see cref="Receive(Place, Local?, Func{ImmutableArray{EmitStmt}}, bool, Func{ImmutableArray{EmitStmt}, ImmutableArray{EmitStmt}}?)"/> for a SET-family receiver: an index-name is no data item and
    /// has no accessors.</summary>
    public ImmutableArray<EmitStmt> Receive(BoundSetTarget receiver, Func<ImmutableArray<EmitStmt>> store, bool storesOnly = false) =>
        receiver is SetPlaceTarget { Place: var place } ? Receive(place, null, store, storesOnly) : store();

    /// <summary>Every one of <paramref name="receivers"/> has been stored (a CALL's RETURNING item and BY REFERENCE
    /// arguments, all at the return): the CLOSE steps of each bracket <see cref="Identify"/> opened, placed before the
    /// statement's phrase bodies run.</summary>
    public ImmutableArray<EmitStmt> Settle(params IEnumerable<Place?> receivers)
    {
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        foreach (var receiver in receivers)
        {
            var unsettled = Unsettled(receiver);
            foreach (var (scope, bracket) in unsettled.AsEnumerable().Reverse())
                if (scope.Placed.Add(bracket))
                    body.AddRange(Steps(bracket.Close));
        }
        return body.ToImmutable();
    }

    /// <summary>Whether <see cref="Settle"/> on <paramref name="receivers"/> would return any CLOSE step — so a statement whose
    /// settlement must be guarded (a CALL's: only a successful activation stores, and the SET runs outside the activation's
    /// own exception partition) emits its guard only when there is something to guard.</summary>
    public bool Settles(IEnumerable<Place?> receivers) =>
        receivers.Any(r => Unsettled(r).Any(u => u.Bracket.Close.Count > 0));

    /// <summary>The bracket of <paramref name="receiver"/> that <see cref="Identify"/> opened and no store has placed yet.</summary>
    private List<(Scope Scope, ReceiverBracket Bracket)> Unsettled(Place? receiver) =>
        receiver is null ? [] : [.. Find(receiver).Where(f => f.Scope.Opened.Contains(f.Bracket) && !f.Scope.Placed.Contains(f.Bracket))];

    /// <summary>EVERY bracket, of any scope in force, that has one for <paramref name="receiver"/>, outermost first: an object
    /// property's own bracket (<see cref="PropertyReceiverKey"/>) encloses the bracket that evaluates the
    /// receiver's subscript or reference modifier (<see cref="WrittenReceiverKey"/>), because the property's
    /// identified object is evaluated and fetched before the modifier of its data item is. A function in a reference modifier
    /// of a property receiver carries both, and the binder wraps them as two <see cref="BoundReceiverBrackets"/> nodes, so the
    /// two brackets sit in two scopes.</summary>
    private List<(Scope Scope, ReceiverBracket Bracket)> Find(Place receiver) =>
    [
        .. _scopes.SelectMany(scope => scope.Brackets.Where(b => b.Receiver.Names(receiver)).Select(b => (scope, b)))
            .OrderBy(f => f.b.Receiver is PropertyReceiverKey ? 0 : 1)
    ];
}
