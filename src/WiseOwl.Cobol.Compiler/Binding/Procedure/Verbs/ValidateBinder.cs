// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.ReportSection;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>
/// ⛔ THE VALIDATE STATEMENT (§2023:14.9.50; ISO/IEC 1989:2002 §14.8.46; docs/rearchitecture/DESIGN-validate-facility.md). Each identifier-1 is resolved,
/// screened against the statement's syntax rules (§2023:14.9.50.3 SR1, SR2, SR4, SR5; SR3 in <see cref="BindStatuses"/>; SR6 is the
/// exception-checking PERFORM's, <c>EcBinder.ExceptionPerform</c>) and expanded at bind time into a <see cref="BoundValidate"/> over "the elements of the
/// operand" (GR2), as INITIALIZE expands into its stores. A statement naming several identifiers is one node per identifier-1 in a
/// <see cref="BoundImplicitSeries"/> (GR3), so a RESUME NEXT STATEMENT from a declarative lands at the next implicit VALIDATE.
/// <para>Stage one (GR6 a): each elementary item is checked for compatibility with its PICTURE, SIGN and USAGE through
/// the class condition the standard's own class tests define (§2023:8.8.4.4.4 GR3 n), b), e)), bound here as a <see cref="BoundClassCondition"/> so the
/// emitter renders the one condition renderer's answer. A table below identifier-1 is a loop over its occurrences (GR7 b); a part of the operand whose storage a cursor cannot reach is refused by
/// name (COBOL7363): a validation covering part of the operand would call a record valid that the standard calls invalid.</para>
/// <para>Stage two (GR6 b): an element whose entry wrote a DESTINATION clause (§2002:13.16.17) moves its content, or the default value
/// stage one established for it (§2002:13.16.16), to each identifier-1 of the clause. The clauses' operands are written in the data division and
/// resolved here, in the procedure phase: <see cref="ValidationClauseScreen.ScreenClauses"/> asks every entry's syntax rules once, before any statement binds, and each
/// VALIDATE statement then binds the moves its operand's elements make.</para>
/// <para>Stage five (GR6 e): every entry whose VALIDATE-STATUS clause names an element of the operand (§2002:13.16.60), in data-division order, with
/// the elements it names marked in the walk (<see cref="ValidateStatusMark"/>) so the emitter keeps an indicator per occurrence of each.</para>
/// </summary>
internal sealed class ValidateBinder(BinderContext ctx, StatementBindContext host, ValidationClauseScope scope, ValidationClauseScreen screen)
{
    /// <summary>The counters <paramref name="child"/>'s VARYING clause declares, bound for one statement's loop over its occurrences
    /// (§2023:13.18.64.4 GR3): each expression with the established counters of the entries above it and the clause's own in scope. Null when one
    /// is refused (reported): its binding failed, it names a counter this statement does not establish, or the clause is a container's whose
    /// expression this stage does not carry into a contained program.</summary>
    private List<ValidateCounter>? BindCounters(DataItem child, Operand operand)
    {
        var counters = scope.CountersOf(child);
        var bound = new List<ValidateCounter>(counters.Count);
        if (counters.Count == 0) return bound;
        bool container = ctx.Data.State.Clauses.ValidationClausesOf(child) is null;
        string phrase = $"the VARYING clause of '{child.DisplayName}'";
        foreach (var counter in counters)
        {
            var (_, fromCtx, byCtx) = ctx.Data.ClauseSyntax.VaryingCounters[counter];
            if (fromCtx is null && byCtx is null)
            {
                bound.Add(new ValidateCounter(counter.Local, counter.Name, null, null));
                continue;
            }
            BoundExpr? from = null, by = null;
            foreach (var (e, declared, isFrom) in new[] { (fromCtx, counter.From, true), (byCtx, counter.By, false) })
            {
                if (e is null) continue;
                if (declared is null) return null;   // its binding was refused where the entry is declared (reported there)
                BoundExpr x = declared;
                if (declared is BoundUdfEvaluatedExpr)
                {
                    // A function the expression activates is carried by each statement's own evaluation: bound again here, in the scope of the
                    // element that declares the entry. A contained program validating its container's GLOBAL record is not in that scope, and
                    // evaluates the expression as the container's screen bound it, with the activations it carries (ValidationClauseBindings).
                    if (!container)
                    {
                        if (scope.BindCounterExpr(e, child, [.. scope.CountersInScope(child.Parent!), .. counter.Group]) is not { } again) return null;
                        x = again;
                    }
                    operand.State.Activates = true;
                }
                // A reference to an element of the operand reads its default where stage one established one (§2023:13.18.17.4 GR1).
                if (ValidateDefaultReads.SubstituteValue(x, p => ReadOf(p, operand), out var unreached) is not { } read)
                {
                    UnbuiltDefault(operand, phrase, unreached);
                    return null;
                }
                if (isFrom) from = read; else by = read;
            }
            bound.Add(new ValidateCounter(counter.Local, counter.Name, from, by));
        }
        return bound;
    }

    /// <summary>The file whose record <paramref name="item"/> lies in, when the file's RECORD clause has the VARYING phrase with a DEPENDING phrase
    /// (§2023:14.9.50.4 GR8: identifier-1 that "references, in whole or in part, a record in the file section whose FD entry contains a RECORD clause
    /// with the VARYING phrase" is processed as though filled on the right by spaces). The record's length is then the DEPENDING item's content
    /// (§2023:13.18.43.4 GR13a). Without the DEPENDING phrase the record's length is its own description's, and the READ that delivers a shorter
    /// record already fills the record area with spaces (<c>RecordArea.Fit</c>), so nothing is left to fill; null then, and for a record of no file.</summary>
    private static FileModel? VaryingRecordFile(DataItem item)
    {
        var record = item.Root;
        return record.RecordOfFile is { Varying.DependingOperand: not null, VaryingDependingItem: not null } file ? file : null;
    }

    /// <summary>The operands of <paramref name="clauses"/> for one VALIDATE statement. For this element's own entry they are resolved here, once
    /// per statement (<see cref="OperandState.Operands"/>), in the scope of the source element that declares the entry. Each DESTINATION receiver
    /// is identified at its store (<c>ReceivingOperandBinder.ResolveReceivingAtStore</c>; §2023:14.9.25.4 GR1, the rules of the MOVE statement the clause
    /// makes, §2023:13.18.18.4 GR1), so a subscript lowered to a temporary reads the VARYING counter of the occurrence being distributed and every
    /// store stage two made before it. Each identification is kept with its operand and placed where the statement identifies it, its references to
    /// elements of the operand reading their defaults (§2023:13.18.17.4 GR1): a DESTINATION receiver's at its store
    /// (<see cref="ReceiversOf"/>), the DEFAULT identifier's in the steps that fill its default (<see cref="ClauseOperands.DefaultIdentification"/>),
    /// which run at each occurrence where it names a counter, and a VALIDATE-STATUS identifier's ahead of its move (<see cref="BindStatuses"/>). For a container's entry they are the
    /// operands the container bound in its own scope (<see cref="ValidationClauseBindings"/>): the clause's words
    /// name what the container sees, a local item of the container or one this program re-declares, and are never resolved here. Null when
    /// the operands are refused (reported here) or were reported by their resolution.</summary>
    private ClauseOperands? OperandsOf(ValidationClauses clauses, ValidationClauseBindings? container, Operand operand)
    {
        var item = clauses.Item;
        string name = item.DisplayName;
        if (container is not null)
        {
            if (operand.State.Operands.TryGetValue(item, out var carried)) return carried;
            if (!container.TryBound(item, out var bound))
            {
                // The container's screen refused the clause, under the failed compile; nothing else leaves a GLOBAL entry's clause unbound.
                if (!ctx.Edition.HasErrors)
                    throw new InvalidOperationException($"the clauses of the GLOBAL entry '{name}' were not bound by the program that declares it");
                return null;
            }
            // What the operands' resolution staged is this statement's, as it is a statement's of the container (ResolveOperands).
            ctx.Data.Procedure.PendingPreOps.AddRange(bound.Staged);
            operand.State.Operands[item] = bound;
            return bound;
        }
        if (operand.State.Operands.TryGetValue(item, out var resolved)) return resolved;
        resolved = screen.ResolveOperands(clauses);
        operand.State.Operands[item] = resolved;
        return resolved;
    }

    /// <summary>Bind <c>VALIDATE { identifier-1 } …</c> (§2023:14.9.50.2).</summary>
    public BoundStatement Bind(Core.ValidateFacilityStatementContext v)
    {
        var members = new List<BoundStatement>();
        foreach (var dref in v.dataReference())
            if (host.Statements.ImplicitStatement(() => BindOperand(dref)) is { } node) members.Add(node);
        return BoundImplicitSeries.Of(members);
    }

    /// <summary>One identifier-1: screened, then expanded into its elements. Null when the operand was refused (the diagnostic is reported).</summary>
    private BoundValidate? BindOperand(Core.DataReferenceContext dref)
    {
        using var atOperand = ctx.Edition.At(dref);
        if (ScreenValidateOperand(dref) is not { } place) return null;
        string written = WrittenSource.Of(dref);
        if (PlaceCursor.Over(place) is not { } cursor)
        {
            Unbuilt(written, "its storage form is one this stage cannot reach");
            return null;
        }
        ctx.Data.State.ValidationBindings.RecordValidated(place.Item);   // §2023:13.18.62.3 SR4 (ValidationClauseScreen.ScreenStatusOperands)
        var operand = new Operand(place, written, new OperandState());
        if (HoldCounts(operand) is not { } counts) return null;
        using var holding = ctx.Refs.Places.HoldingCounts(operand.State.HeldCounts);
        var key = OccurrenceKey(place);
        if (PinnedTables(place, key, operand) is not { } pinned) return null;
        if (BindStatuses(operand, key) is not { } statuses) return null;
        var steps = new List<ValidateStep>();
        if (pinned.Count > 0) _establishes.Push([]);
        bool expanded = Expand(cursor, steps, operand, key, []);
        var pinnedEstablishes = pinned.Count > 0 ? _establishes.Pop() : [];
        if (!expanded) return null;
        // Innermost first, so each pinned table holds the steps below it; the defaults that read a pinned counter are established in the innermost.
        for (int i = pinned.Count - 1; i >= 0; i--)
        {
            var (occurrence, counters) = pinned[i];
            steps = [new ValidatePinned(NextLoopVar(), occurrence, counters, i == pinned.Count - 1 ? pinnedEstablishes : [], steps)];
        }
        return new BoundValidate(place, steps, operand.State.Fills, operand.State.Activates, VaryingRecordFile(place.Item), statuses, counts);
    }

    /// <summary>The statement's hold of the number of occurrences of the occurs-depending table identifier-1 holds (§2023:14.9.50.4 GR7c), with the
    /// steps that fill it from the DEPENDING item as the statement begins (<see cref="BoundValidate.Counts"/>): a temporary of the DEPENDING item's
    /// description, recorded by the table's clause (<see cref="OperandState.HeldCounts"/>) for every place of the statement to read
    /// (<c>PlaceBuilder.HoldingCounts</c>). An occurs-depending table is the trailing storage of its record and contains no other (§2023:13.18.38.3 SR1
    /// b, SR22), so identifier-1 holds at most one and stage one meets it at most once. Empty when identifier-1 holds none; null, reported, when the
    /// hold cannot be made.</summary>
    private List<BoundStatement>? HoldCounts(Operand operand)
    {
        if (RecordTree.OdoTableBeneath(operand.Place.Item) is not { OccursSpec: { Depending: { } depending } spec } table
            || ctx.Refs.Places.ResolveDepending(spec) is not { } read)
            return [];
        var temp = ctx.Data.Temps.Create(depending, "__VALCNT-", "__valcnt", table.DisplayName);
        if (ctx.Refs.Places.ResolveItem(temp) is not { } held)
        {
            Unbuilt(operand.Written, $"the number of occurrences of the table '{table.DisplayName}' has a storage form this stage cannot hold");
            return null;
        }
        operand.State.HeldCounts[spec] = held;
        return [CountMove(read, held)];
    }

    /// <summary>The move that fills a count's hold <paramref name="held"/> from <paramref name="from"/>, the DEPENDING item or the value a reference
    /// to it reads.</summary>
    private BoundMove CountMove(Place from, Place held) =>
        host.Move.BindMoveOf(new BoundFieldOperand(from), [held], ImplicitMovePhrase.ValidateOccurrenceCount with { ValidityAskedByStatement = true });

    /// <summary>Stage one's evaluation of the DEPENDING item of <paramref name="table"/> where it meets the table (§2023:14.9.50.4 GR7 c;
    /// <see cref="ValidateLoop.Hold"/>): the DEPENDING item read as a condition reads it, so one that is an element of the operand gives its default
    /// where stage one established one (§2023:13.18.17.4 GR1: "any subsequent reference to that data item"). Empty for a table whose count the
    /// statement does not hold; null when the read is refused (reported).</summary>
    private IReadOnlyList<BoundStatement>? CountHold(DataItem table, Operand operand)
    {
        if (table.OccursSpec is not { } spec || !operand.State.HeldCounts.TryGetValue(spec, out var held)) return [];
        if (spec.Depending is not { } depending || ctx.Refs.Places.ResolveOccurrence(depending, spec.DependingOccurrence) is not { } read) return [];
        var reference = ReadOf(read, operand);
        if (reference.Refused) return null;
        return reference.Read is { } selected ? [.. reference.Select!, CountMove(selected, held)] : [CountMove(read, held)];
    }

    /// <summary>A temporary of <paramref name="item"/>'s description for this statement. A temporary of a group holding the occurs-depending table
    /// whose count the statement holds holds a copy of that table, whose count is the same hold (<see cref="OperandState.HeldCounts"/>), so the
    /// temporary is read and written at the length the item is.</summary>
    private DataItem TempOf(DataItem item, string cobolPrefix, string csPrefix, Operand operand)
    {
        var temp = ctx.Data.Temps.Create(item, cobolPrefix, csPrefix, item.DisplayName);
        ShareHeldCount(item, temp, operand);
        return temp;
    }

    /// <summary>Give <paramref name="copy"/>, a temporary of <paramref name="item"/>'s description, the statement's hold of the count of the
    /// occurs-depending table <paramref name="item"/> holds, for the table's copy (<see cref="OperandState.HeldCounts"/>).</summary>
    private static void ShareHeldCount(DataItem item, DataItem copy, Operand operand)
    {
        if (RecordTree.OdoTableBeneath(item) is { OccursSpec: { } spec } && operand.State.HeldCounts.TryGetValue(spec, out var held)
            && RecordTree.OdoTableBeneath(copy) is { OccursSpec: { } copied })
            operand.State.HeldCounts[copied] = held;
    }

    /// <summary>Stage five of the statement (§2002:14.8.46.3 GR6e): every entry whose VALIDATE-STATUS clause has a FOR phrase that references an element of
    /// the operand, in data-division order (<see cref="ValidationClauseScreen.StatusEntries"/>), each clause with the identifier-2 that name elements of the operand and the move
    /// into the subject at each of its occurrences, and the elements they name recorded for the expansion to mark (<see cref="OperandState.Targets"/>).
    /// §2023:14.9.50.3 SR3 is asked here: an entry that is identifier-1's or subordinate to it shall not contain such a clause. Null when refused
    /// (reported).</summary>
    private List<ValidateStatusEntry>? BindStatuses(Operand operand, IReadOnlyList<Position>? key)
    {
        var o = operand.Place.Item;
        var entries = new List<ValidateStatusEntry>();
        foreach (var (clauses, container, facts) in screen.StatusEntries())
        {
            if (!facts.Any(f => f.For.Any(t => ValidateChecks.IsWithin(t.Item, o)))) continue;   // no FOR phrase references an element of the operand
            var item = clauses.Item;
            if (ValidateChecks.IsWithin(item, o))
            {
                ctx.Edition.Error(DiagnosticArms.ValidateOperandDescription.ValidateEntryContainsValidateStatusClause, operand.Written,
                    item.DisplayName, ReferenceEquals(item, o) ? "is identifier-1's" : "is subordinate to identifier-1");
                return null;
            }
            if (OperandsOf(clauses, container, operand) is not { } operands) return null;   // reported
            // GR8: each occurrence of the subject; SR3 forbids a DEPENDING phrase there, so every table it lies in has a fixed number of occurrences.
            var dims = item.SubscriptLevels().Select(level => new ValidateStatusDimension(NextLoopVar(), RecordLayout.DeclaredOccurrences(level))).ToList();
            IReadOnlyList<Position> at = [.. dims.Select(d => (Position)new PositionLocal(d.Var))];
            if (ctx.Refs.Places.PlaceForItem(item, at) is not { } subject)
            {
                Unbuilt(operand.Written, $"the storage of '{item.DisplayName}', whose VALIDATE-STATUS clause names an element of the operand, is one this stage cannot reach");
                return null;
            }
            var bound = new List<ValidateStatusClause>(facts.Count);
            for (int i = 0; i < facts.Count; i++)
            {
                var reads = new List<ValidateStatusRead>();
                foreach (var named in facts[i].For)
                {
                    if (!ValidateChecks.IsWithin(named.Item, o)) continue;   // not an element of this operand: the clause does not read it (GR6)
                    if (TargetOf(named.Item, operand, key) is not { } target) return null;
                    IReadOnlyList<Position> occurrence = named.Literals is { } literals ? [.. literals.Select(n => (Position)new PositionConstant(n))]
                        : named.Item.SubscriptArity > 0 ? at : [];
                    reads.Add(new ValidateStatusRead(target, occurrence));
                }
                // GR4 moves "the current content" of identifier-1, so only what identifies it reads a default.
                var (written, identification) = operands.StatusSenders[i];
                if (ValidateDefaultReads.SubstituteIdentified(written, identification, readsItem: written is not BoundFieldOperand, p => ReadOf(p, operand),
                        out var unreached) is not { } sender)
                {
                    UnbuiltDefault(operand, $"the VALIDATE-STATUS clause of '{item.DisplayName}'", unreached);
                    return null;
                }
                var move = host.Move.BindMoveOf(sender.Value, [subject], ImplicitMovePhrase.ValidateStatus with { ValidityAskedByStatement = true });
                bound.Add(new ValidateStatusClause(facts[i].Error, facts[i].On, reads, sender.Steps, move));
            }
            entries.Add(new ValidateStatusEntry(dims, bound, host.Init.BindImplicitDefault(subject)));
        }
        return entries;
    }

    /// <summary>The indicator of the element <paramref name="item"/> for this statement, made when first asked, so every clause naming it reads one.
    /// Null when identifier-1's storage form does not say which occurrence it is (reported).</summary>
    private ValidateStatusTarget? TargetOf(DataItem item, Operand operand, IReadOnlyList<Position>? key)
    {
        if (operand.State.Targets.TryGetValue(item, out var target)) return target;
        int pinned = operand.Place.Item.SubscriptArity;
        if (key is null && pinned > 0 || screen.SubjectPlace(item) is not { } first)
        {
            Unbuilt(operand.Written, $"a VALIDATE-STATUS clause names '{item.DisplayName}', and identifier-1's storage form does not say which occurrence it is");
            return null;
        }
        target = new ValidateStatusTarget(first, [.. (key ?? []).Take(pinned)]);
        operand.State.Targets[item] = target;
        return target;
    }

    /// <summary>The tables identifier-1 lies in, or is an occurrence of, whose entry wrote a VARYING clause, outermost first, each with the occurrence
    /// identifier-1's subscript pins (§2023:14.9.50.4 GR7a) and its counters bound for the statement (<see cref="ValidatePinned"/>). Null when one is
    /// refused (reported): its counters' binding failed, or identifier-1's place does not say which occurrence it is.</summary>
    private List<(Position Occurrence, List<ValidateCounter> Counters)>? PinnedTables(Place place, IReadOnlyList<Position>? key, Operand operand)
    {
        var chain = new List<DataItem>();
        for (DataItem? x = place.Item; x is not null; x = x.Parent) if (scope.CountersOf(x).Count > 0) chain.Add(x);
        chain.Reverse();
        var pinned = new List<(Position, List<ValidateCounter>)>(chain.Count);
        foreach (var table in chain)
        {
            if (key is null || table.SubscriptArity < 1 || table.SubscriptArity > key.Count)
            {
                Unbuilt(operand.Written, $"the VARYING clause of '{table.DisplayName}' counts the occurrences of a table identifier-1 lies in, and "
                    + "identifier-1's storage form does not say which occurrence it is");
                return null;
            }
            if (BindCounters(table, operand) is not { } counters) return null;
            pinned.Add((key[table.SubscriptArity - 1], counters));
        }
        return pinned;
    }

    /// <summary>identifier-1 as resolved and as written: what the expansion reports against and what GR9 and GR10 compare storage with; and what
    /// its expansion gathers for the whole statement (<see cref="State"/>).</summary>
    private readonly record struct Operand(Place Place, string Written, OperandState State);

    /// <summary>What one VALIDATE operand's expansion gathers for the statement as a whole: the default values its later stages read, one per
    /// element, made when first asked (<see cref="TryHoldDefault"/>), and whether a condition its stages evaluate activates a function or a method
    /// (<see cref="BoundValidate.Activates"/>, set by <see cref="BindWhen"/>).</summary>
    private sealed class OperandState
    {
        public readonly Dictionary<DataItem, HeldDefault> ByItem = new(ReferenceEqualityComparer.Instance);

        /// <summary>The elements whose default is held per occurrence and whose stage-one fill is placed (<see cref="EstablishAt"/>).</summary>
        public readonly HashSet<DataItem> Established = new(ReferenceEqualityComparer.Instance);

        /// <summary>The fills stage one makes at their elements' places in its walk (<see cref="EstablishInOrder"/>).</summary>
        public readonly Dictionary<DataItem, ValidateDefault> InOrder = new(ReferenceEqualityComparer.Instance);

        /// <summary>The clause operands of each entry of this element the statement reaches, resolved once (<see cref="OperandsOf"/>): a receiver
        /// identified at its store is one written reference, whose identification the statement places at each of its stores. Null where the
        /// resolution was refused.</summary>
        public readonly Dictionary<DataItem, ClauseOperands?> Operands = new(ReferenceEqualityComparer.Instance);

        /// <summary>The statement's hold of each occurs-depending table's number of occurrences, by the OCCURS clause that declares the table or a
        /// temporary's copy of it (<see cref="HoldCounts"/>, <see cref="TempOf"/>).</summary>
        public readonly Dictionary<OccursSpec, Place> HeldCounts = new(ReferenceEqualityComparer.Instance);
        public readonly List<ValidateDefault> Fills = [];
        public bool Activates;

        /// <summary>The elements a VALIDATE-STATUS clause names for stage five (<see cref="BindStatuses"/>), each marked where the expansion reaches it
        /// (<see cref="ExpandMarked"/>).</summary>
        public readonly Dictionary<DataItem, ValidateStatusTarget> Targets = new(ReferenceEqualityComparer.Instance);
    }

    /// <summary>The occurrence numbers identifier-1's own reference already pins (<see cref="PlaceCursor.OccurrencePositions"/>) — the subscripts a
    /// REDEFINES view below it is addressed by (<c>PlaceBuilder.PlaceForItem</c>) — or null when the place has no structural path to read them from
    /// (a view's window) and sits in a table, where no count of them is known.</summary>
    private static IReadOnlyList<Position>? OccurrenceKey(Place place) =>
        PlaceCursor.OccurrencePositions(place) ?? (place.DenotedItem is { SubscriptArity: 0 } ? [] : null);

    /// <summary>The classes "the elements of the operand" are drawn from: every item "except for items of class index, object, or
    /// pointer" (§2023:14.9.50.4 GR2), asked of the one operand-class classifier. A message-tag item is left out as well: stage one
    /// has no check for its content.</summary>
    private const OperandClasses ElementClasses = OperandClasses.NumericElementaryItem | OperandClasses.OtherClassItem;

    private int _loopVar;   // program-unique loop-counter ordinal

    /// <summary>The default values of the loop being expanded, innermost on top, whose DEFAULT identifier names a VARYING counter
    /// (<see cref="ValidateLoop.Establishes"/>, <see cref="TryHoldDefault"/>).</summary>
    private readonly Stack<List<ValidateDefault>> _establishes = new();

    /// <summary>The next per-occurrence loop counter of the unit, by its identity: the backend names it.</summary>
    private MethodLocal NextLoopVar() => new StatementLocal(StatementLocalRole.ValidateOccurrence, _loopVar++);

    /// <summary>The cursor at <paramref name="child"/>, an immediate subordinate of <paramref name="cur"/>'s item, with <paramref name="key"/> the
    /// occurrence numbers of the tables above it (its own dimension included when it is the table). A REDEFINES view that is not its class's canonical
    /// member has no structural cursor (<c>MemberCursor.Child</c> stays null for it: INITIALIZE skips a redefinition, §2023:14.9.20.4 GR5 a 3), so it is
    /// built the way a reference to it is: through <c>PlaceBuilder.PlaceForItem</c> at those occurrence numbers.</summary>
    private PlaceCursor? ChildCursor(PlaceCursor cur, DataItem child, IReadOnlyList<Position>? key)
    {
        if (cur.Child(child) is { } structural) return structural;
        if (child.Class is null || key is null) return null;
        return ctx.Refs.Places.PlaceForItem(child, key) is { } place ? PlaceCursor.Over(place) : null;
    }

    /// <summary>The elements of the operand in definition order (§2023:14.9.50.4 GR2), each with its stage-one test. A REDEFINES entry is an element
    /// like any other: §2002:13.16.42.3 GR3 "each definition is used by the VALIDATE statement independently of the others, subjecting the same
    /// data locations to more than one set of checks"; the PRESENT WHEN clause selects among them (§2023:13.18.41.4 GR5), so an element whose entry
    /// writes one is a <see cref="ValidatePresent"/> holding its own steps and its subordinates'. A table is a loop over its occurrences (GR7 b). False
    /// when part of the operand is one this stage does not build (reported as COBOL7363).</summary>
    private bool Expand(PlaceCursor cur, List<ValidateStep> steps, Operand operand, IReadOnlyList<Position>? key, IReadOnlyList<BoundCondition> classes)
    {
        var item = cur.Item;
        if (!EstablishInOrder(item, steps, operand)) return false;
        var (declared, container) = scope.ClausesOf(item);
        if (declared?.PresentWhen is not { } presentWhen || screen.IsRefused(item)
            || !(item.IsGroup || item.IsElementary && OperandClassScreen.IsIn(cur.ToPlace(), ElementClasses)))
            return ExpandMarked(cur, steps, operand, key, classes);
        // §2023:13.18.41.4 GR5: condition-2 decides, per occurrence, whether the subject and every item subordinate to it are processed at all.
        var activations = new List<BoundStatement>();
        if (BindWhen(presentWhen.condition(), item, container, operand, activations, $"the PRESENT WHEN clause of '{item.DisplayName}'") is not { } present) return false;
        var body = new List<ValidateStep>();
        if (!ExpandMarked(cur, body, operand, key, classes)) return false;
        steps.Add(new ValidatePresent(activations.Count == 0 ? present : new BoundUdfEvaluated(activations, present), body));
        return true;
    }

    /// <summary>The steps of the element at <paramref name="cur"/> and its subordinates (<see cref="ExpandElement"/>), inside the mark of a VALIDATE-STATUS
    /// clause's identifier-2 when one names it (<see cref="ValidateStatusMark"/>): within a present subject's steps, so an occurrence a false PRESENT WHEN
    /// condition leaves out is not processed (§2023:14.9.50.4 GR5).</summary>
    private bool ExpandMarked(PlaceCursor cur, List<ValidateStep> steps, Operand operand, IReadOnlyList<Position>? key, IReadOnlyList<BoundCondition> classes)
    {
        if (!operand.State.Targets.TryGetValue(cur.Item, out var target)) return ExpandElement(cur, steps, operand, key, classes);
        if (key is null && cur.Item.SubscriptArity > 0)
        {
            Unbuilt(operand.Written, $"a VALIDATE-STATUS clause names '{cur.Item.DisplayName}', whose occurrence this stage cannot identify");
            return false;
        }
        var body = new List<ValidateStep>();
        if (!ExpandElement(cur, body, operand, key, classes)) return false;
        steps.Add(new ValidateStatusMark(target, key ?? [], body));
        return true;
    }

    /// <summary>The steps of the element at <paramref name="cur"/> and its subordinates, whatever its PRESENT WHEN clause (<see cref="Expand"/>).</summary>
    private bool ExpandElement(PlaceCursor cur, List<ValidateStep> steps, Operand operand, IReadOnlyList<Position>? key, IReadOnlyList<BoundCondition> classes)
    {
        var item = cur.Item;
        string written = operand.Written;
        if (item.IsElementary)
        {
            var place = cur.ToPlace();
            if (!OperandClassScreen.IsIn(place, ElementClasses)) return true;
            if (!BindElement(place, ValidateChecks.FormatTest(place, item), operand, classes, out var element)) return false;
            if (element is not null) steps.Add(element);
            return true;
        }
        if (!item.IsGroup) return true;
        // A group is an element of its own when its entry wrote a DESTINATION clause (stage two) or content-validation entries follow it (stage three):
        // a ValidateGroup holding its subordinates' steps, so each stage orders it against them as its rule says (§2002:14.8.46.3 GR6c: a subordinate
        // before its group). Its CLASS clause checks each subordinate elementary item (§2002:13.16.11.3 GR4), so it travels down with the walk, never
        // tested on the group itself. A group with no stage of its own adds its subordinates' steps where it stands.
        if (!BindElement(ctx.Refs.Places.AsOperand(cur.ToPlace()), format: null, operand, classes: [], out var group)) return false;
        List<ValidateStep> members = group is null ? steps : [];
        if (!ExpandMembers(cur, members, operand, key, ClassTestOf(item) is { } own ? [.. classes, own] : classes)) return false;
        if (group is not null) steps.Add(new ValidateGroup(group, members));
        return true;
    }

    /// <summary>The steps of the immediate subordinates of <paramref name="cur"/>'s group, in definition order, each with the CLASS tests of the
    /// groups above it (<paramref name="below"/>); a table's in the loop over its occurrences (GR7 b). False as <see cref="Expand"/> is.</summary>
    private bool ExpandMembers(PlaceCursor cur, List<ValidateStep> steps, Operand operand, IReadOnlyList<Position>? key, IReadOnlyList<BoundCondition> below)
    {
        var item = cur.Item;
        string written = operand.Written;
        foreach (var child in item.Children)
        {
            if (!(child.IsGroup || child.IsElementary) || child.Renames is not null) continue;   // no storage of its own (a 66-level entry)
            string name = child.DisplayName;
            if (!child.IsTable)
            {
                if (ChildCursor(cur, child, key) is not { } childCursor)
                {
                    Unbuilt(written, $"the storage of '{name}' is one this stage cannot reach");
                    return false;
                }
                if (!Expand(childCursor, steps, operand, key, below)) return false;
                continue;
            }
            // GR7 b: each occurrence is processed independently - one loop over the table's current occurrences (GR7 c: the DEPENDING item's value).
            var v = NextLoopVar();
            Position occurrence = new PositionLocal(v);
            IReadOnlyList<Position>? inner = key is null ? null : [.. key, occurrence];
            var tableCursor = cur.Child(child);
            PlaceCursor? element = tableCursor is null ? ChildCursor(cur, child, inner)
                : child.IsDynamicTable ? tableCursor.DynamicElement(occurrence)
                : tableCursor.Indexed(occurrence);
            if (element is null || OccurrenceCounts.Current(child, tableCursor?.StoragePath, ctx.Refs.Places) is not { } count)
            {
                Unbuilt(written, $"the occurrences of the table '{name}' cannot be reached or counted here");
                return false;
            }
            if (CountHold(child, operand) is not { } hold) return false;
            // GR7b: the counters of the table's VARYING clause, "initially set and implicitly incremented for each occurrence".
            if (BindCounters(child, operand) is not { } counters) return false;
            var body = new List<ValidateStep>();
            _establishes.Push([]);
            bool expanded = Expand(element, body, operand, inner, below);
            var establishes = _establishes.Pop();
            if (!expanded) return false;
            // ⛔ A loop whose elements take part in no stage still EVALUATES its counters' expressions: data-name-1 is established "for each repetition of the
            // associated data item during each stage" (§2023:13.18.64.4 GR3) — the table's occurrences are processed even when every content suits them —
            // so a written FROM or BY can activate a function (§2023:8.4.3.2.4 GR1) or produce a noninteger value, EC-VALIDATE-VARYING (GR6). The emitter
            // decides whether that evaluation is observable (its checking enabled, a function activated); the loop is kept for it to decide.
            if (body.Count > 0 || hold.Count > 0 || establishes.Count > 0 || counters.Any(c => c.From is not null || c.By is not null))
                steps.Add(new ValidateLoop(v, count, body, counters, establishes, hold));
        }
        return true;
    }

    /// <summary>Bind the element at <paramref name="place"/> with its stage-one test <paramref name="format"/> (null when every content suits it), its
    /// stage two when its entry wrote a DESTINATION clause (§2002:14.8.46.3 GR6b), and its stage three when its entry wrote a CLASS clause, a group
    /// above it within the operand wrote one (<paramref name="classes"/>, §2002:13.16.11.3 GR4), or content-validation entries follow its entry
    /// (GR6c). An element with no stage is left out (<paramref name="element"/> null). False when the element is one this stage does not build or breaks
    /// GR9 or GR10 (reported).</summary>
    private bool BindElement(Place place, BoundCondition? format, Operand operand, IReadOnlyList<BoundCondition> classes, out ValidateElement? element)
    {
        element = null;
        var item = place.Item;
        var (declared, container) = scope.ClausesOf(item);
        if (declared is not null && screen.IsRefused(item)) declared = null;   // a clause screen.ScreenClauses refused, under the failed compile
        if (ContentChecksOf(place, declared, container, classes, operand) is not { } content) return false;
        BoundCondition? relation = null;
        if (declared is { Invalid.Count: > 0 } && !TryRelationOf(item, declared, container, operand, out relation)) return false;
        bool distributes = declared is { Destination: not null };
        // A default that depends on the occurrence (its DEFAULT identifier is or names a VARYING counter) is assigned by stage one at each
        // occurrence (§2023:13.18.17.4 GR1), where the counters hold that occurrence's values (§2023:13.18.64.4 GR3, GR4), and held there for
        // every later reference, whichever stage or occurrence makes it: here, at the element's own occurrence in the walk.
        ClauseOperands? operands = null;
        HeldDefault? hold = null;
        if (declared?.Default is { } identified && !ValidationClauseScreen.IsNone(identified) && identified.sendingOperand()?.sendingIdentifier() is not null)
        {
            if ((operands = OperandsOf(declared, container, operand)) is null) return container is null;
            if (operands.DefaultSender is { } sender && !DefaultClearsOperand(item, sender, operand)) return false;
        }
        if (declared?.Default is { } occurrenceDefault && !ValidationClauseScreen.IsNone(occurrenceDefault) && DefaultReadsCounter(item))
        {
            if ((operands ??= OperandsOf(declared, container, operand)) is null) return container is null;
            if (!TryHoldDefault(item, operands, operand, out hold) || !EstablishAt(item, hold, place, operands, operand)) return false;
        }
        if (!distributes && content.IsEmpty && relation is null)
        {
            if (format is not null) element = new ValidateElement(place, format);
            return true;
        }
        string name = item.DisplayName;
        bool none = declared?.Default is { } defaultClause && ValidationClauseScreen.IsNone(defaultClause);
        // §2002:13.16.16.3 GR1: "any subsequent reference to that data item during the execution of the current VALIDATE statement uses the default
        // value rather than the actual content of the item". Stage three reads it where it can differ from the content the check would read: a
        // DEFAULT clause's own value (an elementary item invalid on format takes no content check, GR5), or a national group's INITIALIZE default
        // (GR1 c, GR3: its numeric items initialize to zero). An alphanumeric item or group that contains all spaces initializes to spaces.
        bool contentReadsDefault = !content.IsEmpty
            && (declared?.Default is not null && !none || item.IsGroup && item.GroupUsage is GroupUsage.National);
        bool holdsDefault = distributes && !none || contentReadsDefault;
        // A refused operand fails the compile here; one its resolution reported fails it already, and a contained program's refusal is reported.
        if (operands is null && declared is { Default: not null } or { Destination: not null } && (operands = OperandsOf(declared, container, operand)) is null)
            return container is null;
        foreach (var (receiver, written) in operands?.Receivers ?? [])
        {
            // GR9: stage two never changes the operand it distributes. "The data item referenced by identifier-1", as subscripted, against the
            // data item the clause specifies, as subscripted: refused only where the overlap is certain at compile time (two occurrences of
            // one table are disjoint).
            if (StorageExtent.CertainlyOverlap(receiver, operand.Place))
            {
                ctx.Edition.Error(DiagnosticArms.ValidateOperandOverlap.DestinationClauseNamesContainsOverlapsData, operand.Written, name,
                    written);
                return false;
            }
        }

        // Stage one's default value (§2002:13.16.16.3 GR2, GR3), held in a temporary of the item's description: "The data item itself remains
        // unchanged", and the receivers take it by the MOVE rules as they would take the item. DEFAULT NONE moves nothing (GR4).
        Place? held = null;
        if (holdsDefault)
        {
            if (hold is null && !TryHoldDefault(item, operands, operand, out hold)) return false;
            if ((held = HeldAt(hold, place, operand)) is null) return false;
        }

        // Stage three's test (§2002:14.8.46.3 GR6c), over the default value where GR1's circumstance holds and stage three reads it.
        BoundCondition? contentValid = content.On(place);
        if (contentReadsDefault && held is not null && contentValid is not null && DefaultApplies(place, item, format, none: false, operand) is { } established)
            contentValid = new BoundLogical(LogicalOperator.Or,
                [new BoundLogical(LogicalOperator.And, [established, content.On(held)!]), new BoundLogical(LogicalOperator.And, [new BoundNot(established), contentValid])]);

        if (!distributes)
        {
            element = new ValidateElement(place, format, ContentValid: contentValid, RelationInvalid: relation);
            return true;
        }
        // GR6: "moved to the data item referenced by each identifier-1 in the order specified, according to the rules for the MOVE statement" - one
        // move per receiver, so each is identified immediately before its store (§2023:14.9.25.4 GR1) and no sending value is frozen ahead of the
        // statement's loops. With DEFAULT NONE the receivers never take a default (GR4), though stage three may read one.
        if (ReceiversOf(name, operands!, operand) is not { } receivers) return false;
        var phrase = ImplicitMovePhrase.ValidateDestination with { ValidityAskedByStatement = true };
        var fromActual = receivers.Select(r => host.Move.BindMoveOf(new BoundFieldOperand(place), [r], phrase)).ToList();
        var fromDefault = held is null || none ? null : receivers.Select(r => host.Move.BindMoveOf(new BoundFieldOperand(held), [r], phrase)).ToList();
        element = new ValidateElement(place, format, DefaultApplies(place, item, format, none, operand), fromActual, fromDefault, contentValid, relation);
        return true;
    }

    /// <summary>The receivers of the DESTINATION clause of the entry <paramref name="name"/> names, each identified at its store
    /// (<c>ReceivingOperandBinder.ResolveReceivingAtStore</c>'s rule, §2023:14.9.25.4 GR1) by the steps its resolution staged. What identifies one, a subscript, a
    /// reference modifier or a function's argument, reads the default of an element of the operand where stage one established one
    /// (§2023:13.18.17.4 GR1); the receiver itself is stored, never read. Null, reported, when such a default cannot be read.</summary>
    private List<Place>? ReceiversOf(string name, ClauseOperands operands, Operand operand)
    {
        var receivers = new List<Place>(operands.Receivers.Count);
        foreach (var written in operands.Receivers)
        {
            if (ValidateDefaultReads.SubstituteIdentified(written.Place, written.Identification, readsItem: false, p => ReadOf(p, operand), out var unreached)
                is not { } receiver)
            {
                UnbuiltDefault(operand, $"the DESTINATION clause of '{name}'", unreached);
                return null;
            }
            if (receiver.Steps.Count > 0)
                ctx.Data.Procedure.ReceiverIdentifications.Add(new ReceiverBracket(new WrittenReceiverKey(receiver.Value), receiver.Steps, [], []));
            receivers.Add(receiver.Value);
        }
        return receivers;
    }

    /// <summary>Report that <paramref name="phrase"/> reads the default of <paramref name="unreached"/> where its temporary cannot stand in for it;
    /// nothing when the read itself was refused (null, reported there).</summary>
    private void UnbuiltDefault(Operand operand, string phrase, Place? unreached)
    {
        if (unreached is not null)
            Unbuilt(operand.Written, $"{phrase} reads the default value of '{unreached.Item.DisplayName}' where its temporary cannot stand in for it");
    }

    /// <summary>Where one statement holds an element's default value (§2002:13.16.16.3 GR2, GR3; "The data item itself remains unchanged"):
    /// <paramref name="Whole"/>, one temporary of the element's description for every occurrence, or, when null, <paramref name="Temp"/> is the cell of
    /// a grid with one cell per occurrence (<c>CompilerTemps.CreateGrid</c>), for a default that depends on the occurrence; <see cref="HeldAt"/>
    /// addresses it.</summary>
    private sealed record HeldDefault(DataItem Temp, Place? Whole);

    /// <summary>The hold of <paramref name="item"/>'s default value for this statement (<see cref="HeldDefault"/>), made when first asked. A default
    /// that does not depend on the occurrence is one temporary, filled ahead of stage one (<see cref="BoundValidate.Defaults"/>): the DEFAULT
    /// clause's literal or identifier moved there, or with none (no DEFAULT clause, or DEFAULT NONE, GR4) the implicit INITIALIZE value. One whose
    /// DEFAULT identifier is or names a VARYING counter is a grid, filled by stage one at each occurrence it processes (<see cref="EstablishAt"/>).
    /// False, reported, when the default cannot be held or the DEFAULT clause breaks §2002:14.8.46.3 GR10.</summary>
    private bool TryHoldDefault(DataItem item, ClauseOperands? operands, Operand operand, out HeldDefault held)
    {
        if (operand.State.ByItem.TryGetValue(item, out held!)) return true;
        string name = item.DisplayName;
        if (operands?.DefaultSender is not null && DefaultReadsCounter(item))
        {
            // One cell per occurrence of every table the element lies in: the default of each occurrence is the value of identifier-1 with the
            // counters at that occurrence's values (§2023:13.18.64.4 GR3, GR4), assigned by stage one (§2023:13.18.17.4 GR1). A dynamic-capacity
            // table's dimension is one too, whose capacity grows as stage one stores a cell.
            var levels = item.SubscriptLevels();
            ctx.Data.Temps.CreateGrid(item, [.. levels.Select(level => level.IsDynamicTable ? (int?)null : RecordLayout.DeclaredOccurrences(level))],
                "__VALDEF-", "__valdef", name, out var cell);
            ShareHeldCount(item, cell, operand);
            held = new HeldDefault(cell, null);
            operand.State.ByItem[item] = held;
            return true;
        }
        var temp = TempOf(item, "__VALDEF-", "__valdef", operand);
        if (ctx.Refs.Places.ResolveItem(temp) is not { } tempPlace)
        {
            Unbuilt(operand.Written, $"the default value of '{name}' has a storage form this stage cannot hold");
            return false;
        }
        if (DefaultFill(item, operands, operand, tempPlace) is not { } fill) return false;
        held = new HeldDefault(temp, tempPlace);
        operand.State.ByItem[item] = held;
        if (DefaultReadsHeldCell(item, operand)) operand.State.InOrder[item] = fill;
        else operand.State.Fills.Add(fill);
        return true;
    }

    /// <summary>The place that holds <paramref name="held"/>'s default for the occurrence <paramref name="at"/> names, a reference to the element or the
    /// element in the walk: the one temporary, or the grid's cell at <paramref name="at"/>'s occurrence numbers. Null, reported, when the reference's
    /// storage form names no occurrence numbers (<c>PlaceCursor.OccurrencePositions</c>).</summary>
    private Place? HeldAt(HeldDefault held, Place at, Operand operand)
    {
        if (held.Whole is { } whole) return whole;
        if (PlaceCursor.OccurrencePositions(at) is { } positions && positions.Count == held.Temp.SubscriptArity
            && ctx.Refs.Places.PlaceForItem(held.Temp, positions) is { } cell)
            return cell;
        Unbuilt(operand.Written, $"the default value of '{at.Item.DisplayName}' depends on the occurrence, and this reference names its occurrence in a way "
            + "this stage cannot address");
        return null;
    }

    /// <summary>Place stage one's fill of <paramref name="item"/>'s default at the occurrence <paramref name="place"/>, the element in the walk, when it
    /// is held per occurrence: in the loop over the element's innermost table, after its counters (<see cref="ValidateLoop.Establishes"/>), once per
    /// statement. False, reported, when the fill cannot be built.</summary>
    private bool EstablishAt(DataItem item, HeldDefault held, Place place, ClauseOperands? operands, Operand operand)
    {
        if (held.Whole is not null || operand.State.Established.Contains(item)) return true;
        if (HeldAt(held, place, operand) is not { } cell || DefaultFill(item, operands, operand, cell) is not { } fill) return false;
        operand.State.Established.Add(item);
        _establishes.Peek().Add(fill);
        return true;
    }

    /// <summary>Hold <paramref name="item"/>'s default and place its fill here, at the element's place in stage one (<see cref="ValidateEstablish"/>), when
    /// it is one value for every occurrence whose DEFAULT identifier reads an earlier element's default that stage one establishes per occurrence
    /// (<see cref="DefaultReadsHeldCell"/>): the fill reads a cell no step ahead of stage one has filled. False, reported, when the default cannot be
    /// held.</summary>
    private bool EstablishInOrder(DataItem item, List<ValidateStep> steps, Operand operand)
    {
        if (DefaultReadsCounter(item) || !DefaultReadsHeldCell(item, operand)) return true;
        var (declared, container) = scope.ClausesOf(item);
        if (!TryHoldDefault(item, OperandsOf(declared!, container, operand), operand, out _)) return false;
        steps.Add(new ValidateEstablish(operand.State.InOrder[item]));
        return true;
    }

    /// <summary>Whether the DEFAULT identifier of <paramref name="item"/>'s entry, or a subscript, reference modifier or function argument in it, names an
    /// earlier element of the operand whose default stage one establishes as it walks: one held per occurrence (<see cref="DefaultReadsCounter"/>), or
    /// one that itself reads such a default.</summary>
    private bool DefaultReadsHeldCell(DataItem item, Operand operand)
    {
        var (declared, container) = scope.ClausesOf(item);
        if (declared?.Default is not { } clause || clause.sendingOperand()?.sendingIdentifier() is null || ValidationClauseScreen.IsNone(clause) || screen.IsRefused(item)
            || OperandsOf(declared, container, operand) is not { DefaultSender: { } sender } operands)
            return false;
        bool found = false;
        _ = ValidateDefaultReads.SubstituteIdentified(sender, operands.DefaultIdentification, readsItem: true, p =>
        {
            found |= ValidateChecks.Follows(item, p.Item, operand.Place.Item) && (DefaultReadsCounter(p.Item) || DefaultReadsHeldCell(p.Item, operand));
            return ReferenceRead.Content;
        }, out _);
        return found;
    }

    /// <summary>§2023:14.9.50.4 GR10 (§2014:14.9.46.3 GR10, §2002:14.8.46.3 GR10): identifier-1 "shall not contain or overlap any data item specified in a
    /// DEFAULT clause contained in or subordinate to the description of identifier-1 unless that DEFAULT clause follows ... the description of the data item
    /// that the DEFAULT clause references". The rule is of every DEFAULT clause of the operand's elements, whether or not a stage reads the default it
    /// gives. False, reported, when <paramref name="sender"/>, the identifier of <paramref name="item"/>'s clause, breaks it.</summary>
    private bool DefaultClearsOperand(DataItem item, BoundOperand sender, Operand operand)
    {
        if (sender is not BoundFieldOperand { Place: var from } || !StorageExtent.CertainlyOverlap(from, operand.Place)
            || ValidateChecks.Follows(item, from.Item, operand.Place.Item))
            return true;
        ctx.Edition.Error(DiagnosticArms.ValidateOperandOverlap.DefaultClauseNamesContainsOverlapsClause, operand.Written,
            item.DisplayName, from.Item.DisplayName);
        return false;
    }

    /// <summary>The steps that fill <paramref name="target"/> with <paramref name="item"/>'s default value: the DEFAULT identifier's identification,
    /// then the move of literal-1 or identifier-1 (§2023:13.18.17.4 GR2), or the implicit INITIALIZE value (GR3, GR4). Null, reported, when the
    /// DEFAULT clause breaks §2002:14.8.46.3 GR10 or names an earlier element whose value this stage cannot read.</summary>
    private ValidateDefault? DefaultFill(DataItem item, ClauseOperands? operands, Operand operand, Place target)
    {
        var sender = operands?.DefaultSender;
        string name = item.DisplayName;
        BoundMove? fromClause = null;
        BoundInitialize? initialize = null;
        IReadOnlyList<BoundStatement> reads = [];
        if (sender is not null)
        {
            if (!DefaultClearsOperand(item, sender, operand)) return null;
            // GR10's exception: the clause follows the description of the element it names, so the default value is "the value of the data
            // item referenced by identifier-1" (§2023:13.18.17.4 GR2) as this statement reads it, that element's own default where stage one
            // establishes it (GR1: "any subsequent reference to that data item ... uses the default value") and its content otherwise: the
            // read a condition makes (ReadOf), whose own default is held first. So is each element a subscript, a reference modifier or a function
            // argument of identifier-1 names. An element that does not precede this one has no default yet when this one's is established, so the
            // reference is no subsequent one and reads the content.
            if (ValidateDefaultReads.SubstituteIdentified(sender, operands!.DefaultIdentification, readsItem: true,
                    p => ValidateChecks.Follows(item, p.Item, operand.Place.Item) ? ReadOf(p, operand) : ReferenceRead.Content, out var unreached) is not { } read)
            {
                UnbuiltDefault(operand, $"the DEFAULT clause of '{name}'", unreached);
                return null;
            }
            (sender, reads) = read;
            fromClause = host.Move.BindMoveOf(sender, [target], ImplicitMovePhrase.ValidateDefault with { ValidityAskedByStatement = true });
        }
        else
            initialize = host.Init.BindImplicitDefault(target);
        return new ValidateDefault(target, reads, fromClause, initialize);
    }

    /// <summary>Whether <paramref name="item"/>'s DEFAULT identifier is or names a VARYING counter of its entry or of an entry above it
    /// (§2002:13.16.62.2 SR2), so its value depends on the occurrence.</summary>
    private bool DefaultReadsCounter(DataItem item) =>
        scope.ClausesOf(item).Clauses?.Default?.sendingOperand()?.sendingIdentifier() is { } written
        && scope.CountersInScope(item).Any(c => ReportGroupRules.HasWord(written, c.Name));

    /// <summary>How a reference a condition or another clause of the statement makes reads its data item (§2002:13.16.16.3 GR1, through
    /// <see cref="ValidateDefaultReads"/>). A reference to an element of the operand reads the default value stage one established for the occurrence
    /// it names, where GR1's circumstance holds for that occurrence and the default can differ from the content: a DEFAULT clause's value, the
    /// INITIALIZE value of an item invalid on format, or of a national group (GR3). Every other reference reads the content: the default the
    /// implicit INITIALIZE gives an alphanumeric or national item, or a group of alphanumeric display items, that contains all spaces is all
    /// spaces, and an item that is no element of the operand (a group containing it, an item of class index or pointer, another record's
    /// redefinition of it) has no default established. A reference through a view of the item (a reference modification, a national or bit
    /// group's character string) reads the same view of the value, and a table(ALL) function argument reads each element it enumerates so
    /// (<see cref="AllRead"/>). Refused (reported) when the default cannot be held (<see cref="TryHoldDefault"/>).</summary>
    private ReferenceRead ReadOf(Place reference, Operand operand)
    {
        var operandItem = operand.Place.Item;
        if (!StorageExtent.SameStorageLine(reference, operandItem)) return ReferenceRead.Content;
        // A table(ALL) function argument (§2023:15.3 AR14) is "as if each table element associated with that subscript position were specified":
        // each element is a reference to its occurrence, read through the element place the enumeration addresses it by (reference-modified
        // when the argument is, IntrinsicBinder).
        var all = reference as TableAllPlace;
        var element = all?.Element ?? reference;
        var refMod = element as RefModPlace;
        // A reference modification views the item through the image its category is modified in (RefModBinder.RefModView), which the default's
        // own view rebuilds below.
        var read = refMod?.Inner is NumericImagePlace or GroupImagePlace or NatImagePlace or BitImagePlace ? ((PlaceDecorator)refMod.Inner).Inner
            : refMod?.Inner ?? element;
        // Any other view of the item (a national or bit group's character string, §2023:13.18.29.4 GR1b, GR2b) is the same view of the value read.
        var views = new List<PlaceDecorator>();
        while (read is PlaceDecorator view and not OdoGroupPlace and not TableAllPlace and not RefModPlace) { views.Add(view); read = view.Inner; }
        if (read.DenotedItem is not { Renames: null } item || !ValidateChecks.IsWithin(item, operandItem)) return ReferenceRead.Content;
        if (!(item.IsGroup || item.IsElementary && OperandClassScreen.IsIn(read, ElementClasses))) return ReferenceRead.Content;
        var (declared, container) = scope.ClausesOf(item);
        if (declared is not null && screen.IsRefused(item)) declared = null;
        bool fromClause = declared?.Default is { } d && !ValidationClauseScreen.IsNone(d);
        var format = item.IsElementary ? ValidateChecks.FormatTest(read, item) : null;
        if (!fromClause && format is null && !(item.IsGroup && item.GroupUsage is GroupUsage.National)) return ReferenceRead.Content;
        if (DefaultApplies(read, item, format, none: false, operand) is not { } established) return ReferenceRead.Content;
        BoundCondition? inOperand = null;
        if (operandItem.SubscriptArity > 0)
        {
            // The operand is one occurrence of a table: a reference names an element of the operand only when it names an occurrence inside
            // it. An occurrence outside it is no element of the operand, so no default is established for it and the reference reads its content
            // (GR1: "any subsequent reference to that data item"). Decided here where both occurrences are literal, and otherwise at run time by
            // comparing the reference's subscripts with the operand's, level by level.
            if (StorageExtent.OfStore(read) is { } named && StorageExtent.OfStore(operand.Place) is { } validated)
            {
                if (!named.Overlaps(validated)) return ReferenceRead.Content;
            }
            else inOperand = SameOccurrence(read, operand.Place);
        }
        ClauseOperands? operands = null;
        if (fromClause && (operands = OperandsOf(declared!, container, operand)) is null) return ReferenceRead.Refusal;   // reported by screen.ScreenClauses
        if (!TryHoldDefault(item, operands, operand, out var held) || HeldAt(held, read, operand) is not { } heldAt) return ReferenceRead.Refusal;
        if (inOperand is not null) established = new BoundLogical(LogicalOperator.And, [inOperand, established]);
        // The value read through the reference's own view: a temporary of the item's description, viewed as the reference views the item, and the
        // same reference modification of it, since a subset of the value read as the reference is a subset of the item (§2023:8.4.3.3.4 GR5).
        Place Viewed(Place value)
        {
            for (int i = views.Count - 1; i >= 0; i--) value = views[i] with { Inner = value };
            return value;
        }
        Place Modified(DataItem temp, Place value) => refMod is null ? value
            : ctx.Refs.RefMods.RefModView(temp, value, new RefModSpec(refMod.Start, refMod.Length, refMod.AllowZeroLength))
                ?? throw new InvalidOperationException($"the reference modification of '{item.DisplayName}' has no view over a temporary of its own "
                    + "description, which RefModView built over the item");
        if (all is not null)
        {
            var hold = AllRead(all, established, Viewed(heldAt));
            return ReferenceRead.Default(hold.Held, host.Window.OperandSteps([hold.Hold]));
        }
        if (SelectionOf(item, read, established, heldAt, operand) is not { } selected) return ReferenceRead.Refusal;
        return ReferenceRead.Default(Modified(selected.Temp, Viewed(selected.Place)), selected.Select);
    }

    /// <summary>The held form of a table(ALL) function argument <paramref name="all"/> (§2023:15.3 AR14) over an element whose default can differ
    /// from its content (<see cref="SendingValueTemp.HoldTableAll"/>: a temporary table of the element's description, filled in enumeration order
    /// each time the reference is read, a reference-modified argument's held elements viewed as it views each element): each element it
    /// enumerates holds <paramref name="defaultValue"/>, the default value held for its occurrence, where <paramref name="established"/> holds of
    /// it, and its content otherwise (§2023:13.18.17.4 GR1), the store <see cref="SelectionOf"/> makes.</summary>
    private (TableAllPlace Held, BoundHoldTableAll Hold) AllRead(TableAllPlace all, BoundCondition established, Place defaultValue)
    {
        var move = ImplicitMovePhrase.ValidateDefault with { ValidityAskedByStatement = true };
        if (host.SendingValue.HoldTableAll(all, "valsel", (element, heldElement) => new BoundIf(established,
                [host.Move.BindMoveOf(new BoundFieldOperand(defaultValue), [heldElement], move)],
                [host.Move.BindMoveOf(new BoundFieldOperand(element), [heldElement], move)])) is not { } hold)
            throw new InvalidOperationException($"the table(ALL) argument over '{all.Element.Item.DisplayName}' has no held form, which every element of "
                + "the operand of a VALIDATE statement has (§2023:14.9.50.4 GR2 leaves out the classes a held table cannot describe)");
        return hold;
    }

    /// <summary>True at run time when <paramref name="reference"/> names storage inside the occurrence the table element <paramref name="operand"/>
    /// names: the model's tests (<see cref="StorageExtent.WithinAtRunTime"/>), each over the positions' values (<see cref="BoundPositionRead"/>).
    /// The reference is undecorated and declared within the operand's item, so the two are of one storage form, which the model always answers.</summary>
    private static BoundCondition SameOccurrence(Place reference, Place operand)
    {
        if (StorageExtent.WithinAtRunTime(reference, operand) is not { Count: > 0 } tests)
            throw new InvalidOperationException($"the storage model has no run-time occurrence test for '{reference.Item.DisplayName}' within "
                + $"'{operand.Item.DisplayName}' ({reference.Undecorated.GetType().Name} in {operand.Undecorated.GetType().Name}): a reference and the "
                + "table element it lies in are of one storage form");
        var conditions = tests.SelectMany(Conditions).ToList();
        return conditions.Count == 1 ? conditions[0] : new BoundLogical(LogicalOperator.And, conditions);

        static IEnumerable<BoundCondition> Conditions(PositionTest test) => test switch
        {
            PositionTest.Equal e => [Compare(e.Reference, RelationalOperator.Equal, e.Operand)],
            PositionTest.Within w => [Compare(w.Offset, RelationalOperator.GreaterOrEqual, w.Start),
                Compare(w.Offset, RelationalOperator.Less, new PositionBinary(w.Start, PositionOperator.Add, new PositionConstant(w.Width)))],
        };

        static BoundCondition Compare(Position left, RelationalOperator op, Position right) =>
            new BoundRelational(new BoundComputedOperand(new BoundPositionRead(left)), op, new BoundComputedOperand(new BoundPositionRead(right)));
    }

    /// <summary>The value one reference to <paramref name="item"/> reads (§2002:13.16.16.3 GR1, <see cref="ValidateDefaultReads"/>): a temporary of
    /// the item's description, and the step that fills it each time the reference is read, with the default value <paramref name="held"/> where
    /// <paramref name="established"/> holds and with the content at <paramref name="read"/> otherwise. Both moves copy exactly: the temporary has the
    /// item's description, and the content is moved only where no default is established, so it is valid on format. The step is an evaluation of
    /// the condition's operand (<see cref="OperandEvaluationWindow.OperandSteps"/>). Null, reported, when the temporary cannot be held.</summary>
    private (DataItem Temp, Place Place, IReadOnlyList<BoundStatement> Select)? SelectionOf(DataItem item, Place read, BoundCondition established,
        Place held, Operand operand)
    {
        var temp = TempOf(item, "__VALSEL-", "__valsel", operand);
        if (ctx.Refs.Places.ResolveItem(temp) is not { } place)
        {
            Unbuilt(operand.Written, $"the value a condition reads of '{item.DisplayName}' has a storage form this stage cannot hold");
            return null;
        }
        var move = ImplicitMovePhrase.ValidateDefault with { ValidityAskedByStatement = true };
        return (temp, place, host.Window.OperandSteps([new BoundIf(established,
            [host.Move.BindMoveOf(new BoundFieldOperand(held), [place], move)],
            [host.Move.BindMoveOf(new BoundFieldOperand(read), [place], move)])]));
    }

    /// <summary>Stage four's test of one element (§2002:14.8.46.3 GR6d): true when it is invalid on relation, the condition-1 of each of its entry's
    /// INVALID clauses joined by OR ("as though a single INVALID clause had been specified using a condition made by writing each of the original
    /// conditions in parentheses joined by the logical connector OR"), bound for this statement in the scope of the element that declares the entry.
    /// A function a condition references is activated when stage four evaluates it (§2023:8.4.3.2.4 GR1), once per check, ahead of the test.
    /// The test takes effect only while the element's indicator is still valid (§2002:13.16.29.3 GR2), which the emitter reads from stage three's
    /// answer, so a function the content check activates is activated once per check.
    /// False, reported, when a condition is refused: its binding failed, it reads a default value this stage cannot read, or it is a container's
    /// that evaluates a function or a method at each use (<see cref="BindWhen"/>).</summary>
    private bool TryRelationOf(DataItem item, ValidationClauses declared, ValidationClauseBindings? container, Operand operand,
        out BoundCondition? relation)
    {
        relation = null;
        var activations = new List<BoundStatement>();
        var conditions = new List<BoundCondition>();
        foreach (var invalid in declared.Invalid)
        {
            if (BindWhen(invalid.condition(), item, container, operand, activations, $"the INVALID clause of '{item.DisplayName}'") is not { } bound) return false;
            conditions.Add(bound);
        }
        BoundCondition any = conditions.Count == 1 ? conditions[0] : new BoundLogical(LogicalOperator.Or, conditions);
        relation = activations.Count == 0 ? any : new BoundUdfEvaluated(activations, any);
        return true;
    }

    /// <summary>The CLASS test of <paramref name="item"/>'s own entry (<see cref="ValidationClauseBindings.ClassTestOf"/>), bound by the screen of the
    /// element that declares the entry: this program's, or a container's for a GLOBAL record. Null when the entry wrote no CLASS clause.</summary>
    private BoundCondition? ClassTestOf(DataItem item)
    {
        var (declared, container) = scope.ClausesOf(item);
        if (declared?.Class is null || screen.IsRefused(item)) return null;
        return (container ?? ctx.Data.State.ValidationBindings).ClassTestOf(item);
    }

    /// <summary>Stage three's checks of one element (§2002:14.8.46.3 GR6c): the CLASS tests that apply to it and the value sets of the
    /// content-validation entries that follow its entry, each with its WHEN condition bound for this statement. Null when one of them is refused
    /// (reported).</summary>
    private ValidateChecks.ContentChecks? ContentChecksOf(Place place, ValidationClauses? declared, ValidationClauseBindings? container,
        IReadOnlyList<BoundCondition> classes, Operand operand)
    {
        var item = place.Item;
        var tests = new List<ValidateChecks.ClassCheck>();
        foreach (var test in classes)
            if (ValidateChecks.GroupClassCheck(test, place) is { } check) tests.Add(check);
        if (item.IsElementary && ClassTestOf(item) is { } own) tests.Add(new ValidateChecks.ClassCheck(own, ValidateChecks.ClassViewOf(place)));
        var entries = new List<(Condition88 Values, BoundCondition? When)>();
        var activations = new List<BoundStatement>();
        foreach (var entry in declared?.ContentEntries ?? [])
        {
            if (entry.When is not { } when) { entries.Add((entry.Values, null)); continue; }
            if (BindWhen(when, item, container, operand, activations, $"the WHEN phrase of the content-validation entry of '{item.DisplayName}'") is not { } bound) return null;
            entries.Add((entry.Values, bound));
        }
        return new ValidateChecks.ContentChecks(tests, entries, activations, declared?.ContentEntries is [{ Valid: true }, ..],
            ctx.EcState.Turn.Enabled("EC-RANGE-INVALID", null, host.Statements.StatementLine ?? int.MaxValue));
    }

    /// <summary>A condition an entry of the operand writes, for one statement: the WHEN phrase's condition-1 of a content-validation entry
    /// (§2002:13.16.61.3 GR22), an INVALID clause's (§2002:13.16.29.3 GR3) or a PRESENT WHEN clause's condition-2, <paramref name="phrase"/> naming
    /// it, bound in the scope of the element that declares the entry, as its screen bound it; for a containing program's entry
    /// (<paramref name="container"/>), the condition the container's screen bound (<see cref="ValidationClauseBindings.TryCondition"/>), refused
    /// (COBOL7363) when it evaluates a function or a method at each use. It is evaluated after stage one, so a reference it makes to an element of the operand reads
    /// the default value stage one established for it, where one is (§2002:13.16.16.3 GR1; <see cref="ReadOf"/>, <see cref="ValidateDefaultReads"/>).
    /// Null, reported, when such a reference is one this stage cannot read the default through, or when its binding was refused (reported by the
    /// screen).
    /// <para>Stage three evaluates the condition at each check, for each occurrence, and only for an element a check reaches, so a function it
    /// activates is activated there (§2023:8.4.3.2.4 GR1: the value "is determined when the function is referenced at runtime"), never hoisted
    /// ahead of the statement's first stage. The activations are drained onto <paramref name="activations"/>, not attached to the condition:
    /// a check may ask the condition in more than one place (<see cref="ValidateChecks.ContentChecks.On"/>), and each entry's condition-1 decides once per
    /// check whether the entry applies (§2002:13.16.61.3 GR22), so the check runs them once, ahead of its entries.</para></summary>
    private BoundCondition? BindWhen(Core.ConditionContext when, DataItem item, ValidationClauseBindings? container, Operand operand,
        List<BoundStatement> activations, string phrase)
    {
        List<BoundStatement>? taken = null;
        BoundCondition bound;
        if (container is not null)
        {
            // A containing program's entry: its condition as the container's screen bound it, in the container's scope with the counters of the
            // entry and the entries above it nameable (ScreenCondition), which this statement establishes (BindCounters).
            if (!container.TryCondition(item, when, out var carried))
            {
                // The container's screen refused the condition, under the failed compile; nothing else leaves a GLOBAL entry's condition unbound.
                if (!ctx.Edition.HasErrors)
                    throw new InvalidOperationException($"{phrase} was not bound by the program that declares it");
                return null;
            }
            // The functions it activates run at each evaluation (§2023:8.4.3.2.4 GR1), as a statement of the container runs them.
            if (carried is BoundUdfEvaluated staged)
            {
                taken = [.. staged.Activations];
                bound = staged.Inner;
            }
            else bound = carried;
        }
        else
        {
            // The VARYING counters the statement establishes for the entry and the entries above it (§2002:13.16.62.2 SR2) are nameable.
            var counters = scope.CountersInScope(item);
            int errors = ctx.Edition.ErrorsRecorded;
            var mark = host.Window.Mark;
            using (ctx.Data.EnterEntryClauseOf(item)) bound = scope.InCounterScope(counters, () => host.Cond.BindCondition(when));
            if (ctx.Edition.ErrorsRecorded != errors) return null;
            // The functions the condition activates run ahead of it, so it is asked as the evaluation it is: an argument that reads a default reads
            // its selection, filled ahead of the activation.
            taken = host.Window.DrainPerEvaluation(mark);
        }
        BoundCondition asked = taken is null ? bound : new BoundUdfEvaluated(taken, bound);
        if (ValidateDefaultReads.Substitute(asked, p => ReadOf(p, operand), out var unreached) is not { } read)
        {
            UnbuiltDefault(operand, phrase, unreached);
            return null;
        }
        if (taken is null) return read;
        operand.State.Activates = true;
        // The activations as rewritten: each preceded by the selections its arguments read.
        var evaluated = (BoundUdfEvaluated)read;
        activations.AddRange(evaluated.Activations);
        return evaluated.Inner;
    }

    /// <summary>§2002:13.16.16.3 GR1's circumstance, the test stage two reads per occurrence (the operand's content does not change between the two
    /// stages, GR9): a) an elementary item that is invalid on format, or "of usage display or national and contains all spaces" whatever its
    /// category (an all-spaces <c>PIC ZZZ</c> is valid on format, §2002:13.16.38.4 GR15b, and still takes its default); b) an alphanumeric or
    /// strongly-typed group whose subordinate elementary items are all of usage display, all spaces and none invalid on format; c) a national group
    /// whose subordinate elementary items all contain spaces. With DEFAULT NONE (<paramref name="none"/>) the circumstance is GR4's own: "if the
    /// data item contains all spaces or the data item is elementary and is found to be invalid on format, any DESTINATION clause specified for the
    /// data item is ignored", so a group that contains all spaces whatever its subordinates. Null when the circumstance cannot arise.</summary>
    private BoundCondition? DefaultApplies(Place place, DataItem item, BoundCondition? format, bool none, Operand operand)
    {
        BoundCondition AllSpaces() => new BoundRelational(new BoundFieldOperand(place), RelationalOperator.Equal, new BoundFigurative('S'));
        if (item.IsGroup)
        {
            if (item.GroupUsage is GroupUsage.Bit) return null;
            if (none || item.GroupUsage is GroupUsage.National) return AllSpaces();   // GR4; c)
            if (!SpacesValidOnFormat(place, item, operand, out var editedValid)) return null;   // b)
            return editedValid.Count == 0 ? AllSpaces() : new BoundLogical(LogicalOperator.And, [AllSpaces(), .. editedValid]);
        }
        BoundCondition? invalid = format is null ? null : new BoundNot(format);
        BoundCondition? spaces = item.Pic is { Usage: Usage.Display or Usage.National } ? AllSpaces() : null;   // a)
        return (invalid, spaces) switch
        {
            (null, null) => null,
            ({ } i, null) => i,
            (null, { } sp) => sp,
            ({ } i, { } sp) => new BoundLogical(LogicalOperator.Or, [i, sp]),
        };
    }

    /// <summary>GR1 b)'s condition on the subordinates of the group at <paramref name="group"/> once the group holds all spaces: every subordinate
    /// elementary item is of usage display, and none is invalid on format with the spaces it then holds. A space is valid on format for an
    /// alphanumeric or alphabetic item without a '9' position and invalid for one with a '9' and for a numeric or boolean one (<see cref="ValidateChecks.FormatTest"/>); an edited item's all-spaces content is
    /// valid exactly when its PICTURE admits it, which its own format test decides at run time, asked of its first occurrence (every occurrence
    /// holds the same spaces), each such test in <paramref name="edited"/>. False when b) cannot hold.</summary>
    private bool SpacesValidOnFormat(Place group, DataItem item, Operand operand, out List<BoundCondition> edited)
    {
        edited = [];
        foreach (var e in ValidateChecks.Elementaries(item))
        {
            if (e.Pic is not { Usage: Usage.Display } pic) return false;
            if (!ItemCategory.IsEditedCategory(pic))
            {
                if (pic.Category is PicCategory.Alphanumeric && ValidateChecks.PositionsOf(pic)?.Contains('9') is not true) continue;
                return false;
            }
            if (PlaceCursor.OccurrencePositions(group) is not { } positions
                || ctx.Refs.Places.PlaceForItem(e, [.. positions, .. Enumerable.Repeat<Position>(new PositionConstant(1), e.SubscriptArity - positions.Count)]) is not { } at)
            {
                Unbuilt(operand.Written, $"whether the group '{item.DisplayName}' takes its default depends on the edited item '{e.DisplayName}', which this "
                    + "stage cannot address");
                return false;
            }
            edited.Add(ValidateChecks.FormatTest(at, e)!);
        }
        return true;
    }

    private void Unbuilt(string written, string why) =>
        ctx.Edition.Error(DiagnosticArms.ValidateOperandUnbuilt.WiseOwlCobolDoesNotYetValidate, written, why);

    /// <summary>One identifier-1 of VALIDATE against §2023:14.9.50.3. The reference-modifier (SR1) is read off the written
    /// reference, before resolution, so a numeric item's reference modification — a shape the resolver defers — is
    /// refused too; the rest ask the resolved place. An unresolvable reference was reported by the resolver. The resolved place,
    /// or null when the operand is refused.</summary>
    private Place? ScreenValidateOperand(Core.DataReferenceContext dref)
    {
        string written = WrittenSource.Of(dref);
        bool ok = true;
        if (ReferenceResolver.ReadWritten(dref).IsReferenceModified)
        {
            ctx.Edition.Error(DiagnosticArms.ValidateOperandForm.ValidateIdentifier1NotReferenceModified, written);
            ok = false;
        }

        // An unresolvable reference was reported by the resolver (an undefined name, a subscript on a non-table item). A shape the
        // resolver DEFERS is reported here, never dropped: the statement is a series of implicit VALIDATEs (GR3)
        // and a member left out of it would validate the others and skip this one, so it fails the compile like every other
        // part of an operand this stage cannot validate. A special register is no "data item described in the file, linkage,
        // local-storage, or working-storage section" (SR1), so that deferral is SR1's refusal; a reference-modified operand
        // (SR1's second sentence, reported above) is not reported twice.
        var answer = host.Operand.ResolveSending(dref);
        if (ok && answer.Outcome == RefOutcome.Deferred && answer.Shape == DeferredShape.UnroutedSpecialRegister)
        {
            ctx.Edition.Error(DiagnosticArms.ValidateOperandForm.ValidateIdentifier1SpecialRegisterReference, written);
            return null;
        }
        if ((ok ? answer.PlaceOrReported(ctx.Edition) : answer.Place) is not { } place) return null;

        if (place.DenotedItem is not { } item) return null;   // a reference-modified place: SR1 spoke above

        if (item.Section is null)
        {
            ctx.Edition.Error(DiagnosticArms.ValidateOperandForm.ValidateIdentifier1ReferenceDataItem, written);
            ok = false;
        }

        if (!OperandClassScreen.Screen(ctx.Edition, OperandPositions.ValidateIdentifier, place, written)) ok = false;

        if (item.Level == 66)
        {
            ctx.Edition.Error(DiagnosticArms.ValidateOperandDescription.ValidateIdentifier1NotReference66, written);
            ok = false;
        }

        if (item.IsAnyLength)
        {
            ctx.Edition.Error(DiagnosticArms.ValidateOperandDescription.ValidateIdentifier1NotDescribedAny, written);
            ok = false;
        }

        return ok ? place : null;
    }
}
