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
/// ⛔ THE BACKEND HALF OF THE X3.23-1985 DATA-NAME, ALL REFERENCES OF, FILE-NAME AND CD-NAME USE FOR DEBUGGING TRIGGERS (general rules 2, 5-8, 11, 14,
/// 15, 23, 24; docs/CONTROL_FLOW_DESIGN.md D20). The binder decided every <see cref="DebugFire"/> (<c>DebugTriggerPlanner</c>); this
/// places them. Each fire renders ONE guarded call, <c>if (__DebugReady) __RunDebugRef(line, name, contents, section, occurrences…)</c>:
/// the register is space-filled and set (<c>DebugItem.PopulateReference</c>) and the debugging section runs over its pc range. The guard
/// comes first, so a program run with the object-time switch off evaluates no operand it would not otherwise read.
/// <para>WHERE A FIRE LANDS is its <see cref="DebugWhen"/>. <see cref="DebugWhen.Before"/> and <see cref="DebugWhen.After"/> bracket the
/// statement here. <see cref="DebugWhen.BeforeIo"/> (WRITE, REWRITE: after the FROM move) and <see cref="DebugWhen.AfterAction"/> (a RECEIVE that
/// took its data, a READ that delivered a record, the I-O of a DELETE or START) are interior to a verb, so the wrapper only HOLDS them and the verb's emitter lands them at its own point
/// (<see cref="LandBeforeIo"/>, <see cref="LandAfterAction"/>); the loop phases are held for the PERFORM emitter the same way
/// (<see cref="TakeLoopFires"/>). A fire the verb never landed is an internal error raised at the wrapper — never a trigger that silently
/// did not run.</para>
/// <para>DEBUG-CONTENTS is the item's storage image (rule 24 c: "the content of the data item referenced by identifier-1 at the time that
/// control passes to the debugging section"; rule 11: no conversion), a counter register's storage image (LINAGE-COUNTER, LINE-COUNTER, PAGE-COUNTER: no place stands for it), the CD's record-area image for a cd-name (rule 23 e), the file's record area for a READ and spaces for every other file-name fire (rule 23 c, d); DEBUG-SUB-n are the occurrence numbers of
/// the reference's subscripted levels, outermost first (rule 14).</para>
/// </summary>
internal sealed class DebugTriggerEmitter(EmitContext ctx, PlaceTable places, NumericRenderer num)
{
    private EmitBuilder B => ctx.NodeBuilder;

    private IReadOnlyList<DebugFire> _beforeIo = [];
    private IReadOnlyList<DebugFire> _afterAction = [];
    private LoopFires? _loop;
    private PhraseFlags? _phrases;
    private IReadOnlyDictionary<DebugFire, StoreFlag> _stored = new Dictionary<DebugFire, StoreFlag>();
    /// <summary>What the binder made of each reference of the statement now being emitted that its fires describe (<see cref="BoundDebugTriggered.Identifications"/>), by the place the
    /// statement holds (reference identity): what <see cref="IdentifiedAtStore"/> and <see cref="IdentifyAgain"/> read.</summary>
    private IReadOnlyDictionary<Place, DebugIdentification> _identified = new Dictionary<Place, DebugIdentification>();
    private int _line;
    /// <summary>The after-statement fires of the statements now being emitted, innermost first: what a nested transfer of control must run first.</summary>
    private readonly Stack<(IReadOnlyList<DebugFire> Fires, int Line, PhraseFlags Flags)> _owedAfter = new();

    /// <summary>The flags of a fire that runs only when the statement stored into its item (<see cref="DebugFire.WhenStored"/>): <paramref name="Stored"/> is true unless the verb's
    /// emitter finds the store skipped, and <paramref name="Ok"/> records that an earlier store of the same item succeeded.</summary>
    internal readonly record struct StoreFlag(Local Stored, Local Ok);

    /// <summary>The "this phrase was evaluated" flags of one EVALUATE or SEARCH statement's fires (<see cref="DebugFire.Phrases"/>): a local per phrase
    /// index, declared before the statement, set by the verb's emitter where the phrase's condition begins to be evaluated
    /// (<see cref="Mark"/>) and read by the fires that name the phrase.</summary>
    internal sealed class PhraseFlags(IReadOnlyDictionary<int, Local> names, IReadOnlyDictionary<DebugFire, StoreFlag>? stored = null)
    {
        /// <summary>No phrase is flagged: the statement has no fire that depends on one.</summary>
        public static readonly PhraseFlags None = new(new Dictionary<int, Local>());

        /// <summary>The same phrase flags, with the "the statement stored into the item" flag of each <see cref="DebugFire.WhenStored"/> fire.</summary>
        public PhraseFlags WithStored(IReadOnlyDictionary<DebugFire, StoreFlag> flags) => new(names, flags);

        /// <summary>The "stored" flag of each fire that runs only when the statement stored into its item (<see cref="DebugFire.WhenStored"/>), by fire.</summary>
        public IReadOnlyDictionary<DebugFire, StoreFlag> Stored { get; } = stored ?? new Dictionary<DebugFire, StoreFlag>();

        /// <summary>The local that records phrase <paramref name="index"/> as evaluated, or null when no fire depends on the phrase.</summary>
        public Local? FlagOf(int index) => names.TryGetValue(index, out var flag) ? flag : null;

        /// <summary><paramref name="condition"/> with the assignment that records phrase <paramref name="index"/> as evaluated in front of it
        /// (unchanged when no fire depends on the phrase). The assignment is part of the condition's own expression, so it runs exactly when
        /// the condition does.</summary>
        public EmitExpr Mark(EmitBuilder b, int index, EmitExpr condition)
        {
            if (FlagOf(index) is not { } flag) return condition;
            using var family = b.Family(EmitFamily.Debugging);
            return b.Logical(LogicalOp.AndAlso, b.Store(b.LocalAt(flag), b.Constant(new PrimitiveType(Primitive.Boolean), true)), condition);
        }

        /// <summary>The condition under which <paramref name="fire"/> runs: "any phrase it names was evaluated" and "the statement stored into the item",
        /// or null for an unguarded fire.</summary>
        public EmitExpr? Guard(EmitBuilder b, DebugFire fire)
        {
            using var family = b.Family(EmitFamily.Debugging);
            EmitExpr? phrases = fire.Phrases is null ? null
                : b.Chain(LogicalOp.OrElse, [.. fire.Phrases.Select(k => (EmitExpr)b.Load(b.LocalAt(names[k])))]);
            EmitExpr? stored = Stored.TryGetValue(fire, out var flag) ? b.Load(b.LocalAt(flag.Stored)) : null;
            return phrases is not null && stored is not null ? b.Logical(LogicalOp.AndAlso, phrases, stored) : phrases ?? stored;
        }
    }

    /// <summary>The loop-phase fires a PERFORM emitter takes, with the PERFORM statement's source line (DEBUG-LINE).</summary>
    internal sealed record LoopFires(IReadOnlyList<DebugFire> Fires, int Line);

    /// <summary>Lower one triggering statement: the fires before it, the statement through <paramref name="emitInner"/> (whose result says whether it
    /// transfers control out of the paragraph case), the fires after it. Transfers when <paramref name="emitInner"/>'s statement does.</summary>
    public Lowered Emit(BoundDebugTriggered n, Func<BoundStatement, Lowered> emitInner)
    {
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        var (savedIo, savedAction, savedLoop, savedPhrases, savedLine, savedStored) = (_beforeIo, _afterAction, _loop, _phrases, _line, _stored);
        var savedIdentified = _identified;
        _line = n.SourceLine;
        _identified = n.Identifications.ToDictionary<DebugIdentification, Place>(i => i.Written, (IEqualityComparer<Place>)ReferenceEqualityComparer.Instance!);
        // The references the fires describe are identified once, before anything of the statement runs (the binder's step, rendered).
        if (n.Identify is { } identify) body.AddRange(PlaceIdentification.Declare(ctx, EmitFamily.Debugging, identify));
        var fires = n.Fires;
        var phraseIndices = fires.Where(f => f.Phrases is not null).SelectMany(f => f.Phrases!).Distinct().Order().ToList();
        var (flags, stored) = DeclareFlags(fires, phraseIndices, body);
        _phrases = phraseIndices.Count > 0 ? flags : null;
        _stored = stored;
        if (stored.Count > 0) flags = flags.WithStored(stored);
        _beforeIo = Of(fires, DebugWhen.BeforeIo);
        _afterAction = Of(fires, DebugWhen.AfterAction);
        var loop = fires.Where(f => f.When is DebugWhen.LoopInit or DebugWhen.LoopAugment or DebugWhen.LoopTest).ToList();
        _loop = loop.Count > 0 ? new LoopFires(loop, n.SourceLine) : null;
        var after = Of(fires, DebugWhen.After);
        bool owes = after.Count > 0;
        if (owes) _owedAfter.Push((after, n.SourceLine, flags));
        try
        {
            foreach (var fire in Of(fires, DebugWhen.Before)) body.Add(Fire(fire, n.SourceLine, flags));
            var inner = emitInner(n.Inner);
            body.AddRange(inner.Statements);
            if (_beforeIo.Count > 0 || _afterAction.Count > 0 || _loop is not null || _phrases is not null)
                throw new InvalidOperationException(
                    $"the debug fires of a statement at line {n.SourceLine} were never landed by its verb's emitter "
                    + $"(BeforeIo {_beforeIo.Count}, AfterAction {_afterAction.Count}, loop phases {_loop?.Fires.Count ?? 0}, "
                    + $"phrase flags {_phrases is not null}); "
                    + $"{n.Inner.GetType().Name} has no emission point for them (docs/CONTROL_FLOW_DESIGN.md D20)");
            if (!inner.Transfers)
                foreach (var fire in after) body.Add(Fire(fire, n.SourceLine, flags));
            return new Lowered(body.ToImmutable(), inner.Transfers);
        }
        finally
        {
            if (owes) _owedAfter.Pop();
            (_beforeIo, _afterAction, _loop, _phrases, _line, _stored) = (savedIo, savedAction, savedLoop, savedPhrases, savedLine, savedStored);
            _identified = savedIdentified;
        }
    }

    /// <summary>Declares the flags the statement's fires read (before the statement, into <paramref name="body"/>): a local per phrase the fires wait on, and for each fire of the item
    /// alone the pair of "stored" and "an earlier store succeeded" (each owns a flag, true unless the verb's emitter finds its store skipped: <see cref="StoreFlagFor"/>, so a verb with
    /// no such path needs no cooperation).</summary>
    private (PhraseFlags Flags, Dictionary<DebugFire, StoreFlag> Stored) DeclareFlags(IReadOnlyList<DebugFire> fires, List<int> phraseIndices, ImmutableArray<EmitStmt>.Builder body)
    {
        var b = B;
        using var family = b.Family(EmitFamily.Debugging);
        var boolean = new PrimitiveType(Primitive.Boolean);
        var flags = PhraseFlags.None;
        if (phraseIndices.Count > 0)
        {
            int id = ctx.Names.Ordinal(NameSequence.DebugPhrases);
            flags = new PhraseFlags(phraseIndices.ToDictionary(k => k, k => b.NewLocal(NameStems.DebugPhrase.At(id, k), boolean)));
            foreach (var k in phraseIndices) body.Add(b.LocalDecl(flags.FlagOf(k)!, b.Constant(boolean, false)));
        }
        var stored = new Dictionary<DebugFire, StoreFlag>(ReferenceEqualityComparer.Instance);
        foreach (var f in fires.Where(f => f.WhenStored))
        {
            int ordinal = ctx.Names.Ordinal(NameSequence.DebugPhrases);
            stored[f] = new StoreFlag(b.NewLocal(NameStems.DebugStored.At(ordinal), boolean), b.NewLocal(NameStems.DebugStoredOk.At(ordinal), boolean));
        }
        foreach (var flag in stored.Values)
        {
            body.Add(b.LocalDecl(flag.Stored, b.Constant(boolean, true)));
            body.Add(b.LocalDecl(flag.Ok, b.Constant(boolean, false)));
        }
        return (flags, stored);
    }

    /// <summary>Whether a transfer here owes any section (<see cref="LandBeforeTransfer"/> would return a statement): a converted transfer that owes none is built whole as
    /// nodes, and one that owes some keeps its text (kb/Work PB6893).</summary>
    public bool OwesBeforeTransfer => _owedAfter.Any(owed => owed.Fires.Count > 0);

    /// <summary>⛔ The statement emitter places these statements immediately before a statement that transfers control away
    /// (<see cref="IBoundTransfersControl"/>) from inside the statements now being emitted: a statement that triggers an after-statement
    /// debugging section and holds the transfer in one of its imperative phrases (<c>IF D = 1 GO TO P</c>, <c>ADD 1 TO E NOT ON SIZE ERROR
    /// GO TO P</c>) has finished its own action when the nested statement runs (rule 7: the nested statement is another statement), and
    /// the code after the transfer is never reached, so its section runs here, innermost statement first. A path that does not take the
    /// transfer reaches the statement's ordinary after-statement fires, so each path runs each section once.</summary>
    public ImmutableArray<EmitStmt> LandBeforeTransfer() => OwedStatements();

    /// <summary>The statement of each section owed, innermost statement first.</summary>
    public ImmutableArray<EmitStmt> OwedStatements() =>
        [.. _owedAfter.SelectMany(owed => owed.Fires.Select(fire => Fire(fire, owed.Line, owed.Flags)))];

    private static List<DebugFire> Of(IReadOnlyList<DebugFire> fires, DebugWhen when) => fires.Where(f => f.When == when).ToList();

    /// <summary>The place a verb whose rules identify <paramref name="receiver"/> immediately before its store renders that store through: when a debugging
    /// section of the statement now being emitted describes the receiver, the receiver with each subscript assigned into the locals the section reads
    /// (<see cref="DebugIdentification.AtStore"/>, built by the binder), else <paramref name="receiver"/> itself. It emits nothing, so a
    /// verb asks it wherever it renders the store. The statement-start identification those locals hold is the binder's
    /// (<see cref="BoundDebugTriggered.Identify"/>), whose rules are <c>DebugTriggerIdentification</c>'s: a receiver its statement identifies at its store is identified there
    /// again, "unless otherwise specified by the rules for a statement" (§1985:IV.4.3.8).</summary>
    public Place IdentifiedAtStore(Place receiver) =>
        _identified.TryGetValue(receiver, out var identification) ? identification.AtStore : receiver;

    /// <summary>Emits the identification of <paramref name="written"/> again, into the locals a debugging section of the statement now being emitted
    /// reads, where an implicit statement of its own begins — the INITIALIZE of one identifier-1 (§2023:14.9.20.4 GR3: "the same as if a separate
    /// INITIALIZE statement had been written for each identifier-1 in the same order"), whose elementary stores are places of the expansion and never
    /// the written reference <see cref="IdentifiedAtStore"/> keys on. Returns nothing when no section describes it.</summary>
    public ImmutableArray<EmitStmt> IdentifyAgain(Place written)
    {
        if (!_identified.TryGetValue(written, out var identification)) return [];
        return PlaceIdentification.Declare(ctx, EmitFamily.Debugging, identification.Again);   // identifier-1 identified where its implicit statement begins (kb/Work PB5385)
    }

    /// <summary>The flag that records whether the statement now being emitted stored into <paramref name="receiver"/>'s item, when a fire of the item alone
    /// waits on it (<see cref="DebugFire.WhenStored"/>), else null. An arithmetic statement with an ON SIZE ERROR path clears it where the receiver's store was
    /// skipped (<see cref="ArithmeticEmitter"/>), so §1985:XV.3.2.4 GR6's "causes the content … to be changed" is asked of the path the statement took.</summary>
    public StoreFlag? StoreFlagFor(Place receiver) =>
        _stored.Where(kv => ReferenceEquals(kv.Key.Target.Item, receiver.Item)).Select(kv => (StoreFlag?)kv.Value).FirstOrDefault();

    /// <summary>Every flag <see cref="StoreFlagFor"/> can answer for the statement now being emitted: the ones a statement that failed before it stored anywhere clears.</summary>
    public IEnumerable<StoreFlag> StoreFlags => _stored.Values;

    /// <summary>A WRITE or REWRITE emitter calls this immediately after its FROM phrase's implicit move and before the I-O
    /// (general rules 5 a and 6 a).</summary>
    public ImmutableArray<EmitStmt> LandBeforeIo()
    {
        var fires = _beforeIo;
        _beforeIo = [];
        return [.. fires.Select(fire => Fire(fire, _line, PhraseFlags.None))];
    }

    /// <summary>An EVALUATE or SEARCH emitter takes the phrase flags of the statement it emits, once, before it emits anything nested (a nested
    /// statement is another statement, with its own fires), and wraps each phrase's condition in <see cref="PhraseFlags.Mark"/>.</summary>
    public PhraseFlags TakePhraseFlags()
    {
        var flags = _phrases ?? PhraseFlags.None;
        _phrases = null;
        return flags;
    }

    /// <summary>Whether the statement now being emitted holds a fire its verb's emitter has yet to land at <see cref="LandAfterAction"/>:
    /// a verb whose success block exists only for its phrases (the keyed READ) opens it for these too.</summary>
    public bool HasAfterAction => _afterAction.Count > 0;

    /// <summary>A READ, RETURN, RECEIVE, DELETE or START emitter calls this where the verb's own action AND its phrases' imperative statements are
    /// done (general rules 2 and 8 b: "immediately after execution of that statement", and the phrases are inside it, §1985:XIV.3.5.4 GR4; a RETURN's
    /// and RECEIVE's only on the path that delivered data; a READ's on that path, and on the one that delivered none through
    /// <see cref="LandFileNameAfterFailure"/>). While the phrases are emitted the fires are owed (<see cref="OweAfterAction"/>).</summary>
    public ImmutableArray<EmitStmt> LandAfterAction()
    {
        var landed = LandAfterActionKeeping();
        _afterAction = [];
        return landed;
    }

    /// <summary>Held after-action fires are owed while the verb's phrases are emitted, as an enclosing statement's after-statement fires are: a
    /// transfer of control nested in a phrase (<see cref="LandBeforeTransfer"/>) runs them first, so each path runs each section once. The verb's
    /// emitter wraps the phrases the section follows in <c>using (Debug.OweAfterAction())</c> and lands the fires after it.</summary>
    public IDisposable OweAfterAction()
    {
        if (_afterAction.Count == 0) return NoOwed.Instance;
        _owedAfter.Push((_afterAction, _line, PhraseFlags.None));
        return new Owed(_owedAfter);
    }

    private sealed class NoOwed : IDisposable
    {
        public static readonly NoOwed Instance = new();
        public void Dispose() { }
    }

    private sealed class Owed(Stack<(IReadOnlyList<DebugFire> Fires, int Line, PhraseFlags Flags)> stack) : IDisposable
    {
        public void Dispose() => stack.Pop();
    }

    /// <summary>As <see cref="LandAfterAction"/>, but the fires stay held for the READ's other arm (<see cref="LandFileNameAfterFailure"/>), which
    /// lands the file-name section and then <see cref="DiscardAfterAction"/>s the rest.</summary>
    public ImmutableArray<EmitStmt> LandAfterActionKeeping() => [.. _afterAction.Select(fire => Fire(fire, _line, PhraseFlags.None))];

    /// <summary>Whether a held after-action fire is a file-name section (rule 2): the only kind a READ that delivered no record runs.</summary>
    public bool HasFileNameAfterAction => _afterAction.Any(f => f.Target.Kind is DebugTargetKind.FileName);

    /// <summary>The READ arm that delivered no record and ran no AT END or INVALID KEY statement: rule 2 b still runs the file-name section, but
    /// nothing else held for the statement. An INTO receiver's section does not run ("If identifier-1 is specified in a phrase that is not
    /// executed or evaluated, the associated debugging section is not executed", rule 5; no content changed, rule 6 c), and DEBUG-CONTENTS holds
    /// spaces, no record having been read (rules 23 c, 11). The fires stay held for <see cref="DiscardAfterAction"/>.</summary>
    public ImmutableArray<EmitStmt> LandFileNameAfterFailure() =>
        [.. _afterAction.Where(f => f.Target.Kind is DebugTargetKind.FileName).Select(fire => Fire(fire with { Contents = DebugContents.Spaces }, _line, PhraseFlags.None))];

    /// <summary>X3.23-1985 USE FOR DEBUGGING, §1985:XV.3.2.4 GR3 b: a debugging section whose subject is procedure-name-1 runs "Immediately after the execution of an ALTER statement which
    /// references procedure-name-1" - the paragraph subject, not a section that contains it (GR9: a qualifier is no reference). GR17: DEBUG-LINE identifies the ALTER statement, DEBUG-NAME is
    /// procedure-name-1 and DEBUG-CONTENTS "the applicable procedure-name associated with the TO phrase". GR7: once per statement for a name written twice, under the TO phrase last in
    /// effect.</summary>
    public ImmutableArray<EmitStmt> EmitAlterTriggers(BoundAlter al)
    {
        if (!ctx.Element.DebugActive) return [];
        var b = B;
        using var family = b.Family(EmitFamily.Debugging);
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        foreach (var altered in al.Entries.GroupBy(e => e.AlteredPc))
            foreach (var subject in ctx.Element.DebugByPc[altered.Key].Where(s => !s.IsSection))
                body.Add(GuardedRun(b, null, al.SourceLine, b.Constant(Str, subject.SubjectName), b.Constant(Str, altered.Last().NewName), subject.SectionStartPc, subject.SectionEndPc, []));
        return body.ToImmutable();
    }

    /// <summary>The READ's last arm has landed what it owes: the held fires are done.</summary>
    public void DiscardAfterAction() => _afterAction = [];

    /// <summary>A PERFORM emitter takes the loop-phase fires of the statement it emits, once, before it emits anything nested (a nested
    /// statement is another statement, with its own fires).</summary>
    public LoopFires? TakeLoopFires()
    {
        var loop = _loop;
        _loop = null;
        return loop;
    }

    /// <summary>The fires of <paramref name="loop"/> that belong to <paramref name="when"/> at PERFORM level <paramref name="level"/>.</summary>
    public ImmutableArray<EmitStmt> EmitLoopPhase(LoopFires? loop, DebugWhen when, int level) =>
        loop is null ? [] : [.. loop.Fires.Where(fire => fire.When == when && fire.Level == level).Select(fire => Fire(fire, loop.Line, PhraseFlags.None))];

    /// <summary>Whether <paramref name="loop"/> has a fire for <paramref name="when"/> at <paramref name="level"/>.</summary>
    public static bool HasLoopPhase(LoopFires? loop, DebugWhen when, int level) =>
        loop is not null && loop.Fires.Any(f => f.When == when && f.Level == level);

    private static readonly PrimitiveType Str = new(Primitive.String);
    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly PrimitiveType Long = new(Primitive.Int64);

    /// <summary>The program class a fire's call stands in: a debug-active unit is always a program (USE FOR DEBUGGING is X3.23-1985's, and no object-oriented unit has it).</summary>
    private TreeEmission Tree => ctx.Tree ?? throw new InvalidOperationException("a debugging fire stands in a program class: USE FOR DEBUGGING has no object-oriented unit");

    /// <summary><c>if (__DebugReady [&amp;&amp; guard]) __RunDebugRef(line, name, contents, section start, section end, occurrences…);</c>, the one guarded call every trigger is.
    /// The guard comes first, so a program run with the object-time switch off evaluates no operand it would not otherwise read.</summary>
    private EmitStmt GuardedRun(EmitBuilder b, EmitExpr? phraseGuard, int line, EmitExpr name, EmitExpr contents, int start, int end, ImmutableArray<EmitExpr> occurrences)
    {
        var self = Tree.Self;
        EmitExpr ready = b.Call(new MethodRef(self, "get___DebugReady", [], new PrimitiveType(Primitive.Boolean), false, 0, MethodRole.Getter, [], false), b.Load(b.ThisAt(self)));
        var runRef = new MethodRef(self, "__RunDebugRef", [Int, Str, Str, Int, Int, new ArrayType(Long)], new PrimitiveType(Primitive.Void), false, 0, MethodRole.Ordinary, [], true);
        EmitExpr call = b.Call(runRef, b.Load(b.ThisAt(self)), b.Constant(Int, line), name, contents, b.Constant(Int, start), b.Constant(Int, end), b.ArrayInit(Long, occurrences));
        return b.If(phraseGuard is null ? ready : b.Logical(LogicalOp.AndAlso, ready, phraseGuard), b.Block(b.Do(call)));
    }

    /// <summary>The guarded call of <paramref name="fire"/> (<see cref="GuardedRun"/>): the register is space-filled and set (<c>DebugItem.PopulateReference</c>) and the debugging
    /// section runs over its pc range.</summary>
    private EmitStmt Fire(DebugFire fire, int line, PhraseFlags flags)
    {
        var b = B;
        using var family = b.Family(EmitFamily.Debugging);
        var occurrences = fire.Referenced is null ? [] : OccurrenceNumbers(b, fire.Referenced);
        return GuardedRun(b, flags.Guard(b, fire), line, b.Constant(Str, fire.Target.Name), Contents(b, fire), fire.Target.SectionStartPc, fire.Target.SectionEndPc, occurrences);
    }

    /// <summary>DEBUG-CONTENTS of <paramref name="fire"/>: a counter register's storage image (rule 24 c: the register has no place), spaces (rule 23 d: the register is space-filled and nothing
    /// is moved into it), the file's WHOLE record area for a READ (rule 23 c: "the entire record read", never cut to its widest record's OCCURS DEPENDING extent), the CD's record-area image for
    /// a cd-name (rule 23 e), or the referenced item's storage image.</summary>
    private EmitExpr Contents(EmitBuilder b, DebugFire fire) => fire.Contents switch
    {
        DebugContents.Register => StorageImage.OfCounterRegister(new BoundComputedOperand(fire.Target.Register!), num),
        DebugContents.Spaces => b.Constant(Str, ""),
        DebugContents.FileRecord => places.RecordArea(fire.Target.File!) is { } area ? RecordAreaImage.Expr(Tree, area, use: AreaUse.Whole) : b.Constant(Str, ""),
        _ when fire.Target.Kind is DebugTargetKind.CdName => RecordAreaImage.Expr(Tree, fire.Referenced!),
        _ => DataItemImage(fire.Referenced!),
    };

    /// <summary>⛔ DEBUG-CONTENTS of a data-name target: "the content of the data item referenced by identifier-1" (X3.23-1985 USE FOR
    /// DEBUGGING general rule 24 c) — the WHOLE item, never the window a reference-modified statement used (syntax rule 12 bars
    /// reference modification of identifier-1, and the item is what the rule moves), and moved "exactly as if it was an alphanumeric to
    /// alphanumeric elementary move with no conversion of data from one form of internal representation to another" (general rule 11):
    /// its storage image, the one channel (<see cref="StorageImage.Of"/>) a binary, packed or float item's bytes travel in.
    /// <para>A WHOLE table (a <see cref="TableAllPlace"/>: SEARCH's identifier-1, a table SORT's data-name-2 and keys)
    /// is every current occurrence of the item, so its content is their storage images
    /// in storage order (<c>CobolTable.AllImage</c>, each level's range read as the walk enters it).</para></summary>
    private EmitExpr DataItemImage(Place referenced)
    {
        if (referenced is TableAllPlace whole) return WholeTableImage(whole);
        var item = WholeItem(referenced);
        return GroupMove.FieldImage(Tree, item, "the DEBUG-CONTENTS of");
    }

    /// <summary>The storage images of every current occurrence of a whole table, in storage order: <c>CobolTable.AllImage</c> of each level's range, read as the walk enters
    /// it (a lambda over the index vector, so a nested dynamic-capacity table's capacity reads the outer occurrence's), and of the element's image over the vector.</summary>
    private EmitExpr WholeTableImage(TableAllPlace whole)
    {
        var places = Tree.Places;
        var counts = whole.Counts.Select(c => (EmitExpr)places.OverIndices(whole, WholeTableLong, () => places.LongOf(places.OccurrenceCount(c)))).ToImmutableArray();
        var range = new GenericInstance(RuntimeRefs.Types.Func_2, [new ArrayType(WholeTableLong), WholeTableLong]);
        return Tree.Builder.Call(RuntimeRefs.CobolTable.AllImage, null, Tree.Builder.ArrayInit(range, counts),
            places.OverIndices(whole, new PrimitiveType(Primitive.String), () => places.StorageImage(whole.Element.Undecorated, transfer: false, "the DEBUG-CONTENTS of")));
    }

    private static readonly PrimitiveType WholeTableLong = new(Primitive.Int64);

    /// <summary>The whole item <paramref name="place"/> references, without the window a statement used (a reference modifier, a slice) but WITH the
    /// current-extent wrapper of a variable-length group: its content is the occurrences the OCCURS DEPENDING ON item says it has, "only that part of the
    /// table area that is specified by the value of the data item referenced by data-name-1 at the start of the operation" (§1985:VI.5.8.4 GR3), and DEBUG-CONTENTS is
    /// moved as an alphanumeric item with the rest space-filled (§1985:XV.3.2.4 GR11, GR24 c).</summary>
    internal static Place WholeItem(Place place) => place switch
    {
        OdoGroupPlace odo => odo with { Inner = WholeItem(odo.Inner) },
        PlaceDecorator d => WholeItem(d.Inner),
        _ => place,
    };

    /// <summary>The occurrence number each subscripted level of the reference computes, outermost first (general rule 14: "the occurrence
    /// number of each level is entered in DEBUG-SUB-1, DEBUG-SUB-2, DEBUG-SUB-3"), as C# <c>long</c> expressions read when the section runs.
    /// A whole table names no occurrence of the levels it ranges over (its trailing levels, enumerated by its own index vector), so those
    /// stay spaces (rule 11).</summary>
    private ImmutableArray<EmitExpr> OccurrenceNumbers(EmitBuilder b, Place place)
    {
        var path = place.Undecorated switch
        {
            MemberPlace m => m.Path,
            DynTablePlace d => d.Path,
            RedefViewPlace r => r.Backing,
            _ => null,
        };
        var numbers = ImmutableArray.CreateBuilder<EmitExpr>();
        if (path is null) return [];
        foreach (var segment in path.Segments)
        {
            Position? index = segment switch
            {
                FixedTableSegment f => f.OneBasedIndex,
                DynTableSegment d => d.OneBasedIndex,
                _ => null,
            };
            if (index is null) continue;
            if (place is TableAllPlace whole && index is PositionLocalElement e && e.Vector == whole.Indices) break;
            if (numbers.Count >= WiseOwl.Cobol.Runtime.DebugItem.MaxSubscriptLevels) break;
            numbers.Add(Tree.Places.PositionAsLong(index));
        }
        return numbers.ToImmutable();
    }
}
