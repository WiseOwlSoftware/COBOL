// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>The two-phase shape a statement stands in (ISO §2023:14.7.5): the flag the receivers' stores set, the local that latches which EC-SIZE name occurred, the
/// size error conditions the statement takes (<see cref="Checks"/>: its renders and landings choose their checked kernels by them) and, for a statement without the phrase,
/// the names whose checking is enabled (<see cref="OnlyNames"/>: the catches take exactly those). A flagless COBOL-85 statement has neither local and takes nothing.</summary>
/// <param name="Flag">The flag a failed store sets.</param>
/// <param name="Ec">The local that latches the exception-name, when the statement's outcome is read by name.</param>
/// <param name="Checks">The size error conditions the statement takes.</param>
/// <param name="OnlyNames">The enabled names of a statement without the phrase.</param>
/// <param name="Phrase">The statement has a SIZE ERROR phrase, ON or NOT.</param>
/// <param name="NotPhraseOnly">The phrase is NOT ON SIZE ERROR alone: "a SIZE ERROR phrase is not specified" (§2023:14.7.5), so an exception condition is set by the
/// no-phrase rules.</param>
/// <param name="Identification">What the statement evaluates while it identifies its operands, which the phrase does not cover; null without the phrase and at COBOL-85.</param>
internal sealed record SizeScope(Local? Flag, Local? Ec, SizeChecks Checks, IReadOnlyList<string>? OnlyNames, bool Phrase = false, bool NotPhraseOnly = false,
    OperandIdentificationPhase? Identification = null)
{
    /// <summary>The flag for a store that takes the checked landing: the statement's flag while it takes EC-SIZE-TRUNCATION, else none - the store is then the unchecked one.</summary>
    public Local? LandingFlag => (Checks & SizeChecks.Truncation) != 0 ? Flag : null;
}

/// <summary>
/// The size-error scope of a statement that takes size error conditions (ISO §2023:14.7.5; §1985:VI.6.4.2): the two-phase shape (<see cref="EmitArith"/>: the flag,
/// the outer try of the initial evaluation, the catches by what the statement takes, the EC-SIZE handling and the ON SIZE ERROR pair), one receiver's guarded compute and
/// store (<see cref="GuardedStore"/>, <see cref="ReceiverStore"/>), the REMAINDER store gated on the statement's flag (<see cref="GatedStore"/>), the unchecked keep of a
/// PROHIBITED resultant (<see cref="KeepsOnProhibitedInexact"/>, <see cref="ProhibitedInexactKeep"/>) and the conditions a render takes (<see cref="TakenBy"/>). The shape
/// the statement being built stands in is the statement scratch <see cref="EcState.SizeScope"/>, which the numeric store reads. Each store is handed in as a delegate: the
/// scope names neither the store nor the statements' emitter.
/// </summary>
internal sealed class SizeErrorScope(EmitContext ctx, EcState ecState, ConditionRaiseEmitter raises, OperandEvaluationEmitter operands, ReceiverBracketEmitter brackets, DebugTriggerEmitter debug, IStatementSink statements)
{
    private static readonly PrimitiveType Bool = new(Primitive.Boolean);
    private static readonly PrimitiveType Text = new(Primitive.String);

    private readonly HashSet<EmitStmt> _guarded = new(ReferenceEqualityComparer.Instance);   // the try nodes of the receivers, each with the catches its statement's outer try has

    private EmitBuilder B => ctx.NodeBuilder;

    private Local NewLocal(string name, EmitType type) => B.NewLocal(name, type);
    private EmitExpr Load(Local local) => B.Load(B.LocalAt(local));
    private EmitStmt Assign(Local local, EmitExpr value) => B.Do(B.Store(B.LocalAt(local), value));
    private EmitExpr Not(EmitExpr e) => B.Unary(UnaryOp.Not, e);
    private EmitExpr Str(string? value) => B.Constant(Text, value);
    private EmitExpr Flag(bool value) => B.Constant(Bool, value);

    /// <summary>The statements of an ON SIZE ERROR / NOT ON SIZE ERROR phrase, lowered as statements of their own: an arithmetic statement among them does not stand in the
    /// two-phase shape being built (<see cref="Isolated"/>); it returns its own statements, which the phrase places.</summary>
    private sealed class PhraseStatements(SizeErrorScope owner, IStatementSink inner) : IStatementSink
    {
        public Lowered EmitStatement(BoundStatement s) => owner.Isolated(() => inner.EmitStatement(s));

        public Lowered EmitStatementList(IReadOnlyList<BoundStatement> stmts) => owner.Isolated(() => inner.EmitStatementList(stmts));

        public ImmutableArray<EmitStmt> EmitProcedureRange(PcRange range, string comment = "", Local? lastUsed = null) =>
            owner.Isolated(() => inner.EmitProcedureRange(range, comment, lastUsed));

        public EmitExpr? NothingHandled() => inner.NothingHandled();
    }

    /// <summary>What <paramref name="write"/> lowers outside the two-phase shape being built (another emitter's statements, a statement of a phrase): the shape the
    /// statement stands in is not its own.</summary>
    private T Isolated<T>(Func<T> write) => Under(null, write);

    /// <summary><paramref name="build"/>'s answer under the shape <paramref name="scope"/>: the statement scratch the store reads (<see cref="EcState.SizeScope"/>).</summary>
    private T Under<T>(SizeScope? scope, Func<T> build)
    {
        var saved = ecState.SizeScope;
        ecState.SizeScope = scope;
        try { return build(); }
        finally { ecState.SizeScope = saved; }
    }

    /// <summary>The size error conditions a render for the statement being emitted takes: the shape's while the statement's two-phase shape stands
    /// (<paramref name="inSizeError"/>), none in the unchecked fast path.</summary>
    public SizeChecks TakenBy(bool inSizeError) => inSizeError && ecState.SizeScope is { } scope ? scope.Checks : SizeChecks.None;

    /// <summary>The size-error catch pair (factored so the outer statement try and every per-receiver <see cref="GuardedStore"/> emit the identical discipline).
    /// <para>A statement without a SIZE ERROR phrase catches only the conditions it takes (<see cref="SizeScope.OnlyNames"/>), the enabled names. Every other condition is not
    /// enabled, so it propagates as it does with checking off: a zero divisor or an exponentiation-rule violation ends the run unit (DOC-A.1-70), where a family-wide catch
    /// would latch it, drop it and go on with the receiver unchanged, and an inexact value under ROUNDED MODE IS PROHIBITED reaches the keep of its receiver
    /// (<see cref="KeepsOnProhibitedInexact"/>), which leaves the statement's flag alone. A statement with the phrase catches everything: §2023:14.7.5 enables checking of all of it. So does a COBOL-85 statement without it, which checks nothing and
    /// ends only itself (§1985:VI.6.4.2 p3; <see cref="EmitArith"/>).</para></summary>
    /// <param name="flag">The statement's flag; null in a flagless statement.</param>
    /// <param name="ecn">The local that latches the condition's name.</param>
    /// <param name="only">The names a statement without the phrase takes; null takes every one.</param>
    /// <param name="alsoOnCatch">Statements each catch runs besides.</param>
    /// <param name="identifying">The local that is true while a receiver's identification runs (<see cref="OperandIdentificationPhase.Running"/>): no catch takes what is
    /// raised then, so it leaves the statement as the condition of a statement without the phrase does.</param>
    private ImmutableArray<CatchClause> SizeCatches(Local? flag, Local? ecn, IReadOnlyList<string>? only, ImmutableArray<EmitStmt> alsoOnCatch = default, Local? identifying = null)
    {
        EmitExpr? Operation() => identifying is null ? null : Not(Load(identifying));
        var also = alsoOnCatch.IsDefault ? [] : alsoOnCatch;
        var sizeError = RuntimeRefs.Types.CobolSizeError;
        var overflow = RuntimeRefs.Types.OverflowException;
        if (flag is null)
        {
            // A flagless statement (EmitArith): nothing reads the outcome, so the catches only end the statement.
            return [B.Catch(sizeError, null, null, B.Block()), B.Catch(overflow, null, null, B.Block())];
        }
        if (ecn is null && only is null)
            return [B.Catch(sizeError, null, Operation(), B.Block([Assign(flag, Flag(true)), .. also])), B.Catch(overflow, null, Operation(), B.Block([Assign(flag, Flag(true)), .. also]))];
        var cse = NewLocal(ctx.Names.Next(NameStems.SizeErrorCaught), sizeError);
        var name = B.Call(RuntimeRefs.CobolFatalException.get_EcName, B.Convert(Load(cse), RuntimeRefs.Types.CobolFatalException, ConversionKind.Reference, false));
        EmitExpr? taken = Operation();
        if (only is not null) taken = B.Call(RuntimeRefs.CobolSizeError.IsTakenBy, Load(cse), Str(ExceptionNameList.Of(only)));
        var catches = ImmutableArray.CreateBuilder<CatchClause>();
        ImmutableArray<EmitStmt> Taken(EmitExpr condition) => [Assign(flag, Flag(true)), .. ecn is null ? ImmutableArray<EmitStmt>.Empty : [Assign(ecn, condition)], .. also];
        catches.Add(B.Catch(sizeError, cse, taken, B.Block(Taken(name))));
        if (only is null || only.Contains("EC-SIZE-OVERFLOW"))
            catches.Add(B.Catch(overflow, null, Operation(), B.Block(Taken(Str("EC-SIZE-OVERFLOW")))));
        return catches.ToImmutable();
    }

    /// <summary>Emit one receiver's compute+store inside its own try when size-error checking is on:
    /// §2023:14.7.7 GR4b makes a raised size error per-receiver ("processing proceeds to the next resulting
    /// data item to the right") and §2023:14.7.5 storing rule 2 requires the untouched receivers to hold the values
    /// they would have had. A single statement-wide try would let one receiver's PROHIBITED/overflow raise
    /// abandon every receiver to its right. <paramref name="mode"/> is the receiver's ROUNDED mode: a PROHIBITED
    /// receiver of an unchecked statement keeps its value on an inexact transfer (<see cref="KeepsOnProhibitedInexact"/>).</summary>
    public ImmutableArray<EmitStmt> GuardedStore(bool inSizeError, Place receiver, CobolRounding mode, Func<Place, ImmutableArray<EmitStmt>> emitOne)
        => KeepsOnProhibitedInexact(inSizeError, mode, () => ReceiverStore(inSizeError, receiver, emitOne));

    /// <summary>One receiver's compute+store with its object-property accessors around it
    /// (<see cref="ReceiverBracketEmitter.Receive(Place, Local?, Func{ImmutableArray{EmitStmt}}, bool, Func{ImmutableArray{EmitStmt}, ImmutableArray{EmitStmt}}?)"/>), inside its own size-error try when checking is on. <paramref name="emitOne"/> stores
    /// through the place it is handed: the receiver as its store identifies it, "immediately before" the result is stored in it
    /// (§1985:VI.6.4.6 GR2's left-to-right sequence of single results, §1985:VI.6.11.4 GR4's REMAINDER), which a debugging section for the item
    /// reads too (<see cref="DebugTriggerEmitter.IdentifiedAtStore"/>).</summary>
    public ImmutableArray<EmitStmt> ReceiverStore(bool inSizeError, Place receiver, Func<Place, ImmutableArray<EmitStmt>> emitOne)
    {
        var at = debug.IdentifiedAtStore(receiver);
        var scope = ecState.SizeScope;
        return Bracketed(receiver, inSizeError ? scope?.Flag : null, () =>
        {
            if (!inSizeError) return emitOne(at);
            if (scope?.Flag is not { } flag)
            {
                // A flagless statement (EmitArith): the store's own try and catches are the whole guard, and it is the statement's outer
                // try's too, so the statement does not open that one for it.
                var own = B.Try(B.Block(emitOne(at)), SizeCatches(null, null, null));
                _guarded.Add(own);
                return [own];
            }
            var run = ImmutableArray.CreateBuilder<EmitStmt>();
            // A debugging section for the item alone (§1985:XV.3.2.4 GR6) follows a statement that "causes the content of the data item … to be changed": the
            // receiver whose store the size error skipped (§1985:VI.6.4.2: its content is unchanged) is not one. The statement's flag is lent to this receiver, so
            // "did it fail" is asked of this store alone, and handed back with what an earlier receiver left in it.
            var stored = debug.StoreFlagFor(receiver);
            Local? earlier = stored is null ? null : NewLocal(ctx.Names.Next(NameStems.DebugWasStored), Bool);
            if (earlier is not null)
            {
                run.Add(B.LocalDecl(earlier, Load(flag)));
                run.Add(Assign(flag, Flag(false)));
            }
            var guard = B.Try(B.Block(emitOne(at)), SizeCatches(flag, scope.Ec, scope.OnlyNames));
            _guarded.Add(guard);
            run.Add(guard);
            // The item's Ok flag is whether an earlier receiver store of the same item succeeded: an item named as a receiver twice has changed, whatever the later store did.
            if (earlier is not null)
            {
                var storedLocal = stored!.Value.Stored;
                var okLocal = stored.Value.Ok;
                run.Add(B.If(Load(flag),
                    B.Block(B.If(Not(Load(okLocal)), B.Block(Assign(storedLocal, Flag(false))))),
                    B.Block(B.Do(B.Store(B.LocalAt(storedLocal), B.Store(B.LocalAt(okLocal), Flag(true)))))));
                run.Add(Assign(flag, B.Binary(BinaryOp.Or, Load(flag), Load(earlier))));
            }
            return run.ToImmutable();
        });
    }

    /// <summary><paramref name="body"/> with <paramref name="receiver"/>'s object-property accessors around it, when it has any: the accessors are the statements
    /// <see cref="ReceiverBracketEmitter"/> returns, lowered outside the two-phase shape being built (<see cref="Isolated"/>), <paramref name="body"/>'s inside it.</summary>
    private ImmutableArray<EmitStmt> Bracketed(Place receiver, Local? flag, Func<ImmutableArray<EmitStmt>> body)
    {
        if (!brackets.HasBrackets(receiver)) return body();
        var scope = ecState.SizeScope;
        return Isolated(() => brackets.Receive(receiver, flag, () => Under(scope, body), around: scope?.Identification is { } phase ? phase.Identifying : null));
    }

    /// <summary>§2023:14.7.4.3 rule 7 in a statement with no size error phrase and checking off. "If the
    /// PROHIBITED phrase is specified, and the arithmetic value cannot be represented exactly in the resultant identifier,
    /// the EC-SIZE-TRUNCATION exception condition is set to exist, the size error condition exists, and the content of the
    /// resultant identifier is unchanged": the rule keeps the resultant whether or not checking is enabled, and with
    /// checking off §2023:14.6.13.1.3 GR8 leaves only whether and how execution continues to the implementor, it continues
    /// (docs/conformance DOC-A.1-70, GnuCOBOL 3.2's disposition). Every landing raises
    /// <c>CobolSizeError.ProhibitedInexact</c> before it stores (<see cref="NumericStoreEmitter.StoreNodes"/>), so the receiver's compute+store (and its
    /// accessors, whose SET a size error skips as under checking) runs in a try that catches that condition alone and
    /// goes on to the next receiver: a zero divisor or any other size error keeps its own disposition. A statement with
    /// a SIZE ERROR phrase or EC-SIZE-TRUNCATION checking (<paramref name="inSizeError"/>) needs none: its own catch takes the raise
    /// and sets the flag. One that enables other EC-SIZE conditions and not EC-SIZE-TRUNCATION is unchecked here: the condition is not raised, so what follows only "if the
    /// size error condition is not raised" (the REMAINDER, §2023:14.9.12.4 GR6c) follows. A receiver of any other mode gets nothing, so the common store is unchanged.</summary>
    public ImmutableArray<EmitStmt> KeepsOnProhibitedInexact(bool inSizeError, CobolRounding mode, Func<ImmutableArray<EmitStmt>> emit)
    {
        if (mode != CobolRounding.Prohibited || (TakenBy(inSizeError) & SizeChecks.Truncation) != 0) return emit();
        return [ProhibitedInexactKeep(B, ctx.Names, emit())];
    }

    /// <summary>The one emitted shape of §2023:14.7.4.3 rule 7's unchecked keep: <paramref name="body"/>'s compute-and-store inside a try whose one catch takes
    /// <c>CobolSizeError.ProhibitedInexact</c>'s condition alone (<c>catch (CobolSizeError e) when (e.IsProhibitedInexact) { }</c>) and does nothing, so the resultant
    /// keeps its content and execution continues (docs/conformance DOC-A.1-70). Its two callers are the two places an implicit or explicit COMPUTE lands a PROHIBITED
    /// resultant with checking off: an arithmetic statement's receiver (<see cref="KeepsOnProhibitedInexact"/>) and a report printable item's §2023:13.18.53.4 GR2 /
    /// §2023:13.18.54.4 GR4 implicit COMPUTE (<c>ReportLineEmitter.KeptOnProhibitedInexact</c>).</summary>
    internal static EmitStmt ProhibitedInexactKeep(EmitBuilder b, NameAllocator names, ImmutableArray<EmitStmt> body)
    {
        var cse = b.NewLocal(names.Next(NameStems.SizeErrorCaught), RuntimeRefs.Types.CobolSizeError);
        var filter = b.Call(RuntimeRefs.CobolSizeError.get_IsProhibitedInexact, b.Load(b.LocalAt(cse)));
        return b.Try(b.Block(body), [b.Catch(RuntimeRefs.Types.CobolSizeError, cse, filter, b.Block())]);
    }

    /// <summary>Can a program observe whether a receiver of <paramref name="receivers"/> was identified before a condition of the initial evaluation was raised: its
    /// identification runs a function, a method or a property accessor, or raises a condition that is checked?</summary>
    public bool IdentificationIsObservable(IReadOnlyList<Receiver> receivers) =>
        receivers.Any(r => brackets.HasBrackets(r.Place)
            || (ecState.Checks("EC-BOUND-SUBSCRIPT") || ecState.Checks("EC-BOUND-REF-MOD")) && ItemIdentification.IdentifiesAtRunTime(r.Place));

    /// <summary>The last exception status of a statement with an ON SIZE ERROR phrase (§2023:14.6.13.1.1): when the flag is set and the latched condition is one of
    /// <paramref name="names"/> (the conditions of Table 13 the phrase enables, §2023:14.7.5), <c>ExceptionEngine.Set(name, true)</c>.</summary>
    private EmitStmt SizeStatus(Local flag, Local ecn, IReadOnlyList<string> names)
    {
        var named = B.Call(RuntimeRefs.ExceptionNameList.Contains, null, Str(ExceptionNameList.Of(names)), Load(ecn));
        return B.If(B.Logical(LogicalOp.AndAlso, Load(flag), named),
            B.Block(B.Commented(B.Do(B.Call(RuntimeRefs.ExceptionEngine.Set, RunUnitNodes.Exceptions(B), Load(ecn), Flag(true), B.Default(Text), B.Default(Text))), "§2023:14.6.13.1.1 — the last exception status")));
    }

    /// <summary>
    /// Run an arithmetic statement's per-receiver stores (<paramref name="emitStores"/>), wrapping them in the
    /// two-phase ON SIZE ERROR machinery (ISO §2023:14.7.5) when <paramref name="sizeErr"/> is present: a <c>__sizeErr</c>
    /// flag is set by any per-receiver overflow (<c>TryStore</c> false, phase b, the other receivers still store,
    /// rule 2) or by a <c>CobolSizeError</c> raised during evaluation (e.g. a zero divisor, phase a, no receiver
    /// changes, rule 4); the ON / NOT ON SIZE ERROR imperative then runs once. With no phrase the stores run
    /// unchecked (the plain <c>Store</c> path) (behavior unchanged) save in a COBOL-85 arithmetic statement (the overload below).
    /// </summary>
    /// <param name="sizeErr">The statement's ON SIZE ERROR and NOT ON SIZE ERROR phrases, null when it has neither.</param>
    /// <param name="emitStores">The statements of the stores, given whether they stand in the two-phase shape.</param>
    /// <param name="readsFlag">Whether a store reads the statement's flag (a REMAINDER store).</param>
    /// <param name="arithmeticStatement">False for an expression that rides the shape without being an arithmetic statement (a position value,
    /// <see cref="ArithmeticEmitter.EmitPositionValue"/>).</param>
    public ImmutableArray<EmitStmt> EmitArith(SizeErrorPhrase? sizeErr, Func<bool, ImmutableArray<EmitStmt>> emitStores, bool readsFlag = false, bool arithmeticStatement = true)
    {
        using var family = B.Family(EmitFamily.Arithmetic);
        // EC-SIZE checking (>>TURN … EC-SIZE … CHECKING ON, ISO §2023:7.3.25): an enabled statement routes through
        // the same two-phase TryStore/try-catch shape even without the phrase, latching which Table 13 condition
        // occurred so the §2023:14.9.49 F3 selection and the fatal default see the precise level-3 name. Checking off
        // + no phrase = the unchecked fast path.
        var ecSize = ecState.EnabledSizeNames();
        // COBOL-85 has no fatal size error. With no ON SIZE ERROR phrase "the values of the affected
        // resultant identifiers are undefined", the others are stored as if no size error had occurred, and "control is
        // transferred to the end of the arithmetic statement" (§1985:VI.6.4.2 p3; §1985:B.2.2 item 45: "the program will
        // continue"), a zero divisor and an exponentiation-rule violation included (GR1, GR2). Such a statement takes the
        // two-phase shape with NO condition checked (every render and landing the unchecked one, so an overflowing
        // resultant keeps its low-order digits as at every edition) and with every raise caught: a resultant whose value
        // cannot be formed keeps its content (GnuCOBOL 3.2's continue-with-the-resultant-unchanged; docs/conformance
        // DOC-A.1-70), the next receiver is stored, and the statement after it runs. 2002 made the condition a fatal
        // exception condition (§2023:14.7.5), which is the shape below for every later edition.
        bool catchesEveryCondition = sizeErr is null && ecSize.Count == 0 && arithmeticStatement
            && !DialectBehaviors.IsActive(DialectBehavior.UnphrasedSizeErrorIsFatal, ctx.Data.DialectLevel);
        if (sizeErr is null && ecSize.Count == 0 && !catchesEveryCondition) return emitStores(false);

        // A statement nothing reads the outcome of declares no flag. A COBOL-85 statement without the phrase takes every raise and goes on (above), so its flag
        // is read only where a store consults it: a REMAINDER store (<paramref name="readsFlag"/>), an object-property accessor's SET that a size error skips, or a debugging section for a
        // receiver's item. Without one a flag would be an unread local per statement with dead writes; the statement is then the receivers' own try and catches alone, and
        // its outer try (the INITIAL evaluation's raises) is written only when something is evaluated outside a receiver's try.
        bool flagless = catchesEveryCondition && !readsFlag && !debug.StoreFlags.Any() && !brackets.ClosesAfterStore;
        if (flagless)
        {
            var run = Under(new SizeScope(null, null, SizeChecks.None, null), () => emitStores(true));
            return OutsideReceivers(run, rest => B.Try(rest, SizeCatches(null, null, null)));
        }

        var statement = ImmutableArray.CreateBuilder<EmitStmt>();
        var flag = NewLocal(ctx.Names.Next(NameStems.SizeErrorFlag), Bool);
        statement.Add(B.LocalDecl(flag, Flag(false)));
        // The phrase enables checking itself. "When the SIZE ERROR phrase is specified for an arithmetic statement, checking for
        // the size error condition is enabled for the arithmetic operations that take place in developing and storing the result
        // of that arithmetic statement" (§2002:14.6.4; §2023:14.7.5 the same), and an enabled condition that exists "is raised, the
        // last exception status is set to indicate that exception condition" (§2002:14.5.12.1). So a
        // statement with ON SIZE ERROR records every EC-SIZE name, with or without a >>TURN; the phrase still takes the
        // processing (EmitSizeHandling runs no selection and no fatal default for it).
        IReadOnlyList<string> statusNames = sizeErr?.OnError is not null ? ExceptionCatalog.SizeErrorNames : ecSize;
        Local? ecnVar = null;
        if (statusNames.Count > 0)
        {
            ecnVar = NewLocal(ctx.Names.Next(NameStems.SizeErrorCondition), Text);
            statement.Add(B.LocalDecl(ecnVar, Str("")));
        }
        // Which conditions this statement takes: the phrase takes every one (§2023:14.7.5); without
        // it only the names whose checking is enabled are taken (§2023:14.6.13.1.1). The renders choose their checked kernels
        // by it, the store chooses the checked landing by it, and the catches below catch exactly it - a condition not
        // taken is the not-enabled disposition (DOC-A.1-70), never a dropped one.
        var scope = new SizeScope(flag, ecnVar, sizeErr is not null ? SizeChecks.All : EcState.ChecksOf(ecSize), sizeErr is null && !catchesEveryCondition ? ecSize : null,
            Phrase: sizeErr is not null, NotPhraseOnly: sizeErr is { OnError: null },
            // The phrase is the statement's arithmetic's, not its operands' identification's (§2023:14.7.5 p2; OperandIdentificationPhase).
            Identification: sizeErr is not null && DialectBehaviors.IsActive(DialectBehavior.SizeErrorPhraseExcludesItemIdentification, ctx.Data.DialectLevel)
                ? new OperandIdentificationPhase(B, ctx.Names, contentCanRaise: ecState.Checks("EC-DATA-CONVERSION")) : null);
        // Checked renders: the range of a sum, the binary64 operators, the checked landings (§2023:14.7.5). A zero divisor / PROHIBITED-inexact quotient raises
        // CobolSizeError; an intermediate that overflows the long engine raises OverflowException. Both are the statement's size error condition (ISO §2023:14.7.5,
        // the phrase enables checking, incl. case 5 intermediate overflow). This outer try catches only the INITIAL evaluation's raises (a statement with no
        // formable initial value has no results to store); each receiver's compute+store sits in its own GuardedStore try (§2023:14.7.7 GR4b: "processing proceeds
        // to the next resulting data item to the right", §2023:14.7.5 storing rule 2). An exception that escapes the receivers' own tries is the INITIAL evaluation's
        // (a zero divisor): no receiver was stored, so no debugging section for the item alone follows (§1985:XV.3.2.4 GR6).
        var body = Under(scope, () => emitStores(true));
        ImmutableArray<EmitStmt> cleared = [.. debug.StoreFlags.Select(f => Assign(f.Stored, Flag(false)))];
        if (scope.Identification is { } phase)
        {
            statement.AddRange(Identified(phase, flag, ecnVar));
            if (phase.Running is { } running) statement.Add(B.LocalDecl(running, Flag(false)));
            statement.AddRange(phase.Operating);
        }
        var guarded = OutsideReceivers(body, rest => B.Try(rest, SizeCatches(flag, ecnVar, scope.OnlyNames, cleared, scope.Identification?.Running)));
        // A function whose value no intermediate holds leaves the statement no operand: its size error is already the statement's.
        if (scope.Identification is { Steps.Count: > 0 }) statement.Add(B.If(Not(Load(flag)), B.Block(guarded)));
        else statement.AddRange(guarded);

        // With an ON SIZE ERROR phrase the phrase takes the condition (§2023:14.6.13.1.3 #1): the last exception status is set and the phrase runs below. Without one the
        // §2023:14.9.49 F3 selection and the fatal default follow (every EC-SIZE-* is fatal, Table 13), which the exception family's emitter builds.
        if (ecnVar is not null && sizeErr?.OnError is not null) statement.Add(SizeStatus(flag, ecnVar, statusNames));
        else if (ecnVar is not null) statement.AddRange(Isolated(() => raises.EmitSizeHandling(() => Load(flag), () => Load(ecnVar), statusNames, hasPhrase: false)));

        statement.AddRange(ConditionalPhrase.Pair(B, new PhraseStatements(this, statements), Load(flag), sizeErr?.OnError, sizeErr?.NotOnError,
            new NotPhraseNodes(Not(Load(flag)), ComplementsPhrase: true, Gate: null)));
        return statement.ToImmutable();
    }

    /// <summary>The stores <paramref name="body"/> with the statement's outer try (<paramref name="outer"/>) at the first statement that is not a receiver's own guarded store, around
    /// everything after it. A receiver's try has the outer one's catches, so no size error leaves it for them.</summary>
    private ImmutableArray<EmitStmt> OutsideReceivers(ImmutableArray<EmitStmt> body, Func<Block, EmitStmt> outer)
    {
        int first = 0;
        while (first < body.Length && _guarded.Contains(body[first])) first++;
        return first == body.Length ? body : [.. body.Take(first), outer(B.Block([.. body.Skip(first)]))];
    }

    /// <summary>The evaluation of the statement's functions, ahead of its two-phase shape. A size error whose name the line enables is an exception condition raised during item
    /// identification: it is processed as it is in a statement without the phrase and the statement ceases (§2023:14.7.5 p2; <see cref="EmitArith"/>'s shape around the
    /// evaluations alone). Where the name is not enabled no exception condition is raised, and p2 does not say what the phrase does
    /// (docs/conformance/3/D-SIZE-ERROR-IN-IDENTIFICATION.md): a function VALUE no intermediate data item holds is an operand the statement's arithmetic cannot use, so it is
    /// the statement's size error and the phrase takes it; a zero divisor or an invalid power in an argument is not, and ends the run unit (docs/conformance DOC-A.1-70).</summary>
    private ImmutableArray<EmitStmt> Identified(OperandIdentificationPhase phase, Local flag, Local? ecn)
    {
        if (phase.Steps.Count == 0) return [];
        var evaluated = operands.Within(() => EmitArith(null, _ => [.. phase.Steps.Select(f => Assign(f.Local, f.Value))], arithmeticStatement: false));
        return [.. phase.Steps.Select(f => B.LocalDecl(f.Local, B.Default(f.Value.Type))),
            B.Try(B.Block(evaluated), SizeCatches(flag, ecn, ValueRange))];
    }

    /// <summary>The conditions of a value outside its intermediate data item's range.</summary>
    private static readonly string[] ValueRange = ["EC-SIZE-OVERFLOW", "EC-SIZE-UNDERFLOW"];

    /// <summary>The store of a receiver with no ROUNDED phrase that DIVIDE ... REMAINDER stores after the quotient (identifier-4): <paramref name="emitOne"/> stores
    /// through the place it is handed. §2023:14.9.12.4 GR6c stores identifier-4 only "if the size error condition is not raised": under a SIZE ERROR phrase (ON, NOT
    /// or both, one disposition for every [NOT] SIZE ERROR statement) or EC-SIZE checking (<paramref name="inSizeError"/>) the store is gated on the
    /// statement's flag, so the quotient's size error leaves the remainder untouched. With checking not enabled and no phrase it is stored whatever the quotient met
    /// (§2023:14.6.13.1.3 GR8; docs/conformance DOC-A.1-70), with the receiver's object-property accessors around it.</summary>
    public ImmutableArray<EmitStmt> GatedStore(bool inSizeError, Place receiver, Func<Place, ImmutableArray<EmitStmt>> emitOne)
    {
        if (!inSizeError)
            return Bracketed(receiver, null, () => emitOne(debug.IdentifiedAtStore(receiver)));
        var run = ImmutableArray.CreateBuilder<EmitStmt>();
        var flag = ecState.SizeScope?.Flag ?? throw new InvalidOperationException("DIVIDE REMAINDER reads the statement's size error flag, which a flagless statement does not declare");
        var gated = GuardedStore(true, receiver, CobolRounding.Truncation, emitOne);
        run.Add(B.If(Not(Load(flag)), B.Block(gated)));
        // The remainder the quotient's size error left unstored is unchanged (§1985:VI.6.11.4 GR8a), so the debugging section for the item
        // alone does not follow it (§1985:XV.3.2.4 GR6 c: the statement "causes the content of the data item … to be changed"), unless an
        // earlier store of the same item succeeded (the quotient's).
        if (debug.StoreFlagFor(receiver) is { } stored)
            run.Add(B.If(B.Logical(LogicalOp.AndAlso, Load(flag), Not(Load(stored.Ok))), B.Block(Assign(stored.Stored, Flag(false)))));
        return run.ToImmutable();
    }
}
