// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>⛔ THE TWO-PHASE SHAPE A STATEMENT STANDS IN (ISO §2023:14.7.5): the flag the receivers' stores set, the local that latches which EC-SIZE name occurred, the
/// size error conditions the statement takes (<see cref="Checks"/>: its renders and landings choose their checked kernels by them) and, for a statement without the phrase,
/// the names whose checking is enabled (<see cref="OnlyNames"/>: the catches take exactly those). A flagless COBOL-85 statement has neither local and takes nothing.</summary>
internal sealed record SizeScope(Local? Flag, Local? Ec, SizeChecks Checks, IReadOnlyList<string>? OnlyNames)
{
    /// <summary>The flag for a store that takes the CHECKED LANDING: the statement's flag while it takes EC-SIZE-TRUNCATION, else none - the store is then the unchecked one.</summary>
    public Local? LandingFlag => (Checks & SizeChecks.Truncation) != 0 ? Flag : null;
}

internal sealed partial class ArithmeticEmitter
{
    /// <summary>The size-error catch pair (factored so the outer statement try and every per-receiver <see cref="GuardedStore"/> emit the identical discipline).
    /// <para>⛔ A statement WITHOUT a SIZE ERROR phrase catches only the conditions it TAKES (<see cref="SizeScope.OnlyNames"/>): the enabled names, and §2023:14.7.4.3 GR7's
    /// keep, which the rule makes whether or not checking is enabled (the condition is latched, the receiver stays, and the EC-SIZE handling then finds the name not enabled
    /// and does nothing — <c>CobolSizeError.IsProhibitedInexact</c>). Every other condition is not enabled, so it propagates: a zero divisor or an exponentiation-rule
    /// violation ends the run unit exactly as it does with checking off (DOC-A.1-70), where a family-wide catch would latch it, drop it and go on with the receiver
    /// unchanged. A statement WITH the phrase catches everything: §2023:14.7.5 enables checking of all of it. So does a COBOL-85 statement without it, which checks nothing and
    /// ends only itself (§1985:VI.6.4.2 p3; <see cref="EmitArith(SizeErrorPhrase?, bool, Action{bool}, bool)"/>).</para></summary>
    private ImmutableArray<CatchClause> SizeCatches(Local? flag, Local? ecn, IReadOnlyList<string>? only, ImmutableArray<EmitStmt> alsoOnCatch = default)
    {
        var also = alsoOnCatch.IsDefault ? [] : alsoOnCatch;
        var sizeError = RuntimeRefs.Types.CobolSizeError;
        var overflow = RuntimeRefs.Types.OverflowException;
        if (flag is null)
        {
            // A FLAGLESS STATEMENT (EmitArith): nothing reads the outcome, so the catches only end the statement.
            return [B.Catch(sizeError, null, null, B.Block()), B.Catch(overflow, null, null, B.Block())];
        }
        if (ecn is null)
            return [B.Catch(sizeError, null, null, B.Block([Assign(flag, Flag(true)), .. also])), B.Catch(overflow, null, null, B.Block([Assign(flag, Flag(true)), .. also]))];
        var cse = NewLocal($"__cse{ctx.Names.NextEc()}", sizeError);
        var name = B.Call(RuntimeRefs.CobolFatalException.get_EcName, B.Convert(Load(cse), RuntimeRefs.Types.CobolFatalException, ConversionKind.Reference, false));
        EmitExpr? taken = null;
        if (only is not null)
        {
            taken = B.Call(RuntimeRefs.CobolSizeError.get_IsProhibitedInexact, Load(cse));
            foreach (string n in only)
                taken = B.Logical(LogicalOp.OrElse, taken, B.Call(RuntimeRefs.String.op_Equality, null, name, Str(n)));
        }
        var catches = ImmutableArray.CreateBuilder<CatchClause>();
        catches.Add(B.Catch(sizeError, cse, taken, B.Block([Assign(flag, Flag(true)), Assign(ecn, name), .. also])));
        if (only is null || only.Contains("EC-SIZE-OVERFLOW"))
            catches.Add(B.Catch(overflow, null, null, B.Block([Assign(flag, Flag(true)), Assign(ecn, Str("EC-SIZE-OVERFLOW")), .. also])));
        return catches.ToImmutable();
    }

    /// <summary>Emit ONE receiver's compute+store inside its own try when size-error checking is on:
    /// §2023:14.7.7 GR4b makes a raised size error PER-RECEIVER — "processing proceeds to the next resulting
    /// data item to the right" — and §2023:14.7.5 storing rule 2 requires the untouched receivers to hold the values
    /// they would have had. A single statement-wide try would let one receiver's PROHIBITED/overflow raise
    /// abandon every receiver to its right. <paramref name="mode"/> is the receiver's ROUNDED mode: a PROHIBITED
    /// receiver of an unchecked statement keeps its value on an inexact transfer (<see cref="KeepsOnProhibitedInexact"/>).</summary>
    private void GuardedStore(bool inSizeError, Place receiver, CobolRounding mode, Action<Place> emitOne)
        => KeepsOnProhibitedInexact(inSizeError, mode, () => ReceiverStore(inSizeError, receiver, emitOne));

    /// <summary>One receiver's compute+store with its object-property accessors around it
    /// (<see cref="ReceiverBracketEmitter.Receive"/>), inside its own size-error try when checking is on. <paramref name="emitOne"/> stores
    /// through the place it is handed: the receiver as its store identifies it, "immediately before" the result is stored in it
    /// (§1985:VI.6.4.6 GR2's left-to-right sequence of single results, §1985:VI.6.11.4 GR4's REMAINDER), which a debugging section for the item
    /// reads too (<see cref="DebugTriggerEmitter.IdentifiedAtStore"/>).</summary>
    private void ReceiverStore(bool inSizeError, Place receiver, Action<Place> emitOne)
    {
        var at = debug.IdentifiedAtStore(receiver);
        var scope = _scope;
        Bracketed(receiver, inSizeError ? scope?.Flag?.Name : null, () =>
        {
            if (!inSizeError) { emitOne(at); return; }
            if (scope?.Flag is not { } flag)
            {
                // A FLAGLESS STATEMENT (EmitArith): the store's own try and catches are the whole guard, and it is the statement's outer
                // try's too, so the statement does not open that one for it.
                var own = B.Try(B.Block(Capture(() => emitOne(at))), SizeCatches(null, null, null));
                _guarded.Add(own);
                Add(own);
                return;
            }
            // A debugging section for the item alone (§1985:XV.3.2.4 GR6) follows a statement that "causes the content of the data item … to be changed": the
            // receiver whose store the size error skipped (§1985:VI.6.4.2: its content is unchanged) is not one. The statement's flag is lent to this receiver, so
            // "did it fail" is asked of this store alone, and handed back with what an earlier receiver left in it.
            string? stored = debug.StoreFlagFor(receiver);
            Local? earlier = stored is null ? null : NewLocal($"__dbgWas{ctx.Names.NextEc()}", Bool);
            if (earlier is not null)
            {
                Add(B.LocalDecl(earlier, Load(flag)));
                Add(Assign(flag, Flag(false)));
            }
            Add(B.Try(B.Block(Capture(() => emitOne(at))), SizeCatches(flag, scope.Ec, scope.OnlyNames)));
            // "{stored}Ok" is whether an earlier receiver store of the same item succeeded: an item named as a receiver twice has changed, whatever the later store did.
            if (earlier is not null)
            {
                var storedLocal = NewLocal(stored!, Bool);
                var okLocal = NewLocal(stored + "Ok", Bool);
                Add(B.If(Load(flag),
                    B.Block(B.If(Not(Load(okLocal)), B.Block(Assign(storedLocal, Flag(false))))),
                    B.Block(B.Do(B.Store(B.LocalAt(storedLocal), B.Store(B.LocalAt(okLocal), Flag(true)))))));
                Add(Assign(flag, B.Binary(BinaryOp.Or, Load(flag), Load(earlier))));
            }
        });
    }

    /// <summary><paramref name="body"/> with <paramref name="receiver"/>'s object-property accessors around it, when it has any: the accessors are the statements
    /// <see cref="ReceiverBracketEmitter"/> writes, so they take <see cref="Door"/>.</summary>
    private void Bracketed(Place receiver, string? flagName, Action body)
    {
        if (!brackets.HasBrackets(receiver)) { body(); return; }
        var scope = _scope;
        Add(Door(() => brackets.Receive(receiver, flagName, () =>
        {
            foreach (var statement in Under(scope, body)) ctx.Writer.Node(statement);
        })));
    }

    /// <summary>⛔ §2023:14.7.4.3 RULE 7 IN A STATEMENT WITH NO SIZE ERROR PHRASE AND CHECKING OFF. "If the
    /// PROHIBITED phrase is specified, and the arithmetic value cannot be represented exactly in the resultant identifier,
    /// the EC-SIZE-TRUNCATION exception condition is set to exist, the size error condition exists, and the content of the
    /// resultant identifier is unchanged": the rule keeps the resultant whether or not checking is enabled, and with
    /// checking off §2023:14.6.13.1.3 GR8 leaves only whether and how execution continues to the implementor — it continues
    /// (docs/CONFORMANCE.md DOC-A.1-70, GnuCOBOL 3.2's disposition). Every landing raises
    /// <c>CobolSizeError.ProhibitedInexact</c> before it stores (<see cref="StoreNodes"/>), so the receiver's compute+store — and its
    /// accessors, whose SET a size error skips as under checking — runs in a try that catches THAT condition alone and
    /// goes on to the next receiver: a zero divisor or any other size error keeps its own disposition. A statement with
    /// a SIZE ERROR phrase or EC-SIZE checking (<paramref name="inSizeError"/>) needs none: its own catch takes the raise
    /// and sets the flag. A receiver of any other mode gets nothing, so the common store is unchanged.</summary>
    private void KeepsOnProhibitedInexact(bool inSizeError, CobolRounding mode, Action emit)
    {
        if (inSizeError || mode != CobolRounding.Prohibited) { emit(); return; }
        Add(ProhibitedInexactKeep(B, ctx.Names, Capture(emit)));
    }

    /// <summary>⛔ THE ONE EMITTED SHAPE OF §2023:14.7.4.3 RULE 7'S UNCHECKED KEEP: <paramref name="body"/>'s compute-and-store inside a try whose one catch takes
    /// <c>CobolSizeError.ProhibitedInexact</c>'s condition alone (<c>catch (CobolSizeError e) when (e.IsProhibitedInexact) { }</c>) and does nothing, so the resultant
    /// keeps its content and execution continues (docs/CONFORMANCE.md DOC-A.1-70). Its two callers are the two places an implicit or explicit COMPUTE lands a PROHIBITED
    /// resultant with checking off: an arithmetic statement's receiver (<see cref="KeepsOnProhibitedInexact"/>) and a report printable item's §2023:13.18.53.4 GR2 /
    /// §2023:13.18.54.4 GR4 implicit COMPUTE (<c>ReportWriterEmitter.FieldImage</c>, through <c>ArithmeticEmitter.EmitProhibitedInexactKeep</c>).</summary>
    internal static EmitStmt ProhibitedInexactKeep(EmitBuilder b, NameAllocator names, ImmutableArray<EmitStmt> body)
    {
        var cse = b.NewLocal($"__cse{names.NextEc()}", RuntimeRefs.Types.CobolSizeError);
        var filter = b.Call(RuntimeRefs.CobolSizeError.get_IsProhibitedInexact, b.Load(b.LocalAt(cse)));
        return b.Try(b.Block(body), [b.Catch(RuntimeRefs.Types.CobolSizeError, cse, filter, b.Block())]);
    }

    /// <summary>The last exception status of a statement with an ON SIZE ERROR phrase (§2023:14.6.13.1.1): when the flag is set and the latched condition is one of
    /// <paramref name="names"/> (the conditions of Table 13 the phrase enables, §2023:14.7.5), <c>ExceptionState.Set(name, true)</c>.</summary>
    private EmitStmt SizeStatus(Local flag, Local ecn, IReadOnlyList<string> names)
    {
        var named = B.Chain(LogicalOp.OrElse, [.. names.Select(n => (EmitExpr)B.Call(RuntimeRefs.String.op_Equality, null, Load(ecn), Str(n)))]);
        return B.If(B.Logical(LogicalOp.AndAlso, Load(flag), named),
            B.Block(B.Commented(B.Do(B.Call(RuntimeRefs.ExceptionState.Set, null, Load(ecn), Flag(true), B.Default(Text), B.Default(Text))), "§2023:14.6.13.1.1 — the last exception status")));
    }

    /// <summary>
    /// Run an arithmetic statement's per-receiver stores (<paramref name="emitStores"/>), wrapping them in the
    /// two-phase ON SIZE ERROR machinery (ISO §2023:14.7.5) when <paramref name="sizeErr"/> is present: a <c>__sizeErr</c>
    /// flag is set by any per-receiver overflow (<c>TryStore</c> false — phase b, the other receivers still store,
    /// rule 2) or by a <c>CobolSizeError</c> raised during evaluation (e.g. a zero divisor — phase a, no receiver
    /// changes, rule 4); the ON / NOT ON SIZE ERROR imperative then runs once. With no phrase the stores run
    /// unchecked (the plain <c>Store</c> path) — behavior unchanged — save in a COBOL-85 arithmetic statement (the overload below).
    /// </summary>
    public void EmitArith(SizeErrorPhrase? sizeErr, Action<bool> emitStores, bool readsFlag = false) =>
        EmitArith(sizeErr, arithmeticStatement: true, ise => Foreign(() => emitStores(ise)), readsFlag);

    /// <summary>What the caller of the public entries writes, as its own statements in the order it writes them: the CORRESPONDING emitter's hoisted operands and its deferral region
    /// are text beside the stores it asks for, and the stores stand where it writes them (<see cref="Top"/> flushes to the unit's writer, which the run collects in order).</summary>
    private void Foreign(Action write)
    {
        bool active = _active;
        _active = false;
        try { write(); }
        finally { _active = active; }
    }

    /// <summary><see cref="EmitArith(SizeErrorPhrase?, Action{bool}, bool)"/> for an arithmetic statement
    /// (<paramref name="arithmeticStatement"/>) or for an expression that rides its shape without being one (a position
    /// value, <see cref="EmitPositionValue"/>).</summary>
    private void EmitArith(SizeErrorPhrase? sizeErr, bool arithmeticStatement, Action<bool> emitStores, bool readsFlag = false) => Top(() =>
    {
        // EC-SIZE checking (>>TURN … EC-SIZE … CHECKING ON, ISO §2023:7.3.25): an ENABLED statement routes through
        // the same two-phase TryStore/try-catch shape even WITHOUT the phrase, latching WHICH Table 13 condition
        // occurred so the §2023:14.9.49 F3 selection and the fatal default see the precise level-3 name. Checking off
        // + no phrase = the unchecked fast path (deep-dive D10 / SSOT §18.16).
        var ecSize = ec.EnabledSizeNames();
        // ⛔ COBOL-85 HAS NO FATAL SIZE ERROR. With no ON SIZE ERROR phrase "the values of the affected
        // resultant identifiers are undefined", the others are stored as if no size error had occurred, and "control is
        // transferred to the end of the arithmetic statement" (§1985:VI.6.4.2 p3; §1985:B.2.2 item 45: "the program will
        // continue"), a zero divisor and an exponentiation-rule violation included (GR1, GR2). Such a statement takes the
        // two-phase shape with NO condition checked — every render and landing the unchecked one, so an overflowing
        // resultant keeps its low-order digits as at every edition — and with EVERY raise caught: a resultant whose value
        // cannot be formed keeps its content (GnuCOBOL 3.2's continue-with-the-resultant-unchanged; docs/CONFORMANCE.md
        // DOC-A.1-70), the next receiver is stored, and the statement after it runs. 2002 made the condition a fatal
        // exception condition (§2023:14.7.5), which is the shape below for every later edition.
        bool catchesEveryCondition = sizeErr is null && ecSize.Count == 0 && arithmeticStatement
            && !DialectBehaviors.IsActive(DialectBehavior.UnphrasedSizeErrorIsFatal, ctx.Data.DialectLevel);
        if (sizeErr is null && ecSize.Count == 0 && !catchesEveryCondition) { emitStores(false); return; }

        // ⛔ A STATEMENT NOTHING READS THE OUTCOME OF DECLARES NO FLAG. A COBOL-85 statement without the phrase takes every raise and goes on (above), so its flag
        // is read only where a store consults it: a REMAINDER store (<paramref name="readsFlag"/>), an object-property accessor's SET that a size error skips, or a debugging section for a
        // receiver's item. Without one the flag was an unread local per statement and its writes dead; the statement is then the receivers' own try and catches alone, and
        // its outer try (the INITIAL evaluation's raises) is written only when something is evaluated outside a receiver's try.
        bool flagless = catchesEveryCondition && !readsFlag && !debug.StoreFlags.Any() && !brackets.ClosesAfterStore;
        if (flagless)
        {
            var run = Under(new SizeScope(null, null, SizeChecks.None, null), () => emitStores(true));
            // The outer try opens at the first statement that is not a receiver's own guarded store, and holds everything after it.
            int first = 0;
            while (first < run.Length && _guarded.Contains(run[first])) first++;
            if (first == run.Length) { Add(run); return; }
            Add(run.Take(first));
            Add(B.Try(B.Block([.. run.Skip(first)]), SizeCatches(null, null, null)));
            return;
        }

        var flag = NewLocal($"__sizeErr{ctx.Names.NextSizeErr()}", Bool);
        Add(B.LocalDecl(flag, Flag(false)));
        // ⛔ THE PHRASE ENABLES CHECKING ITSELF. "When the SIZE ERROR phrase is specified for an arithmetic statement, checking for
        // the size error condition is enabled for the arithmetic operations that take place in developing and storing the result
        // of that arithmetic statement" (§2002:14.6.4; §2023:14.7.5 the same), and an enabled condition that exists "is raised, the
        // last exception status is set to indicate that exception condition" (§2002:14.5.12.1; kb/Work PB5751's addendum). So a
        // statement with ON SIZE ERROR records every EC-SIZE name, with or without a >>TURN; the phrase still takes the
        // processing (EmitSizeHandling runs no selection and no fatal default for it).
        IReadOnlyList<string> statusNames = sizeErr?.OnError is not null ? ExceptionCatalog.SizeErrorNames : ecSize;
        Local? ecnVar = null;
        if (statusNames.Count > 0)
        {
            ecnVar = NewLocal($"__sizeEc{ctx.Names.NextEc()}", Text);
            Add(B.LocalDecl(ecnVar, Str("")));
        }
        // ⛔ WHICH CONDITIONS THIS STATEMENT TAKES: the phrase takes every one (§2023:14.7.5); without
        // it only the names whose checking is enabled are taken (§2023:14.6.13.1.1). The renders choose their checked kernels
        // by it, the store chooses the checked landing by it, and the catches below catch exactly it - a condition not
        // taken is the not-enabled disposition (DOC-A.1-70), never a dropped one.
        var scope = new SizeScope(flag, ecnVar, sizeErr is not null ? SizeChecks.All : EcState.ChecksOf(ecSize), sizeErr is null && !catchesEveryCondition ? ecSize : null);
        // Checked renders: AddChecked / SubChecked / the checked landings (§2023:14.7.5). A zero divisor / PROHIBITED-inexact quotient raises
        // CobolSizeError; an intermediate that overflows the long engine raises OverflowException. Both are the statement's size error condition (ISO §2023:14.7.5 —
        // the phrase ENABLES checking, incl. case 5 intermediate overflow). This OUTER try catches only the INITIAL evaluation's raises (a statement with no
        // formable initial value has no results to store); each receiver's compute+store sits in its own GuardedStore try (§2023:14.7.7 GR4b: "processing proceeds
        // to the next resulting data item to the right", §2023:14.7.5 storing rule 2). An exception that escapes the receivers' own tries is the INITIAL evaluation's
        // (a zero divisor): no receiver was stored, so no debugging section for the item alone follows (§1985:XV.3.2.4 GR6).
        var body = Under(scope, () => emitStores(true));
        ImmutableArray<EmitStmt> cleared = [.. debug.StoreFlags.Select(f => Assign(NewLocal(f, Bool), Flag(false)))];
        Add(B.Try(B.Block(body), SizeCatches(flag, ecnVar, scope.OnlyNames, cleared)));

        // With an ON SIZE ERROR phrase the phrase takes the condition (§2023:14.6.13.1.3 #1): the last exception status is set and the phrase runs below. Without one the
        // §2023:14.9.49 F3 selection and the fatal default follow (every EC-SIZE-* is fatal, Table 13), which the exception family's emitter still writes as text.
        if (ecnVar is not null && sizeErr?.OnError is not null) Add(SizeStatus(flag, ecnVar, statusNames));
        else if (ecnVar is not null) Add(Door(() => ec.EmitSizeHandling(flag.Name, ecnVar.Name, statusNames, hasPhrase: false)));

        Add(ConditionalPhrase.Pair(ctx.Writer, B, new PhraseStatements(this, statements), Load(flag), sizeErr?.OnError, sizeErr?.NotOnError,
            new NotPhraseNodes(Not(Load(flag)), ComplementsPhrase: true, Gate: null)));
    });
}
