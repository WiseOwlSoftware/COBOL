// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Frontend.Parsing;

using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;


namespace WiseOwl.Cobol.Compiler.Binding;

using Core = CobolParserCore;

/// <summary>
/// Resolves a <c>dataReference</c> parse node to a <see cref="Place"/> — the single entry point every verb uses to
/// turn a COBOL operand into a typed C# lvalue (DESIGN §3.4). Two phases:
/// <list type="number">
///   <item><b>Syntactic flatten</b> — walk <c>cobolWord dataReferenceSuffix*</c> into the base name, its OF/IN
///         qualifiers, its subscript list (<c>subscriptPart</c>, one parsed item per subscript) and
///         its reference modifier (<c>refModPart</c>).</item>
///   <item><b>Semantic resolve</b> — resolve the (optionally qualified) name to a <see cref="DataItem"/>, interpret
///         the subscripts to C# index expressions, and build the member-access path with each subscript attached to
///         its OCCURS level (outer→inner).</item>
/// </list>
/// Returns <see langword="null"/> when the reference cannot be resolved in this slice — an unknown name, a special
/// register, a reference-modified reference (<c>(s:l)</c> — G2-1c), or a subscript form not yet handled — so the
/// caller emits a loud not-implemented guard rather than silently mis-binding.
/// <para><b>This type is the funnel, and the rules live in the parts it composes</b> (DESIGN-architecture-review §8.3 (4)):
/// <see cref="Names"/> (§2023:8.4.2.2 qualification), <see cref="Subscripts"/> (§2023:8.4.2.3),
/// <see cref="Positions"/> (the ordinal-position binder subscripts and reference modifiers share), <see cref="RefMods"/> (§2023:8.4.3.3), <see cref="ObjectProperties"/> (§2023:8.4.3.9),
/// <see cref="Counters"/> (the REPORT SECTION sum counters, §2023:13.18.54.4 GR5) and <see cref="Places"/> (the model-layer item-to-Place
/// builder). What stays here is the order they are asked in — the one identification step <c>Identify</c> — the three entries that
/// answer a closed <see cref="RefResolution"/>, the register views that are no data item (CAPACITY, EXCEPTION-OBJECT, DEBUG-ITEM)
/// and the per-resolution state the parts share (<see cref="SegmentDeferred"/>).</para>
/// <para>⛔ <b>WHAT A RESOLUTION MAY DO IS FIXED WHEN THE RESOLVER IS CONSTRUCTED</b>. Three facts are fixed at
/// construction, not ambient mutable state the parts read: whether the resolution probes, the statement site, and the
/// report ledger:</para>
/// <list type="bullet">
///   <item>The STATEMENT SITE (<see cref="Site"/>, <see cref="IStatementSite"/>) is a constructor argument: a procedure
///         resolver is constructed with the statement binder that owns it, a data-division resolver with none.</item>
///   <item>A PROBE is a second construction of the funnel over the same site and the same report ledger
///         (<see cref="Prober"/>), whose parts are its own, so <see cref="Probing"/> is a constant of the object every
///         part holds: <see cref="Probe"/> and every other speculative ask go to the prober, and a COMMIT asked while
///         probing goes back to the committer — no flag is ever saved, set or restored.</item>
///   <item>One report per written reference is ONE ledger (<see cref="ReferenceReports"/>), and a probe reports
///         nothing by construction (<see cref="ReportOnce"/> answers false on the prober).</item>
/// </list>
/// </summary>
public sealed class ReferenceResolver
{
    private readonly DataBinder _data;

    /// <summary>The committing resolver of this pair (this one, unless this is its <see cref="Prober"/>).</summary>
    private readonly ReferenceResolver _committer;

    /// <summary>A resolver over <paramref name="data"/> for the statement binder <paramref name="site"/>, or — when
    /// <paramref name="site"/> is null — a DATA-division resolver, which no statement owns (a VALUE operand, a clause
    /// operand, the place table of a bound unit). Its <see cref="Prober"/> is constructed with it.</summary>
    internal ReferenceResolver(DataBinder data, IStatementSite? site)
    {
        _data = data;
        Site = site;
        Reports = new ReferenceReports();
        _committer = this;
        Prober = new ReferenceResolver(this);
    }

    /// <summary>The PROBING twin of <paramref name="committer"/>: the same binder, site and report ledger, its own parts.</summary>
    private ReferenceResolver(ReferenceResolver committer)
    {
        _data = committer._data;
        Site = committer.Site;
        Reports = committer.Reports;
        _committer = committer;
        Prober = this;
        Probing = true;
    }

    /// <summary>The statement this resolver resolves for (<see cref="IStatementSite"/>), or null for a data-division
    /// resolver: then a position the direct walk cannot read is a deferral (<see cref="SegmentFailure"/>), a reference
    /// modifier's length is not pinned, EC-BOUND-REF-MOD checking reads as not enabled, and an object property whose
    /// object no word spells is no property.</summary>
    internal IStatementSite? Site { get; }

    /// <summary>The PROBING construction of this funnel (itself, on the prober): the resolver every speculative ask goes
    /// through (<see cref="Probe"/>, <see cref="ProbeDeclaration"/>, the object-property sniffs).</summary>
    internal ReferenceResolver Prober { get; }

    /// <summary>The ONE-REPORT-PER-REFERENCE ledger this resolver and its <see cref="Prober"/> share.</summary>
    internal ReferenceReports Reports { get; }
    /// <summary>A SYNTHETIC copy of <paramref name="dref"/> without its LAST <c>dataReferenceSuffix</c> — for a
    /// caller whose resolved SYMBOL has shown that the trailing word the parser attached as a qualifier belongs to
    /// the enclosing construct instead (a THROUGH range's <c>IN alphabet-name-1</c>). The copy ADOPTS
    /// the original children (the <c>BinderDriver.Reparent</c> technique) and never mutates the parse tree, so every
    /// resolver walk — each reads <c>dataReferenceSuffix()</c> off the node it is handed — sees the reference the
    /// symbol decided, with no second resolution path to keep in step.</summary>
    internal static Core.DataReferenceContext WithoutTrailingSuffix(Core.DataReferenceContext dref)
    {
        var cut = new Core.DataReferenceContext(dref.Parent as ParserRuleContext, dref.invokingState);
        int keep = dref.ChildCount - 1;
        for (int i = 0; i < keep; i++)
            switch (dref.GetChild(i))
            {
                case ParserRuleContext rc: cut.AddChild(rc); break;
                case ITerminalNode t: cut.AddChild(t); break;
            }
        cut.Start = dref.Start;
        cut.Stop = dref.GetChild(keep - 1) switch
        {
            ParserRuleContext rc => rc.Stop,
            ITerminalNode t => t.Symbol,
            _ => dref.Start,
        };
        return cut;
    }

    /// <summary>Resolve <paramref name="dref"/> to a <see cref="Place"/>, or <see langword="null"/> if unsupported
    /// here — the DEMANDING form: a name that identifies NO declared item reports <c>COBOL1639</c> (kb/Work
    /// R30 — §2023:8.4.2.1: "a statement shall contain a reference that uniquely identifies that resource"; before
    /// this, a typo in any reference position compiled clean and threw at RUN time). Every OTHER null return —
    /// a special register routed by the caller, an unsupported subscript/RENAMES/Tier-C shape — is feature-debt
    /// staging and stays silent, so the caller's loud posture is unchanged. A caller asking "IS this a data
    /// item?" with a legal alternative on no (the SET format sniffs, the INVOKE class-name receiver, the
    /// boolean/float reroutes) reads <see cref="Probe"/> instead.</summary>
    public RefResolution Resolve(Core.DataReferenceContext dref) => ResolveImpl(dref, report: true);

    /// <summary>The SPECULATIVE form of <see cref="Resolve"/>: identical resolution, but a name that identifies
    /// no item returns null SILENTLY — for type-discriminating probes whose null arm continues to a legal
    /// alternative reading (INVOKE's class-name receiver, SET's format sniffs, EXCEPTION-OBJECT, the
    /// boolean-operand predicate that is documented diagnostic-free). Never use it where a data item is
    /// REQUIRED — that silence is exactly the R30 defect.
    /// <para>⛔ IT RETURNS A SNIFF, NOT A <see cref="Place"/>, AND THE TYPE IS THE FIX. The
    /// documented contract has always been "a probe is a TYPE-DISCRIMINATING sniff whose Place is DISCARDED
    /// after reading its Item" — but it returned a <c>Place</c>, and FOUR callers (CallBinder's BY CONTENT arm,
    /// InvokeBinder's receiver and SetObjectReferenceBinder's sender, PtrBinder's SET UP/DOWN first target) simply
    /// committed it into the bound tree. Everything <c>Probing</c> suppresses to keep a probe pure then went
    /// missing from the committed bind: the §2023:8.8.1.1 position screen and the §2023:13.18.38.3 SR7 index-name screen
    /// never ran (<c>CALL "S" USING BY CONTENT E(XE)</c> with <c>XE PIC X(4)</c> compiled clean while the
    /// adjacent <c>BY REFERENCE</c> operand drew COBOL0844 — one statement, two verdicts), and the D18
    /// materializer's <c>return "1"</c> short-circuit made <c>E(FUNCTION INTEGER(2))</c> bind occurrence ONE — a
    /// WRONG ANSWER. A comment cannot hold that invariant; a return type can.
    /// A caller that has finished discriminating asks <see cref="Resolve"/> for the Place that enters the tree,
    /// which is the pattern <c>SetLocaleBinder.BindSetLocale</c> uses.</para>
    /// <para>⛔ IT ANSWERS WHAT THE ITEM IS, SO A REFUSED DESCRIPTION HAS NO ANSWER: null, as for a name that identifies nothing. A
    /// caller that finds "not an object reference", "not a pointer" or "not a condition" from a probe reports it, and an entry whose
    /// PICTURE, TYPE or SAME AS clause was refused (<see cref="PicInfo.IsPlaceholder"/>) gives nothing to find it from; on null the caller
    /// goes on to <see cref="Resolve"/>, which answers for the entry (<see cref="Described"/>). A caller that asks only WHICH KIND OF NAME
    /// was written asks <see cref="NamedItem"/>.</para></summary>
    public ProbeResult? Probe(Core.DataReferenceContext dref) =>
        ResolveImpl(dref, report: false).Place is { Item.IsUndescribed: false } p
            ? new ProbeResult(p.Item, p is RefModPlace rm ? rm.Category : p.Item.OperandPic?.Category,
                SectionDataItem.NonSectionKind(_data.Edition.Edition, p))
            : null;

    /// <summary>The data item <paramref name="dref"/> names, whether or not its description was refused, or null when it names none:
    /// the probe of a caller whose question is the NAME'S (is this word a data item, or a class-name, a program-prototype-name, an
    /// exception-name?) or the item's identity and place in its record. It is no description: a caller that asks the class,
    /// category or usage of the operand asks <see cref="Probe"/>.</summary>
    internal DataItem? NamedItem(Core.DataReferenceContext dref) => ResolveImpl(dref, report: false).Place?.Item;

    /// <summary>The <see cref="DataItem"/> a written data reference names, asked SILENTLY: the §2023:8.4.2.2
    /// lookup <see cref="Resolve"/> performs, with the declaration and nothing built from it — no
    /// <see cref="Place"/>, no shape screen, no COBOL1639 on a name that identifies nothing. For a caller whose
    /// question is about the DECLARATION (what USAGE does this item carry?) and whose format has a legal reading on
    /// which the name is no data item at all; the SEND statement's TO operand (a message-server-name-1 in
    /// Format 1, a message-tag data-name-2 in Format 2, §2023:14.9.38.2), the SET statement's scaled-sender screen and the
    /// lookups of the debugging declaratives are such callers. Null for a special register, a name nothing declares and an ambiguous reference.</summary>
    internal DataItem? ProbeDeclaration(Core.DataReferenceContext dref)
    {
        if (WrittenQualifiedName.Of(dref) is not { } written) return null;   // a special register, or no name
        return Prober.Names.DataItemNamed(written);
    }

    /// <summary>⛔ THE ONE OWN-ITEM TEST: does the REFERRING element itself describe an item that
    /// <paramref name="dref"/> names, either a data item (<see cref="Probe"/>) or a constant-name (a bare word only,
    /// <see cref="ConstantEntryBinder.ConstantOf"/>)? A contained program or a method sees the SPECIAL-NAMES and REPOSITORY
    /// names its container declares, and "a source element's reference to such a name, even when it is a different
    /// type of user-defined word, is to the item which that source element describes" (§2023:8.4.6.1). So every position
    /// whose format admits both an inherited configuration-section name and an operand asks THIS first, and takes
    /// the configuration-section reading (which records the §2023:8.3.2.2 use) only on a false answer. Both halves are
    /// needed: a constant-name "may be used anywhere that a format specifies a literal of the class and category of
    /// constant-name-1" (§2023:13.10.3 SR2), and a constant is no data item, so a probe alone misses it (the round-2
    /// review finding: an own <c>01 LVL CONSTANT AS 1</c> in STANDARD-COMPARE's argument-4 position was claimed as
    /// the inherited ordering-name). Diagnostic-free, like <see cref="Probe"/>.</summary>
    public bool DescribesOwnItem(Core.DataReferenceContext dref) =>
        _data.Constants.ConstantOf(dref) is not null || NamedItem(dref) is not null;

    /// <summary>What a <see cref="Probe"/> may tell its caller: the resolved <see cref="DataItem"/>, the
    /// operand CATEGORY of the reference (§2023:8.4.3.3.4 GR6 for a reference-modified one — <see cref="RefModPlace"/>'s
    /// own reader — else <see cref="DataItem.OperandPic"/>, the D20 one reader, so a GROUP-USAGE group sniffs as
    /// the boolean / national operand it is), and — <paramref name="NonSectionKind"/> — what the reference is when
    /// it is NOT "a data item defined in the file, working-storage, local-storage, or linkage section" (the
    /// <see cref="SectionDataItem"/> question an activation's keyword-less argument asks BEFORE it chooses its
    /// passing mode). Deliberately NOT a <see cref="Place"/>: a probe is unscreened, so a Place it
    /// produced must never reach the bound tree.</summary>
    public readonly record struct ProbeResult(DataItem Item, PicCategory? OperandCategory, string? NonSectionKind);

    /// <summary>True when a diagnostic has been emitted for <paramref name="dref"/> by this resolver — the
    /// receiving chokepoint reports an undiagnosed null itself (recognized-not-implemented shape).</summary>
    public bool WasDiagnosed(Core.DataReferenceContext dref) => Reports.WasReported(dref);

    /// <summary>True on the PROBING construction (<see cref="Prober"/>) — the R30 purity contract. A
    /// probe is a TYPE-DISCRIMINATING sniff whose Place is discarded after reading its Item, so a probing resolver is
    /// SIDE-EFFECT-FREE: no diagnostics, no OO property temp/op registration (the orphan op made OoWrapPropertyOps prepend
    /// a GET §2023:8.4.3.9.4 GR2 forbids — or reject a WITH NO GET property), and no D18 subscript materialization (a
    /// function-bearing subscript would bind — and later ACTIVATE — twice). A constant of the object: a
    /// COMMIT asked while probing is asked of the committer (<see cref="ResolveImpl"/>), so nothing saves or restores it.</summary>
    internal bool Probing { get; }

    /// <summary>⛔ THE ONE QUESTION A REPORT ASKS FIRST: may this resolution report about
    /// <paramref name="written"/> under <paramref name="rule"/>? False on the <see cref="Prober"/> (a probe never
    /// reports, R30) and for a written reference already reported under the rule (one report per source node, even when a
    /// statement binder resolves the same node more than once); true exactly once otherwise.</summary>
    internal bool ReportOnce(object written, ReferenceReportRule rule = ReferenceReportRule.Reference) =>
        !Probing && Reports.First(rule, written);

    private ReportModel? _enclosingReport;
    private IReadOnlyList<VaryingCounterModel>? _varyingScope;

    /// <summary>The report whose REPORT SECTION clause operands are being bound (ISO §2023:13.18.53.3 SR4 — the sum counters a
    /// SOURCE operand may name are those "defined in the current report"), or null in the procedure division and
    /// everywhere else. Set only by <c>ReportWriterBinder</c>, for the span of its own clause binding; it narrows the
    /// candidates of a sum-counter reference to that report, so a name two reports share is unambiguous there.
    /// The committer holds it, so its <see cref="Prober"/> reads the same scope.</summary>
    internal ReportModel? EnclosingReport
    {
        get => _committer._enclosingReport;
        set => _committer._enclosingReport = value;
    }

    /// <summary>The VARYING counters the report-section expression being bound may name (ISO §2023:13.18.64.3 SR2 — a counter
    /// "may be referenced only within the current entry or a subordinate entry"), the entries above it first, or null outside a
    /// report entry's clause. Set only by <c>ReportWriterBinder</c>. A counter is no data item (§2023:13.18.64.4 GR1 — "a
    /// temporary integer data item"), so every reader of a written NAME asks the symbol table with this scope as the reference's
    /// site (<see cref="ReportSite"/>, <c>NameClass.ReportVarying</c>): the operand and expression binders through
    /// <c>ReportWriterBinder.VaryingExpr</c>, and the subscript renderer (<see cref="ResolveSubscriptName"/>), which is how a
    /// counter subscripts a source item (GR4's NOTE). The committer holds it, as <see cref="EnclosingReport"/>.</summary>
    internal IReadOnlyList<VaryingCounterModel>? VaryingScope
    {
        get => _committer._varyingScope;
        set => _committer._varyingScope = value;
    }

    /// <summary>Where a report-section name being bound is written (<see cref="NameTables.ReportSite"/>): the enclosing report and the
    /// VARYING counters in scope, both null outside a report section clause.</summary>
    internal ReportSite ReportSite => new(EnclosingReport, VaryingScope);

    /// <summary>Set when a subscript or reference-modifier SEGMENT of the current resolution failed because one of
    /// its own operands is a deferred shape (the statement site answered <see cref="SegmentValue.Unbuilt"/>), so the
    /// segment's null is a DEFERRAL, not a refusal. Save/restored per resolution: the site's
    /// materializer can re-enter this resolver for a nested reference.</summary>
    internal bool SegmentDeferred { get; set; }

    // ── The parts this funnel composes (DESIGN-architecture-review §8.3 (4)) ──────

    private CounterResolver? _counters;

    /// <summary>The REPORT SECTION sum-counter references (<see cref="CounterResolver"/>).</summary>
    internal CounterResolver Counters => _counters ??= new(this, _data);

    private ObjectPropertyResolver? _objectProperties;

    /// <summary>The OBJECT PROPERTY references and object views (<see cref="ObjectPropertyResolver"/>).</summary>
    internal ObjectPropertyResolver ObjectProperties => _objectProperties ??= new(this, _data);

    private NameResolution? _names;

    /// <summary>The QUALIFICATION lookups and their reports (<see cref="NameResolution"/>, ISO §2023:8.4.2.2).</summary>
    internal NameResolution Names => _names ??= new(this, _data);

    private RefModBinder? _refMods;

    /// <summary>REFERENCE MODIFICATION: the SR screens and the GR5 view (<see cref="RefModBinder"/>, ISO §2023:8.4.3.3).</summary>
    internal RefModBinder RefMods => _refMods ??= new(this, _data);

    private PlaceBuilder? _places;

    /// <summary>THE ONE ITEM-TO-PLACE BUILDER (<see cref="PlaceBuilder"/>, a model-layer type), over the facts of this
    /// binding as they stand at the moment of each resolution.</summary>
    internal PlaceBuilder Places => _places ??= new(_data);

    private SubscriptBinder? _subscripts;

    /// <summary>SUBSCRIPTS (<see cref="SubscriptBinder"/>, ISO §2023:8.4.2.3).</summary>
    internal SubscriptBinder Subscripts => _subscripts ??= new(this, _data);

    private PositionBinder? _positions;

    /// <summary>THE ORDINAL-POSITION BINDER a subscript and a reference modifier's bounds both bind through
    /// (<see cref="PositionBinder"/>, ISO §2023:8.4.2.3.2 and §2023:8.4.3.3.3 SR4).</summary>
    internal PositionBinder Positions => _positions ??= new(this, _data);

    /// <summary>Resolve <paramref name="dref"/> as a COMMIT (<paramref name="report"/>) or a PROBE: each is asked of its own
    /// construction (<see cref="Prober"/>), so a commit nested inside a probe's site call commits.</summary>
    internal RefResolution ResolveImpl(Core.DataReferenceContext dref, bool report) =>
        report ? _committer.ResolveHere(dref) : Prober.ResolveHere(dref);

    private RefResolution ResolveHere(Core.DataReferenceContext dref)
    {
        bool report = !Probing;
        // ⛔ EVERY DIAGNOSTIC THE RESOLUTION OF A REFERENCE REPORTS IS ABOUT THAT REFERENCE, SO IT IS POSITIONED AT THE
        // REFERENCE'S FIRST TOKEN HERE, AT THE ONE CHOKEPOINT. Positioning here, not in each statement
        // binder, makes a multi-operand statement (`DISPLAY A` with a continuation line `B C`) report COBOL1639 for B and C
        // at their own line, with no verb's binder having to remember. A synthetic
        // reference with no token leaves the position standing (DiagnosticCursorAt.At).
        using var _ = _data.Edition.At(dref);
        bool savedSegment = SegmentDeferred;
        SegmentDeferred = false;
        try
        {
            var answer = Described(dref, ResolveImplCore(dref, report));
            // ⛔ A DEFERRAL GOES ON THE LEDGER HERE, BEFORE ANY CALLER SEES IT: the statement
            // funnel announces it (COBOL1756) whatever the caller then does with the answer — a caller that
            // drops it (`.OfType<Place>()`) cannot make it silent. A probe records nothing (R30 purity).
            if (report && answer.Outcome == RefOutcome.Deferred) _data.Edition.NoteUnbuilt(answer.Feature);
            // ⛔ A REFERENCE UNDER OR OVER AN OCCURS DEPENDING ON TABLE WHOSE data-name-1 SUBSCRIPT RUNS STEPS evaluates them at each
            // reference (§2002:13.16.36.3 GR7), as operand evaluations of the statement that writes it, which takes the activation site
            // a RESUME lands after (§2023:14.9.33.4 GR2 a); ClauseOccurrenceBinder.BindClauseOccurrences).
            if (report && Site is not null && answer.Place is { } place)
            {
                if (_data.DataNameOccurrences.EvaluatedOdoItems.Contains(place.Item) || _data.DataNameOccurrences.IsUnderContainerTableEvaluatedAtReference(place.Item))
                    _data.Procedure.OperandEvaluations.Advance(_data.Procedure.OperandEvaluations.Current.PlusClause());
            }
            return answer;
        }
        finally { SegmentDeferred = savedSegment; }
    }

    /// <summary>The non-place answer for a SEGMENT (subscript or reference-modifier) the renderer could not
    /// render: deferred when the resolver has no materializer (a data-division resolver) or the segment's own
    /// operand is deferred; otherwise REPORTED — the materializer reports every segment it refuses
    /// (a segment that is not an arithmetic expression is not a subscript, ISO §2023:8.4.2.3.2).</summary>
    internal RefResolution SegmentFailure(string written) =>
        Site is null ? RefResolution.Deferred(DeferredShape.SegmentWithoutStatement, written)
        : SegmentDeferred ? RefResolution.Deferred(DeferredShape.DeferredSegmentOperand, written)
        : RefResolution.Refused(written);

    /// <summary>The non-place answer when <see cref="PlaceForItem"/> built no place: its deferred shape, or —
    /// when it names none — the entry whose declaration was refused (a REJECTED REDEFINES view, Tier D
    /// <see cref="RedefinesTier.Rejected"/>, or a subordinate of one; a level-66 RENAMES entry whose operands did not
    /// resolve). ⛔ ONE MISTAKE, ONE DIAGNOSTIC (kb/Work PB7440): the refusal was reported at the declaration, and the
    /// reference is its consequence, so it reports nothing more. It answers for the statement through the refusal
    /// ledger (<see cref="EditionContext.NoteCauseReportedAtEntry(IEnumerable{object})"/>), which holds the entries
    /// whose screens reported; a refusal no entry of the declaration reported is left to the statement funnel's
    /// COBOL2362 net.</summary>
    private RefResolution ItemFailure(Core.DataReferenceContext dref, PlaceGap gap)
    {
        string written = WrittenSource.Of(dref);
        if (gap.Deferred is { } shape) return RefResolution.Deferred(shape, written);
        if (ReportOnce(dref)) _data.Edition.NoteCauseReportedAtEntry(RefusalEntriesOf(gap.Refused));
        return RefResolution.Refused(written);
    }

    /// <summary>⛔ NO STATEMENT EVER HOLDS AN OPERAND WHOSE DESCRIPTION IS A PLACEHOLDER (docs/rearchitecture/DESIGN-data-model.md §2.7).
    /// Every rule a statement has is about the class, category, usage or size of its operands, and an entry whose PICTURE, TYPE
    /// or SAME AS clause was refused (<see cref="PicInfo.IsPlaceholder"/>) gives none of them. So the reference itself is answered here, once,
    /// as a reference to a refused declaration is (<see cref="ItemFailure"/>): <see cref="RefOutcome.Reported"/>, with the entry's report behind it. The
    /// type then does the rest: there is no <see cref="Place"/> for a statement binder to ask about, and it binds the refusal node it binds
    /// for an undefined name, so a statement added later obeys the rule without knowing it. The reference's own rules (its
    /// qualification, subscripts and reference modifier) were judged before this and keep their reports: they are rules about what the
    /// reference writes. A PROBE is answered with the item: it asks which kind of name was written, and a refused entry still declares a
    /// data item.</summary>
    private RefResolution Described(Core.DataReferenceContext dref, RefResolution answer)
    {
        if (Probing || answer.Place is not { Item.IsUndescribed: true } place) return answer;
        if (ReportOnce(dref)) _data.Edition.NoteCauseReportedAtEntry(place.Item);
        return RefResolution.RefusedDescriptionOf(place, WrittenSource.Of(dref));
    }

    /// <summary>The entries whose reported refusal leaves <paramref name="refused"/> without a place: for a view of a
    /// rejected REDEFINES class, every entry of the class's members (a clause screen reports at the redefining entry,
    /// COBOL0855 at the area, a placement screen at the leaf the area cannot carry); otherwise the entry itself.</summary>
    internal static IEnumerable<object> RefusalEntriesOf(DataItem refused) =>
        refused.Class is { Tier: RedefinesTier.Rejected } cls ? cls.Members.SelectMany(RecordTree.SelfAndDescendantsOf) : [refused];

    /// <summary>What <see cref="Identify"/> concluded about a written data reference: EITHER a final
    /// <paramref name="Answer"/> (the name is no storage data item — a register, a sum counter, a refused reference —
    /// or the reference was refused) OR the data <paramref name="Item"/> the name identifies, with the reference
    /// <paramref name="Written"/> and its subscripts rendered to <paramref name="IndexExprs"/> (every OCCURS level
    /// bound, §2023:8.4.2.3.3 SR3; empty for a property temp, whose subscripts were identifier-3's). Never both.</summary>
    private readonly record struct Identified(
        RefResolution? Answer, DataItem? Item, WrittenReference Written, List<Position>? IndexExprs, Place? ImplicitPlace = null);

    private RefResolution ResolveImplCore(Core.DataReferenceContext dref, bool report)
    {
        var id = Identify(dref, report, forAddressOf: false);
        if (id.Answer is { } answer) return answer;
        // What follows the identification is the PLACE half: the item's place, then the reference-modification tail.
        var item = id.Item!;
        var written = id.Written;
        var cleanRef = written.RefModPart;   // the reference modifier (refModSpec : leftmost : length)

        // ⛔ EVERY NAMED ITEM TAKES THE SAME TAIL — a level-66 RENAMES alias included. The alias's
        // place is built by PlaceForItem, the ONE item→place builder, and then meets the reference-modification
        // tail below like any other identifier. It is not composed in an arm of its own that returns
        // before that tail: `RN(2:3)` would bind the WHOLE alias, ISO §2023:8.4.3.3.4 GR5's "unique data item that is a
        // subset of the data item referenced by identifier-1" would never be created, `MOVE RN(2:3) TO X` would move every
        // character of the span, and `RN(2:N)` with N = 0 would overwrite the span instead of raising EC-BOUND-REF-MOD
        // (§2023:7.3.23.3 GR1, directive omitted). That holds for the THROUGH form's RenamesPlace AND the
        // no-THROUGH form's place of data-name-2.
        // An implicitly-defined name that is no storage item (DEBUG-CONTENTS) brings its own place; every other item's is built.
        PlaceGap gap = default;
        var inner = WrittenPlace(dref, id.ImplicitPlace ?? Places.PlaceForItem(item, id.IndexExprs!, out gap), report);
        if (inner is null) return ItemFailure(dref, gap);

        if (cleanRef is null) return RefResolution.Resolved(inner, "");
        // identifier-1's DESCRIPTION is the item its place stands for, not the name as written: for a no-THROUGH
        // RENAMES alias that is data-name-2, whose attributes §2023:13.18.45.4 GR1 makes data-name-1's own; for a
        // THROUGH alias it is the alias itself (an alphanumeric group item, GR2); for every other item the two
        // are the same item. The syntactic path, the data-division path (ResolveItemRefMod) and the resolved-place
        // path (RefModOf) all read it this way, so SR1 and the view are asked of one description.
        DataItem described = inner.Item;
        int preOpMark = _data.Procedure.PendingPreOps.Mark();   // the reference modifier's own pre-ops (function activations) start here
        if (RefMods.ReadScreenedRefMod(dref, written, described, out var refusal) is not { } spec) return refusal!;
        // §2023:14.6.4 steps 6 → 7: an occurs-depending group's length is evaluated BEFORE the reference modifier, so when
        // the modifier registered pre-ops (a function whose side effect may change the DEPENDING ON object) the length
        // is pinned ahead of them.
        if (_data.Procedure.PendingPreOps.AnyAfter(preOpMark) && Site is { } site
            && OdoDependence.ReadsDependingObject(inner))
            inner = site.FreezeOdoExtent(inner, preOpMark, dref.Start.Line);
        return RefMods.RefModView(described, inner, spec) is { } view
            ? RefResolution.Resolved(view, "")
            : RefResolution.Deferred(DeferredShape.NumericRefModSubstrate, WrittenSource.Of(dref));
    }

    /// <summary>⛔ THE ONE IDENTIFICATION STEP OF A WRITTEN DATA REFERENCE — every entry that
    /// resolves an <i>identifier</i> asks it, so a screen added here reaches them all: <see cref="ResolveImplCore"/>
    /// (<see cref="Resolve"/> and <see cref="Probe"/>) takes the place half after it, and
    /// <see cref="ResolveForAddressOf"/> the ADDRESS OF half. The steps, in the order the name classes are asked: the
    /// special registers and the implicitly-defined names that are no storage item (CAPACITY register, EXCEPTION-OBJECT,
    /// DEBUG-ITEM, a REPORT SECTION sum counter), the §2023:8.4.3.3.3 SR3 reference-modification count, the §2023:8.4.2.2
    /// qualified or unqualified lookup with its one report (<see cref="ReportUnidentified"/>), the §2023:13.7.3 SR4 LINKAGE
    /// screen (<see cref="ScreenLinkageReference"/>) and the written subscripts (<see cref="ReadSubscripts"/>).
    /// <para>⛔ THE SECOND COPY OF THIS SEQUENCE IS WHAT THIS REPLACED. ResolveForAddressOf re-sequenced the front half
    /// by hand and dropped two of its screens: <c>SET P TO ADDRESS OF L-REC</c> over a LINKAGE record the procedure
    /// division may not reference (§2023:13.7.3 SR4) compiled clean, and an ambiguous or index-name operand was told it
    /// "names none" where <c>MOVE</c> drew COBOL1639 / COBOL1637.</para>
    /// <para><paramref name="forAddressOf"/> is the one place the operand differs: §2023:8.4.3.11.3 SR1 admits only a data
    /// item of the file, working-storage, local-storage or linkage section, so an object-property or object-view
    /// chain (§2023:8.4.3.9, §2023:8.4.3.5) is not tried — it would synthesize a property temp, and register a pending
    /// §2023:8.4.3.9.4 operation, for an operand the caller must refuse — and a name that is one of those (the answer is a
    /// place, or a chain) draws the caller's own operand-shape refusal, not "not defined".</para></summary>
    private Identified Identify(Core.DataReferenceContext dref, bool report, bool forAddressOf)
    {
        // The three answers. The written text is built only on a failure path.
        RefResolution Refused() => RefResolution.Refused(WrittenSource.Of(dref));
        RefResolution Deferred(DeferredShape shape) => RefResolution.Deferred(shape, WrittenSource.Of(dref));
        static RefResolution Resolved(Place place) => RefResolution.Resolved(place, "");
        static Identified Ends(RefResolution answer) => new(answer, null, default, null);
        // A special register — LINAGE-COUNTER (I-O control system, ISO §2023:8.4.3.14), LINE-/PAGE-COUNTER (Report
        // Writer control system, ISO §2023:8.4.3.15) — is runtime-sourced, never a storage Place; the binder routes it
        // to BoundLinageCounterRef / BoundReportCounterRef (StatementBinder.ReportWriter.cs). The early return is
        // LOAD-BEARING for the QUALIFIED form (`LINAGE-COUNTER OF file`, `LINE-COUNTER OF report`): there
        // the leading word is the FILE-/REPORT-NAME qualifier and would otherwise mis-resolve here as a base data-name.
        if (dref.Register() != SpecialRegister.None) return Ends(Deferred(DeferredShape.UnroutedSpecialRegister));
        // No base word outside a special register is a parse-error recovery node: the parser reported it.
        if (dref.cobolWord() is null) return Ends(Refused());
        // The reference AS WRITTEN, read by the ONE decomposition (see WrittenReference), and its name and
        // qualifiers as the symbol table keys them, each word read off its token once, here, for every arm below.
        var written = ReadWritten(dref);
        var qualifiers = written.Qualifiers;
        var named = WrittenQualifiedName.OfRead(dref, qualifiers);
        string name = named.Name;

        // The OCCURS DYNAMIC CAPACITY register (ISO §2023:13.18.38.4 GR15 / §2023:8.5.1.9.1; data-model D9): an implicitly-
        // defined VIEW over the owning dynamic table's current capacity — never a storage item, so it is not in
        // ByName and is resolved HERE (before ordinary name lookup) to a CapacityRegisterPlace whose Read() emits
        // {tablePath}.Capacity. The NAME identifies it outright (§2023:13.18.38.3 SR30 first sentence — "Data-name-3
        // shall not be defined elsewhere in the source element"), so every other question is a predicate over the
        // reference AS WRITTEN and belongs to this one screen, not to a fall-through.
        if (CapacityRegisterFor(dref, report) is { } capReg)
            return Ends(CapacityPlaceOf(dref, capReg) is { } capPlace ? Resolved(capPlace) : Refused());

        // The PREDEFINED OBJECT REFERENCE EXCEPTION-OBJECT (ISO §2023:8.4.3.6): §2023:8.4.3.6.3 SR2 —
        // "EXCEPTION-OBJECT is implicitly described as class object and category object reference, as an external
        // data item, and as a universal object reference" — so the STANDARD declares this name, no data
        // description entry does, and it is resolved HERE (before ordinary name lookup, the CAPACITY / DEBUG-ITEM
        // pattern) to a read-only VIEW over the run unit's one instance (§2023:8.4.3.6.4 GR2).
        // ⛔ IT IS RESOLVED IN THE ONE RESOLVER SO EVERY CALLER INHERITS IT. Before this, only SET asked the
        // question (SetObjectReferenceBinder's own arm), so every OTHER reference — `IF EXCEPTION-OBJECT = NULL`, an INVOKE
        // receiver, a function argument, and even the ILLEGAL `MOVE U TO EXCEPTION-OBJECT` — drew COBOL1639
        // "'EXCEPTION-OBJECT' is not defined … Check the spelling, or declare the item", advice the very next
        // diagnostic (COBOL0901, "is a reserved word … cannot be used as a user-defined word") forbids taking.
        // The RECEIVING half of SR1 is screened at the ONE receiving chokepoint (ReceivingOperandBinder.ResolveReceiving);
        // this arm is what makes the SENDING half legal source rather than a typo.
        // The predicate is <see cref="IsExceptionObjectRegister"/> — the ONE answer every caller asks for.
        if (IsExceptionObjectRegister(dref)) return Ends(Resolved(new ExceptionObjectPlace(_data.State.Implicit.ExceptionObjectRegister)));

        // The X3.23-1985 DEBUG-ITEM special register / member (VCR Table 7 row 7.17): an IMPLICITLY-defined read-only
        // VIEW over the program-instance __dbgItem — not in ByName, so resolved HERE (before ordinary name lookup) to
        // a DebugRegisterPlace. Registered ONLY when a procedure-subject debugging declarative is active under WITH
        // DEBUGGING MODE (DebugRegisters empty otherwise → this never fires for a non-debug program). The unqualified,
        // unsubscripted form is covered, with or without a reference modifier: DEBUG-CONTENTS (1:12) is the reference
        // modification of an alphanumeric item like any other (§2023:8.4.3.3.3 SR1; X3.23-1985 USE FOR DEBUGGING general rule 10
        // describes DEBUG-CONTENTS as PICTURE X(n)), so the register's place meets the reference-modification
        // tail below. A qualified DEBUG-* falls through to loud.
        // Only a program whose debugging section activated the family asks (the suffix list is an allocation per reference).
        if (_data.State.Implicit.DebugRegisters.Count > 0 && dref.dataReferenceSuffix().All(suffix => suffix.refModPart() is not null)
            && _data.Symbols.Identify(dref.cobolWord(), NameClasses.DebugRegister, report) is { Symbol: var dbg })
        {
            if (!RefMods.ScreenRefModCount(written.RefModCount, dref, name)) return Ends(Refused());
            if (Site is not null) _data.State.ResolvedOperands.RecordItem(dref, dbg.RegisterItem);   // the register, also where an entry takes its name in error
            return new Identified(null, dbg.RegisterItem, written, [], dbg);
        }

        // A REPORT SECTION SUM COUNTER (ISO §2023:13.18.54.4 GR5 — the data-name after the level number names the
        // COUNTER, not the printable item; GR12 permits procedure division statements to read and alter it): an
        // IMPLICITLY-defined VIEW over the report engine's counter, not in ByName, so it is resolved HERE — the
        // CAPACITY-register pattern — to a ReportSumCounterPlace whose read/write are SumImage/SetSumImage.
        // Its qualifiers are the report group entries above it and, outermost, its REPORT-NAME
        // (§2023:8.4.2.2.3 SR4; §2023:8.4.2.2.2 Format 1's file-report-qualifier). A REPEATING entry's
        // counter is a table and takes the ordinary subscripts.
        if (Counters.SumCounterFor(dref, report) is { } sumCounter) return Ends(sumCounter);


        // ISO §2023:8.4.3.3.3 SR3 — "Identifier-1 shall not be a reference-modification format identifier." The
        // grammar cannot express this (dataReferenceSuffix* and qualification's own (subscriptPart|refModPart)*
        // both admit unlimited ref-mods), so it is COUNTED (WrittenReference.RefModCount). Before that count,
        // `??=` kept the FIRST of each of the two carriers a ref-mod then had and one outranked the other, so
        // `MOVE A (3:4)(2:2)` COMPILED CLEAN and returned A(2:2) — a silent wrong value, not a composition and not
        // a rejection.
        if (!RefMods.ScreenRefModCount(written.RefModCount, dref, name)) return Ends(Refused());

        // A reference whose chain ends in a non-word object (SELF, SUPER, a view, a function, NULL) is never a data name.
        DataItem? item = written.PropertyObject is not null ? null
            : Names.DataItemNamed(named);
        // §2023:8.4.3.1.2 Format 7: `property-name-1 OF identifier-3` is textually a qualified data
        // reference, so it legitimately FAILS normal qualification. ResolveObjectProperty splits the chain — identifier-3
        // takes the qualifiers and the subscripts (§2023:8.4.3.1.4 GR1a before d)) — and synthesizes the §2023:8.4.3.9.4 GR1–GR3
        // temp; the rest of THIS method gives the temp the reference-modification tail (§2023:8.4.3.1.4 GR1g), which
        // §2023:8.4.3.9.3 SR5/SR6 permit on the property value. A view of a qualified data item written `A OF G AS C` arrives
        // here too, and is that view.
        bool objectProperty = false;
        if (item is null && forAddressOf)
        {
            // An ADDRESS OF operand is a data item of a section (§2023:8.4.3.11.3 SR1): a property or a view of one is not,
            // and trying it would register a pending §2023:8.4.3.9.4 operation for an operand the caller refuses. The
            // caller's own operand-shape refusal names the rule, so a chain stays silent here; any other name that
            // resolves to nothing is reported like every other identifier's.
            if (report && !ObjectProperties.IsObjectViewOfQualifiedItem(dref) && !ObjectProperties.IsObjectPropertyReference(dref))
                Names.ReportUnidentified(dref, named);
            return Ends(Refused());
        }
        if (item is null)
        {
            if (ObjectProperties.ViewOfQualifiedItem(dref, report) is { } viewOfItem) return Ends(viewOfItem);
            var (temp, final) = ObjectProperties.ResolveObjectProperty(dref, written);
            if (temp is { } property && report && Site is not null) _data.State.ResolvedOperands.RecordResult(dref, property);
            if (final is not null) return Ends(final);
            objectProperty = (item = temp) is not null;
        }
        if (item is null)
        {
            // The NAME resolves to nothing — a typo or a mis-qualification, never a feature gap (kb/Work R30).
            // Every later null in this method is an unsupported-shape staging of a name that DID resolve.
            if (report) Names.ReportUnidentified(dref, named);
            return Ends(Refused());
        }

        List<Position> indexExprs = [];   // a property temp has no OCCURS: the written subscripts were identifier-3's
        if (!objectProperty)
        {
            // The declaration this written reference names, recorded where the procedure binder decides it:
            // a post-bind reader asks the node, never the name again.
            if (Site is not null) _data.State.ResolvedOperands.RecordItem(dref, item);
            if (report) Names.ScreenLinkageReference(dref, item);
            if (Subscripts.ReadSubscripts(dref, item, written.SubscriptGroup, out var subscripts) is { } subscriptFailure)
                return Ends(subscriptFailure);
            indexExprs = subscripts;
        }
        return new Identified(null, item, written, indexExprs);
    }

    /// <summary>The place for an already-resolved <paramref name="item"/> using the SUBSCRIPTS of
    /// <paramref name="dref"/> — the condition-name-with-subscripts form (ISO §2023:8.4.2.3 Format 2): a level-88
    /// reference's subscripts identify the occurrence of its CONDITIONAL VARIABLE. The same closed answer as
    /// <see cref="Resolve"/>, with a deferral put on the unbuilt ledger the same way.</summary>
    public RefResolution ResolveForItem(Core.DataReferenceContext dref, DataItem item)
    {
        using var _ = _data.Edition.At(dref);   // positioned at the reference, as ResolveHere is
        bool savedSegment = SegmentDeferred;
        SegmentDeferred = false;
        try
        {
            // SR2 names the CONDITIONAL VARIABLE for a condition-name reference (§2023:8.4.2.3 Format 2), which is
            // exactly the item this entry is handed — so the ONE subscript reading applies unchanged.
            var answer = Subscripts.ReadSubscripts(dref, item, SubscriptBinder.SubscriptGroupOf(dref), out var indexExprs)
                ?? (WrittenPlace(dref, Places.PlaceForItem(item, indexExprs, out var gap), !Probing) is { } place
                    ? Described(dref, RefResolution.Resolved(place, "")) : ItemFailure(dref, gap));
            if (answer.Outcome == RefOutcome.Deferred) _data.Edition.NoteUnbuilt(answer.Feature);
            return answer;
        }
        finally { SegmentDeferred = savedSegment; }
    }

    /// <summary>⛔ THE PLACE HALF'S ONE TAIL FOR A WRITTEN REFERENCE: the item's <paramref name="built"/> place linked to
    /// the occurrence the symbol table recorded at the reference (<see cref="Linked{T}(T, Antlr4.Runtime.IToken)"/>), then — when this
    /// resolver commits (<paramref name="report"/>) — the implicit half of the LINKAGE screen: an OCCURS DEPENDING ON object the
    /// operand's extent reads is a reference to that object (§2023:8.4.5, "contributes to, or is affected by, the execution of the
    /// statement"), and a LINKAGE item the procedure division may not reference draws COBOL2746 (§2023:13.7.3 SR4).
    /// Every entry that builds a committed place for a written reference ends here — <see cref="ResolveImplCore"/> for an
    /// identifier and <see cref="ResolveForItem"/> for a condition-name's conditional variable — so a third entry cannot drop the
    /// screen again. Null when the place could not be built.</summary>
    private Place? WrittenPlace(Core.DataReferenceContext dref, Place? built, bool report)
    {
        var place = Linked(built, dref.Start);
        if (place is not null && report) Names.ScreenImplicitLinkageReferences(dref, place);
        return place;
    }

    /// <summary>⛔ THE ONE DECOMPOSITION OF A <c>dataReference</c> AS WRITTEN. Three resolutions
    /// each wrote this walk out for themselves — <see cref="ResolveImplCore"/>, <see cref="ResolveForAddressOf"/>
    /// and <see cref="SubscriptGroupOf"/> — and a fourth, SEARCH's identifier-1, wrote none at all and took
    /// <c>dref.cobolWord()</c>, the BASE WORD, so every suffix the programmer wrote was discarded unread. Reading
    /// a written reference is ONE job; the §2023:8.4.2.2 lookup and every shape rule are predicates over the result.
    /// <para>Mirrors the grammar exactly: <c>dataReference : cobolWord dataReferenceSuffix*</c> with
    /// <c>dataReferenceSuffix : subscriptPart | refModPart | qualification</c>, and <c>qualification</c> carrying
    /// its OWN <c>(subscriptPart | refModPart)*</c> tail. ⛔ Counts REF-MODS ONLY: a subscript followed by a
    /// ref-mod (<c>T(I) (2:3)</c>) is the legal §2023:8.4.3.1.4 GR1 a→g order and must stay untouched.</para></summary>
    internal static WrittenReference ReadWritten(Core.DataReferenceContext dref)
    {
        List<string>? qualifiers = null;
        Core.SubscriptPartContext? subCtx = null;
        Core.RefModPartContext? cleanRef = null;
        Core.PropertyObjectContext? propertyObject = null;
        int refModCount = 0;

        foreach (var suffix in dref.dataReferenceSuffix())
        {
            if (suffix.qualification() is { } q)
            {
                (qualifiers ??= []).Add(q.cobolWord().Name());
                if (q.subscriptPart() is [var qs, ..]) subCtx ??= qs;
                refModCount += q.refModPart().Length;
                if (q.refModPart().Length > 0) cleanRef ??= q.refModPart()[0];
            }
            else if (suffix.refModPart() is { } rmp) { refModCount++; cleanRef ??= rmp; }
            else if (suffix.subscriptPart() is { } s) subCtx ??= s;
            else if (suffix.propertyObject() is { } po)
            {
                propertyObject ??= po;
                // §2023:8.4.3.1.4 GR1g: a reference modifier written after a function object's arguments applies to the
                // whole identifier, last — never to the object reference the function returns.
                foreach (var resultRef in ObjectPropertyResolver.ResultRefModsOf(po)) { refModCount++; cleanRef ??= resultRef; }
            }
        }
        return new WrittenReference(qualifiers, subCtx, cleanRef, refModCount, propertyObject);
    }

    /// <summary>The user-defined word a <c>dataReference</c> names, as written — or null for the LINAGE-COUNTER,
    /// LINE-COUNTER and PAGE-COUNTER special-register alternatives (§2023:8.4.3.14; §2023:8.4.2.2.2 Format 8, the
    /// qualified-report-counter), which name a register, not a word: their file-name or report-name is the grammar's
    /// <c>counterQualifier</c>, never the reference's <c>cobolWord</c>.</summary>
    internal static string? WrittenWordOf(Core.DataReferenceContext dref) =>
        dref.cobolWord()?.Name();

    /// <summary>A reference written where a general format prints a <b>table</b> operand, resolved and read: the
    /// <see cref="DataItem"/> the qualifiers single out, plus the two facts the statement's own syntax rules are
    /// about — how many subscripts were written, and whether a reference modification was.</summary>
    /// <param name="Item">The item the §2023:8.4.2.2 candidate-set match singles out.</param>
    /// <param name="SubscriptCount">Subscripts AS WRITTEN, 0 for an unsubscripted reference.</param>
    /// <param name="IsReferenceModified">True when the reference carries a reference modification.</param>
    public readonly record struct TableOperand(DataItem Item, int SubscriptCount, bool IsReferenceModified);

    /// <summary>⛔ THE ONE RESOLUTION OF A REFERENCE WRITTEN WHERE A GENERAL FORMAT PRINTS A <b>TABLE</b> OPERAND
    /// — SEARCH's and SEARCH ALL's identifier-1, the Format-2 SORT's data-name-2 and, for the same
    /// reason, a SORT/MERGE KEY: a statement whose rule is about the NAMED ITEM — whether it may be a
    /// key at all — asks what the name denotes before any occurrence of it is resolved. It is deliberately NOT <see cref="Resolve"/>: a
    /// table operand names the TABLE, not one occurrence of it, and ISO §2023:14.9.37.3 SR2 says identifier-1 "shall
    /// not be subscripted at the level for which the SEARCH is applicable" — so there is no subscript for the
    /// searched level and therefore no <see cref="Place"/> to build. What such a statement needs is the data item
    /// plus the reference AS WRITTEN.
    /// <para>⛔ THE QUALIFICATION IS THE ORDINARY ONE, AND THAT IS THE WHOLE POINT. Before this, SEARCH reduced
    /// identifier-1 to <c>drefs[0].cobolWord()</c> — its BASE WORD — and took
    /// <c>candidates.FirstOrDefault(i =&gt; i.IsTable)</c>, so with two groups each declaring a table <c>E</c>,
    /// <c>SEARCH E IN G2</c> searched whichever <c>E</c> was declared FIRST: a wrong answer on legal, unambiguous
    /// COBOL, decided by declaration order, with the qualifier that would have settled it thrown away unread
    /// (§2023:8.4.2.2 — qualification establishes uniqueness; §2023:14.9.37.4 GR1 — the search varies the first index
    /// associated with identifier-1, and for a qualified reference identifier-1 is the QUALIFIED table).</para>
    /// <para>Reporting posture — the DEMANDING one of <see cref="Resolve"/>: a name that identifies no item, or
    /// that qualification cannot single out, draws COBOL1639 here, so a null the caller gets back is already
    /// reported (<see cref="WasDiagnosed"/> answers true). A SPECIAL REGISTER returns null having reported
    /// NOTHING — it identifies a resource, just not one with a data description, and the verdict that belongs to
    /// it is the statement's own operand rule, written in the one check catalog.</para></summary>
    public TableOperand? ResolveTableOperand(Core.DataReferenceContext dref)
    {
        if (dref.cobolWord() is null) return null;
        var written = ReadWritten(dref);
        var named = WrittenQualifiedName.OfRead(dref, written.Qualifiers);
        if (Names.FindReportedItem(dref, named) is not { } item) return null;
        // The subscripts AS WRITTEN, split by the ONE declaration-informed splitter — the same
        // reading SR8/SR9 already demand of a Format-2 key subscript, for the same reason: the RENDERED index
        // expression has erased how many operands the programmer wrote.
        return new TableOperand(item, Subscripts.SubscriptSegmentsOf(written.SubscriptGroup)?.Count ?? 0,
            written.IsReferenceModified);
    }

    /// <summary>Build the <see cref="Place"/> for a by-name reference with ALREADY-RENDERED C# index expressions
    /// (one per OCCURS level, outermost first). A level-66 RENAMES entry is built by the same
    /// <see cref="PlaceForItem"/> as every other item; it is never a table element, so a written
    /// subscript on one builds no place.</summary>
    internal Place? ResolveByName(WrittenQualifiedName written, IReadOnlyList<Position> indexExprs) =>
        Names.DataItemNamed(written) is { } item ? Linked(Places.PlaceForItem(item, indexExprs), written.Head) : null;

    /// <summary>⛔ THE LINK OF A WRITTEN REFERENCE'S PLACE TO ITS OCCURRENCE (docs/rearchitecture/DESIGN-listing.md section 6.7.1):
    /// the place INSTANCE built for the reference written at <paramref name="head"/> is linked to the occurrence the symbol table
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

    /// <summary>⛔ THE ONE BUILDER OF A WHOLE TABLE THE PROGRAM WROTE (<see cref="PlaceBuilder.WholeTable"/>, linked): SEARCH's identifier-1,
    /// a table SORT's data-name-2 and each key data-name, INITIALIZE of a whole dynamic table. The place is the written reference's, so it is
    /// linked to the occurrence at <paramref name="head"/> and the statement's store into the table (<c>SORT</c>, <c>INITIALIZE</c>) is that
    /// occurrence's store kind: a statement that names a whole table asks here, never the place builder
    /// (<c>ReferenceOccurrenceDriftTests.NoWholeTableIsBuiltOutsideTheResolver</c>).</summary>
    internal TableAllPlace? WholeTable(DataItem item, IReadOnlyList<Position> outer, Antlr4.Runtime.IToken head) =>
        Linked(Places.WholeTable(item, outer), head);

    /// <summary>Resolve an <c>ADDRESS OF</c> operand (ISO §2023:8.4.3.11) to its item plus the OCCURS displacement
    /// of its subscripts — the <c>(idx − 1) × width</c> character-position terms (<see cref="OffsetTerm"/>) within
    /// the item's storage class, or a null displacement for an unsubscripted (possibly OF/IN-qualified) reference. The
    /// address of occurrence k is the class cell displaced by the SAME in-class occurrence law the Tier-B view
    /// window uses (<see cref="PlaceForItem"/> — a table lays its occurrences end-to-end in the ONE cell
    /// image), so the two share one formula, <see cref="PositionOffset"/>.
    /// <para>⛔ A REFERENCE-MODIFIED OPERAND IS LEGAL: §2023:8.4.3.11.3 SR4a itself speaks of
    /// "subscripting and reference modification in identifier-1", and identifier-1 is a general identifier. It goes
    /// through the ONE ref-mod admission <see cref="ReadScreenedRefMod"/> that <see cref="Resolve"/> uses (SR3
    /// count, SR1 exclusion, the spec, the literal range screen); the address is that of its leftmost position,
    /// which the caller adds to the item's.</para>
    /// Null overall = an unresolvable name, a subscript-count mismatch, or a reference refused by one of those
    /// screens — the caller reports loud, never a wrong address.</summary>
    internal AddressOfOperand? ResolveForAddressOf(Core.DataReferenceContext dref)
    {
        // ⛔ THE ONE IDENTIFICATION STEP: the special-register and implicit-name screens, the §2023:8.4.2.2
        // lookup and its report (an ambiguous or index-name operand is told so, as MOVE tells it), the §2023:13.7.3 SR4
        // LINKAGE screen (a record the procedure division may not reference is not addressable either) and the
        // §2023:8.4.2.3.3 SR2/SR3/SR5 subscript screen (the omitted-list arm does not return the address of
        // the table's FIRST occurrence for `ADDRESS OF E`). An answer is an operand that is no data item of a section
        // (§2023:8.4.3.11.3 SR1) or a reference already refused: null, and the caller names the operand-shape rule unless
        // the resolver has (WasDiagnosed). What stays HERE is the address-specific tail.
        var id = Identify(dref, report: true, forAddressOf: true);
        if (id.Item is not { } item || id.ImplicitPlace is not null) return null;   // a register is no data item of a section
        var written = id.Written;
        var subCtx = written.SubscriptGroup;
        var exprs = id.IndexExprs!;
        RefModSpec? refMod = null;
        Place? bitPlace = null;
        OdoGroupPlace? extent = null;
        // The reference as written, for the statement that holds the operand to name it among its operands (X3.23-1985 USE FOR DEBUGGING
        // general rule 5: "explicitly references"); null for a shape the place builder cannot model.
        var operandPlace = Linked(Places.PlaceForItem(item, exprs), dref.Start);
        if (written.IsReferenceModified || BitLayout.IsBitItem(item))
        {
            var inner = operandPlace;
            if (written.IsReferenceModified)
            {
                if (RefMods.ReadScreenedRefMod(dref, written, inner?.Item ?? item, out _) is not { } spec) return null;
                refMod = spec;
                // §2023:8.4.3.3.4 GR5 / 5): the area a position is tested against is identifier-1's CURRENT size, and an
                // occurs-depending group's is a run-time value (§2023:13.18.38.4 GR8) — the same extent a read of the
                // reference measures through its sending image.
                extent = inner as OdoGroupPlace;
            }
            if (BitLayout.IsBitItem(item)) bitPlace = inner;
        }
        if (subCtx is null) return new AddressOfOperand(item, null, refMod, bitPlace, extent, operandPlace);
        // The in-class OCCURS levels outer→inner — the PlaceForItem Tier-B walk (same layout, same formula).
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
        // The ONE displacement term of a fixed level (WindowScope.FixedLevelTerm), the one the Tier-B view window takes, with the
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
    /// modifier (§2023:8.4.3.3.4 GR5) — "a position outside the area of identifier-1", the area being the group's current
    /// size under §2023:13.18.38.4 GR8); null for every operand whose size is a compile-time fact.</param>
    /// <param name="Item">The data item the reference names (the table ELEMENT's item for a subscripted one).</param>
    /// <param name="OccursDisplacement">The <c>(idx − 1) × width</c> terms within the item's storage class, in bytes and for a bit item in
    /// bits (<see cref="WindowScope.FixedLevelBitTerm"/>), or null
    /// for an unsubscripted reference — and for an item at or under a dynamic-capacity table, which §2023:8.4.3.11.3 SR6
    /// refuses before any address is formed (no occurrence of one has a fixed stride).</param>
    /// <param name="RefMod">The screened reference modifier, or null when none is written. §2023:8.4.3.11.4 GR1's
    /// "address of identifier-1" is then the address of the unique data item reference modification creates
    /// (§2023:8.4.3.3.4 GR5), i.e. of its leftmost position.</param>
    /// <param name="Written">The item's place with its subscripts as the operand wrote them, for every item the place builder models; the bound
    /// <c>BoundAddressOf.Written</c>, the operand the statement explicitly references.</param>
    /// <param name="SubscriptedPlace">The item's place with its subscripts and WITHOUT the reference modification,
    /// built only for a bit item (SR4's proof is a walk over a place); null for any other item and for a shape the
    /// place builder cannot model, which the proof then accepts rather than reject what it cannot prove.</param>
    internal readonly record struct AddressOfOperand(
        DataItem Item, IReadOnlyList<OffsetTerm>? OccursDisplacement, RefModSpec? RefMod, Place? SubscriptedPlace,
        OdoGroupPlace? CurrentExtent, Place? Written);

    /// <summary>Why a written reference that NAMES a CAPACITY register still has no place. Each arm
    /// is a syntax rule, not a hole: the register's name identifies it outright (§2023:13.18.38.3 SR30 first sentence),
    /// so a reference that names it is never "not defined".</summary>
    internal enum CapacityRefFault
    {
        /// <summary>A legal reference — <see cref="CapacityRef.Place"/> is non-null.</summary>
        None,
        /// <summary>§2023:13.18.38.3 SR31 — "Data-name-3 shall not be subscripted."</summary>
        Subscripted,
        /// <summary>§2023:8.4.3.3.3 SR1 — the register is not an identifier-1 reference modification may name.</summary>
        RefModified,
        /// <summary>§2023:13.18.38.3 SR30 second sentence with §2023:8.4.2.2.3 SR4 — the written OF/IN qualifiers do not name
        /// successively more inclusive context of the register's implied position.</summary>
        Qualifiers,
        /// <summary>§2023:8.4.2.2.3 SR1 — the written qualifiers reach more than one register of the nearest declaring
        /// element: the TYPE / SAME AS copies of one written entry each carry the register (§2023:13.18.38.3 SR30 second
        /// sentence), so "uniqueness shall be established through a sequence of qualifiers".</summary>
        Ambiguous,
        /// <summary>The register's table is itself subordinate to a table, so SR30 puts the register inside that
        /// outer table: §2023:8.4.2.3.3 SR3/SR5 then REQUIRE a subscript that §2023:13.18.38.3 SR31 FORBIDS, and no reference
        /// form is writable. ⚠ DETERMINATION — see the diagnostic's own note.</summary>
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

    /// <summary>⛔ THE ONE MATCH OF A WRITTEN REFERENCE AGAINST THE NAMED OCCURS DYNAMIC CAPACITY REGISTERS
    /// — a PURE check over the registers the ONE name lookup
    /// the symbol table reaches in the active scope (<c>Identify(word, NameClass.CapacityRegister, report)</c>: the element's
    /// registers, or a method's own) with NO side effects (unlike
    /// the full <see cref="Resolve"/> pipeline, which routes an unresolved qualified name through the
    /// property-reference hook and enqueues a pending op). The SET Format 14 reroute peek uses this so it never
    /// mints a spurious property temp/op for a non-capacity target (data-model D9; OCCURS DYNAMIC review #7).
    /// <see langword="null"/> means the base name names NO register; a non-null result with a null
    /// <see cref="CapacityRef.Place"/> is a rule violation the reporting caller states.
    /// <para>⛔ IT MATCHES THE REFERENCE, NOT A BARE NAME. The prior shape was
    /// <c>r.HasNoSuffix &amp;&amp; CapacityRegisters.TryGetValue(...) &amp;&amp; BuildTablePath(table) is { }</c> —
    /// two conjuncts that each DELETED a reference form instead of judging it. <c>HasNoSuffix</c> is a test on the
    /// PARSE shape and <c>dataReferenceSuffix</c> carries QUALIFICATION as well as subscripts, so the legal
    /// <c>SET WS-CAP OF WS-TABLE TO 7</c> (§2023:13.18.38.3 SR30 with §2023:8.4.2.2.3 SR2 — "A name may be qualified even
    /// though it does not need qualification") failed it; the zero-index <c>BuildTablePath</c> returned null for
    /// every table with a table ancestor. Because the register is off <c>ByName</c>, failing either conjunct was
    /// not a fallback but the END of resolution, and the general resolver then said COBOL1639 "is not defined"
    /// — false about a name the OCCURS clause declares.</para>
    /// <para>The qualifier test is the ONE §2023:8.4.2.2 matcher (<see cref="QualifierChains.QualifierChainMatches"/>), read
    /// off the register's real <see cref="DataItem.Parent"/> — SR30's "treated as though implicitly defined at the
    /// same level as the entry containing the OCCURS clause", set where the register is minted
    /// (<c>DataBinder.Odo.cs</c>). Within ONE source element two registers share a spelling only when they are the
    /// TYPE / SAME AS copies of one written entry (SR30's first sentence forbids every other duplicate), and then
    /// SR30's second sentence makes them told apart by qualification: the registers the written
    /// qualifiers reach in the nearest declaring element are counted, and more than one is §2023:8.4.2.2.3 SR1's
    /// ambiguity (<see cref="CapacityRefFault.Ambiguous"/>), judged by the ONE verdict
    /// <see cref="ReferenceUniqueness.UniqueOrReportAmbiguous{T}"/>.</para>
    /// <para>⛔ ACROSS SOURCE ELEMENTS IT IS §2023:8.4.6.2.1. A contained program also sees every
    /// container's GLOBAL record's registers, nearest container first after its own (the symbol table's register table, kb/Work PB5932),
    /// and rule 1 applies "the normal rules for qualification" over that whole set before rule 3 picks the nearest
    /// declaring element: the first register the written qualifiers reach is the candidate (the nearest one when
    /// none does, so the qualifier fault is stated about it), and an ordinary data-name of the spelling in a NEARER
    /// element, or any other declaration of the spelling there, takes the reference instead (<see cref="SymbolTable.NearerNameOfAnotherClassHides"/> — the rule the
    /// index-name class already obeys), handing it back to the ordinary lookup.</para></summary>
    internal CapacityRef? CapacityRegisterFor(Core.DataReferenceContext dref, bool report)
    {
        // The word is identified before its text is read: a token's text is a new string at each read, and every data reference
        // asks this arm first (section 9's budget, PB5932 review round 1).
        if (dref.cobolWord() is not { } word
            || _data.Symbols.Identify(word, NameClasses.CapacityRegister, report) is not { Symbol: { Tables: var tables } })
            return null;
        string name = word.GetText();
        var written = ReadWritten(dref);
        // The nearest declaring element's reached registers, or the nearest register at all when the qualifiers reach none, so the
        // qualifier fault is stated about it (the one choice, shared with the data division's clause operands).
        if (_data.Symbols.NearestCapacityRegister(tables, name, written.Qualifiers) is not { } nearest
            || nearest.Table.OccursSpec?.CapacityRegister is not { } reg) return null;
        var (table, reached) = nearest;
        var place = CapacityRegisterPlaceOf(table);
        var fault =
              written.SubscriptGroup is not null                     ? CapacityRefFault.Subscripted
            : written.RefModCount > 0                                ? CapacityRefFault.RefModified
            : reached.Count == 0                                     ? CapacityRefFault.Qualifiers
            : reached.Count > 1                                      ? CapacityRefFault.Ambiguous
            : place is null                                          ? CapacityRefFault.UnderATable
            : CapacityRefFault.None;
        return new CapacityRef(table, reg, fault is CapacityRefFault.None ? place : null, fault,
            new NameCandidates<DataItem>(reached));
    }

    /// <summary>⛔ THE ONE JUDGMENT OF A REGISTER ITSELF, once the written reference has picked it: the place of
    /// <paramref name="table"/>'s CAPACITY register, or <see langword="null"/> when the table is subordinate to a
    /// table (<see cref="CapacityRefFault.UnderATable"/>: §2023:13.18.38.3 SR30 puts the register inside that outer table,
    /// where §2023:8.4.2.3.3 SR3 requires the subscript §2023:13.18.38.3 SR31 forbids). It is asked of the register a unique
    /// reference names AND of the one the <c>--permissive</c> disposition of an ambiguous reference picks, because
    /// ambiguity is a fault of the WRITTEN reference and does not excuse the register it resolves to (were only the unique arm to ask it,
    /// the permissive arm would hand back a null place with no diagnostic, COBOL2362).</summary>
    private CapacityRegisterPlace? CapacityRegisterPlaceOf(DataItem table) =>
        table.OccursSpec?.CapacityRegister is { } reg && PlaceBuilder.BuildTablePath(table) is { } path
            ? new CapacityRegisterPlace(path, reg) : null;

    /// <summary>⛔ <b>THE ONE TEST for "this written reference IS the predefined object reference
    /// EXCEPTION-OBJECT"</b> (ISO §2023:8.4.3.6) — spelling, FORM and EDITION together, so no caller can
    /// hold a different opinion about what the name is. It sits beside <see cref="CapacityRegisterFor"/> because it
    /// answers the same shape of question for the other implicitly-declared name, and because the RESOLVER is where
    /// the answer belongs: §2023:8.4.3.6.3 SR2 declares the name, no data description entry does, and a caller that does
    /// not ask gets "not defined" about a name the standard itself declares.
    /// <para>⛔ THE EDITION IS PART OF THE QUESTION, AND LEAVING IT OUT OF ONE ARM REJECTED LEGAL SOURCE. The
    /// object-orientation facility — and with it §2023:8.9's reservation of the word — arrived in COBOL-2002, so at
    /// <c>--std 85</c> EXCEPTION-OBJECT is an ORDINARY user-defined word: <c>01 EXCEPTION-OBJECT PIC X(4).</c>
    /// followed by <c>MOVE "ABCD" TO EXCEPTION-OBJECT</c> is conforming '85 source. When only the resolver arm
    /// carried the gate and the receiving screen compared the spelling by itself, that program drew
    /// COBOL2196 — SR1 quoted at a program that never referenced the register
    /// (feedback_two_arm_dispatch, feedback_edition_gate_sweep). From 2002 the reservation makes the name
    /// undeclarable, so there is nothing left for the interception to shadow.</para>
    /// <para>Only the plain unqualified / unsubscripted / unreference-modified form is the register:
    /// §2023:8.4.3.6.2's general format is the bare word, so a suffixed occurrence is some other (undefined)
    /// reference and must keep the ordinary resolution.</para></summary>
    internal bool IsExceptionObjectRegister(Core.DataReferenceContext dref) =>
        ReservedWords.Find("EXCEPTION-OBJECT")!.IsReservedAt(_data.Edition.DialectLevel)
        && dref.dataReferenceSuffix().Length == 0
        && Procedure.Verbs.PredefinedObjectRules.OoIsExceptionObject(dref.GetText(), _data.CobolWords);

    /// <summary>The place of one entry of the X3.23-1985 DEBUG-ITEM group, reached by the entry the group lists
    /// (MOVE CORRESPONDING's pair walk), or <see langword="null"/> for an item that is no register entry.</summary>
    internal DebugRegisterPlace? DebugRegisterPlaceOf(DataItem entry) => _data.State.Implicit.DebugPlaceOf(entry);

    /// <summary>The places of the named entries of the X3.23-1985 DEBUG-ITEM group, in the order of its description (general rule 10);
    /// the FILLER entries are not receivers (INITIALIZE: §2023:14.9.20.4 GR5a.2) and have no place.</summary>
    internal IEnumerable<DebugRegisterPlace> DebugItemMemberPlaces() =>
        _data.State.Implicit.DebugItemMembers.Select(m => new DebugRegisterPlace(m.Item, m.Member));

    /// <summary>The place a matched <see cref="CapacityRef"/> resolves to, REPORTING its fault when it has one —
    /// the single reporting site for every ill-formed reference to a named CAPACITY register. Every
    /// arm names the rule the reference breaks; none of them can be "not defined", because the name IS defined.
    /// <para>⚠ <b>DETERMINATION (<see cref="CapacityRefFault.UnderATable"/>)</b> — a dynamic-capacity table nested
    /// within another table is legal to DEFINE (§2023:8.5.1.9.1 SR3: it "may be nested in any combination to the same
    /// number of levels as a fixed-capacity table") and its register may be NAMED, but no reference to that register
    /// is writable. §2023:13.18.38.3 SR30 puts the register at the same level as the OCCURS entry — inside the outer
    /// table, and deliberately unlike the occurs-depending item, which §2023:13.18.38.3 SR20 forces OUTSIDE the table —
    /// so §2023:8.4.2.3.3 SR3 ("the number of subscripts shall equal the number of OCCURS clauses in the description of
    /// the table element being referenced") and SR5 ("Each table element reference shall be subscripted except
    /// when such reference appears" — seven contexts, none of them this) require one subscript per enclosing table,
    /// while §2023:13.18.38.3 SR31 forbids any. The reading REJECTED was "the bare name designates the capacity of every
    /// occurrence", the occurs-depending analogy: it has no textual support, and it contradicts the per-occurrence
    /// capacity model §2023:15.3's table(ALL) enumeration already rests on — each outer occurrence holds
    /// its own <c>CobolDynTable</c> with its own capacity, so one SET cannot mean all of them.</para></summary>
    private Place? CapacityPlaceOf(Core.DataReferenceContext dref, CapacityRef cap)
    {
        if (cap.Fault is CapacityRefFault.None) return cap.Place;
        // R30 purity: a probe never diagnoses, and a written reference is reported once. Every fault
        // but Ambiguous yields null at every ask; Ambiguous's --permissive pick must be the SAME place at every ask,
        // reported or not.
        bool report = ReportOnce(dref);
        if (!report && cap.Fault is not CapacityRefFault.Ambiguous) return null;
        string text = WrittenSource.Of(dref);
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
                // §2023:8.4.3.3.3 SR1 lives in ONE place — RefModExclusion — and the register answers it like any item.
                _data.Edition.Error(DiagnosticCatalog.RefModIdentifierNotPermitted,
                    $"'{text}': reference modification of {RefModBinder.RefModExclusion(cap.Register, _data.Edition.Edition) ?? "a CAPACITY register"} "
                    + $"is not permitted ({EditionInfo.Designated(RefModBinder.RefModIdentifierRule(_data.Edition.Edition))})");
                return null;
            case CapacityRefFault.Qualifiers:
                string innermost = cap.Register.Parent is { CobolName: { } p }
                    ? $"; the innermost permitted qualifier is '{p}'" : "";
                _data.Edition.Error(DiagnosticCatalog.CapacityRegisterQualifier,
                    $"'{text}': the written qualifiers do not name context of '{subject}'. {sr30} "
                    + "treats a CAPACITY register \"as though implicitly defined at the same level as the entry "
                    + $"containing the OCCURS clause\", so '{subject}' stands beside '{table}' and its qualifiers "
                    + $"are the group names above it{innermost}. {edition.CiteRuleFrom2014("§2014:8.4.1.1.2 SR4", "§2023:8.4.2.2.3 SR4")} requires them \"in the order "
                    + "of successively more inclusive levels in the hierarchy\".");
                return null;
            case CapacityRefFault.Ambiguous:
                // §2023:8.4.2.2.3 SR1, through the ONE verdict every name class shares. Its --permissive disposition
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
                    $"CapacityRefFault.{cap.Fault} carries no diagnostic (kb/Work PB457).");
        }
    }

    /// <summary>data-name-3's own rules at the edition in force: where it is defined, and that it is not subscripted.</summary>
    private string RegisterDefinitionRule => _data.Edition.Edition.CiteRuleFrom2014("§2014:13.18.38.2 SR30", "§2023:13.18.38.3 SR30");
    private string RegisterSubscriptRule => _data.Edition.Edition.CiteRuleFrom2014("§2014:13.18.38.2 SR31", "§2023:13.18.38.3 SR31");

    private void ReportSubscriptedRegister(string text, string subject, string table) =>
        _data.Edition.Error(DiagnosticCatalog.CapacityRegisterSubscripted,
            $"'{text}': '{subject}' is the CAPACITY register of the dynamic-capacity table '{table}' and "
            + $"{RegisterSubscriptRule} says \"Data-name-3 shall not be subscripted\". Write the register's "
            + "name alone (optionally qualified), and subscript the TABLE's elements instead.");

    private void ReportRegisterUnderATable(string text, string subject, string table) =>
        _data.Edition.Error(DiagnosticCatalog.CapacityRegisterUnderTable,
            $"'{text}': '{subject}' is the CAPACITY register of '{table}', which is itself subordinate to a "
            + $"table, so {RegisterDefinitionRule} places the register inside that outer table. "
            + $"{_data.Edition.Edition.CiteRule("§2014:8.4.1.2.2 SR3 and SR5", "§2023:8.4.2.3.3 SR3 and SR5", y2002: "§2002:8.4.1.2.2 SR3 and SR5", y2014: "§2014:8.4.1.2.2 SR3 and SR5")} then require one subscript per enclosing OCCURS clause, and {RegisterSubscriptRule} "
            + "forbids subscripting data-name-3 — no reference form is writable. Name the register only on "
            + "a dynamic-capacity table that has no table ancestor, or read the capacity with FUNCTION "
            + "LENGTH over the subscripted inner table instead.");

    /// <summary>The subscript rules of <paramref name="register"/> for a constant entry's length phrase, which measures it before it is minted
    /// and builds no place: the two faults a procedure-division reference has (<see cref="CapacityPlaceOf"/>). True having reported.</summary>
    internal bool RegisterLengthOperandRefused(Core.DataReferenceContext dref, DataItem register, bool subscripted)
    {
        string text = WrittenSource.Of(dref), subject = register.DisplayName, table = register.CapacityOf?.DisplayName ?? "the entry being described";
        if (subscripted) ReportSubscriptedRegister(text, subject, table);
        else if (register.SubscriptArity > 0) ReportRegisterUnderATable(text, subject, table);
        else return false;
        return true;
    }

}

/// <summary>A <c>dataReference</c> AS WRITTEN: the qualifier chain, the subscript group and the
/// reference-modification carriers, exactly as the source spells them and before any name is looked up.
/// <para>⛔ The <b>written</b> reference is a thing in its own right, and it is what a statement's own syntax
/// rules are about. ISO §2023:14.9.37.3 SR1 ("Identifier-1 shall not be reference-modified"), SR2 ("… shall not be
/// subscripted at the level for which the SEARCH is applicable") and SR3 ("… contained within one or more
/// other tables, for which the subscripting is still required") are three predicates over THIS, not over the
/// resolved item and not over a rendered access path — which is why SEARCH, which read only
/// <c>cobolWord()</c>, could enforce none of them and searched whichever table was declared first.</para></summary>
/// <param name="Written">The OF/IN qualifiers in written order, inner → outer, or null when the reference
/// carries none — the common case, which therefore allocates nothing.</param>
/// <param name="SubscriptGroup">The first <c>subscriptPart</c>: the reference's subscript list. Taken from the
/// base word's own suffix or from a qualification's suffix tail (<c>K OF E (IX)</c> hangs it off the
/// qualification).</param>
/// <param name="RefModPart">The first <c>refModPart</c> (<c>leftmost : length</c> as expressions).</param>
/// <param name="RefModCount">How many reference modifications the whole reference carries — §2023:8.4.3.3.3 SR3
/// admits at most one, and the count is the only way to see a second one.</param>
/// <param name="PropertyObject">The non-word object the qualifier chain ends in (<c>OF SELF</c>, <c>OF SUPER</c>,
/// <c>OF U AS C</c>, <c>OF FUNCTION F</c>, <c>OF NULL</c>) — §2023:8.4.3.1.2 Format 7's identifier-3 where a word cannot
/// spell it.</param>
internal readonly record struct WrittenReference(
    List<string>? Written,
    Core.SubscriptPartContext? SubscriptGroup,
    Core.RefModPartContext? RefModPart,
    int RefModCount,
    Core.PropertyObjectContext? PropertyObject)
{
    /// <summary>The shared empty qualifier list for an unqualified reference. Read-only by contract: every
    /// consumer (<see cref="NameResolution.ReportUnidentified"/>) only enumerates it.</summary>
    private static readonly List<string> NoQualifiers = [];

    /// <summary>The OF/IN qualifiers, inner → outer; empty for an unqualified reference.</summary>
    public List<string> Qualifiers => Written ?? NoQualifiers;

    /// <summary>True when the reference carries a reference modification in any of its spellings.</summary>
    public bool IsReferenceModified => RefModCount > 0;
}
