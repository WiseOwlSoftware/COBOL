// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Frontend.Parsing;

using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;


namespace WiseOwl.Cobol.Compiler.Binding;

using Core = CobolParserCore;

/// <summary>
/// Resolves a written data reference to a <see cref="Place"/>: the single entry point every verb uses to
/// turn a COBOL operand into a typed C# lvalue. The work has two phases:
/// <list type="number">
///   <item><b>Syntactic decomposition</b> (<see cref="ReadWritten"/>): <c>cobolWord dataReferenceSuffix*</c> is read into a
///         <see cref="WrittenReference"/>, the base word followed by its OF/IN qualifiers, subscript lists
///         (<c>subscriptPart</c>), reference modifiers (<c>refModPart</c>) and property objects.</item>
///   <item><b>Semantic resolution</b>: the (optionally qualified) name is resolved to a <see cref="DataItem"/>, the
///         subscripts are bound to positions, and the place is built with each subscript attached to
///         its OCCURS level (outer→inner).</item>
/// </list>
/// The answer is a closed <see cref="RefResolution"/> (a place, a reported refusal, or a deferred shape), so a
/// reference that cannot be resolved is never silently mis-bound.
/// <para><b>This type is the funnel, and the rules live in the parts it composes</b>:
/// <see cref="Names"/> (§2023:8.4.2.2 qualification), <see cref="Subscripts"/> (§2023:8.4.2.3),
/// <see cref="Positions"/> (the ordinal-position binder subscripts and reference modifiers share), <see cref="RefMods"/> (§2023:8.4.3.3), <see cref="ObjectProperties"/> (§2023:8.4.3.9),
/// <see cref="Counters"/> (the REPORT SECTION sum counters, §2023:13.18.54.4 GR5) and <see cref="Places"/> (the model-layer item-to-Place
/// builder). What stays here is the order they are asked in (the one identification step <c>Identify</c>), the entries that
/// answer a <see cref="RefResolution"/> or an ADDRESS OF operand, and the register views that are no data item (CAPACITY,
/// EXCEPTION-OBJECT, DEBUG-ITEM).</para>
/// <para><b>What a resolution sees and may do is fixed when the resolver is constructed</b>, so neither it nor a part holds
/// anything a caller sets, saves or restores; what one resolution finds out on its way (a position whose own operand is
/// deferred) is a value its readers return:</para>
/// <list type="bullet">
///   <item>The statement site (<see cref="Site"/>, <see cref="IStatementSite"/>) is a constructor argument: a procedure
///         resolver is constructed with the statement binder that owns it, a data-division resolver with none.</item>
///   <item>The report site (<see cref="ReportSite"/>) and the table a SEARCH's WHEN phrase is read for (<see cref="SearchedTable"/>) are those of
///         the resolver constructed for the clause or the phrase (<see cref="At"/>, <see cref="Naming"/>). The binder of the
///         clause puts it in force for the span of the binding (<c>BinderContext.Resolving</c>).</item>
///   <item>A probe is a second construction of the funnel over the same site and the same report ledger
///         (<see cref="Prober"/>), whose parts are its own, so <see cref="Probing"/> is a constant of the object every
///         part holds: <see cref="Probe"/> and every other speculative ask go to the prober, and a COMMIT asked while
///         probing goes back to the committer, no flag is ever saved, set or restored.</item>
///   <item>One report per written reference is one ledger (<see cref="ReferenceReports"/>), and a probe reports
///         nothing by construction (<see cref="ReportOnce(WrittenReference, ReferenceReportRule)"/> answers false on the prober).</item>
/// </list>
/// </summary>
public sealed class ReferenceResolver
{
    private readonly DataBinder _data;

    /// <summary>The committing resolver of this pair (this one, unless this is its <see cref="Prober"/>).</summary>
    private readonly ReferenceResolver _committer;

    /// <summary>A resolver over <paramref name="data"/> for the statement binder <paramref name="site"/>, or (when
    /// <paramref name="site"/> is null) a DATA-division resolver, which no statement owns (a VALUE operand, a clause
    /// operand, the place table of a bound unit). Its <see cref="Prober"/> is constructed with it.</summary>
    internal ReferenceResolver(DataBinder data, IStatementSite? site) : this(data, site, new ReferenceReports(), new PlaceBuilder(data), default, null) { }

    private ReferenceResolver(DataBinder data, IStatementSite? site, ReferenceReports reports, PlaceBuilder places, ReportSite reportSite,
        EnclosingOccurrenceReading? searchedTable)
    {
        _data = data;
        Site = site;
        Reports = reports;
        Places = places;
        ReportSite = reportSite;
        SearchedTable = searchedTable;
        _committer = this;
        Prober = new ReferenceResolver(this);
    }

    /// <summary>The probing twin of <paramref name="committer"/>: the same binder, sites, report ledger and place builder, its other parts its own.</summary>
    private ReferenceResolver(ReferenceResolver committer)
    {
        _data = committer._data;
        Site = committer.Site;
        Reports = committer.Reports;
        Places = committer.Places;
        ReportSite = committer.ReportSite;
        SearchedTable = committer.SearchedTable;
        _committer = committer;
        Prober = this;
        Probing = true;
    }

    /// <summary>The statement this resolver resolves for (<see cref="IStatementSite"/>), or null for a data-division
    /// resolver: then a position the direct walk cannot read is a deferral (<see cref="SegmentFailure"/>), a reference
    /// modifier's length is not pinned, EC-BOUND-REF-MOD checking reads as not enabled, and an object property whose
    /// object no word spells is no property.</summary>
    internal IStatementSite? Site { get; }

    /// <summary>The probing construction of this funnel (itself, on the prober): the resolver every speculative ask goes
    /// through (<see cref="Probe"/>, <see cref="ProbeDeclaration"/>, the object-property sniffs).</summary>
    internal ReferenceResolver Prober { get; }

    /// <summary>The ONE-REPORT-PER-REFERENCE ledger this resolver and its <see cref="Prober"/> share.</summary>
    internal ReferenceReports Reports { get; }
    /// <summary>Resolve <paramref name="reference"/> to a <see cref="RefResolution"/>, the demanding form: a name that
    /// identifies no declared item reports <c>COBOL1639</c> (§2023:8.4.2.1: "a statement shall contain a reference that uniquely identifies that resource").
    /// A shape that is legal but not built (a special register the caller should have routed, an unsupported
    /// shape) is answered as deferred rather than reported as an error here. A caller asking "is this a data
    /// item?" with a legal alternative on no (the SET format sniffs, the INVOKE class-name receiver, the
    /// boolean/float reroutes) reads <see cref="Probe"/> instead.</summary>
    internal RefResolution Resolve(WrittenReference reference) => ResolveImpl(reference, report: true);

    /// <summary>The speculative form of <see cref="Resolve"/>: identical resolution, but a name that identifies
    /// no item returns null silently, for type-discriminating probes whose null arm continues to a legal
    /// alternative reading (INVOKE's class-name receiver, SET's format sniffs, EXCEPTION-OBJECT, the
    /// boolean-operand predicate that is documented diagnostic-free). Never use it where a data item is
    /// required, because it says nothing when the name is wrong.
    /// <para>It returns a sniff, not a <see cref="Place"/>, on purpose: a probe's place is unscreened and must not enter
    /// the bound tree. Everything <see cref="Probing"/> suppresses to keep a probe free of side effects would be
    /// missing from a committed bind, among it the §2023:8.8.1.1 position screen, the §2023:13.18.38.3 SR7 index-name
    /// screen and the activation of a function written in a subscript.
    /// A caller that has finished discriminating asks <see cref="Resolve"/> for the Place that enters the tree,
    /// which is the pattern <c>SetLocaleBinder.BindSetLocale</c> uses.</para>
    /// <para>It answers what the item is, so a refused description has no answer: null, as for a name that identifies nothing. A
    /// caller that finds "not an object reference", "not a pointer" or "not a condition" from a probe reports it, and an entry whose
    /// PICTURE, TYPE or SAME AS clause was refused (<see cref="PicInfo.IsPlaceholder"/>) gives nothing to find it from; on null the caller
    /// goes on to <see cref="Resolve"/>, which answers for the entry (<see cref="Described"/>). A caller that asks only which KIND OF NAME
    /// was written asks <see cref="NamedItem"/>.</para></summary>
    internal ProbeResult? Probe(WrittenReference reference) =>
        ResolveImpl(reference, report: false).Place is { Item.IsUndescribed: false } p
            ? new ProbeResult(p.Item, p is RefModPlace rm ? rm.Category : p.Item.OperandPic?.Category,
                SectionDataItem.NonSectionKind(_data.Edition.Edition, p))
            : null;

    /// <summary>The data item <paramref name="reference"/> names, whether or not its description was refused, or null when it names none:
    /// the probe of a caller whose question is the NAME'S (is this word a data item, or a class-name, a program-prototype-name, an
    /// exception-name?) or the item's identity and place in its record. It is no description: a caller that asks the class,
    /// category or usage of the operand asks <see cref="Probe"/>. A reference that is itself in error (the number of its subscripts, a refused reference modifier) names its
    /// item all the same: the caller goes on to <see cref="Resolve"/>, which reports that error, never that the word names nothing.</summary>
    internal DataItem? NamedItem(WrittenReference reference) => ResolveImpl(reference, report: false).Place?.Item ?? ProbeDeclaration(reference);

    /// <summary>The <see cref="DataItem"/> a written data reference names, asked silently: the §2023:8.4.2.2
    /// lookup <see cref="Resolve"/> performs, with the declaration and nothing built from it, no
    /// <see cref="Place"/>, no shape screen, no COBOL1639 on a name that identifies nothing. For a caller whose
    /// question is about the declaration (what USAGE does this item carry?) and whose format has a legal reading on
    /// which the name is no data item at all; the SEND statement's TO operand (a message-server-name-1 in
    /// Format 1, a message-tag data-name-2 in Format 2, §2023:14.9.38.2), the SET statement's scaled-sender screen and the
    /// lookups of the debugging declaratives are such callers. Null for a special register, a name nothing declares and an ambiguous reference.</summary>
    internal DataItem? ProbeDeclaration(WrittenReference reference)
    {
        if (WrittenQualifiedName.Of(reference) is not { } written) return null;   // a special register, or no name
        return Prober.Names.DataItemNamed(written);
    }

    /// <summary>The one own-item test: does the referring element itself describe an item that
    /// <paramref name="reference"/> names, either a data item (<see cref="Probe"/>) or a constant-name (a bare word only,
    /// <see cref="ConstantEntryBinder.ConstantOf"/>)? A contained program or a method sees the SPECIAL-NAMES and REPOSITORY
    /// names its container declares, and "a source element's reference to such a name, even when it is a different
    /// type of user-defined word, is to the item which that source element describes" (§2023:8.4.6.1). So every position
    /// whose format admits both an inherited configuration-section name and an operand asks this first, and takes
    /// the configuration-section reading (which records the §2023:8.3.2.2 use) only on a false answer. Both halves are
    /// needed: a constant-name "may be used anywhere that a format specifies a literal of the class and category of
    /// constant-name-1" (§2023:13.10.3 SR2), and a constant is no data item, so a probe alone misses it (the round-2
    /// review finding: an own <c>01 LVL CONSTANT AS 1</c> in STANDARD-COMPARE's argument-4 position was claimed as
    /// the inherited ordering-name). Diagnostic-free, like <see cref="Probe"/>.</summary>
    internal bool DescribesOwnItem(WrittenReference reference) =>
        _data.Constants.ConstantOf(reference) is not null || NamedItem(reference) is not null;

    /// <summary>What a <see cref="Probe"/> may tell its caller: the resolved <see cref="DataItem"/>, the
    /// operand category of the reference (§2023:8.4.3.3.4 GR6 for a reference-modified one, <see cref="RefModPlace"/>'s
    /// own reader, else <see cref="DataItem.OperandPic"/>, so a GROUP-USAGE group sniffs as
    /// the boolean / national operand it is), and, <paramref name="NonSectionKind"/>, what the reference is when
    /// it is not "a data item defined in the file, working-storage, local-storage, or linkage section" (the
    /// <see cref="SectionDataItem"/> question an activation's keyword-less argument asks before it chooses its
    /// passing mode). Deliberately not a <see cref="Place"/>: a probe is unscreened, so a place it
    /// produced must never reach the bound tree.</summary>
    public readonly record struct ProbeResult(DataItem Item, PicCategory? OperandCategory, string? NonSectionKind);

    /// <summary>True when a diagnostic has been emitted for <paramref name="reference"/> by this resolver: the
    /// receiving chokepoint reports an undiagnosed null itself (recognized-not-implemented shape).</summary>
    internal bool WasDiagnosed(WrittenReference reference) => Reports.WasReported(reference.Node);

    /// <summary>True on the probing construction (<see cref="Prober"/>), which is side-effect free. A
    /// probe is a type-discriminating sniff whose place is discarded after reading its item, so a probing resolver emits
    /// no diagnostics, registers no object-property temporary or operation (an orphan operation would make
    /// <c>OoWrapPropertyOps</c> prepend a GET that §2023:8.4.3.9.4 GR2 forbids, or reject a WITH NO GET property), and
    /// materializes no subscript into a temporary (a function-bearing subscript would bind, and later activate, twice).
    /// A constant of the object: a
    /// COMMIT asked while probing is asked of the committer (<see cref="ResolveImpl"/>), so nothing saves or restores it.</summary>
    internal bool Probing { get; }

    /// <summary>The one question a report asks first: may this resolution report about
    /// <paramref name="written"/> under <paramref name="rule"/>? False on the <see cref="Prober"/> (a probe never
    /// reports) and for a written reference already reported under the rule (one report per source node, even when a
    /// statement binder resolves the same node more than once); true exactly once otherwise. While no diagnostic is kept
    /// (<see cref="EditionContext.KeepsReports"/>) the ledger is asked and not written: the operand is bound again where its report is kept.</summary>
    internal bool ReportOnce(object written, ReferenceReportRule rule = ReferenceReportRule.Reference) =>
        !Probing && (_data.Edition.KeepsReports ? Reports.First(rule, written) : !Reports.Holds(rule, written));

    /// <summary><see cref="ReportOnce(object, ReferenceReportRule)"/> of a reference: the node it is written at is what is counted.</summary>
    internal bool ReportOnce(WrittenReference written, ReferenceReportRule rule = ReferenceReportRule.Reference) =>
        ReportOnce(written.Node, rule);

    /// <summary>The resolver of the references written at <paramref name="reportSite"/>: the same binder, statement site,
    /// report ledger and place builder.</summary>
    internal ReferenceResolver At(ReportSite reportSite) => new(_data, Site, Reports, Places, reportSite, SearchedTable);

    /// <summary>The resolver of the references of one WHEN phrase of a SEARCH, whose first reference to the table
    /// <paramref name="searched"/> asks about names the enclosing occurrence: the same binder, sites, report ledger and
    /// place builder.</summary>
    internal ReferenceResolver Naming(EnclosingOccurrenceReading searched) => new(_data, Site, Reports, Places, ReportSite, searched);

    /// <summary>Where a report-section name being bound is written (<see cref="NameTables.ReportSite"/>): the report whose REPORT SECTION
    /// clause operands are being bound, and the VARYING counters in scope, both null in the procedure division and everywhere else. A
    /// sum-counter reference is one of that report's (§2023:13.18.53.3 SR4, "defined in the current report"), so a name two
    /// reports share is unambiguous there. A VARYING counter "may be referenced only within the current entry or a subordinate entry"
    /// (§2023:13.18.64.3 SR2) and is no data item (§2023:13.18.64.4 GR1, "a temporary integer data item"), so every reader of
    /// a written NAME asks the symbol table with this site: the operand and expression binders through <c>ReportWriterBinder.VaryingExpr</c>,
    /// and the position binder, which is how a counter subscripts a source item (GR4's NOTE).</summary>
    internal ReportSite ReportSite { get; }

    /// <summary>What reads the enclosing occurrence a SEARCH's WHEN phrase names (<see cref="EnclosingOccurrenceReading"/>), or null when the
    /// references are of no such phrase.</summary>
    internal EnclosingOccurrenceReading? SearchedTable { get; }

    // ── The parts this funnel composes ──────

    private CounterResolver? _counters;

    /// <summary>The REPORT SECTION sum-counter references (<see cref="CounterResolver"/>).</summary>
    internal CounterResolver Counters => _counters ??= new(this, _data);

    private ObjectPropertyResolver? _objectProperties;

    /// <summary>The OBJECT PROPERTY references and object views (<see cref="ObjectPropertyResolver"/>).</summary>
    internal ObjectPropertyResolver ObjectProperties => _objectProperties ??= new(this, _data);

    private NameResolution? _names;

    /// <summary>The qualification lookups and their reports (<see cref="NameResolution"/>, ISO §2023:8.4.2.2).</summary>
    internal NameResolution Names => _names ??= new(this, _data);

    private RefModBinder? _refMods;

    /// <summary>Reference modification: the SR screens and the GR5 view (<see cref="RefModBinder"/>, ISO §2023:8.4.3.3).</summary>
    internal RefModBinder RefMods => _refMods ??= new(this, _data);

    /// <summary>The one ITEM-TO-PLACE builder (<see cref="PlaceBuilder"/>, a model-layer type), over the facts of this
    /// binding as they stand at the moment of each resolution. One object for the unit's resolver and every resolver made of it for a clause or a
    /// phrase, because a statement that fixes a table's number of occurrences (<see cref="PlaceBuilder.HoldingCounts"/>) fixes it for every
    /// reference it holds, whichever clause that is written in.</summary>
    internal PlaceBuilder Places { get; }

    private SubscriptBinder? _subscripts;

    /// <summary>Subscripts (<see cref="SubscriptBinder"/>, ISO §2023:8.4.2.3).</summary>
    internal SubscriptBinder Subscripts => _subscripts ??= new(this, _data);

    private PositionBinder? _positions;

    /// <summary>The ORDINAL-POSITION binder a subscript and a reference modifier's bounds both bind through
    /// (<see cref="PositionBinder"/>, ISO §2023:8.4.2.3.2 and §2023:8.4.3.3.3 SR4).</summary>
    internal PositionBinder Positions => _positions ??= new(this, _data);

    /// <summary>Resolve <paramref name="reference"/> as a COMMIT (<paramref name="report"/>) or a probe: each is asked of its own
    /// construction (<see cref="Prober"/>), so a commit nested inside a probe's site call commits.</summary>
    internal RefResolution ResolveImpl(WrittenReference reference, bool report) =>
        report ? _committer.ResolveHere(reference) : Prober.ResolveHere(reference);

    private RefResolution ResolveHere(WrittenReference reference)
    {
        bool report = !Probing;
        // Every diagnostic the resolution of a reference reports is about that reference, so it is positioned at the
        // reference's first token here, at the one chokepoint. Positioning here, not in each statement
        // binder, makes a multi-operand statement (`DISPLAY A` with a continuation line `B C`) report COBOL1639 for B and C
        // at their own line, with no verb's binder having to remember. A synthetic
        // reference with no token leaves the position standing (DiagnosticCursorAt.At).
        using var _ = _data.Edition.At(reference.Node);
        var answer = Described(reference, ResolveImplCore(reference, report));
        // A deferral goes on the ledger here, before any caller sees it: the statement
        // funnel announces it (COBOL1756) whatever the caller then does with the answer, a caller that
        // drops it (`.OfType<Place>()`) cannot make it silent. A probe records nothing.
        if (report && answer.Outcome == RefOutcome.Deferred) _data.Edition.NoteUnbuilt(answer.Feature);
        // A reference under or over an OCCURS DEPENDING on TABLE whose data-name-1 subscript runs steps evaluates them at each
        // reference (§2002:13.16.36.3 GR7), as operand evaluations of the statement that writes it, which takes the activation site
        // a RESUME lands after (§2023:14.9.33.4 GR2 a); ClauseOccurrenceBinder.BindClauseOccurrences).
        if (report && Site is not null && answer.Place is { } place)
        {
            if (_data.DataNameOccurrences.EvaluatedOdoItems.Contains(place.Item) || _data.DataNameOccurrences.IsUnderContainerTableEvaluatedAtReference(place.Item))
                _data.Procedure.OperandEvaluations.Advance(_data.Procedure.OperandEvaluations.Current.PlusClause());
        }
        return answer;
    }

    /// <summary>The non-place answer for a SEGMENT (subscript or reference-modifier) the renderer could not
    /// render: deferred when the resolver has no materializer (a data-division resolver) or the segment's own
    /// operand is deferred; otherwise reported, the materializer reports every segment it refuses
    /// (a segment that is not an arithmetic expression is not a subscript, ISO §2023:8.4.2.3.2).</summary>
    /// <param name="written">The reference as written.</param>
    /// <param name="deferred">Whether the reader of the segments answered that an operand of one is a deferred shape
    /// (<see cref="PositionBinder.BindPosition"/>).</param>
    internal RefResolution SegmentFailure(string written, bool deferred) =>
        Site is null ? RefResolution.Deferred(DeferredShape.SegmentWithoutStatement, written)
        : deferred ? RefResolution.Deferred(DeferredShape.DeferredSegmentOperand, written)
        : RefResolution.Refused(written);

    /// <summary>The non-place answer when <see cref="PlaceBuilder.PlaceForItem(DataItem, IReadOnlyList{Position}, out DataItem)"/> built no place: the entry whose
    /// declaration was refused (a rejected REDEFINES view, Tier D
    /// <see cref="RedefinesTier.Rejected"/>, or a subordinate of one; a level-66 RENAMES entry whose operands did not
    /// resolve). One mistake, one diagnostic: the refusal was reported at the declaration, and the
    /// reference is its consequence, so it reports nothing more. It answers for the statement through the refusal
    /// ledger (<see cref="EditionContext.NoteCauseReportedAtEntry(IEnumerable{object})"/>), which holds the entries
    /// whose screens reported; a refusal no entry of the declaration reported is left to the statement funnel's
    /// COBOL2362 net.</summary>
    private RefResolution ItemFailure(WrittenReference reference, DataItem refused)
    {
        if (ReportOnce(reference)) NoteRefusedItem(refused);
        return RefResolution.Refused(reference.Text);
    }

    /// <summary>The statement's answer where a data item it names by its description, and not through a written reference, has no place: the item's (or its REDEFINES
    /// area's) entry was refused where it is written, and <see cref="NoteRefusedItem"/> answers for that report.</summary>
    internal Bound.BoundStatement RefusedItem(params ReadOnlySpan<DataItem> items)
    {
        foreach (var item in items) NoteRefusedItem(item);
        return Bound.BoundRejected.Reported(_data.Edition);
    }

    /// <summary>Answer for a reference to <paramref name="item"/>, which has no place, with the report its entry drew (<see cref="RefusalEntriesOf"/>); an item no entry of
    /// which was reported is a compiler defect and is left to the statement funnel's COBOL2362 net.</summary>
    internal void NoteRefusedItem(DataItem item) => _data.Edition.NoteCauseReportedAtEntry(RefusalEntriesOf(item));

    /// <summary>No statement ever holds an operand whose description is a placeholder.
    /// Every rule a statement has is about the class, category, usage or size of its operands, and an entry whose PICTURE, TYPE
    /// or SAME AS clause was refused (<see cref="PicInfo.IsPlaceholder"/>) gives none of them. So the reference itself is answered here, once,
    /// as a reference to a refused declaration is (<see cref="ItemFailure"/>): <see cref="RefOutcome.Reported"/>, with the entry's report behind it. The
    /// type then does the rest: there is no <see cref="Place"/> for a statement binder to ask about, and it binds the refusal node it binds
    /// for an undefined name, so a statement added later obeys the rule without knowing it. The reference's own rules (its
    /// qualification, subscripts and reference modifier) were judged before this and keep their reports: they are rules about what the
    /// reference writes. A probe is answered with the item: it asks which kind of name was written, and a refused entry still declares a
    /// data item.</summary>
    private RefResolution Described(WrittenReference reference, RefResolution answer)
    {
        if (Probing || answer.Place is not { Item.IsUndescribed: true } place) return answer;
        if (ReportOnce(reference)) _data.Edition.NoteCauseReportedAtEntry(place.Item);
        return RefResolution.RefusedDescriptionOf(place, reference.Text);
    }

    /// <summary>The entries whose reported refusal leaves <paramref name="refused"/> without a place: for a view of a
    /// rejected REDEFINES class, every entry of the class's members (a clause screen reports at the redefining entry,
    /// COBOL0855 at the area, a placement screen at the leaf the area cannot carry); otherwise the entry itself.</summary>
    internal static IEnumerable<object> RefusalEntriesOf(DataItem refused) =>
        refused.Class is { Tier: RedefinesTier.Rejected } cls ? cls.Members.SelectMany(RecordTree.SelfAndDescendantsOf) : [refused];

    /// <summary>What <see cref="Identify"/> concluded about a written data reference: either a final
    /// <paramref name="Answer"/> (the name is no storage data item, a register, a sum counter, a refused reference,
    /// or the reference was refused) OR the data <paramref name="Item"/> the name identifies, with the
    /// reference's subscripts bound to <paramref name="IndexExprs"/> (every OCCURS level
    /// bound, §2023:8.4.2.3.3 SR3; empty for a property temp, whose subscripts were identifier-3's). Never both.</summary>
    private readonly record struct Identified(
        RefResolution? Answer, DataItem? Item, List<Position>? IndexExprs, Place? ImplicitPlace = null);

    private RefResolution ResolveImplCore(WrittenReference reference, bool report)
    {
        var id = Identify(reference, report, forAddressOf: false);
        if (id.Answer is { } answer) return answer;
        // What follows the identification is the place half: the item's place, then the reference-modification tail.
        var item = id.Item!;

        // Every named item takes the same tail, a level-66 RENAMES alias included. The alias's
        // place is built by PlaceForItem, the one item→place builder, and then meets the reference-modification
        // tail below like any other identifier, so that `RN(2:3)` creates ISO §2023:8.4.3.3.4 GR5's "unique data item that is a
        // subset of the data item referenced by identifier-1" and not the whole alias, and `RN(2:N)` with N = 0 raises
        // EC-BOUND-REF-MOD (§2023:7.3.23.3 GR1, directive omitted). That holds for the THROUGH form's RenamesPlace and the
        // no-THROUGH form's place of data-name-2.
        // An implicitly-defined name that is no storage item (DEBUG-CONTENTS) brings its own place; every other item's is built.
        DataItem refused = item;
        var inner = WrittenPlace(reference, id.ImplicitPlace ?? Places.PlaceForItem(item, id.IndexExprs!, out refused), report);
        if (inner is null) return ItemFailure(reference, refused);

        if (!reference.IsReferenceModified) return RefResolution.Resolved(inner, "");
        // identifier-1's description is the item its place stands for, not the name as written: for a no-THROUGH
        // RENAMES alias that is data-name-2, whose attributes §2023:13.18.45.4 GR1 makes data-name-1's own; for a
        // THROUGH alias it is the alias itself (an alphanumeric group item, GR2); for every other item the two
        // are the same item. The syntactic path, the data-division path (ResolveItemRefMod) and the resolved-place
        // path (RefModOf) all read it this way, so SR1 and the view are asked of one description.
        DataItem described = inner.Item;
        int preOpMark = _data.Procedure.PendingPreOps.Mark();   // the reference modifier's own pre-ops (function activations) start here
        if (RefMods.ReadScreenedRefMod(reference, described, out var refusal) is not { } spec) return refusal!;
        // §2023:14.6.4 steps 6 → 7: an occurs-depending group's length is evaluated before the reference modifier, so when
        // the modifier registered pre-ops (a function whose side effect may change the DEPENDING ON object) the length
        // is pinned ahead of them.
        if (_data.Procedure.PendingPreOps.AnyAfter(preOpMark) && Site is { } site
            && OdoDependence.ReadsDependingObject(inner))
            inner = site.FreezeOdoExtent(inner, preOpMark, reference.Node.Start.Line);
        return RefResolution.Resolved(RefMods.RefModView(described, inner, spec), "");
    }

    /// <summary>The one identification step of a written data reference, which every entry that
    /// resolves an <i>identifier</i> asks, so a screen added here reaches them all: <see cref="ResolveImplCore"/>
    /// (<see cref="Resolve"/> and <see cref="Probe"/>) takes the place half after it, and
    /// <see cref="ResolveForAddressOf"/> the ADDRESS OF half. The steps, in the order the name classes are asked: the
    /// special registers and the implicitly-defined names that are no storage item (CAPACITY register, EXCEPTION-OBJECT,
    /// DEBUG-ITEM, a REPORT SECTION sum counter), the §2023:8.4.3.3.3 SR3 reference-modification count, the §2023:8.4.2.2
    /// qualified or unqualified lookup with its one report (<see cref="NameResolution.ReportUnidentified"/>), the §2023:13.7.3 SR4 LINKAGE
    /// screen (<see cref="NameResolution.ScreenLinkageReference"/>) and the written subscripts (<see cref="SubscriptBinder.ReadSubscripts"/>).
    /// <para><paramref name="forAddressOf"/> is the one place the operand differs: §2023:8.4.3.11.3 SR1 admits only a data
    /// item of the file, working-storage, local-storage or linkage section, so an object-property or object-view
    /// chain (§2023:8.4.3.9, §2023:8.4.3.5) is not tried (it would synthesize a property temp, and register a pending
    /// §2023:8.4.3.9.4 operation, for an operand the caller must refuse) and a name that is one of those (the answer is a
    /// place, or a chain) draws the caller's own operand-shape refusal, not "not defined".</para></summary>
    private Identified Identify(WrittenReference reference, bool report, bool forAddressOf)
    {
        // The three answers. The written text is built only on a failure path.
        RefResolution Refused() => RefResolution.Refused(reference.Text);
        RefResolution Deferred(DeferredShape shape) => RefResolution.Deferred(shape, reference.Text);
        static RefResolution Resolved(Place place) => RefResolution.Resolved(place, "");
        static Identified Ends(RefResolution answer) => new(answer, null, null);
        // A special register, LINAGE-COUNTER (I-O control system, ISO §2023:8.4.3.14), LINE-/PAGE-COUNTER (Report
        // Writer control system, ISO §2023:8.4.3.15), is runtime-sourced, never a storage Place; the binder routes it
        // to BoundLinageCounterRef / BoundReportCounterRef (StatementBinder.ReportWriter.cs). The early return is
        // load-bearing for the qualified form (`LINAGE-COUNTER OF file`, `LINE-COUNTER OF report`): there
        // the leading word is the FILE-/report-name qualifier and would otherwise mis-resolve here as a base data-name.
        // LINAGE-COUNTER under a reference modifier is a character item and no register value: its place meets the
        // reference-modification tail like the DEBUG-ITEM members' below.
        if (reference.Whole is { } modified && modified.Register() is SpecialRegister.LinageCounter && reference.IsReferenceModified)
            return RefMods.ScreenRefModCount(reference.RefModCount, reference.Node, reference.Text) && Counters.ModifiedLinageCounter(modified) is { } counter
                ? new Identified(null, counter.RegisterItem, [], counter)
                : Ends(Refused());
        if (reference.Whole?.Register() is not (null or SpecialRegister.None)) return Ends(Deferred(DeferredShape.UnroutedSpecialRegister));
        // No base word outside a special register is a parse-error recovery node: the parser reported it.
        if (reference.Head is null) return Ends(Refused());
        // Its name and qualifiers as the symbol table keys them, the head word read off its token once, here, for every arm below.
        var named = reference.Name;
        string name = named.Name;

        // The OCCURS DYNAMIC CAPACITY register (ISO §2023:13.18.38.4 GR15 / §2023:8.5.1.9.1): an implicitly-
        // defined view over the owning dynamic table's current capacity, never a storage item, so it is not in
        // ByName and is resolved here (before ordinary name lookup) to a CapacityRegisterPlace whose Read() emits
        // {tablePath}.Capacity. The NAME identifies it outright (§2023:13.18.38.3 SR30 first sentence, "Data-name-3
        // shall not be defined elsewhere in the source element"), so every other question is a predicate over the
        // reference as written and belongs to this one screen, not to a fall-through.
        if (CapacityRegisterFor(reference, report) is { } capReg)
            return Ends(CapacityPlaceOf(reference, capReg) is { } capPlace ? Resolved(capPlace) : Refused());

        // The predefined object reference EXCEPTION-OBJECT (ISO §2023:8.4.3.6): §2023:8.4.3.6.3 SR2
        // ("EXCEPTION-OBJECT is implicitly described as class object and category object reference, as an external
        // data item, and as a universal object reference") so the STANDARD declares this name, no data
        // description entry does, and it is resolved here (before ordinary name lookup, the CAPACITY / DEBUG-ITEM
        // pattern) to a read-only view over the run unit's one instance (§2023:8.4.3.6.4 GR2).
        // It is resolved in the one resolver so every caller inherits it: a comparison, an INVOKE receiver and a
        // function argument alike, and the illegal `MOVE U TO EXCEPTION-OBJECT`.
        // The receiving half of SR1 is screened at the one receiving chokepoint (ReceivingOperandBinder.ResolveReceiving);
        // this arm is what makes the sending half legal source rather than a typo.
        // The predicate is <see cref="IsExceptionObjectRegister"/>: the one answer every caller asks for.
        if (IsExceptionObjectRegister(reference))
        {
            _data.Symbols.Entries.RecordExceptionObject(reference, report);
            return Ends(Resolved(new ExceptionObjectPlace(_data.State.Implicit.ExceptionObjectRegister)));
        }

        // The X3.23-1985 DEBUG-ITEM special register / member: an IMPLICITLY-defined read-only
        // view over the program-instance __dbgItem, not in ByName, so resolved here (before ordinary name lookup) to
        // a DebugRegisterPlace. Registered ONLY when a procedure-subject debugging declarative is active under WITH
        // DEBUGGING MODE (DebugRegisters empty otherwise → this never fires for a non-debug program). The unqualified,
        // unsubscripted form is covered, with or without a reference modifier: DEBUG-CONTENTS (1:12) is the reference
        // modification of an alphanumeric item like any other (§2023:8.4.3.3.3 SR1; X3.23-1985 USE FOR DEBUGGING general rule 10
        // describes DEBUG-CONTENTS as PICTURE X(n)), so the register's place meets the reference-modification
        // tail below. A qualified DEBUG-* falls through to the ordinary lookup.
        if (_data.State.Implicit.DebugRegisters.Count > 0 && reference.WritesOnlyModifiers
            && _data.Symbols.Identify(reference.Head, NameClasses.DebugRegister, report) is { Symbol: var dbg })
        {
            if (!RefMods.ScreenRefModCount(reference.RefModCount, reference.Node, name)) return Ends(Refused());
            if (Site is not null && reference.Whole is { } whole) _data.State.ResolvedOperands.RecordItem(whole, dbg.RegisterItem);   // the register, also where an entry takes its name in error
            return new Identified(null, dbg.RegisterItem, [], dbg);
        }

        // A report section sum counter (ISO §2023:13.18.54.4 GR5, the data-name after the level number names the
        // counter, not the printable item; GR12 permits procedure division statements to read and alter it): an
        // IMPLICITLY-defined view over the report engine's counter, not in ByName, so it is resolved here, the
        // CAPACITY-register pattern, to a ReportSumCounterPlace whose read/write are SumImage/SetSumImage.
        // Its qualifiers are the report group entries above it and, outermost, its report-name
        // (§2023:8.4.2.2.3 SR4; §2023:8.4.2.2.2 Format 1's file-report-qualifier). A repeating entry's
        // counter is a table and takes the ordinary subscripts.
        if (Counters.SumCounterFor(reference, report) is { } sumCounter) return Ends(sumCounter);


        // ISO §2023:8.4.3.3.3 SR3: "Identifier-1 shall not be a reference-modification format identifier." The
        // grammar cannot express this (dataReferenceSuffix* and qualification's own (subscriptPart|refModPart)*
        // both admit unlimited ref-mods), so it is counted (WrittenReference.RefModCount): `MOVE A (3:4)(2:2)` is rejected.
        if (!RefMods.ScreenRefModCount(reference.RefModCount, reference.Node, name)) return Ends(Refused());

        // A reference whose chain ends in a non-word object (SELF, SUPER, a view, a function, NULL) is never a data name.
        DataItem? item = reference.PropertyObject is not null ? null
            : Names.DataItemNamed(named);
        // §2023:8.4.3.1.2 Format 7: `property-name-1 OF identifier-3` is textually a qualified data
        // reference, so it legitimately fails normal qualification. ResolveObjectProperty splits the chain, identifier-3
        // takes the qualifiers and the subscripts (§2023:8.4.3.1.4 GR1a before d)), and synthesizes the §2023:8.4.3.9.4 GR1-GR3
        // temp; the rest of this method gives the temp the reference-modification tail (§2023:8.4.3.1.4 GR1g), which
        // §2023:8.4.3.9.3 SR5/SR6 permit on the property value. A view of a qualified data item written `A OF G AS C` arrives
        // here too, and is that view.
        bool objectProperty = false;
        if (item is null && forAddressOf)
        {
            // An ADDRESS OF operand is a data item of a section (§2023:8.4.3.11.3 SR1): a property or a view of one is not,
            // and trying it would register a pending §2023:8.4.3.9.4 operation for an operand the caller refuses. The
            // caller's own operand-shape refusal names the rule, so a chain stays silent here; any other name that
            // resolves to nothing is reported like every other identifier's.
            if (report && !ObjectProperties.IsObjectViewOfQualifiedItem(reference) && !ObjectProperties.IsObjectPropertyReference(reference))
                Names.ReportUnidentified(reference, named);
            return Ends(Refused());
        }
        if (item is null)
        {
            if (ObjectProperties.ViewOfQualifiedItem(reference, report) is { } viewOfItem) return Ends(viewOfItem);
            var (temp, final) = ObjectProperties.ResolveObjectProperty(reference);
            if (temp is { } property && report && Site is not null && reference.Whole is { } activation) _data.State.ResolvedOperands.RecordResult(activation, property);
            if (final is not null) return Ends(final);
            objectProperty = (item = temp) is not null;
        }
        if (item is null && Site is not null && ReturnCodeRegisterFor(reference, name) is { } returnCode)
        {
            if (report) _data.Edition.Extension(ExtensionIds.ReturnCode, ImplicitRegisters.ReturnCodeName);
            return Ends(Resolved(new ReturnCodePlace(returnCode)));
        }
        if (item is null)
        {
            // The name resolves to nothing: a typo or a mis-qualification, never a feature gap.
            // Every later null in this method is an unbuilt shape of a name that did resolve.
            if (report) Names.ReportUnidentified(reference, named);
            return Ends(Refused());
        }

        List<Position> indexExprs = [];   // a property temp has no OCCURS: the written subscripts were identifier-3's
        if (!objectProperty)
        {
            // The declaration this written reference names, recorded where the procedure binder decides it:
            // a post-bind reader asks the node, never the name again.
            if (Site is not null && reference.Whole is { } whole) _data.State.ResolvedOperands.RecordItem(whole, item);
            if (report) Names.ScreenLinkageReference(reference, item);
            if (Subscripts.ReadSubscripts(reference, item, out var subscripts) is { } subscriptFailure)
                return Ends(subscriptFailure);
            indexExprs = subscripts;
        }
        return new Identified(null, item, indexExprs);
    }

    /// <summary>The RETURN-CODE special register (the nonstandard extension <c>ExtensionIds.ReturnCode</c>) when <paramref name="reference"/> is that word and the
    /// source element gives the word no meaning of its own, or null. RETURN-CODE is no reserved word: a data item, a paragraph, a file or anything else a program declares
    /// under the name is the program's, so this is asked last, of a word every name class has answered no to.</summary>
    private DataItem? ReturnCodeRegisterFor(WrittenReference reference, string name) =>
        name == ReturnCodeKey && reference.IsBareWord && reference.Name is { } written
        && _data.Symbols.IdentifyDataName(written, report: false).Count == 0 && _data.Symbols.Declared.OtherThanData(name, [], _data.ActiveScope) is null
        && _data.Symbols.DataNames.RefusedScreenDeclarationOf(name) is null && _data.Symbols.Reports.RefusedEntriesOf(name).Count == 0
            ? _data.State.Implicit.ReturnCodeRegister(_data.TakeUid) : null;

    private static readonly string ReturnCodeKey = WiseOwl.Cobol.Runtime.CobolNames.UpperFold(ImplicitRegisters.ReturnCodeName);

    /// <summary>The place for an already-resolved <paramref name="item"/> using the subscripts of
    /// <paramref name="reference"/>, the condition-name-with-subscripts form (ISO §2023:8.4.2.3 Format 2): a level-88
    /// reference's subscripts identify the occurrence of its conditional variable. The same closed answer as
    /// <see cref="Resolve"/>, with a deferral put on the unbuilt ledger the same way.</summary>
    internal RefResolution ResolveForItem(WrittenReference reference, DataItem item)
    {
        using var _ = _data.Edition.At(reference.Node);   // positioned at the reference, as ResolveHere is
        // SR2 names the conditional variable for a condition-name reference (§2023:8.4.2.3 Format 2), which is
        // exactly the item this entry is handed, so the one subscript reading applies unchanged.
        var answer = Subscripts.ReadSubscripts(reference, item, out var indexExprs)
            ?? (WrittenPlace(reference, Places.PlaceForItem(item, indexExprs, out var gap), !Probing) is { } place
                ? Described(reference, RefResolution.Resolved(place, "")) : ItemFailure(reference, gap));
        if (answer.Outcome == RefOutcome.Deferred) _data.Edition.NoteUnbuilt(answer.Feature);
        return answer;
    }

    /// <summary>The place half's one tail for a written reference: the item's <paramref name="built"/> place linked to
    /// the occurrence the symbol table recorded at the reference (<see cref="Linked{T}(T, Antlr4.Runtime.IToken)"/>), then, when this
    /// resolver commits (<paramref name="report"/>), the implicit half of the LINKAGE screen: an OCCURS DEPENDING ON object the
    /// operand's extent reads is a reference to that object (§2023:8.4.5, "contributes to, or is affected by, the execution of the
    /// statement"), and a LINKAGE item the procedure division may not reference draws COBOL2746 (§2023:13.7.3 SR4).
    /// Every entry that builds a committed place for a written reference ends here (<see cref="ResolveImplCore"/> for an
    /// identifier and <see cref="ResolveForItem"/> for a condition-name's conditional variable), so the screen applies to all
    /// of them. Null when the place could not be built.</summary>
    private Place? WrittenPlace(WrittenReference reference, Place? built, bool report)
    {
        var place = Linked(built, reference.Node.Start);
        if (place is not null && report) Names.ScreenImplicitLinkageReferences(reference, place);
        return place;
    }

    /// <summary>The one decomposition of a <c>dataReference</c> as written, the only member of the funnel that walks the suffix chain:
    /// every resolution reads the <see cref="WrittenReference"/> it makes, and the §2023:8.4.2.2 lookup and every shape rule are
    /// predicates over that.
    /// <para>Mirrors the grammar exactly: <c>dataReference : cobolWord dataReferenceSuffix*</c> with
    /// <c>dataReferenceSuffix : subscriptPart | refModPart | qualification | propertyObject</c>. A counter register takes
    /// <c>refModPart*</c> alone.</para></summary>
    internal static WrittenReference ReadWritten(Core.DataReferenceContext dref)
    {
        if (dref.refModPart() is { Length: > 0 } ofRegister) return new WrittenReference(dref, [.. ofRegister.Select(static m => new WrittenPart(m))]);
        if (dref.ChildCount < 2 || dref.dataReferenceSuffix() is not { Length: > 0 } suffixes) return new WrittenReference(dref, null);
        var parts = new List<WrittenPart>(suffixes.Length);
        foreach (var suffix in suffixes)
        {
            if (suffix.qualification() is { } q)
                parts.Add(new WrittenPart(q.cobolWord(), ByIn: q.IN() is not null));
            else if (suffix.propertyObject() is { } po)
            {
                parts.Add(new WrittenPart(po));
                // §2023:8.4.3.1.4 GR1g: a reference modifier written after a function object's arguments applies to the
                // whole identifier, last, and never to the object reference the function returns.
                foreach (var ofResult in ObjectPropertyResolver.ResultRefModsOf(po)) parts.Add(new WrittenPart(ofResult));
            }
            else if (suffix.subscriptPart() is { } list) parts.Add(new WrittenPart(list));
            else if (suffix.refModPart() is { } modifier) parts.Add(new WrittenPart(modifier));
        }
        return new WrittenReference(dref, [.. parts]);
    }

    /// <summary>The user-defined word a <c>dataReference</c> names, as written, or null for the LINAGE-COUNTER,
    /// LINE-COUNTER and PAGE-COUNTER special-register alternatives (§2023:8.4.3.14; §2023:8.4.2.2.2 Format 8, the
    /// qualified-report-counter), which name a register, not a word: their file-name or report-name is the grammar's
    /// <c>counterQualifier</c>, never the reference's <c>cobolWord</c>.</summary>
    internal static string? WrittenWordOf(WrittenReference reference) =>
        reference.Head?.Name();

    /// <summary>A reference written where a general format prints a <b>table</b> operand, resolved and read: the
    /// <see cref="DataItem"/> the qualifiers single out, plus the two facts the statement's own syntax rules are
    /// about, how many subscripts were written, and whether a reference modification was.</summary>
    /// <param name="Item">The item the §2023:8.4.2.2 candidate-set match singles out.</param>
    /// <param name="SubscriptCount">Subscripts as written, 0 for an unsubscripted reference.</param>
    /// <param name="IsReferenceModified">True when the reference carries a reference modification.</param>
    public readonly record struct TableOperand(DataItem Item, int SubscriptCount, bool IsReferenceModified);

    /// <summary>The one resolution of a reference written where a general format prints a <b>table</b> operand:
    /// SEARCH's and SEARCH ALL's identifier-1, the Format-2 SORT's data-name-2 and, for the same
    /// reason, a SORT/MERGE KEY. A statement whose rule is about the named item (whether it may be a
    /// key at all) asks what the name denotes before any occurrence of it is resolved. It is deliberately not <see cref="Resolve"/>: a
    /// table operand names the table, not one occurrence of it, and ISO §2023:14.9.37.3 SR2 says identifier-1 "shall
    /// not be subscripted at the level for which the SEARCH is applicable", so there is no subscript for the
    /// searched level and therefore no <see cref="Place"/> to build. What such a statement needs is the data item
    /// plus the reference as written.
    /// <para>The qualification is the ordinary one: <c>SEARCH E IN G2</c> searches the table <c>E</c> of <c>G2</c> even when
    /// another group declares an <c>E</c> first (§2023:8.4.2.2, qualification establishes uniqueness; §2023:14.9.37.4 GR1, the
    /// search varies the first index associated with identifier-1, and for a qualified reference identifier-1 is the qualified
    /// table).</para>
    /// <para>Reporting is the demanding form of <see cref="Resolve"/>: a name that identifies no item, or
    /// that qualification cannot single out, draws COBOL1639 here, so a null the caller gets back is already
    /// reported (<see cref="WasDiagnosed"/> answers true). A special register returns null having reported
    /// nothing: it identifies a resource, just not one with a data description, and the verdict that belongs to
    /// it is the statement's own operand rule, written in the one check catalog.</para></summary>
    internal TableOperand? ResolveTableOperand(WrittenReference reference)
    {
        if (reference.Head is null) return null;
        // The CAPACITY data item of a dynamic-capacity table is a data item of the record (§2023:13.18.38.3 SR30); the name table holds it apart from the
        // described ones. A reference its qualifiers make fail is reported as any other name's is, below.
        var register = CapacityRegisterFor(reference, report: true);
        var item = register is { Fault: not (CapacityRefFault.Qualifiers or CapacityRefFault.Ambiguous) } named ? named.Register
            : Names.FindReportedItem(reference, reference.Name);
        if (item is null) return null;
        // The subscripts as written, split by the one declaration-informed splitter, the same
        // reading SR8/SR9 already demand of a Format-2 key subscript, for the same reason: the rendered index
        // expression has erased how many operands the programmer wrote.
        return new TableOperand(item, Subscripts.SubscriptSegments(reference)?.Count ?? 0,
            reference.IsReferenceModified);
    }

    /// <summary>Build the <see cref="Place"/> for a by-name reference with ALREADY-RENDERED C# index expressions
    /// (one per OCCURS level, outermost first). A level-66 RENAMES entry is built by the same
    /// <see cref="PlaceBuilder.PlaceForItem(DataItem, IReadOnlyList{Position})"/> as every other item; it is never a table element, so a written
    /// subscript on one builds no place.</summary>
    internal Place? ResolveByName(WrittenQualifiedName written, IReadOnlyList<Position> indexExprs) =>
        Names.DataItemNamed(written) is { } item ? Linked(Places.PlaceForItem(item, indexExprs), written.Head) : null;

    /// <summary>The link of a written reference's PLACE to its occurrence:
    /// the place instance built for the reference written at <paramref name="head"/> is linked to the occurrence the symbol table
    /// recorded there, so the statement funnel classifies the occurrence by the store position the place stands at. The instance keeps where it
    /// is written (<see cref="WrittenPositions"/>), and is taken before it is linked, for the link is to the instance. Nothing is linked
    /// when no listing records references, and a place nobody wrote (a temporary, an implicit operand) is never handed here.</summary>
    internal T? Linked<T>(T? place, Antlr4.Runtime.IToken head) where T : Place =>
        place?.PlacedAt(head) is not { } written ? null
            : !_data.Symbols.Entries.Group.RecordsReferences ? written
            : _data.Symbols.Entries.Group.Link(written, _data.Symbols.Entries.OccurrenceOf(head));

    /// <summary>The same link for an index-name receiver (an index-name's cell is held as a field name, so the receiver node is the
    /// reference: <c>OperandBinder.SetTargetOf</c>, SEARCH's VARYING phrase).</summary>
    internal Bound.SetIndexTarget Linked(Bound.SetIndexTarget target, Antlr4.Runtime.IToken head) =>
        !_data.Symbols.Entries.Group.RecordsReferences ? target
            : _data.Symbols.Entries.Group.Link(target, _data.Symbols.Entries.OccurrenceOf(head));

    /// <summary>The one builder of a whole table the program wrote (<see cref="PlaceBuilder.WholeTable"/>, linked): SEARCH's identifier-1,
    /// a table SORT's data-name-2 and each key data-name, INITIALIZE of a whole dynamic table. The place is the written reference's, so it is
    /// linked to the occurrence at <paramref name="head"/> and the statement's store into the table (<c>SORT</c>, <c>INITIALIZE</c>) is that
    /// occurrence's store kind: a statement that names a whole table asks here, never the place builder.</summary>
    internal TableAllPlace? WholeTable(DataItem item, IReadOnlyList<Position> outer, Antlr4.Runtime.IToken head) =>
        Linked(Places.WholeTable(item, outer), head);

    /// <summary>Resolve an <c>ADDRESS OF</c> operand (ISO §2023:8.4.3.11) to its item plus the OCCURS displacement
    /// of its subscripts: the <c>(idx − 1) × width</c> character-position terms (<see cref="OffsetTerm"/>) within
    /// the item's storage class, or a null displacement for an unsubscripted (possibly OF/IN-qualified) reference. The
    /// address of occurrence k is the class cell displaced by the same in-class occurrence law the Tier-B view
    /// window uses (<see cref="PlaceBuilder.PlaceForItem(DataItem, IReadOnlyList{Position})"/>, a table lays its occurrences end-to-end in the one cell
    /// image), so the two share one formula, <see cref="PositionOffset"/>.
    /// <para>A reference-modified operand is legal: §2023:8.4.3.11.3 SR4a itself speaks of
    /// "subscripting and reference modification in identifier-1", and identifier-1 is a general identifier. It goes
    /// through the one ref-mod admission <see cref="RefModBinder.ReadScreenedRefMod"/> that <see cref="Resolve"/> uses (SR3
    /// count, SR1 exclusion, the spec, the literal range screen); the address is that of its leftmost position,
    /// which the caller adds to the item's.</para>
    /// <para>Null overall = an unresolvable name, a subscript-count mismatch, or a reference refused by one of those
    /// screens: the caller reports loud, never a wrong address.</para></summary>
    internal AddressOfOperand? ResolveForAddressOf(WrittenReference reference)
    {
        // The one identification step: the special-register and implicit-name screens, the §2023:8.4.2.2
        // lookup and its report (an ambiguous or index-name operand is told so, as MOVE tells it), the §2023:13.7.3 SR4
        // LINKAGE screen (a record the procedure division may not reference is not addressable either) and the
        // §2023:8.4.2.3.3 SR2/SR3/SR5 subscript screen (the omitted-list arm does not return the address of
        // the table's FIRST occurrence for `ADDRESS OF E`). An answer is an operand that is no data item of a section
        // (§2023:8.4.3.11.3 SR1) or a reference already refused: null, and the caller names the operand-shape rule unless
        // the resolver has (WasDiagnosed). What stays here is the address-specific tail.
        var id = Identify(reference, report: true, forAddressOf: true);
        if (id.Item is not { } item || id.ImplicitPlace is not null) return null;   // a register is no data item of a section
        var exprs = id.IndexExprs!;
        RefModSpec? refMod = null;
        Place? bitPlace = null;
        OdoGroupPlace? extent = null;
        // The reference as written, for the statement that holds the operand to name it among its operands (X3.23-1985 USE FOR DEBUGGING
        // general rule 5: "explicitly references"); null for a shape the place builder cannot model.
        var operandPlace = Linked(Places.PlaceForItem(item, exprs), reference.Node.Start);
        if (reference.IsReferenceModified || BitLayout.IsBitItem(item))
        {
            var inner = operandPlace;
            if (reference.IsReferenceModified)
            {
                if (RefMods.ReadScreenedRefMod(reference, inner?.Item ?? item, out _) is not { } spec) return null;
                refMod = spec;
                // §2023:8.4.3.3.4 GR5 / 5): the area a position is tested against is identifier-1's current size, and an
                // occurs-depending group's is a run-time value (§2023:13.18.38.4 GR8), the same extent a read of the
                // reference measures through its sending image.
                extent = inner as OdoGroupPlace;
            }
            if (BitLayout.IsBitItem(item)) bitPlace = inner;
        }
        if (reference.SubscriptGroup is null) return new AddressOfOperand(item, null, refMod, bitPlace, extent, operandPlace);
        // The in-class OCCURS levels outer→inner: the PlaceForItem Tier-B walk (same layout, same formula).
        var occursLevels = new List<DataItem>();
        bool underDynamicTable = false;
        for (DataItem? n = item; n is not null && ReferenceEquals(n.Class, item.Class); n = n.Parent)
        {
            if (n.Occurs is not null) occursLevels.Add(n);
            underDynamicTable |= n.IsDynamicTable;
        }
        // SR6's refusal is the binder's, and it needs the operand: a dynamic level has no fixed stride to render.
        if (underDynamicTable) return new AddressOfOperand(item, null, refMod, bitPlace, extent, operandPlace);
        occursLevels.Reverse();
        if (occursLevels.Count != exprs.Count) return null;   // wrong subscript count → loud
        // The one displacement term of a fixed level (WindowScope.FixedLevelTerm), the one the Tier-B view window takes, with the
        // subscript checks a reference's term carries (PlaceBuilder.BoundOf); in bits for a bit item, whose occurrences share bytes.
        bool bits = BitLayout.IsBitItem(item);
        var disp = occursLevels.Select((lv, k) =>
        {
            var bound = PlaceBuilder.BoundOf(lv, Places.OdoReferenceCheckFor);
            return bits ? WindowScope.FixedLevelBitTerm(lv, exprs[k], bound) : WindowScope.FixedLevelTerm(lv, exprs[k], bound);
        }).ToList();
        return new AddressOfOperand(item, disp, refMod, bitPlace, extent, operandPlace);
    }

    /// <summary>What an <c>ADDRESS OF identifier-1</c> operand (ISO §2023:8.4.3.11) resolves to: the item, the OCCURS
    /// displacement of its subscripts, the reference modification when one is written, and, for a bit item, the
    /// place its §2023:8.4.3.11.3 SR4 alignment proof walks.</summary>
    /// <param name="CurrentExtent">The occurs-depending group place whose CURRENT extent bounds a written reference
    /// modifier (§2023:8.4.3.3.4 GR5), "a position outside the area of identifier-1", the area being the group's current
    /// size under §2023:13.18.38.4 GR8); null for every operand whose size is a compile-time fact.</param>
    /// <param name="Item">The data item the reference names (the table element's item for a subscripted one).</param>
    /// <param name="OccursDisplacement">The <c>(idx − 1) × width</c> terms within the item's storage class, in bytes and for a bit item in
    /// bits (<see cref="WindowScope.FixedLevelBitTerm"/>), or null
    /// for an unsubscripted reference, and for an item at or under a dynamic-capacity table, which §2023:8.4.3.11.3 SR6
    /// refuses before any address is formed (no occurrence of one has a fixed stride).</param>
    /// <param name="RefMod">The screened reference modifier, or null when none is written. §2023:8.4.3.11.4 GR1's
    /// "address of identifier-1" is then the address of the unique data item reference modification creates
    /// (§2023:8.4.3.3.4 GR5), i.e. of its leftmost position.</param>
    /// <param name="Written">The item's place with its subscripts as the operand wrote them, for every item the place builder models; the bound
    /// <c>BoundAddressOf.Written</c>, the operand the statement explicitly references.</param>
    /// <param name="SubscriptedPlace">The item's place with its subscripts and without the reference modification,
    /// built only for a bit item (SR4's proof is a walk over a place); null for any other item and for a shape the
    /// place builder cannot model, which the proof then accepts rather than reject what it cannot prove.</param>
    internal readonly record struct AddressOfOperand(
        DataItem Item, IReadOnlyList<OffsetTerm>? OccursDisplacement, RefModSpec? RefMod, Place? SubscriptedPlace,
        OdoGroupPlace? CurrentExtent, Place? Written);

    /// <summary>Why a written reference that names a CAPACITY register still has no place. Each arm
    /// is a syntax rule, not a hole: the register's name identifies it outright (§2023:13.18.38.3 SR30 first sentence),
    /// so a reference that names it is never "not defined".</summary>
    internal enum CapacityRefFault
    {
        /// <summary>A legal reference: <see cref="CapacityRef.Place"/> is non-null.</summary>
        None,
        /// <summary>§2023:13.18.38.3 SR31: "Data-name-3 shall not be subscripted."</summary>
        Subscripted,
        /// <summary>§2023:8.4.3.3.3 SR1: the register is not an identifier-1 reference modification may name.</summary>
        RefModified,
        /// <summary>§2023:13.18.38.3 SR30 second sentence with §2023:8.4.2.2.3 SR4: the written OF/IN qualifiers do not name
        /// successively more inclusive context of the register's implied position.</summary>
        Qualifiers,
        /// <summary>§2023:8.4.2.2.3 SR1: the written qualifiers reach more than one register of the nearest declaring
        /// element: the TYPE / SAME AS copies of one written entry each carry the register (§2023:13.18.38.3 SR30 second
        /// sentence), so "uniqueness shall be established through a sequence of qualifiers".</summary>
        Ambiguous,
        /// <summary>The register's table is itself subordinate to a table, so SR30 puts the register inside that
        /// outer table: §2023:8.4.2.3.3 SR3/SR5 then require a subscript that §2023:13.18.38.3 SR31 forbids, and no reference
        /// form is writable. Determination: see the diagnostic's own note.</summary>
        UnderATable,
    }

    /// <summary>A written reference matched against the source element's named CAPACITY registers: the owning
    /// dynamic-capacity <paramref name="Table"/>, the <paramref name="Register"/> view item, the
    /// <paramref name="Place"/> when the reference is legal, and the <paramref name="Fault"/> otherwise.
    /// <paramref name="Reached"/> is every register's table of the nearest declaring element the written qualifiers
    /// reach (more than one only under <see cref="CapacityRefFault.Ambiguous"/>). <paramref name="Place"/> is non-null
    /// exactly when <paramref name="Fault"/> is <see cref="CapacityRefFault.None"/>: an ambiguous reference has no
    /// place until the reporting site's <c>--permissive</c> disposition picks a register, and that register is then
    /// judged by <see cref="CapacityRegisterPlaceOf"/> like an unambiguous one.</summary>
    internal readonly record struct CapacityRef(
        DataItem Table, DataItem Register, CapacityRegisterPlace? Place, CapacityRefFault Fault,
        NameCandidates<DataItem> Reached);

    /// <summary>The one match of a written reference against the named OCCURS dynamic CAPACITY registers,
    /// a pure check over the registers the one name lookup
    /// the symbol table reaches in the active scope (<c>Identify(word, NameClass.CapacityRegister, report)</c>: the element's
    /// registers, or a method's own) with no side effects (unlike
    /// the full <see cref="Resolve"/> pipeline, which routes an unresolved qualified name through the
    /// property-reference hook and enqueues a pending op). The SET Format 14 reroute peek uses this so it never
    /// mints a spurious property temp/op for a non-capacity target.
    /// <see langword="null"/> means the base name names no register; a non-null result with a null
    /// <see cref="CapacityRef.Place"/> is a rule violation the reporting caller states.
    /// <para>It matches the reference, not a bare name, so a qualified register is found: <c>SET WS-CAP OF WS-TABLE TO 7</c>
    /// is legal (§2023:13.18.38.3 SR30 with §2023:8.4.2.2.3 SR2, "A name may be qualified even
    /// though it does not need qualification").</para>
    /// <para>The qualifier test is the one §2023:8.4.2.2 matcher (<see cref="QualifierChains.QualifierChainMatches"/>), read
    /// off the register's real <see cref="DataItem.Parent"/>, SR30's "treated as though implicitly defined at the
    /// same level as the entry containing the OCCURS clause", set where the register is minted
    /// (<c>DataBinder.Odo.cs</c>). Within one source element two registers share a spelling only when they are the
    /// TYPE / SAME AS copies of one written entry (SR30's first sentence forbids every other duplicate), and then
    /// SR30's second sentence makes them told apart by qualification: the registers the written
    /// qualifiers reach in the nearest declaring element are counted, and more than one is §2023:8.4.2.2.3 SR1's
    /// ambiguity (<see cref="CapacityRefFault.Ambiguous"/>), judged by the one verdict
    /// <see cref="ReferenceUniqueness.UniqueOrReportAmbiguous{T}"/>.</para>
    /// <para>Across source elements it is §2023:8.4.6.2.1. A contained program also sees every
    /// container's GLOBAL record's registers, nearest container first after its own (the symbol table's register table),
    /// and rule 1 applies "the normal rules for qualification" over that whole set before rule 3 picks the nearest
    /// declaring element: the first register the written qualifiers reach is the candidate (the nearest one when
    /// none does, so the qualifier fault is stated about it), and an ordinary data-name of the spelling in a nearer
    /// element, or any other declaration of the spelling there, takes the reference instead (<see cref="SymbolTable.NearerNameHides"/>, the rule the
    /// index-name class already obeys), handing it back to the ordinary lookup.</para></summary>
    internal CapacityRef? CapacityRegisterFor(WrittenReference reference, bool report)
    {
        // The word is identified before its text is read: a token's text is a new string at each read, and every data reference
        // asks this arm first.
        if (reference.Head is not { } word
            || _data.Symbols.Identify(word, NameClasses.CapacityRegister, report: false) is not { Symbol: { Tables: var tables } })
            return null;
        string name = word.GetText();
        // The nearest declaring element's reached registers, or the nearest register at all when the qualifiers reach none, so the
        // qualifier fault is stated about it (the one choice, shared with the data division's clause operands).
        if (_data.Symbols.NearestCapacityRegister(tables, name, reference.Qualifiers) is not { } nearest
            || nearest.Table.OccursSpec?.CapacityRegister is not { } reg) return null;
        var (table, reached) = nearest;
        // The reference is one to the register it reaches, whatever else is wrong with it.
        if (_data.Uniqueness.Referenced(new NameCandidates<DataItem>(reached))?.OccursSpec?.CapacityRegister is { } referenced)
            _data.Symbols.Entries.Record(_data.Symbols.Entries.EntryOf(referenced), word, report);
        var place = CapacityRegisterPlaceOf(table);
        var fault =
              reference.SubscriptGroup is not null                     ? CapacityRefFault.Subscripted
            : reference.IsReferenceModified                                ? CapacityRefFault.RefModified
            : reached.Count == 0                                     ? CapacityRefFault.Qualifiers
            : reached.Count > 1                                      ? CapacityRefFault.Ambiguous
            : place is null                                          ? CapacityRefFault.UnderATable
            : CapacityRefFault.None;
        return new CapacityRef(table, reg, fault is CapacityRefFault.None ? place : null, fault,
            new NameCandidates<DataItem>(reached));
    }

    /// <summary>The one JUDGMENT of a register itself, once the written reference has picked it: the place of
    /// <paramref name="table"/>'s CAPACITY register, or <see langword="null"/> when the table is subordinate to a
    /// table (<see cref="CapacityRefFault.UnderATable"/>: §2023:13.18.38.3 SR30 puts the register inside that outer table,
    /// where §2023:8.4.2.3.3 SR3 requires the subscript §2023:13.18.38.3 SR31 forbids). It is asked of the register a unique
    /// reference names and of the one the <c>--permissive</c> disposition of an ambiguous reference picks, because
    /// ambiguity is a fault of the written reference and does not excuse the register it resolves to (were only the unique arm to ask it,
    /// the permissive arm would hand back a null place with no diagnostic, COBOL2362).</summary>
    private CapacityRegisterPlace? CapacityRegisterPlaceOf(DataItem table) =>
        table.OccursSpec?.CapacityRegister is { } reg && PlaceBuilder.BuildTablePath(table) is { } path
            ? new CapacityRegisterPlace(path, reg) : null;

    /// <summary><b>The one test for "this written reference IS the predefined object reference
    /// EXCEPTION-OBJECT"</b> (ISO §2023:8.4.3.6): spelling, form and EDITION together, so no caller can
    /// hold a different opinion about what the name is. It sits beside <see cref="CapacityRegisterFor"/> because it
    /// answers the same shape of question for the other implicitly-declared name, and because the resolver is where
    /// the answer belongs: §2023:8.4.3.6.3 SR2 declares the name, no data description entry does, and a caller that does
    /// not ask gets "not defined" about a name the standard itself declares.
    /// <para>The edition is part of the question. The
    /// object-orientation facility (and with it §2023:8.9's reservation of the word) arrived in COBOL-2002, so at
    /// <c>--std 85</c> EXCEPTION-OBJECT is an ordinary user-defined word: <c>01 EXCEPTION-OBJECT PIC X(4).</c>
    /// followed by <c>MOVE "ABCD" TO EXCEPTION-OBJECT</c> is conforming '85 source, which every caller must accept.
    /// From 2002 the reservation makes the name
    /// undeclarable, so there is nothing left for the interception to shadow.</para>
    /// <para>Only the plain unqualified / unsubscripted / unreference-modified form is the register:
    /// §2023:8.4.3.6.2's general format is the bare word, so a suffixed occurrence is some other (undefined)
    /// reference and must keep the ordinary resolution.</para></summary>
    internal bool IsExceptionObjectRegister(WrittenReference reference) =>
        ReservedWords.Find("EXCEPTION-OBJECT")!.IsReservedAt(_data.Edition.DialectLevel)
        && reference.IsBareWord
        && Procedure.Verbs.PredefinedObjectRules.OoIsExceptionObject(reference.Head!.GetText(), _data.CobolWords);

    /// <summary>The place of one entry of the X3.23-1985 DEBUG-ITEM group, reached by the entry the group lists
    /// (MOVE CORRESPONDING's pair walk), or <see langword="null"/> for an item that is no register entry.</summary>
    internal DebugRegisterPlace? DebugRegisterPlaceOf(DataItem entry) => _data.State.Implicit.DebugPlaceOf(entry);

    /// <summary>The places of the named entries of the X3.23-1985 DEBUG-ITEM group, in the order of its description (general rule 10);
    /// the FILLER entries are not receivers (INITIALIZE: §2023:14.9.20.4 GR5a.2) and have no place.</summary>
    internal IEnumerable<DebugRegisterPlace> DebugItemMemberPlaces() =>
        _data.State.Implicit.DebugItemMembers.Select(m => new DebugRegisterPlace(m.Item, m.Member));

    /// <summary>The place a matched <see cref="CapacityRef"/> resolves to, REPORTING its fault when it has one:
    /// the single reporting site for every ill-formed reference to a named CAPACITY register. Every
    /// arm names the rule the reference breaks; none of them can be "not defined", because the name is defined.
    /// <para><b>Determination (<see cref="CapacityRefFault.UnderATable"/>)</b>, a dynamic-capacity table nested
    /// within another table is legal to DEFINE (§2023:8.5.1.9.1 SR3: it "may be nested in any combination to the same
    /// number of levels as a fixed-capacity table") and its register may be named, but no reference to that register
    /// is writable. §2023:13.18.38.3 SR30 puts the register at the same level as the OCCURS entry, inside the outer
    /// table, and deliberately unlike the occurs-depending item, which §2023:13.18.38.3 SR20 forces outside the table,
    /// so §2023:8.4.2.3.3 SR3 ("the number of subscripts shall equal the number of OCCURS clauses in the description of
    /// the table element being referenced") and SR5 ("Each table element reference shall be subscripted except
    /// when such reference appears", seven contexts, none of them this) require one subscript per enclosing table,
    /// while §2023:13.18.38.3 SR31 forbids any. The reading rejected was "the bare name designates the capacity of every
    /// occurrence", the occurs-depending analogy: it has no textual support, and it contradicts the per-occurrence
    /// capacity model §2023:15.3's table(ALL) enumeration already rests on, each outer occurrence holds
    /// its own <c>CobolDynTable</c> with its own capacity, so one SET cannot mean all of them.</para></summary>
    private Place? CapacityPlaceOf(WrittenReference reference, CapacityRef cap)
    {
        if (cap.Fault is CapacityRefFault.None) return cap.Place;
        // A probe never diagnoses, and a written reference is reported once. Every fault
        // but Ambiguous yields null at every ask; Ambiguous's --permissive pick must be the same place at every ask,
        // reported or not.
        bool report = ReportOnce(reference);
        if (!report && cap.Fault is not CapacityRefFault.Ambiguous) return null;
        string text = reference.Text;
        string subject = cap.Register.DisplayName;
        string table = cap.Table.DisplayName;
        // The CAPACITY register's rules at the edition in force (OCCURS DYNAMIC is COBOL-2014's).
        var edition = _data.Edition.Edition;
        string sr30 = RegisterDefinitionRule;
        switch (cap.Fault)
        {
            case CapacityRefFault.Subscripted:
                ReportSubscriptedRegister(text, subject, table);
                return null;
            case CapacityRefFault.RefModified:
                // §2023:8.4.3.3.3 SR1 lives in one place (RefModExclusion) and the register answers it like any item.
                _data.Edition.Error(DiagnosticArms.RefModIdentifierNotPermitted.ReferenceModificationNotPermitted, text,
                    RefModBinder.RefModExclusion(cap.Register, _data.Edition.Edition) ?? "a CAPACITY register");
                return null;
            case CapacityRefFault.Qualifiers:
                string innermost = cap.Register.Parent is { CobolName: { } p }
                    ? $"; the innermost permitted qualifier is '{p}'" : "";
                _data.Edition.Error(DiagnosticArms.CapacityRegisterQualifier.WrittenQualifiersDoNotNameContext, text, subject, sr30, table,
                    innermost);
                return null;
            case CapacityRefFault.Ambiguous:
                // §2023:8.4.2.2.3 SR1, through the one verdict every name class shares. Its --permissive disposition
                // picks the first declared register, which is then judged like a unique reference's: a register
                // under a table is still COBOL2126, never a null place with no diagnostic.
                if (_data.Uniqueness.UniqueOrReportAmbiguous(cap.Reached, "the CAPACITY register reference", text, out _, report)
                    is not { } picked) return null;
                if (CapacityRegisterPlaceOf(picked) is { } pickedPlace) return pickedPlace;
                if (report) ReportRegisterUnderATable(text, subject, table);
                return null;
            case CapacityRefFault.UnderATable:
                ReportRegisterUnderATable(text, subject, table);
                return null;
            default:
                // CapacityRefFault.None cannot reach here (its Place is returned before the switch), and every other
                // member has a case above. This arm is an internal-error backstop, never a user-reachable path.
                throw new InvalidOperationException(
                    $"CapacityRefFault.{cap.Fault} carries no diagnostic.");
        }
    }

    /// <summary>data-name-3's own rules at the edition in force: where it is defined, and that it is not subscripted.</summary>
    private string RegisterDefinitionRule => _data.Edition.Edition.CiteRuleFrom2014("§2014:13.18.38.2 SR30", "§2023:13.18.38.3 SR30");
    private string RegisterSubscriptRule => _data.Edition.Edition.CiteRuleFrom2014("§2014:13.18.38.2 SR31", "§2023:13.18.38.3 SR31");

    private void ReportSubscriptedRegister(string text, string subject, string table) =>
        _data.Edition.Error(DiagnosticArms.CapacityRegisterSubscripted.CapacityRegisterDynamicCapacityTableSays, text, subject, table,
        RegisterSubscriptRule);

    private void ReportRegisterUnderATable(string text, string subject, string table) =>
        _data.Edition.Error(DiagnosticArms.CapacityRegisterUnderTable.CapacityRegisterItselfSubordinateTablePlaces, text, subject, table,
        RegisterDefinitionRule, RegisterSubscriptRule);

    /// <summary>The subscript rules of <paramref name="register"/> for a constant entry's length phrase, which measures it before it is minted
    /// and builds no place: the two faults a procedure-division reference has (<see cref="CapacityPlaceOf"/>). True having reported.</summary>
    internal bool RegisterLengthOperandRefused(WrittenReference reference, DataItem register, bool subscripted)
    {
        string text = reference.Text, subject = register.DisplayName, table = register.CapacityOf?.DisplayName ?? "the entry being described";
        if (subscripted) ReportSubscriptedRegister(text, subject, table);
        else if (register.SubscriptArity > 0) ReportRegisterUnderATable(text, subject, table);
        else return false;
        return true;
    }

}
