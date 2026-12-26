// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;                // ParserRuleContext — the source-element walk
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Bound;        // BoundDeclarative (a unit's or method's USE declaratives)
using WiseOwl.Cobol.Compiler.Binding.Model;        // Usage / PicCategory / PicInfo
using WiseOwl.Cobol.Compiler.Binding.Passes;       // GroupBindContext
using WiseOwl.Cobol.Frontend.Common;               // CobolLiteral (the one literal decoder)
using WiseOwl.Cobol.Editions;             // IDiagnosticSink / EditionDiagnostic / DiagnosticSeverity
using WiseOwl.Cobol.Frontend.Cst;         // DataReferenceCst.Register / SpecialRegister
using WiseOwl.Cobol.Frontend.Parsing;   // CobolParserCore / CobolParserCoreBaseVisitor
using WiseOwl.Cobol.Frontend.Preprocessor;// FlagDirective / FlagOption / FlagOptions / FlagDirectiveLine
using WiseOwl.Cobol.Runtime.IO;           // FileOpenMode (the USE-declarative open-mode ordinal, I-O-DECLARATIVE)
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Validation;

/// <summary>
/// The migration-flagging pass (ISO §2023:7.3.14 FLAG-02 / §2023:7.3.15 FLAG-14) — a sibling to
/// <see cref="VersionConformancePass"/>, run right after it in <c>CompilationGroupBinder</c>. It emits a Warning for every
/// construct that an active <c>&gt;&gt;FLAG-02</c>/<c>&gt;&gt;FLAG-14</c> option flags (GR1: the implementor SHALL
/// provide the warning mechanism). It is a SEPARATE pass, not a bolt-on, because flagging is an orthogonal axis to
/// edition gating: it fires on the user's DIRECTIVE STATE (a <c>&gt;&gt;FLAG</c> ON at the construct's line),
/// regardless of <c>--std</c>, and is ALWAYS a Warning (never fails the compile).
///
/// It is a PARSE-TREE visitor (the source-line reason, design D2): the flag fold is line-sensitive (GR2 — a flag
/// applies to the text FOLLOWING its directive), and a bound statement carries no uniform source line, whereas
/// every parse node has <c>ctx.Start.Line</c> — anchored to the same final-text lines as the
/// <see cref="FlagEvent"/>s (<see cref="FlagDirectiveProcessor"/> collects on the FINAL text). It reuses the
/// generated ANTLR base visitor (the same traversal mechanism the <see cref="VersionConformancePass"/> parse arm uses).
/// Syntactic options decide from the parse node directly; options needing a resolved fact read what the procedure binder
/// resolved the node to (<see cref="ResolvedOperands"/>), never a name. Design SSOT:
/// <c>docs/rearchitecture/DESIGN-flag-directives.md</c>.
/// </summary>
internal sealed partial class FlagConformancePass : CursorFollowingVisitor   // the cursor follows the walk
{
    private readonly FlagState _flag;
    private readonly IDiagnosticSink _sink;
    private readonly EditionInfo _edition;
    // ⛔ THE PASS RESOLVES NOTHING (it knows no name set either). Every detector that
    // needs a model fact — the FILE a WRITE targets (m WRITE-END-OF-PAGE: LINAGE), the REPORT a TERMINATE names (FLAG-02 f:
    // VARYING), the data item and the condition-name a FLAG-14 e/f test references (I-O-STATUS-04/07: a FILE STATUS item,
    // a level-88 on one), the operands of d MOVE-TO-SAME-NAME and the receivers of e RANGE-EXCEPTION-FOR-INDEX — reads
    // what the PROCEDURE BINDER resolved that operand node to, in the name scope it stands in (§2023:8.4.2.2.1,
    // §2023:8.4.6.2.1, a method's own names first §2023:11.7.4 GR5): DataBindState.ResolvedOperands, keyed by parse node.
    // It then reads the ROLE off the resolved object: the FileModel's Linage, the ReportModel's HasVarying, a DataItem
    // that IS (reference identity) some visible file's FileStatusItem. The pass builds no unit, method,
    // OPTIONS or declarative scope of its own and resolves no operand a second time; a scope rule the binder learns is
    // this pass's the day it lands.
    private readonly ResolvedOperands _resolved;
    // The procedure state of the source element whose text the walk is in (the binder's record of it: its files, its
    // configuration, the OPTIONS paragraph in effect for its body and its own USE declaratives), entered as the walk enters
    // the element's subtree and restored on exit, so a contained program or a method reads its own. Null only outside every
    // source element the binder bound.
    private ProcedureElement? _procedure;
    // The compile-time directive states the state-coupled options read: the >>REF-MOD-ZERO-LENGTH tri-state (i) and
    // the >>TURN EC-checking model (i needs EC-BOUND-REF-MOD; e needs EC-RANGE-INDEX).
    private readonly OnOffDirectiveState _refModZl;
    private readonly GroupChecking _checking;

    /// <summary>The checking state of the statements being walked: the group's directives, and inside an exception-checking PERFORM the state its phrases
    /// were bound under (<see cref="VisitStatementBlock"/>).</summary>
    private TurnState _turn;
    // FLAG-02 b EC-PROGRAM-EXCEPTIONS (§2023:7.3.14.4 GR4b): the SOURCE ELEMENTS of the compilation group (§2023:3.164 — a source
    // unit excluding any contained source units: a program, a function, a contained program, a class, an interface and
    // a method definition each), in source order, each recording whether its own text calls a function or invokes a
    // method. A >>TURN directive for an EC-PROGRAM-family exception is flagged (post-walk) when the source element it
    // belongs to calls or invokes. _activationSites is the BINDER's record of the activations that carry no syntactic
    // marker (DataBindState.ActivationSites).
    private readonly List<SourceElement> _elements = [];
    private SourceElement? _currentElement;
    private readonly IReadOnlySet<object> _activationSites;
    /// <summary>What each data description and report group entry described, the binders' own record of it: the completed
    /// description, which the pass reads instead of the clauses written on the entry (a TYPE clause's description is the item's,
    /// §2023:13.18.57.4 GR1).</summary>
    private readonly DescribedEntries _entries;

    /// <summary>The records of every binder of the group (<see cref="DescriptionDemand"/>), read as one: an entry and a VALUE operand
    /// belong to the one binder that read them.</summary>
    private sealed class DescribedEntries(IReadOnlyList<DescriptionDemand> demands)
    {
        public DataItem? ItemOf(CobolParserCore.DataDescriptionEntryContext entry) => First(demand => demand.ItemOf(entry));

        public PicInfo? ReportPictureOf(CobolParserCore.ReportGroupEntryContext entry) => First(demand => demand.ReportPictureOf(entry));

        public string? ValueTextOf(CobolParserCore.ValueClauseOperandContext operand) => First(demand => demand.ValueTextOf(operand));

        private T? First<T>(Func<DescriptionDemand, T?> read) where T : class
        {
            foreach (var demand in demands)
                if (read(demand) is { } found) return found;
            return null;
        }
    }

    /// <summary>One source element's own line span (its contained source units' text is inside it but not part of it —
    /// the innermost element containing a line owns that line) and whether it calls or invokes.</summary>
    private sealed class SourceElement(int firstLine, int lastLine)
    {
        public int FirstLine { get; } = firstLine;
        public int LastLine { get; } = lastLine;
        public bool CallsOrInvokes { get; set; }
    }

    /// <summary>The EC-PROGRAM-family exception-names whose <c>&gt;&gt;TURN</c> directive FLAG-02 b flags
    /// (§2023:7.3.14.4 GR4b) — EC-ALL plus the three EC-PROGRAM level-3 names.</summary>
    private static readonly IReadOnlySet<string> EcProgramFamily =
        new HashSet<string>(CobolNames.Comparer)
        { "EC-ALL", "EC-PROGRAM", "EC-PROGRAM-ARG-OMITTED", "EC-PROGRAM-NOT-FOUND" };

    private FlagConformancePass(FlagState flag, EditionInfo edition, IDiagnosticSink sink,
        OnOffDirectiveState refModZl, GroupChecking checking, ResolvedOperands resolved, IReadOnlySet<object> activationSites,
        DescribedEntries entries) : base(sink)
    {
        _entries = entries;
        _flag = flag;
        _edition = edition;
        _sink = sink;
        _refModZl = refModZl;
        _checking = checking;
        _turn = checking.Directives;
        _resolved = resolved;
        _activationSites = activationSites;
    }

    /// <summary>Flag every construct an active FLAG option covers. A no-op (no walk) when no FLAG directive is
    /// present — the zero-overhead invariant: a source with no <c>&gt;&gt;FLAG</c> line is byte-identical to a
    /// build without this pass.</summary>
    public static void Run(GroupBindContext group, FlagState flag, EditionContext sink)
    {
        if (!flag.Any) return;

        // The binder's records, read whole after the last appender (ProcedureBound) — every forest of the group, program,
        // class half and interface alike: what each operand node resolved to and each source element's procedure state
        // (DataBindState.ResolvedOperands), and the function activations and property references that look like data
        // references (DataBindState.ActivationSites).
        var binders = group.AllBindersAndInterfaces().ToList();
        var resolved = ResolvedOperands.Union(binders.Select(binder => binder.State.ResolvedOperands));
        var activationSites = new HashSet<object>(ReferenceEqualityComparer.Instance);
        foreach (var binder in binders) activationSites.UnionWith(binder.State.ActivationSites);

        var entries = new DescribedEntries([.. binders.Select(binder => binder.Demand)]);
        var pass = new FlagConformancePass(flag, sink.Edition, sink, group.Session.RefModZeroLength, group.Session.Checking, resolved, activationSites, entries);
        pass.VisitPositioned(group.Tree);
        pass.FlagEcProgramDirectives();   // b EC-PROGRAM-EXCEPTIONS — cross-ref >>TURN lines with the source elements that call/invoke
    }

    /// <summary>FLAG-02 b EC-PROGRAM-EXCEPTIONS (§2023:7.3.14.4 GR4b) — flag EACH <c>&gt;&gt;TURN</c> directive that names an
    /// EC-PROGRAM-family exception when the source element it belongs to calls a function or invokes a method. Runs
    /// after the walk: the directive lines come from <see cref="TurnState"/> (a frontend event, not a parse node), and
    /// the elements' call facts were collected during the walk. Each warning is positioned AT its directive's line, so
    /// two qualifying directives in one element are two located warnings, never one that names neither.</summary>
    private void FlagEcProgramDirectives()
    {
        foreach (int line in _checking.Directives.DirectiveLinesNaming(EcProgramFamily).Distinct())
            if (SourceElementOf(line) is { CallsOrInvokes: true })
                FlagAtLine(FlagOption.Flag02EcProgramExceptions, line,
                    "the >>TURN for an EC-PROGRAM-family exception in a source element that calls a function or invokes a method");
    }

    /// <summary>The source element a directive written on <paramref name="line"/> belongs to: the INNERMOST element whose
    /// span contains the line (a contained program, a method, … is its own source element — §2023:3.164 excludes it from
    /// its container — so its call/invoke does not count for a containing element's directive, and vice versa); a
    /// directive written BEFORE an element's IDENTIFICATION DIVISION (it is in no element's span yet) belongs to the
    /// element that follows it, the one whose text it governs (§2023:7.3.25.4 GR6: a TURN governs the statements that follow
    /// it) — the earliest-starting element after the line, the OUTERMOST when a container and its first contained
    /// element start together (they are recorded outermost first). Null after the last element.</summary>
    private SourceElement? SourceElementOf(int line)
    {
        SourceElement? inner = null, next = null;
        foreach (var e in _elements)
        {
            if (e.FirstLine <= line && line <= e.LastLine)
            {
                if (inner is null || e.LastLine - e.FirstLine <= inner.LastLine - inner.FirstLine) inner = e;
            }
            else if (e.FirstLine > line && next is null)
                next = e;
        }
        return inner ?? next;
    }

    // ── The source-element walk (§2023:3.164). Every definition that is a source unit opens an element; a program unit
    //    (outermost, contained, or a function) and a method also enter the procedure state the binder recorded for it,
    //    keyed by the node it recorded it for (a unit's IDENTIFICATION DIVISION — the one node a contained program shares
    //    with the synthetic unit context its binder is built over — and a method's definition). ──

    public override object? VisitProgramUnit(CobolParserCore.ProgramUnitContext ctx) => VisitElement(ctx, ctx.identificationDivision());

    public override object? VisitNestedProgram(CobolParserCore.NestedProgramContext ctx) => VisitElement(ctx, ctx.identificationDivision());

    public override object? VisitClassDefinition(CobolParserCore.ClassDefinitionContext ctx) => VisitElement(ctx, null);

    public override object? VisitInterfaceDefinition(CobolParserCore.InterfaceDefinitionContext ctx) => VisitElement(ctx, null);

    /// <summary>A method is a source element of its own: its statements are read with ITS procedure state —
    /// its own OPTIONS paragraph (§2023:11.9.4 GR1) and its own USE declaratives over its class half's files.</summary>
    public override object? VisitMethodDefinition(CobolParserCore.MethodDefinitionContext ctx) => VisitElement(ctx, ctx);

    /// <summary>Open the source element <paramref name="ctx"/> for the walk of its subtree and close it on exit, entering the
    /// procedure state the binder recorded for <paramref name="recordedAt"/> (an element it recorded none for keeps the
    /// enclosing one).</summary>
    private object? VisitElement(ParserRuleContext ctx, ParserRuleContext? recordedAt)
    {
        var element = new SourceElement(ctx.Start.Line, ctx.Stop?.Line ?? ctx.Start.Line);
        _elements.Add(element);
        var (enclosing, enclosingProcedure) = (_currentElement, _procedure);
        _currentElement = element;
        if (recordedAt is not null && _resolved.ElementOf(recordedAt) is { } procedure) _procedure = procedure;
        try { return base.VisitChildren(ctx); }
        finally { (_currentElement, _procedure) = (enclosing, enclosingProcedure); }
    }

    /// <summary>GR4 d's two questions of the USE declaratives a statement of the current element can select, asked of the Format-1 ones
    /// (<see cref="BoundDeclarative.ModeIndex"/> is the <see cref="FileOpenMode"/> ordinal; null for a file-name-targeted or
    /// Format-3/4 declarative, which GR4 d does not consider): whether ANY is an open-mode declarative (USE … ON
    /// INPUT/OUTPUT/I-O/EXTEND — the INVALID-KEY rule), and whether an INPUT or I-O one is (the AT-END rule).</summary>
    private bool HasModeDeclarative => _procedure?.Declaratives.Any(d => d.ModeIndex is not null) == true;

    private bool HasReadModeDeclarative => _procedure?.Declaratives.Any(
        d => d.ModeIndex == (int)FileOpenMode.Input || d.ModeIndex == (int)FileOpenMode.IO) == true;

    // ── FLAG-02 b EC-PROGRAM-EXCEPTIONS (§2023:7.3.14.4 GR4b) — record that the current source element calls a function
    //    (a FUNCTION activation, a keyword-omitted function-identifier §2023:8.4.3.2.3 SR2) or invokes a method (INVOKE,
    //    the §2023:8.4.3.4 inline method invocation, or a §2023:8.4.3.9 property reference, whose accessor is a method). The
    //    >>TURN directives are flagged post-walk (FlagEcProgramDirectives), keyed on the source element they belong to. ──
    public override object? VisitFunctionCall(CobolParserCore.FunctionCallContext ctx)
    {
        NoteActivation();
        FlagReference(ctx);
        return base.VisitChildren(ctx);
    }

    public override object? VisitInvokeStatement(CobolParserCore.InvokeStatementContext ctx)
    {
        NoteActivation();
        return base.VisitChildren(ctx);
    }

    public override object? VisitInlineMethodInvocation(CobolParserCore.InlineMethodInvocationContext ctx)
    {
        NoteActivation();
        FlagReference(ctx);
        return base.VisitChildren(ctx);
    }

    /// <summary>A data reference the BINDER resolved to a keyword-omitted function-identifier or a property reference
    /// (<see cref="DataBindState.ActivationSites"/>): the two activations whose text looks like a data reference.</summary>
    public override object? VisitDataReference(CobolParserCore.DataReferenceContext ctx)
    {
        if (IsActivation(ctx)) NoteActivation();
        FlagReference(ctx);
        return base.VisitChildren(ctx);
    }

    /// <summary>⛔ THE ONE DOOR FOR EVERY WRITTEN REFERENCE TO A DATA ITEM OR A FUNCTION, whichever node the parser gave it: the word
    /// FUNCTION written, omitted (a data reference to the parser, §2002:8.4.2.2.2 SR2), or an inline method invocation. Each option
    /// that names a function or a referenced item is asked here, of what the binder resolved the node to.</summary>
    private void FlagReference(ParserRuleContext reference)
    {
        FlagFunctionReference85(reference);       // FLAG-85 g NUMVAL, e FUNCTION-ARGUMENT
        FlagNativeArithmeticFunction(reference);  // FLAG-NATIVE-ARITHMETIC
        FlagZeroLengthReference(reference);       // FLAG-85 k ZERO-LENGTH
    }

    private void NoteActivation()
    {
        if (_currentElement is not null) _currentElement.CallsOrInvokes = true;
    }

    /// <summary>Emit the option's warning (the ONE <see cref="FlagOptions.Warning"/>) if it is flagging at
    /// <paramref name="line"/>, positioned where the sink's cursor stands (the walk follows the construct).</summary>
    private void Flag(FlagOption option, int line, string where)
    {
        if (_flag.IsOnAt(line, option)) _sink.Report(FlagOptions.Warning(option, where, _edition));
    }

    /// <summary><see cref="Flag"/> for a construct that is NOT a parse node of the walk — a compiler directive (the
    /// <c>&gt;&gt;TURN</c> of FLAG-02 b), known only by its resultant-text line: the warning is positioned AT that line
    /// (column 0, the directive's own start — the form <c>TurnState.Build</c> positions its directive diagnostics
    /// in). Without a position the warning carries no location and two identical unlocated warnings collapse into one.</summary>
    private void FlagAtLine(FlagOption option, int line, string where)
    {
        using var _ = _sink.At(line, 0);
        Flag(option, line, where);
    }

    // ── FLAG-14 h READ-PREVIOUS (§2023:7.3.15.4 GR4h) — a READ … PREVIOUS (sequential or keyed; the parse rule is
    //    common). Purely syntactic. ──
    public override object? VisitReadStatement(CobolParserCore.ReadStatementContext ctx)
    {
        if (ctx.readDirection()?.PREVIOUS() is not null)
            Flag(FlagOption.Flag14ReadPrevious, ctx.Start.Line, "the READ PREVIOUS statement");

        // d I-O-DECLARATIVE — a READ retrieving SEQUENTIALLY (a NEXT/PREVIOUS direction, or the file's access mode is
        // sequential) is AT-END-capable: flag it lacking AT END when an INPUT/I-O declarative is present. Otherwise
        // it is a random (keyed) read → INVALID-KEY-capable: flag it lacking INVALID KEY when any open-mode
        // declarative is present. A file that does not resolve stays unflagged (no organization ⇒ neither branch fires).
        var file = _resolved.FileOf(ctx.fileName());
        FlagReadZeroLength(file, ctx.Start.Line);   // FLAG-85 k ZERO-LENGTH
        bool sequential = ctx.readDirection() is not null || file?.AccessMode == FileAccessMode.Sequential;
        if (sequential)
        {
            if (!Specifies(ctx.conditionalPhrases(), ConditionalPhraseFamily.AtEnd) && HasReadModeDeclarative)
                FlagIoDeclarative(ctx.Start.Line, "a READ without an AT END phrase");
        }
        else
            IoDeclarativeInvalidKey(InvalidKeyVerb.Read, ctx.conditionalPhrases(), file, ctx.Start.Line);
        return base.VisitChildren(ctx);
    }

    // ── FLAG-02 c I-O-STATUS-07 (§2023:7.3.14.4 GR4c) — a CLOSE specifying WITH NO REWIND or the REEL/UNIT phrase
    //    (§2023:14.9.6.3 SR2 makes REEL and UNIT one phrase). Purely syntactic; one flag per CLOSE statement. ──
    public override object? VisitCloseStatement(CobolParserCore.CloseStatementContext ctx)
    {
        foreach (var phrase in ctx.closeFilePhrase())
        {
            var opt = phrase.closeOption();
            if (opt is null) continue;
            // §2023:7.3.14.4 GR4 c names "the WITH NO REWIND phrase or the UNIT phrase" — and §2023:14.9.6.3 SR2 makes
            // REEL the SAME phrase as UNIT ("The words REEL and UNIT are equivalent"), so a CLOSE written with
            // REEL specifies the UNIT phrase and flags identically. The old predicate deliberately excluded
            // REEL on a misreading of GR4 c — a second consumer of one parse node breaking a spelling
            // equivalence the semantic consumer kept.
            if (opt.REEL() is not null || opt.UNIT() is not null || (opt.NO() is not null && opt.REWIND() is not null))
            {
                Flag(FlagOption.Flag02IoStatus07, ctx.Start.Line, "the CLOSE WITH NO REWIND / UNIT statement");
                break;   // GR4 c flags the CLOSE statement once, however many such phrases it carries
            }
        }
        return base.VisitChildren(ctx);
    }

    // ── FLAG-14 i REF-MOD-ZERO-LENGTH (§2023:7.3.15.4 GR4 i; E.2 item 23) — a reference modification flagged ONLY when
    //    the >>REF-MOD-ZERO-LENGTH directive is UNSPECIFIED (neither explicit ON nor OFF) at the site AND
    //    EC-BOUND-REF-MOD checking is on there (a zero-length result would then raise the exception). Every ref-mod
    //    is ONE parse node, `refModSpec`.
    //    GR4 i flags "a reference modification of a data-item" — the reference modification of a FUNCTION's result
    //    (`FUNCTION UPPER-CASE (X) (1:2)`, or the keyword-omitted form) is not one. ──
    public override object? VisitRefModSpec(CobolParserCore.RefModSpecContext ctx)
    {
        if (!ModifiesAFunctionResult(ctx)) FlagRefMod(ctx.Start.Line);
        return base.VisitChildren(ctx);
    }

    /// <summary>Whether the reference modification <paramref name="refMod"/> modifies the RESULT of a function rather
    /// than a data item: its host — the nearest enclosing function call, or data reference — is a FUNCTION activation (an
    /// explicit <c>functionCall</c>, or a data reference the binder resolved to a keyword-omitted function,
    /// <see cref="DataBindState.ActivationSites"/>).</summary>
    private bool ModifiesAFunctionResult(ParserRuleContext refMod)
    {
        for (var host = refMod.Parent; host is not null; host = host.Parent)
            switch (host)
            {
                case CobolParserCore.FunctionCallContext: return true;
                case CobolParserCore.DataReferenceContext dref: return IsActivation(dref);
            }
        return false;
    }

    /// <summary>Whether the binder resolved <paramref name="dref"/> to a keyword-omitted function activation: the
    /// reference itself, or — for one written inside a subscript, which the subscript renderer binds from its tokens —
    /// its head token (PositionBinder.IsFunctionBearing records that).</summary>
    private bool IsActivation(CobolParserCore.DataReferenceContext dref)
        => _activationSites.Contains(dref) || _activationSites.Contains(dref.Start);

    /// <summary>A phrase of an exception-checking PERFORM is read under the checking its implicit TURN directives leave in force (§2023:14.9.28.4 GR14):
    /// an option that flags a statement "when checking … is enabled" counts that way of enabling it as it counts a directive.</summary>
    public override object? VisitStatementBlock(CobolParserCore.StatementBlockContext ctx)
    {
        if (_checking.StateOf(ctx) is not { } state) return base.VisitChildren(ctx);
        var outer = _turn;
        _turn = state;
        try { return base.VisitChildren(ctx); }
        finally { _turn = outer; }
    }

    private void FlagRefMod(int line)
    {
        if (_refModZl.IsUnspecifiedAt(line) && _turn.Enabled("EC-BOUND-REF-MOD", null, line))
            Flag(FlagOption.Flag14RefModZeroLength, line,
                "the reference modification (>>REF-MOD-ZERO-LENGTH unspecified and EC-BOUND-REF-MOD checking on)");
    }

    // ── The VALUE-clause data options — anchored at the VALUE clause's source line (the flaggable syntax). The VALUE clause
    //    is the one WRITTEN on the entry; the description it applies to is the item the data binder bound the entry to
    //    (DescriptionDemand.ItemOf): its completed description, with a TYPE clause expanded (§2023:13.18.57.4 GR1), a group's
    //    USAGE applied to its elementary items (§2023:13.18.60.4 GR1) and the category a BLANK WHEN ZERO clause, the unit's
    //    CURRENCY SIGN and DECIMAL-POINT IS COMMA give the PICTURE (§2023:13.18.8.4 GR2, §2023:13.18.40). The pass derives
    //    none of it from the clauses. An entry that described no item (a 66 or 88 entry, a malformed one) has no
    //    description to flag. The report section's items are data items too, and its VALUE clause (format 4) takes the same
    //    numeric-edited rules (§2023:13.18.63.3 SR6 "literals in formats 1, 2, and 4", SR34); the screen section's takes no
    //    numeric literal and no figurative constant (SR15). k reaches every data item; g/l/j reach numeric-edited items. ──
    public override object? VisitDataDescriptionEntry(CobolParserCore.DataDescriptionEntryContext ctx)
    {
        if (WrittenValue(ctx) is { } value && _entries.ItemOf(ctx) is { } item)
            FlagValue(value, HasNoSpecifiedLength(item), item.Pic);
        return base.VisitChildren(ctx);
    }

    public override object? VisitReportGroupEntry(CobolParserCore.ReportGroupEntryContext ctx)
    {
        var clauses = ctx.reportGroupBody().reportGroupClause();
        if (clauses.Select(clause => clause.valueClause()).LastOrDefault(clause => clause is not null) is { } value
            && _entries.ReportPictureOf(ctx) is { } picture)
            // A picture the VALUE literal implies (§2023:13.15.3 SR14) specifies no length of its own.
            FlagValue(value, noSpecifiedLength: clauses.All(clause => clause.pictureClause() is null), picture);
        return base.VisitChildren(ctx);
    }

    /// <summary>Flag g, j, k and l at one VALUE clause. What an operand specifies is the literal it stands for, as the data binder read
    /// it (<see cref="DescriptionDemand.ValueTextOf"/>): a constant-name is its literal (§2023:13.10.4 GR1) and a concatenation
    /// expression the literal it is equivalent to (§2023:8.8.3.3 GR3).</summary>
    private void FlagValue(CobolParserCore.ValueClauseContext value, bool noSpecifiedLength, PicInfo? picture)
    {
        int line = value.Start.Line;
        bool figurative = false, zero = false, unedited = false;
        foreach (string text in ValueOperandsOf(value).Select(_entries.ValueTextOf).OfType<string>())
        {
            var constant = FigurativeConstants.Classify(text);
            if (constant.Kind is null && constant.AllLiteral is null) unedited |= HasNoEditingSymbols(text);
            else (figurative, zero) = (true, zero || constant.Kind == 'Z');
        }

        // k VALUE-FIG-CON-LENGTH (§2023:7.3.15.4 GR4 k; E.2 item 11): a figurative constant in the VALUE clause of a data
        // item with no specified length.
        if (figurative && noSpecifiedLength)
            Flag(FlagOption.Flag14ValueFigConLength, line,
                "a figurative constant in the VALUE clause of a data item with no specified length");
        if (picture is not { Category: PicCategory.NumericEdited }) return;
        // g NUM-ED-ZERO-FIGCONST + l VALUE-ZERO — the figurative constant ZERO (ZERO/ZEROS/ZEROES, with or without ALL). One
        // condition, two independently-toggled options.
        if (zero)
        {
            Flag(FlagOption.Flag14NumEdZeroFigconst, line, "the figurative constant ZERO in the VALUE clause of a numeric-edited item");
            Flag(FlagOption.Flag14ValueZero, line, "the figurative constant ZERO in the VALUE clause of a numeric-edited item");
        }
        // j VALUE-EDITING — a LITERAL (numeric or nonnumeric, NOT a figurative constant) carrying no editing symbols.
        // §2023:13.18.63.3 SR6/SR11 + E.2 item 29: at 2023 editing is auto-supplied for a numeric literal and compulsory for an
        // alphanumeric/national literal (both changed 2014→2023).
        if (unedited)
            Flag(FlagOption.Flag14ValueEditing, line, "a numeric-edited VALUE literal that contains no editing symbols");
    }

    /// <summary>The literal operands of a data-item, table or report-section VALUE clause (§2023:13.18.63.2 formats 1, 2 and 4): the
    /// subscripts of a FROM or TO phrase are none.</summary>
    private static IEnumerable<CobolParserCore.ValueClauseOperandContext> ValueOperandsOf(CobolParserCore.ValueClauseContext value)
        => value.valueItem().SelectMany(item => item.valueClauseOperand())
            .Concat(value.valueClauseTablePhrase().SelectMany(phrase => phrase.valueClauseOperand()));

    // ── FLAG-14 b COMPILE-TIME-ARITHMETIC-EXPRESSIONS (§2023:7.3.15.4 GR4b) at the CONSTANT entry — arithmetic-expression-1
    //    of `CONSTANT AS …` is a compile-time arithmetic expression (§2023:7.3.6.1; "may be specified in the DEFINE and
    //    EVALUATE directives, in a constant conditional expression, and in a constant entry"). The directive operands
    //    are flagged at the conditional-compilation stage; this is the one site that stage never sees. Both ask
    //    FlagOptions.IsFlaggableCompileTimeArithmetic. ──
    public override object? VisitConstantEntryBody(CobolParserCore.ConstantEntryBodyContext ctx)
    {
        if (ctx.constantValue()?.arithmeticExpression() is { } expression
            && FlagOptions.IsFlaggableCompileTimeArithmetic(expression))
            Flag(FlagOption.Flag14CompileTimeArithmeticExpressions, ctx.Start.Line,
                "the arithmetic expression of a CONSTANT entry");
        return base.VisitChildren(ctx);
    }

    // ── FLAG-14 m WRITE-END-OF-PAGE (§2023:7.3.15.4 GR4m) — a WRITE that ALLOWS an END-OF-PAGE phrase (its file has a
    //    LINAGE clause, §2023:14.9.51) but does not specify it. "The END-OF-PAGE phrase" is the positive AT END-OF-PAGE
    //    phrase: §2023:14.9.51.3 SR19 names it and the NOT END-OF-PAGE phrase separately, so a WRITE written with only the
    //    NOT phrase does not specify it. The "allows EOP" fact is the LINAGE of the file the WRITE's operand names (the
    //    FILE file-name, or the file whose logical record the record-name, qualified or not, names — TargetFile); anchored
    //    at the WRITE. ──
    public override object? VisitWriteStatement(CobolParserCore.WriteStatementContext ctx)
    {
        var file = TargetFile(ctx.fileName(), ctx.recordName());
        if (file?.Linage is not null
            && !Specifies(ctx.conditionalPhrases(), ConditionalPhraseFamily.EndOfPage))
            Flag(FlagOption.Flag14WriteEndOfPage, ctx.Start.Line,
                "the WRITE without an END-OF-PAGE phrase (the file has a LINAGE clause)");
        // d I-O-DECLARATIVE — a WRITE to a keyed file (INVALID-KEY-capable) without an INVALID KEY phrase.
        IoDeclarativeInvalidKey(InvalidKeyVerb.Write, ctx.conditionalPhrases(), file, ctx.Start.Line);
        return base.VisitChildren(ctx);
    }

    // ── FLAG-14 d I-O-DECLARATIVE (§2023:7.3.15.4 GR4 d; E.2 item 19) — the remaining INVALID-KEY-capable statements
    //    (REWRITE / DELETE / START on a keyed file). Each is flagged, lacking its INVALID KEY phrase, when the unit
    //    has an INPUT/OUTPUT/I-O/EXTEND USE declarative (which now executes on the exception at 2023). ──
    public override object? VisitRewriteStatement(CobolParserCore.RewriteStatementContext ctx)
    {
        IoDeclarativeInvalidKey(InvalidKeyVerb.Rewrite, ctx.conditionalPhrases(),
            TargetFile(ctx.fileName(), ctx.recordName()), ctx.Start.Line);
        return base.VisitChildren(ctx);
    }

    public override object? VisitDeleteStatement(CobolParserCore.DeleteStatementContext ctx)
    {
        IoDeclarativeInvalidKey(InvalidKeyVerb.Delete, ctx.conditionalPhrases(),
            _resolved.FileOf(ctx.fileName()), ctx.Start.Line);
        return base.VisitChildren(ctx);
    }

    public override object? VisitStartStatement(CobolParserCore.StartStatementContext ctx)
    {
        IoDeclarativeInvalidKey(InvalidKeyVerb.Start, ctx.conditionalPhrases(),
            _resolved.FileOf(ctx.fileName()), ctx.Start.Line);
        return base.VisitChildren(ctx);
    }

    /// <summary>Rule 1 of GR4 d — flag a statement that CAN be specified with an INVALID KEY phrase
    /// (<see cref="IoPhraseAdmission.AdmitsInvalidKey"/>: §2023:7.3.15.4 GR4d) "can be specified with an INVALID KEY
    /// phrase") but lacks it, when the unit has ANY open-mode USE declarative.</summary>
    private void IoDeclarativeInvalidKey(InvalidKeyVerb verb, CobolParserCore.ConditionalPhrasesContext? phrases, FileModel? file, int line)
    {
        if (!Specifies(phrases, ConditionalPhraseFamily.InvalidKey) && HasModeDeclarative && IoPhraseAdmission.AdmitsInvalidKey(verb, file))
            FlagIoDeclarative(line, "an I-O statement without an INVALID KEY phrase");
    }

    /// <summary>Whether a statement specifies the phrase GR4 d or m names: the INVALID KEY, AT END or END-OF-PAGE phrase itself. Its
    /// NOT twin is another phrase, which the general formats print and the rules name beside it (§2023:14.9.51.3 SR19), and which leaves
    /// the exception to the declarative (§2023:9.1.14 GR3), so a statement written with only the NOT phrase is without the phrase.</summary>
    private static bool Specifies(CobolParserCore.ConditionalPhrasesContext? phrases, ConditionalPhraseFamily family)
        => ConditionalPhrases.Find(phrases, new(family, Negated: false)) is not null;

    private void FlagIoDeclarative(int line, string what)
        => Flag(FlagOption.Flag14IoDeclarative, line,
            $"{what} while an INPUT/OUTPUT/I-O/EXTEND USE declarative is in effect (it now executes on the exception)");

    /// <summary>The <see cref="FileModel"/> a WRITE/REWRITE targets, as the binder resolved its operand: the file the explicit
    /// <c>FILE file-name</c> names when it is written, else the file of which the record-name reference names a logical record
    /// (qualified or not: <c>REC IN F</c> names the same record as <c>REC</c> when it is unique;
    /// <c>FileOperandResolution.ResolveRecordName</c>), so the two forms of one WRITE find one file, in a program and in a
    /// method alike. Null when the binder resolved no file.</summary>
    private FileModel? TargetFile(CobolParserCore.FileNameContext? file, CobolParserCore.RecordNameContext? record)
        => _resolved.FileOf(file is not null ? file : record?.dataReference());

    // ── FLAG-02 f TERMINATE-WITH-VARYING (§2023:7.3.14.4 GR4f) — a TERMINATE of a report whose description contains a
    //    VARYING clause (§2023:13.18.64). Flagged once per TERMINATE when any named report carries a VARYING; each named
    //    report is the one the binder resolved the report-name to (its own, or a container's GLOBAL one). ──
    public override object? VisitTerminateStatement(CobolParserCore.TerminateStatementContext ctx)
    {
        foreach (var report in ctx.reportName())
            if (_resolved.ReportOf(report) is { HasVarying: true })
            {
                Flag(FlagOption.Flag02TerminateWithVarying, ctx.Start.Line,
                    "the TERMINATE of a report whose description contains a VARYING clause");
                break;
            }
        return base.VisitChildren(ctx);
    }

    // ── FLAG-02 d MOVE-TO-SAME-NAME (§2023:7.3.14.4 GR4d) — a MOVE whose sending and a receiving operand are described
    //    by the SAME data description entry (symbol identity: both resolve to the one <see cref="DataItem"/>, so
    //    differing subscripts / ref-mod of one item still count — §2023:14.9.39 "same data description entry"), when that
    //    DDE is (1) of category alphanumeric-edited — the category of the OPERANDS, so a reference-modified operand
    //    (alphanumeric, §2023:8.4.3.3.4 GR6a) does not meet it — or (2) has a subordinate OCCURS…DEPENDING whose DEPENDING
    //    item is subordinate to it. Each operand is the data item the binder resolved it to. ──
    public override object? VisitMoveStatement(CobolParserCore.MoveStatementContext ctx)
    {
        FlagMove85(ctx);   // FLAG-85 b CORRESPONDING, c DE-EDITING, f MOVE, k ZERO-LENGTH
        // The pairs the binder moved, of either format; with the CORRESPONDING phrase its two groups as written are operands too.
        // GR4 d flags the MOVE once, however many pairs share a data description entry.
        if (_resolved.PairsOf(ctx).Any(pair => pair.Sending is BoundFieldOperand { Place: var sending }
                && ReferenceEquals(sending.Item, pair.Receiving.Item)
                && MoveToSameNameFlaggable(sending.Item, operandsRefModified: sending is RefModPlace || pair.Receiving is RefModPlace))
            || ctx.sendingIdentifier()?.dataReference() is { } from && ctx.receivingIdentifier()?.dataReference() is { } to
                && _resolved.ItemOf(from) is { } group && ReferenceEquals(group, _resolved.ItemOf(to))
                && MoveToSameNameFlaggable(group, operandsRefModified: false))
            Flag(FlagOption.Flag02MoveToSameName, ctx.Start.Line,
                "the MOVE whose sending and receiving operands are the same data description entry");
        return base.VisitChildren(ctx);
    }

    /// <summary>Whether a same-DDE MOVE operand triggers GR4 d: (1) the OPERANDS are category alphanumeric-edited (the
    /// ONE established test — <see cref="PicCategory.Alphanumeric"/> storage carrying an edit mask, §2023:13.18.40 — on an
    /// operand that is not reference-modified: for a reference-modified unique data item "the category
    /// alphanumeric-edited is considered class and category alphanumeric", §2023:8.4.3.3.4 GR6 a, so the operand's category
    /// is not the DDE's), or (2) the DDE includes a subordinate OCCURS…DEPENDING clause whose DEPENDING item is
    /// subordinate to it (§2023:13.18.38 — a group moved to itself whose length depends on a count inside the moved region;
    /// a property of the entry, which a reference modification does not change).
    /// <para>⛔ NATIONAL-EDITED IS DELIBERATELY ABSENT, and it is not an oversight: §2023:7.3.14.4
    /// GR4 d) 1. names "category alphanumeric-edited" and stops, while §2023:14.9.25.4 GR6b.1 — the rule about the
    /// same overlap — names "alphanumeric-edited or national-edited". The FLAG is narrower than the undefined
    /// behaviour it flags, in the printed standard, so this reads <see cref="PicInfo.EditMask"/> beside the
    /// ALPHANUMERIC category rather than <c>PicInfo.IsCharacterEdited</c>. Widening it would flag conforming
    /// source under a directive whose own rule does not cover it.</para></summary>
    private static bool MoveToSameNameFlaggable(DataItem item, bool operandsRefModified)
        => (!operandsRefModified && item.Pic is { Category: PicCategory.Alphanumeric, EditMask: not null })
        || (RecordTree.OdoTableBeneath(item) is { OccursSpec.Depending: { } dep } && OdoModel.IsWithin(dep, item));

    // ── FLAG-02 e RANGE-EXCEPTION-FOR-INDEX (§2023:7.3.14.4 GR4e) — a Format-1 index-assignment (SET … TO) or Format-2
    //    index-arithmetic (SET … UP/DOWN BY) whose receiving field is an INDEX-NAME, flagged when EC-RANGE-INDEX
    //    checking is enabled. **Only an index-NAME receiver range-checks** (§2023:14.9.39.4 Format-1 GR2a / Format-2 GR4a):
    //    a class-index DATA item (USAGE INDEX) receiver copies its value UNCHANGED (Format-1 GR2b) and never raises
    //    EC-RANGE-INDEX, so it is NOT flagged. A receiver is an index-name iff its base name is in the current unit's
    //    INDEXED BY registry (ForestSlice.IndexNames); a data-name / pointer / capacity / dynamic-length receiver of
    //    the SHARED SET-TO / SET-UP/DOWN grammar (Formats 5/10/14/16) is intrinsically excluded (never an index-name). ──
    //    The one setToStatement rule carries every SET … TO shape; Format 1's is the one whose sender is
    //    the arithmetic arm and which spells no ADDRESS phrase (a NULL sender and Format 7's spelling are never Format 1).
    public override object? VisitSetToStatement(CobolParserCore.SetToStatementContext ctx)
    {
        if (ctx.setToSender().arithmeticExpression() is not null && !ctx.SpellsAddressPhrase())
            FlagIndexSet(SetReceiverReferences(ctx.setToReceiver()), ctx.Start.Line);
        return base.VisitChildren(ctx);
    }

    public override object? VisitSetIndexStatement(CobolParserCore.SetIndexStatementContext ctx)
    {
        FlagIndexSet(SetReceiverReferences(ctx.setReceivingIdentifier()), ctx.Start.Line);
        return base.VisitChildren(ctx);
    }

    /// <summary>The data-reference receivers of a SET (a non-receivable identifier form was refused at bind, and is no index-name).</summary>
    private static CobolParserCore.DataReferenceContext[] SetReceiverReferences(
        CobolParserCore.SetReceivingIdentifierContext[] receivers) =>
        receivers.Select(r => r.dataReference()).OfType<CobolParserCore.DataReferenceContext>().ToArray();

    /// <summary>The data-reference receivers of a Format-1-shaped setToStatement (one that spells no ADDRESS phrase, so
    /// no receiver carries <c>ADDRESS OF</c>).</summary>
    private static CobolParserCore.DataReferenceContext[] SetReceiverReferences(
        CobolParserCore.SetToReceiverContext[] receivers) =>
        receivers.Select(r => r.dataReference()).OfType<CobolParserCore.DataReferenceContext>().ToArray();

    /// <summary>Flag the SET once (GR4 e) when a receiving operand is an index-name AND EC-RANGE-INDEX checking is enabled
    /// at the statement line — the same <see cref="TurnState"/> read i uses for EC-BOUND-REF-MOD; the fold honours the
    /// exception hierarchy, so an enabling <c>&gt;&gt;TURN EC-RANGE</c> / <c>EC-ALL</c> also counts.</summary>
    private void FlagIndexSet(IReadOnlyList<CobolParserCore.DataReferenceContext> receivers, int line)
    {
        foreach (var recv in receivers)
        {
            // An index-name VISIBLE where the statement stands — the method's own (§2023:11.7.4 GR5) or the unit's — as the
            // binder resolved the same receiver (NameResolution.ResolveIndexName).
            if (!_resolved.IsIndexName(recv)) continue;
            if (_turn.Enabled("EC-RANGE-INDEX", null, line))
                Flag(FlagOption.Flag02RangeExceptionForIndex, line,
                    "the SET of an index-name while EC-RANGE-INDEX checking is enabled");
            break;   // GR4 e flags the SET once, however many receivers are index-names
        }
    }

    /// <summary>The VALUE clause written on the entry, or null: the flaggable syntax, whose line anchors the warning.</summary>
    private static CobolParserCore.ValueClauseContext? WrittenValue(CobolParserCore.DataDescriptionEntryContext ctx)
        => ctx.dataDescriptionBody()?.dataDescriptionClauses()?.dataDescriptionClause()
            .Select(clause => clause.valueClause()).LastOrDefault(value => value is not null);

    /// <summary>Whether the bound item has no specified length: it is not a group (a group whose VALUE clause specifies a
    /// figurative constant, §2023:13.18.63.3 SR13, has its subordinates' length), and either no PICTURE clause and no length-fixing
    /// USAGE describes it, or a DYNAMIC LENGTH clause does: "the length of the data item defined by the entry can vary"
    /// (§2023:13.18.19.4 GR1), its PICTURE gives one character position and LIMIT a maximum.
    /// A PICTURE synthesized from a picture-less USAGE, its own or its group's, specifies the length that usage fixes
    /// (§2023:13.16.3 SR8, §2023:13.18.60.4 GR1); a PICTURE the VALUE clause implies (§2023:13.16.3 SR9) specifies none,
    /// for it is the length of the figurative constant itself.</summary>
    private static bool HasNoSpecifiedLength(DataItem item)
        => !item.HasSubordinates && (item.Pic is null || item.PicIsValueImplied || item.IsDynamicLength);

    /// <summary>Whether <paramref name="literal"/>, the text of a literal that is no figurative constant, contains NO editing symbols (j
    /// VALUE-EDITING). A numeric literal never carries editing symbols; an alphanumeric (plain or hexadecimal) or national literal is
    /// scanned for the unambiguous numeric-editing insertion characters. Only a '0'- or 'B'-only insertion (ambiguous
    /// with a digit / a letter) escapes the scan — a rare false-negative for this advisory flag. A boolean literal is no
    /// numeric-edited value and is not flagged. The characters scanned are
    /// the literal's VALUE — <see cref="CobolLiteral.Decode"/>, the one literal decoder: a doubled delimiter is one
    /// character (§2023:8.3.3.2.3 SR3, §2023:8.3.3.5.3 SR3 for a national literal; §2023:8.3.3.2.4 GR1: the delimiters are no part of
    /// the value), and an <c>X"2E"</c> hexadecimal literal is the
    /// <c>.</c> it denotes (§2023:8.3.3.2.4 GR4).</summary>
    private static bool HasNoEditingSymbols(string literal) =>
        !CobolLiteral.IsStringLiteral(literal)
        || (CobolLiteral.ClassOf(literal) is LiteralClass.Alphanumeric or LiteralClass.National
            && !ContainsEditingSymbol(CobolLiteral.Decode(literal)));

    // The unambiguous numeric-editing INSERTION characters as they appear in an edited value literal (§2023:13.18.40.3).
    // '0' (zero insertion) and 'B' (space insertion) are omitted — indistinguishable from a digit / a letter in the
    // literal text without re-deriving the picture mask.
    private static readonly char[] EditingChars = [' ', '/', ',', '.', '+', '-', '$', '*'];

    private static bool ContainsEditingSymbol(string content)
    {
        if (content.IndexOfAny(EditingChars) >= 0) return true;
        string trimmed = content.TrimEnd();   // the CR / DB trailing sign insertions
        return CobolNames.EndsWith(trimmed, "CR")
            || CobolNames.EndsWith(trimmed, "DB");
    }

    /// <summary>The first descendant of type <typeparamref name="T"/> in <paramref name="node"/>'s subtree (pre-order),
    /// or null. A small generic walk — the flag detectors reach into a construct's operand subtree without threading
    /// the exact (edition-varying) grammar path.</summary>
    private static T? FirstDescendant<T>(Antlr4.Runtime.Tree.IParseTree node) where T : class
    {
        for (int i = 0; i < node.ChildCount; i++)
        {
            var child = node.GetChild(i);
            if (child is T hit) return hit;
            if (FirstDescendant<T>(child) is { } deeper) return deeper;
        }
        return null;
    }
}
