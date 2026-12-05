// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>
/// ⛔ THE VALIDATE STATEMENT (§2023:14.9.50; ISO/IEC 1989:2002 §14.8.46; docs/rearchitecture/DESIGN-validate-facility.md). Each identifier-1 is resolved,
/// screened against the statement's syntax rules (§2023:14.9.50.3 SR1, SR2, SR4, SR5; SR3 reads the VALIDATE-STATUS clause, built in stage S5; SR6 is the
/// exception-checking PERFORM's, <c>EcBinder.ExceptionPerform</c>) and expanded at bind time into a <see cref="BoundValidate"/> over "the elements of the
/// operand" (GR2), as INITIALIZE expands into its stores. A statement naming several identifiers is one node per identifier-1 in a
/// <see cref="BoundImplicitSeries"/> (GR3), so a RESUME NEXT STATEMENT from a declarative lands at the next implicit VALIDATE.
/// <para>Stage one (GR6 a): each elementary item is checked for compatibility with its PICTURE, SIGN and USAGE through
/// the class condition the standard's own class tests define (§2023:8.8.4.4.4 GR3 n), b), e)), bound here as a <see cref="BoundClassCondition"/> so the
/// emitter renders the one condition renderer's answer. A table below identifier-1 is a loop over its occurrences (GR7 b); a part of the operand whose storage a cursor cannot reach is refused by
/// name (COBOL7363): a validation covering part of the operand would call a record valid that the standard calls invalid.</para>
/// <para>Stage two (GR6 b, kb/Work PB5577 S2): an element whose entry wrote a DESTINATION clause (§2002:13.16.17) moves its content, or the default value
/// stage one established for it (§2002:13.16.16), to each identifier-1 of the clause. The clauses' operands are written in the data division and
/// resolved here, in the procedure phase: <see cref="ScreenClauses"/> asks every entry's syntax rules once, before any statement binds, and each
/// VALIDATE statement then binds the moves its operand's elements make.</para>
/// </summary>
internal sealed class ValidateBinder(BinderContext ctx, StatementBinder host)
{
    /// <summary>The entries whose DEFAULT or DESTINATION clause <see cref="ScreenClauses"/> refused: reported there, once, and left out of every
    /// statement's stage two under the failed compile.</summary>
    private readonly HashSet<DataItem> _refusedClauses = new(ReferenceEqualityComparer.Instance);

    /// <summary>⛔ THE ONE SCREEN OF THE DEFAULT AND DESTINATION CLAUSES (§2002:13.16.16.2, §2002:13.16.17.2; kb/Work PB5577), asked of every entry of
    /// the unit that wrote one, whether or not a VALIDATE statement reaches it: a syntax rule is about the entry, not about the statement that runs it.
    /// The MOVE validity each clause defines (DEFAULT SR2, DESTINATION SR1) is the MOVE statement's own screen, framed as the clause's implicit move
    /// (<see cref="MoveBinder.ScreenImplicitMove"/>); DEFAULT SR1 and DESTINATION SR3 are COBOL9097. DESTINATION SR2 (no VALIDATE-STATUS clause in
    /// identifier-1's entry or below it) asks a clause that is still declined by name (COBOL1708, stage S5), so no program it applies to compiles.</summary>
    public void ScreenClauses()
    {
        foreach (var clauses in ctx.Data.State.Clauses.ValidationClauseEntries)
        {
            int errors = ctx.Edition.ErrorsRecorded;
            var mark = host.Window.Mark;
            using (InDeclaringElement(clauses.Item)) ScreenEntry(clauses);
            host.Window.DrainPerEvaluation(mark);   // a screen evaluates nothing: what its resolutions staged is each statement's own to bind
            if (ctx.Edition.ErrorsRecorded != errors) _refusedClauses.Add(clauses.Item);
        }
    }

    private void ScreenEntry(ValidationClauses clauses)
    {
        var item = clauses.Item;
        string name = item.CobolName ?? "FILLER";
        // The subject as a sending or receiving operand: its first occurrence when it is a table element. The MOVE rules ask its class and
        // category, which every occurrence shares.
        if (SubjectPlace(item) is not { } subject) return;
        if (clauses.Default is { } d)
        {
            using var at = ctx.Edition.At(d);
            // §2023:13.18.17.3 SR1 names message-tag too, a class only the 2023 edition defines (§2002:13.16.16.2 SR1 names the other three).
            if (IntrinsicArgumentRules.ClassOfPlace(subject) is { } cls and (CobolClass.Index or CobolClass.MessageTag or CobolClass.Object or CobolClass.Pointer))
                ctx.Edition.Error(DiagnosticCatalog.ValidationClauseRule,
                    $"'{name}' is of class {IntrinsicArgumentRules.Name(cls)} and has a DEFAULT clause; the subject of the entry shall not be of class "
                    + ctx.Edition.Edition.Cite("", "index, message-tag, object, or pointer", y2002: "index, object, or pointer", y2014: "index, object, or pointer")
                    + $" ({Rule("§2002:13.16.16.2 SR1", "§2014:13.18.17.2 SR1", "§2023:13.18.17.3 SR1")})");
            else if (DefaultSender(d) is { } sender)
                host.Move.ScreenImplicitMove(sender, [subject], ImplicitMovePhrase.ValidateDefault);
        }
        if (clauses.Destination is { } dest)
            foreach (var dref in dest.dataReference())
            {
                using var at = ctx.Edition.At(dref);
                if (host.Expr.ResolveReceiving(dref) is not { } receiver) continue;   // reported by the resolver
                if (item.IsGlobalName && (receiver.Item is { IsGlobalName: false } ? receiver.Item.CobolName ?? "FILLER" : LocalNameInPositions(dref)) is { } local)
                    ctx.Edition.Error(DiagnosticCatalog.ValidationClauseRule,
                        $"'{name}' is a global name and its DESTINATION clause names '{local}', which is not; if the subject of the "
                        + "entry is a global name, every data-name appearing in identifier-1 shall be a global name ("
                        + $"{Rule("§2002:13.16.17.2 SR3", "§2014:13.18.18.2 SR3", "§2023:13.18.18.3 SR3")})");
                host.Move.ScreenImplicitMove(new BoundFieldOperand(subject), [receiver], ImplicitMovePhrase.ValidateDestination);
            }
    }

    /// <summary>⛔ THE SCOPE AN ENTRY'S CLAUSE OPERANDS ARE RESOLVED IN (kb/Work PB5577 review R1-1): the source element that declares the
    /// entry, as for every reference its data division makes (<c>DataBinder.ScopeOf</c>). A METHOD's entry names its method's own items
    /// first (§2023:11.7.4 GR5), and an entry of the object, factory or program names that element's items even while a method's statement
    /// is bound, where the method's own items of the same spelling would otherwise hide them. Entered around the screen and around each
    /// statement's stage-two resolution alike, so both resolve the clause the same way.</summary>
    private Cursor<OoMethodDataScope?>.RestoreScope InDeclaringElement(DataItem item) =>
        ctx.Data.Procedure.ActiveMethodScope.Enter(ctx.Data.Oo.RootOwner.GetValueOrDefault(item.Root)?.DataScope);

    /// <summary>The first data-name or index-name written in a subscript or a reference modifier of <paramref name="dref"/> that is not a
    /// global name, or null: §2002:13.16.17.2 SR3's "every data-name appearing in identifier-1" covers those words as well as the item
    /// identifier-1 names (whose qualifiers are its ancestors, global with it, §2023:8.4.6.2.2).</summary>
    private string? LocalNameInPositions(Core.DataReferenceContext dref) =>
        NamesInPositions(dref).Where(n => !n.Item.IsGlobalName).Select(n => n.Name).FirstOrDefault();

    /// <summary>Each data-name or index-name written in a subscript or a reference modifier of <paramref name="dref"/>, with the item it
    /// names (an index-name's table). Each word is identified with the qualifiers written after it, through the probing resolver (the
    /// reference's own resolution reported any fault).</summary>
    private IEnumerable<(string Name, DataItem Item)> NamesInPositions(Core.DataReferenceContext dref)
    {
        var names = ctx.Refs.Prober.Names;
        foreach (var suffix in dref.dataReferenceSuffix())
        {
            var parts = new List<Antlr4.Runtime.ParserRuleContext>();
            if (suffix.subscriptPart() is { } subscripts) parts.Add(subscripts);
            if (suffix.refModPart() is { } refMod) parts.Add(refMod);
            if (suffix.qualification() is { } q) { parts.AddRange(q.subscriptPart()); parts.AddRange(q.refModPart()); }
            foreach (var part in parts)
            {
                var tokens = ParseTreeWalk.SelfAndDescendants(part).OfType<Antlr4.Runtime.Tree.ITerminalNode>().Select(t => t.Symbol).ToList();
                for (int i = 0; i < tokens.Count; i++)
                {
                    if (!SubscriptBinder.IsNameToken(tokens[i])) continue;
                    var written = WrittenQualifiedName.Of(tokens, i, SubscriptBinder.IsNameToken, out int last);
                    if (names.DataItemNamed(written) is { } named) yield return (named.CobolName ?? "FILLER", named);
                    else if (names.ResolveIndexName(written, tokens[i]) is { Outcome: IndexRefOutcome.Resolved, Decl: { } index })
                        yield return (index.Name, index.Table);
                    i = last;
                }
            }
        }
    }

    /// <summary>The DEFAULT and DESTINATION clauses <paramref name="item"/>'s entry wrote, and how many containment levels out that entry is
    /// declared: 0 for this unit's own entry, n for an entry of its n-th container (a GLOBAL record a contained program validates,
    /// §2023:13.18.27.4 GR2), whose clauses are that container's (<see cref="InheritedGlobals.ValidationClauses"/>).</summary>
    private (ValidationClauses? Clauses, int Depth) ClausesOf(DataItem item)
    {
        if (ctx.Data.State.Clauses.ValidationClausesOf(item) is { } own) return (own, 0);
        foreach (var (facts, depth) in ctx.Data.State.Inherited.ValidationClauses)
            if (facts.ValidationClausesOf(item) is { } inherited) return (inherited, depth);
        return (null, 0);
    }

    /// <summary>For a clause a container's entry wrote (<paramref name="depth"/> levels out): the first name in <paramref name="dref"/>,
    /// resolved here, that a declaration NEARER than the container holds, or null. The clause names what its own program sees; a name
    /// declared nearer than <paramref name="depth"/> is a different item that hides it here (§2023:8.4.6.2.1 GR3a), while every
    /// declaration at the container's depth or beyond is the one the container itself names (nearest first in both).</summary>
    private string? NearerDeclaration(Core.DataReferenceContext dref, DataItem resolved, int depth)
    {
        var forest = ctx.Data.State.Forest;
        if (forest.DeclaringDepth(resolved) < depth) return resolved.CobolName ?? "FILLER";
        return NamesInPositions(dref).Where(n => forest.DeclaringDepth(n.Item) < depth).Select(n => n.Name).FirstOrDefault();
    }

    /// <summary>The rule the edition in force numbers, designated for a message (the facility begins at 2002, so no 1985 rule exists).</summary>
    private string Rule(string y2002, string y2014, string y2023) =>
        EditionInfo.Designated(ctx.Edition.Edition.Cite("", y2023, y2002: y2002, y2014: y2014));

    /// <summary>The subject of an entry as an operand: the item, at occurrence 1 of every table it lies in.</summary>
    private Place? SubjectPlace(DataItem item) =>
        ctx.Refs.Places.PlaceForItem(item, [.. Enumerable.Repeat<Position>(new PositionConstant(1), item.SubscriptArity)]);

    /// <summary>The DEFAULT clause's explicit value (§2002:13.16.16.3 GR2): literal-1, or identifier-1 as a sending operand; null for DEFAULT NONE
    /// (GR4, "NONE" being a context-sensitive word of the clause, §2023:8.10) and for an identifier the resolver reported.</summary>
    private BoundOperand? DefaultSender(Core.ValidateDefaultClauseContext d)
    {
        if (d.literal() is { } lit) return host.Expr.LiteralOperand(lit);
        if (IsNone(d)) return null;
        // A constant-name or symbolic-character stands where literal-1 does (§2023:13.10.3 SR2; kb/Work PB780), asked FIRST as every procedure
        // operand asks it (ExpressionBinder.FieldOperand).
        if (host.Expr.LiteralAliasOperand(d.dataReference()) is { } alias) return alias;
        return host.Expr.ResolveSending(d.dataReference()).PlaceOrReported(ctx.Edition) is { } p ? new BoundFieldOperand(p) : null;
    }

    /// <summary>DEFAULT NONE (§2002:13.16.16.1): the context-sensitive word (§2023:8.10), which the grammar reads as a one-word data reference.</summary>
    private bool IsNone(Core.ValidateDefaultClauseContext d) =>
        d.dataReference() is { } r && ctx.CobolWords.Is(r.GetText(), "NONE");   // a >>COBOL-WORDS synonym of NONE included (§2023:7.3.10.4 GR2)

    /// <summary>Bind <c>VALIDATE { identifier-1 } …</c> (§2023:14.9.50.2).</summary>
    public BoundStatement Bind(Core.ValidateFacilityStatementContext v)
    {
        var members = new List<BoundStatement>();
        foreach (var dref in v.dataReference())
            if (BindOperand(dref) is { } node) members.Add(node);
        return BoundImplicitSeries.Of(members);
    }

    /// <summary>One identifier-1: screened, then expanded into its elements. Null when the operand was refused (the diagnostic is reported).</summary>
    private BoundValidate? BindOperand(Core.DataReferenceContext dref)
    {
        if (ScreenValidateOperand(dref) is not { } place) return null;
        string written = WrittenSource.Of(dref);
        if (PlaceCursor.Over(place) is not { } cursor)
        {
            Unbuilt(written, "its storage form is one this stage cannot reach");
            return null;
        }
        var steps = new List<ValidateStep>();
        return Expand(cursor, steps, new Operand(place, written), OccurrenceKey(place)) ? new BoundValidate(place, steps) : null;
    }

    /// <summary>identifier-1 as resolved and as written: what the expansion reports against and what GR9 and GR10 compare storage with.</summary>
    private readonly record struct Operand(Place Place, string Written);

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

    /// <summary>The next per-occurrence loop counter of the unit, by its identity (kb/Work PB4321): the backend names it.</summary>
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
    /// data locations to more than one set of checks" (the PRESENT WHEN clause, stage S4, selects among them). A table is a loop over its
    /// occurrences (GR7 b). False when part of the operand is one this stage does not build (reported as COBOL7363).</summary>
    private bool Expand(PlaceCursor cur, List<ValidateStep> steps, Operand operand, IReadOnlyList<Position>? key)
    {
        var item = cur.Item;
        string written = operand.Written;
        if (item.IsElementary)
        {
            if (item.Pic is { } pic && ItemCategory.IsEditedCategory(pic))
            {
                // §2023:14.9.50.4 GR6 a: the check against the PICTURE of an edited item is not built (design section 6, S4); passing it
                // as valid would report a record the standard calls invalid, so the operand is refused.
                Unbuilt(written, $"the edited item '{item.CobolName ?? "FILLER"}' has a format check this stage does not build");
                return false;
            }
            var place = cur.ToPlace();
            if (!OperandClassScreen.IsIn(place, ElementClasses)) return true;
            return AddElement(steps, place, FormatTest(place, item), operand);
        }
        if (!item.IsGroup) return true;
        // A group is an element of its own when its entry wrote a DESTINATION clause (stage two); it precedes its subordinates, in definition order.
        if (!AddElement(steps, cur.ToPlace(), format: null, operand)) return false;
        foreach (var child in item.Children)
        {
            if (!(child.IsGroup || child.IsElementary) || child.Renames is not null) continue;   // no storage of its own (a 66-level entry)
            string name = child.CobolName ?? "FILLER";
            if (!child.IsTable)
            {
                if (ChildCursor(cur, child, key) is not { } childCursor)
                {
                    Unbuilt(written, $"the storage of '{name}' is one this stage cannot reach");
                    return false;
                }
                if (!Expand(childCursor, steps, operand, key)) return false;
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
            var body = new List<ValidateStep>();
            if (!Expand(element, body, operand, inner)) return false;
            if (body.Count > 0) steps.Add(new ValidateLoop(v, count, body));
        }
        return true;
    }

    /// <summary>Add the element at <paramref name="place"/> with its stage-one test <paramref name="format"/> (null when every content suits it) and,
    /// when its entry wrote a DESTINATION clause, its stage two (§2002:14.8.46.3 GR6 b; kb/Work PB5577). An element with neither takes no stage and is
    /// left out. False when the element is one this stage does not build or breaks GR9 or GR10 (reported).</summary>
    private bool AddElement(List<ValidateStep> steps, Place place, BoundCondition? format, Operand operand)
    {
        var item = place.Item;
        var (declared, depth) = ClausesOf(item);
        if (declared is not { Destination: { } destination } clauses || _refusedClauses.Contains(item))
        {
            if (format is not null) steps.Add(new ValidateElement(place, format));
            return true;   // no stage two, or a clause ScreenClauses refused under the failed compile
        }
        string name = item.CobolName ?? "FILLER";
        using var declaring = InDeclaringElement(item);
        if (item.IsGroup && VariableLengthCompatibility.IsVariableLength(item))
        {
            // The default temporary of a variable-length group would need the extent stage one fixes (GR7 c), which S4 holds.
            Unbuilt(operand.Written, $"the variable-length group '{name}' has a DESTINATION clause, whose default this stage does not build");
            return false;
        }
        var receivers = new List<Place>();
        foreach (var dref in destination.dataReference())
        {
            if (host.Expr.ResolveReceiving(dref) is not { } receiver) return true;   // reported by ScreenClauses' resolution
            if (depth > 0 && NearerDeclaration(dref, receiver.Item, depth) is { } hidden)
            {
                UnbuiltHidden(operand, name, "DESTINATION", hidden);
                return false;
            }
            // GR9: stage two never changes the operand it distributes. "The data item referenced by identifier-1", as subscripted, against the
            // data item the clause specifies, as subscripted: refused only where the overlap is certain at compile time (two occurrences of
            // one table are disjoint; kb/Work PB5577 review R1-2).
            if (StorageExtent.CertainlyOverlap(receiver, operand.Place))
            {
                ctx.Edition.Error(DiagnosticCatalog.ValidateOperandOverlap,
                    $"VALIDATE '{operand.Written}': the DESTINATION clause of '{name}' names '{WrittenSource.Of(dref)}', which '{operand.Written}' contains "
                    + "or overlaps; the data item referenced by identifier-1 shall not contain or overlap any data item specified in a DESTINATION clause "
                    + $"contained in or subordinate to the description of identifier-1 ({Rule("§2002:14.8.46.3 GR9", "§2014:14.9.46.3 GR9", "§2023:14.9.50.4 GR9")})");
                return false;
            }
            receivers.Add(receiver);
        }

        // Stage one's default value (§2002:13.16.16.3 GR2, GR3), held in a temporary of the item's description: "The data item itself remains
        // unchanged", and the receivers take it by the MOVE rules as they would take the item. DEFAULT NONE moves nothing (GR4).
        BoundMove? fromClause = null;
        BoundInitialize? initialize = null;
        Place? held = null;
        if (clauses.Default is not { } d || !IsNone(d))
        {
            var temp = ctx.Data.Temps.Create(item, "__VALDEF-", "__valdef", name);
            if (ctx.Refs.Places.ResolveItem(temp) is not { } tempPlace)
            {
                Unbuilt(operand.Written, $"the default value of '{name}' has a storage form this stage cannot hold");
                return false;
            }
            held = tempPlace;
            if (clauses.Default is { } explicitDefault)
            {
                if (DefaultSender(explicitDefault) is not { } sender) return true;   // reported by ScreenClauses
                if (depth > 0 && sender is BoundFieldOperand { Place: var named } && explicitDefault.dataReference() is { } defaultRef
                    && NearerDeclaration(defaultRef, named.Item, depth) is { } hidden)
                {
                    UnbuiltHidden(operand, name, "DEFAULT", hidden);
                    return false;
                }
                if (sender is BoundFieldOperand { Place: var from } && StorageExtent.CertainlyOverlap(from, operand.Place))
                {
                    // GR10's exception, a DEFAULT clause that follows the description of the item it names inside identifier-1, reads that item's
                    // OWN default when one is established (§2002:13.16.16.3 GR1: "any subsequent reference ... uses the default value"): stage S4's.
                    if (Follows(item, from.Item, operand.Place.Item))
                        Unbuilt(operand.Written, $"the DEFAULT clause of '{name}' names '{from.Item.CobolName ?? "FILLER"}', an element of the operand, "
                            + "whose own default this stage does not read");
                    else
                        ctx.Edition.Error(DiagnosticCatalog.ValidateOperandOverlap,
                            $"VALIDATE '{operand.Written}': the DEFAULT clause of '{name}' names '{from.Item.CobolName ?? "FILLER"}', which "
                            + $"'{operand.Written}' contains or overlaps, and the clause does not follow that item's description within the subordinate "
                            + $"items of identifier-1 ({Rule("§2002:14.8.46.3 GR10", "§2014:14.9.46.3 GR10", "§2023:14.9.50.4 GR10")})");
                    return false;
                }
                fromClause = host.Move.BindMoveOf(sender, [tempPlace], ImplicitMovePhrase.ValidateDefault with { ValidityAskedByStatement = true });
            }
            else
                initialize = host.Init.BindImplicitDefault(tempPlace);
        }

        // GR6: "moved to the data item referenced by each identifier-1 in the order specified, according to the rules for the MOVE statement" - one
        // move per receiver, so each is identified immediately before its store (§2023:14.9.25.4 GR1) and no sending value is frozen ahead of the
        // statement's loops.
        var phrase = ImplicitMovePhrase.ValidateDestination with { ValidityAskedByStatement = true };
        var fromActual = receivers.Select(r => host.Move.BindMoveOf(new BoundFieldOperand(place), [r], phrase)).ToList();
        var fromDefault = held is null ? null : receivers.Select(r => host.Move.BindMoveOf(new BoundFieldOperand(held), [r], phrase)).ToList();
        steps.Add(new ValidateElement(place, format, fromClause, initialize, DefaultApplies(place, item, format, none: held is null), fromActual, fromDefault));
        return true;
    }

    /// <summary>A container's clause whose operand a nearer declaration hides here: resolving it in the container's own scope from a contained
    /// program is not built, so the operand is refused by name (COBOL7363) rather than distributed to the item the name finds here.</summary>
    private void UnbuiltHidden(Operand operand, string name, string clause, string hidden) =>
        Unbuilt(operand.Written, $"the {clause} clause of '{name}' is written in a containing program and names '{hidden}', which a nearer "
            + "declaration hides here; this stage does not resolve the clause in its own program's scope");

    /// <summary>Whether <paramref name="subject"/>'s entry follows <paramref name="named"/>'s within the subordinate items of
    /// <paramref name="operand"/> (§2002:14.8.46.3 GR10's exception): both are below it and the named item is defined first.</summary>
    private static bool Follows(DataItem subject, DataItem named, DataItem operand) =>
        IsWithin(named, operand) && IsWithin(subject, operand) && named.Uid < subject.Uid;

    private static bool IsWithin(DataItem item, DataItem group)
    {
        for (DataItem? x = item; x is not null; x = x.Parent) if (ReferenceEquals(x, group)) return true;
        return false;
    }

    /// <summary>§2002:13.16.16.3 GR1's circumstance, the test stage two reads per occurrence (the operand's content does not change between the two
    /// stages, GR9): a) an elementary item that is invalid on format, or of usage display or national and all spaces; b) an alphanumeric or
    /// strongly-typed group whose subordinate elementary items are all of usage display, all spaces and none invalid on format; c) a national group
    /// whose subordinate elementary items all contain spaces. A space is valid on format for an alphanumeric or alphabetic item and invalid for a
    /// numeric or boolean one, so b) holds exactly for a group of alphanumeric and alphabetic display items that contains all spaces. With DEFAULT
    /// NONE (<paramref name="none"/>) the circumstance is GR4's own: "if the data item contains all spaces or the data item is elementary and is
    /// found to be invalid on format, any DESTINATION clause specified for the data item is ignored", so a group that contains all spaces whatever its
    /// subordinates. Null when the circumstance cannot arise.</summary>
    private static BoundCondition? DefaultApplies(Place place, DataItem item, BoundCondition? format, bool none)
    {
        BoundCondition AllSpaces() => new BoundRelational(new BoundFieldOperand(place), "==", new BoundFigurative('S'));
        if (item.IsGroup)
        {
            if (item.GroupUsage is GroupUsage.Bit) return null;
            if (none || item.GroupUsage is GroupUsage.National) return AllSpaces();   // GR4; c)
            return Elementaries(item).All(e => e.Pic is { Usage: Usage.Display, Category: PicCategory.Alphanumeric }) ? AllSpaces() : null;   // b)
        }
        BoundCondition? invalid = format is null ? null : new BoundNot(format);
        BoundCondition? spaces = item.Pic is { Category: PicCategory.Alphanumeric or PicCategory.National, Usage: Usage.Display or Usage.National }
            ? AllSpaces() : null;   // a), for the categories a space is valid in; a numeric or boolean all-spaces item is invalid on format
        return (invalid, spaces) switch
        {
            (null, null) => null,
            ({ } i, null) => i,
            (null, { } sp) => sp,
            ({ } i, { } sp) => new BoundLogical("||", [i, sp]),
        };
    }

    private static IEnumerable<DataItem> Elementaries(DataItem group) =>
        group.Children.Where(c => c.Renames is null).SelectMany(c => c.IsGroup ? Elementaries(c) : c.IsElementary ? [c] : Enumerable.Empty<DataItem>());

    /// <summary>Stage one's test for one elementary item (§2023:14.9.50.4 GR6 a: "compatibility with the PICTURE, SIGN, and USAGE clauses"): the content
    /// a numeric item holds is a number (the numeric class test, §2023:8.8.4.4.4 GR3n), an alphabetic item holds only letters and spaces (GR3 b) and a
    /// boolean item only 0 and 1 (GR3 e). Null for an item every content suits.</summary>
    private static BoundCondition? FormatTest(Place place, DataItem item)
    {
        if (item.Pic is not { } pic) return null;
        char? kind = pic.Category switch
        {
            PicCategory.Numeric when pic.IsClassNumeric => 'N',
            PicCategory.Boolean => 'B',
            PicCategory.Alphanumeric when pic.IsAlphabetic => 'A',
            _ => null,
        };
        return kind is { } k ? new BoundClassCondition(new BoundFieldOperand(place), k, Negated: false) : null;
    }

    private void Unbuilt(string written, string why) =>
        ctx.Edition.Error(DiagnosticCatalog.ValidateOperandUnbuilt,
            $"VALIDATE '{written}': {why}; the VALIDATE facility is built in stages (docs/rearchitecture/DESIGN-validate-facility.md section 6) and a "
            + "validation of part of the operand would report as valid a record the standard calls invalid (ISO §2023:14.9.50.4 GR7)");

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
            ctx.Edition.Error(DiagnosticCatalog.ValidateOperandForm,
                $"VALIDATE '{written}' — identifier-1 shall not be reference-modified (ISO §2023:14.9.50.3 SR1)");
            ok = false;
        }

        // An unresolvable reference was reported by the resolver (an undefined name, a subscript on a non-table item). A shape the
        // resolver DEFERS is reported here, never dropped (kb/Work PB6395): the statement is a series of implicit VALIDATEs (GR3)
        // and a member left out of it would validate the others and skip this one, so it fails the compile like every other
        // part of an operand this stage cannot validate. A special register is no "data item described in the file, linkage,
        // local-storage, or working-storage section" (SR1), so that deferral is SR1's refusal; a reference-modified operand
        // (SR1's second sentence, reported above) is not reported twice.
        var answer = host.Expr.ResolveSending(dref);
        if (ok && answer.Outcome == RefOutcome.Deferred && answer.Shape == DeferredShape.UnroutedSpecialRegister)
        {
            ctx.Edition.Error(DiagnosticCatalog.ValidateOperandForm,
                $"VALIDATE '{written}' — identifier-1 is a special register, and it shall reference a data item described in the "
                + "file, linkage, local-storage, or working-storage section (ISO §2023:14.9.50.3 SR1)");
            return null;
        }
        if ((ok ? answer.PlaceOrReported(ctx.Edition) : answer.Place) is not { } place) return null;

        if (place.DenotedItem is not { } item) return null;   // a reference-modified place: SR1 spoke above

        if (item.Section is null)
        {
            ctx.Edition.Error(DiagnosticCatalog.ValidateOperandForm,
                $"VALIDATE '{written}' — identifier-1 shall reference a data item described in the file, linkage, "
                + "local-storage, or working-storage section (ISO §2023:14.9.50.3 SR1)");
            ok = false;
        }

        if (!OperandClassScreen.Screen(ctx.Edition, OperandPositions.ValidateIdentifier, place, written)) ok = false;

        if (item.Level == 66)
        {
            ctx.Edition.Error(DiagnosticCatalog.ValidateOperandDescription,
                $"VALIDATE '{written}' — identifier-1 shall not reference a 66-level entry (ISO §2023:14.9.50.3 SR4)");
            ok = false;
        }

        if (item.IsAnyLength)
        {
            ctx.Edition.Error(DiagnosticCatalog.ValidateOperandDescription,
                $"VALIDATE '{written}' — identifier-1 shall not be described with the ANY LENGTH clause "
                + "(ISO §2023:14.9.50.3 SR5)");
            ok = false;
        }

        return ok ? place : null;
    }
}
