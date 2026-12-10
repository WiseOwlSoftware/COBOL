// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;                // ParserRuleContext — the source-element walk
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.NameTables;              // FlagState / PictureAnalyzer / EditionContext
using WiseOwl.Cobol.Compiler.Binding.Bound;        // BoundDeclarative (a unit's or method's USE declaratives)
using WiseOwl.Cobol.Compiler.Binding.Model;        // Usage / PicCategory / PicInfo
using WiseOwl.Cobol.Compiler.Binding.Passes;       // GroupBindContext
using WiseOwl.Cobol.Frontend.Common;               // CobolLiteral (the one literal decoder)
using WiseOwl.Cobol.Editions;             // IDiagnosticSink / EditionDiagnostic / DiagnosticSeverity
using WiseOwl.Cobol.Editions.Diagnostics; // DiagnosticCatalog
using WiseOwl.Cobol.Frontend.Cst;         // DataReferenceCst.Register / SpecialRegister
using WiseOwl.Cobol.Frontend.Parsing;   // CobolParserCore / CobolParserCoreBaseVisitor
using WiseOwl.Cobol.Frontend.Preprocessor;// FlagDirective / FlagOption / FlagOptions / FlagDirectiveLine
using WiseOwl.Cobol.Runtime.IO;           // FileOpenMode (the USE-declarative open-mode ordinal, I-O-DECLARATIVE)
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Validation;

/// <summary>
/// The migration-flagging pass (ISO §2023:7.3.14 FLAG-02 / §2023:7.3.15 FLAG-14) — a sibling to
/// <see cref="VersionConformancePass"/>, run right after it in <c>BinderDriver</c>. It emits a Warning for every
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
/// resolved the node to (<see cref="ResolvedOperands"/>, kb/Work PB6388), never a name. Design SSOT:
/// <c>docs/rearchitecture/DESIGN-flag-directives.md</c>.
/// </summary>
internal sealed partial class FlagConformancePass : CursorFollowingVisitor   // the cursor follows the walk (kb/Work PB82)
{
    private readonly FlagState _flag;
    private readonly IDiagnosticSink _sink;
    // ⛔ THE PASS RESOLVES NOTHING (kb/Work PB6388; before it, PB3288: it knows no name set either). Every detector that
    // needs a model fact — the FILE a WRITE targets (m WRITE-END-OF-PAGE: LINAGE), the REPORT a TERMINATE names (FLAG-02 f:
    // VARYING), the data item and the condition-name a FLAG-14 e/f test references (I-O-STATUS-04/07: a FILE STATUS item,
    // a level-88 on one), the operands of d MOVE-TO-SAME-NAME and the receivers of e RANGE-EXCEPTION-FOR-INDEX — reads
    // what the PROCEDURE BINDER resolved that operand node to, in the name scope it stands in (§2023:8.4.2.2.1,
    // §2023:8.4.6.2.1, a method's own names first §2023:11.7.4 GR5): DataBindState.ResolvedOperands, keyed by parse node.
    // It then reads the ROLE off the resolved object: the FileModel's Linage, the ReportModel's HasVarying, a DataItem
    // that IS (reference identity) some visible file's FileStatusItem. The pass used to rebuild the binder's unit, method,
    // OPTIONS and declarative scopes and resolve every operand a second time, and each scope rule it missed was a landed
    // defect of its own (PB1952, PB3288, PB4119, PB5932); a scope rule the binder learns is now this pass's the day it lands.
    private readonly ResolvedOperands _resolved;
    // The procedure state of the source element whose text the walk is in (the binder's record of it: its files, its
    // configuration, the OPTIONS paragraph in effect for its body and its own USE declaratives), entered as the walk enters
    // the element's subtree and restored on exit, so a contained program or a method reads its own. Null only outside every
    // source element the binder bound.
    private ProcedureElement? _procedure;
    // The compile-time directive states the state-coupled options read: the >>REF-MOD-ZERO-LENGTH tri-state (i) and
    // the >>TURN EC-checking model (i needs EC-BOUND-REF-MOD; e needs EC-RANGE-INDEX).
    private readonly OnOffDirectiveState _refModZl;
    private readonly TurnState _turn;
    // FLAG-02 b EC-PROGRAM-EXCEPTIONS (§2023:7.3.14.4 GR4b): the SOURCE ELEMENTS of the compilation group (§2023:3.164 — a source
    // unit excluding any contained source units: a program, a function, a contained program, a class, an interface and
    // a method definition each), in source order, each recording whether its own text calls a function or invokes a
    // method. A >>TURN directive for an EC-PROGRAM-family exception is flagged (post-walk) when the source element it
    // belongs to calls or invokes. _activationSites is the BINDER's record of the activations that carry no syntactic
    // marker (DataBindState.ActivationSites).
    private readonly List<SourceElement> _elements = [];
    private SourceElement? _currentElement;
    private readonly IReadOnlySet<object> _activationSites;
    /// <summary>The item each data description entry bound to (null for none), the binders' own record of it: the description a
    /// TYPE clause stands for is the item's, never the clauses written on the entry (§2023:13.18.57.4 GR1, kb/Work PB6715).</summary>
    private readonly Func<CobolParserCore.DataDescriptionEntryContext, DataItem?> _itemOf;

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
    // A discard EditionContext so the reused PictureAnalyzer (the ONE picture-category mechanism) can classify a
    // parse-tree PICTURE string WITHOUT re-emitting its bind-time diagnostics to the real sink. At 2023 (the
    // superset) so no legal symbol is spuriously rejected; the picture was already validated during binding.
    private readonly EditionContext _discard = new(2023);

    private FlagConformancePass(FlagState flag, IDiagnosticSink sink,
        OnOffDirectiveState refModZl, TurnState turn, ResolvedOperands resolved, IReadOnlySet<object> activationSites,
        Func<CobolParserCore.DataDescriptionEntryContext, DataItem?> itemOf) : base(sink)
    {
        _itemOf = itemOf;
        _flag = flag;
        _sink = sink;
        _refModZl = refModZl;
        _turn = turn;
        _resolved = resolved;
        _activationSites = activationSites;
    }

    /// <summary>Flag every construct an active FLAG option covers. A no-op (no walk) when no FLAG directive is
    /// present — the zero-overhead invariant: a source with no <c>&gt;&gt;FLAG</c> line is byte-identical to a
    /// build without this pass.</summary>
    public static void Run(GroupBindContext group, FlagState flag, IDiagnosticSink sink)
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

        var demands = binders.Select(binder => binder.Demand).ToList();
        DataItem? ItemOf(CobolParserCore.DataDescriptionEntryContext entry)
        {
            foreach (var demand in demands)
                if (demand.ItemOf(entry) is { } item) return item;
            return null;
        }
        var pass = new FlagConformancePass(flag, sink, group.Session.RefModZeroLength, group.Session.Turn, resolved, activationSites, ItemOf);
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
        foreach (int line in _turn.DirectiveLinesNaming(EcProgramFamily).Distinct())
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

    /// <summary>A method is a source element of its own (kb/Work PB1952): its statements are read with ITS procedure state —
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

    /// <summary>GR4 d's two questions of the current element's own USE declaratives, asked of its Format-1 ones
    /// (<see cref="BoundDeclarative.ModeIndex"/> is the <see cref="FileOpenMode"/> ordinal; null for a file-name-targeted or
    /// Format-3/4 declarative, which GR4 d does not consider): whether ANY is an open-mode declarative (USE … ON
    /// INPUT/OUTPUT/I-O/EXTEND — the INVALID-KEY rule), and whether an INPUT or I-O one is (the AT-END rule). A contained
    /// program and a method have their own; neither inherits its container's.</summary>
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
        FlagFunctionCall85(ctx);
        FlagNativeArithmeticFunction(ctx);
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
        return base.VisitChildren(ctx);
    }

    /// <summary>A data reference the BINDER resolved to a keyword-omitted function-identifier or a property reference
    /// (<see cref="DataBindState.ActivationSites"/>): the two activations whose text looks like a data reference.</summary>
    public override object? VisitDataReference(CobolParserCore.DataReferenceContext ctx)
    {
        if (IsActivation(ctx)) NoteActivation();
        FlagZeroLengthReference(ctx);   // FLAG-85 k ZERO-LENGTH
        return base.VisitChildren(ctx);
    }

    private void NoteActivation()
    {
        if (_currentElement is not null) _currentElement.CallsOrInvokes = true;
    }

    /// <summary>Emit the option's warning (the ONE <see cref="FlagOptions.Warning"/>) if it is flagging at
    /// <paramref name="line"/>, positioned where the sink's cursor stands (the walk follows the construct).</summary>
    private void Flag(FlagOption option, int line, string where)
    {
        if (_flag.IsOnAt(line, option)) _sink.Report(FlagOptions.Warning(option, where));
    }

    /// <summary><see cref="Flag"/> for a construct that is NOT a parse node of the walk — a compiler directive (the
    /// <c>&gt;&gt;TURN</c> of FLAG-02 b), known only by its resultant-text line: the warning is positioned AT that line
    /// (column 0, the directive's own start — the form <c>TurnState.Build</c> positions its directive diagnostics
    /// in). Without a position the warning carried no location and two identical unlocated warnings collapsed into one
    /// (kb/Work PB1376).</summary>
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
            if (!ConditionalPhrases.HasFamily(ctx.conditionalPhrases(), ConditionalPhraseFamily.AtEnd) && HasReadModeDeclarative)
                FlagIoDeclarative(ctx.Start.Line, "a READ without an AT END phrase");
        }
        else
            IoDeclarativeInvalidKey(InvalidKeyVerb.Read, ConditionalPhrases.HasFamily(ctx.conditionalPhrases(), ConditionalPhraseFamily.InvalidKey), file, ctx.Start.Line);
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
            // equivalence the semantic consumer kept (kb/Work PB141).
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
    //    is ONE parse node, `refModSpec` (kb/Work PB2113 retired the second, a SUBSCRIPT-mode group with a colon).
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

    private void FlagRefMod(int line)
    {
        if (_refModZl.IsUnspecifiedAt(line) && _turn.Enabled("EC-BOUND-REF-MOD", null, line))
            Flag(FlagOption.Flag14RefModZeroLength, line,
                "the reference modification (>>REF-MOD-ZERO-LENGTH unspecified and EC-BOUND-REF-MOD checking on)");
    }

    // ── The VALUE-clause data options — anchored at the VALUE clause's source line (the flaggable syntax). k
    //    reaches ANY real data item; g/l/j reach numeric-edited items (a PICTURE-string property, §2023:13.18.40, via the
    //    ONE PictureAnalyzer). FILLER-safe (no name lookup). ──
    public override object? VisitDataDescriptionEntry(CobolParserCore.DataDescriptionEntryContext ctx)
    {
        var (picture, value, usage, blankWhenZero) = Clauses(ctx);
        if (value is not null)
        {
            int line = value.Start.Line;
            var fig = FirstDescendant<CobolParserCore.FigurativeConstantContext>(value);

            // k VALUE-FIG-CON-LENGTH (§2023:7.3.15.4 GR4 k; E.2 item 11) — a figurative constant VALUE on a data item
            // with NO SPECIFIED LENGTH: no PICTURE, no length-implying USAGE (DISPLAY/absent gives none without a
            // PICTURE; COMP-*/INDEX/POINTER/… imply one), and NOT a group (a group's figurative VALUE is filled to
            // the subordinates' length, §2023:13.18.63.3 SR13). Applies to any real data item (levels 1-49, 77); a
            // level-88 condition-name reaches here via valueClause and is excluded.
            // An entry with a TYPE clause is described as though the type declaration's description were coded in its place
            // (§2023:13.18.57.4 GR1): its length and category are the bound item's, which the TYPE expansion gave it.
            var typed = TypedItem(ctx);
            if (fig is not null && IsRealDataLevel(ctx)
                && (typed is not null ? typed.Pic is null && typed.Children.Count == 0
                    : picture is null && UsageGivesNoLength(usage) && !HasSubordinates(ctx)))
                Flag(FlagOption.Flag14ValueFigConLength, line,
                    "a figurative constant in the VALUE clause of a data item with no specified length");

            // g/l/j — numeric-edited items only.
            if (typed is not null ? typed.Pic is { Category: PicCategory.NumericEdited }
                : picture is not null && IsNumericEditedPicture(picture, blankWhenZero))
            {
                if (fig is not null)
                {
                    // g NUM-ED-ZERO-FIGCONST + l VALUE-ZERO — the figurative constant ZERO (ZERO/ZEROS/ZEROES, with
                    // or without ALL). One condition, two independently-toggled options.
                    if (fig.zeroWord() is not null)
                    {
                        Flag(FlagOption.Flag14NumEdZeroFigconst, line, "the figurative constant ZERO in the VALUE clause of a numeric-edited item");
                        Flag(FlagOption.Flag14ValueZero, line, "the figurative constant ZERO in the VALUE clause of a numeric-edited item");
                    }
                }
                else if (LiteralHasNoEditingSymbols(value))
                {
                    // j VALUE-EDITING — the VALUE is a LITERAL (numeric or nonnumeric, NOT a figurative constant)
                    // carrying no editing symbols. §2023:13.18.63.3 SR6/SR11 + E.2 item 29: at 2023 editing is auto-supplied
                    // for a numeric literal and compulsory for an alphanumeric/national literal (both changed 2014→2023).
                    Flag(FlagOption.Flag14ValueEditing, line, "a numeric-edited VALUE literal that contains no editing symbols");
                }
            }
        }
        return base.VisitChildren(ctx);
    }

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
            && ConditionalPhrases.Find(ctx.conditionalPhrases(), new(ConditionalPhraseFamily.EndOfPage, Negated: false)) is null)
            Flag(FlagOption.Flag14WriteEndOfPage, ctx.Start.Line,
                "the WRITE without an END-OF-PAGE phrase (the file has a LINAGE clause)");
        // d I-O-DECLARATIVE — a WRITE to a keyed file (INVALID-KEY-capable) without an INVALID KEY phrase.
        IoDeclarativeInvalidKey(InvalidKeyVerb.Write, ConditionalPhrases.HasFamily(ctx.conditionalPhrases(), ConditionalPhraseFamily.InvalidKey), file, ctx.Start.Line);
        return base.VisitChildren(ctx);
    }

    // ── FLAG-14 d I-O-DECLARATIVE (§2023:7.3.15.4 GR4 d; E.2 item 19) — the remaining INVALID-KEY-capable statements
    //    (REWRITE / DELETE / START on a keyed file). Each is flagged, lacking its INVALID KEY phrase, when the unit
    //    has an INPUT/OUTPUT/I-O/EXTEND USE declarative (which now executes on the exception at 2023). ──
    public override object? VisitRewriteStatement(CobolParserCore.RewriteStatementContext ctx)
    {
        IoDeclarativeInvalidKey(InvalidKeyVerb.Rewrite, ConditionalPhrases.HasFamily(ctx.conditionalPhrases(), ConditionalPhraseFamily.InvalidKey),
            TargetFile(ctx.fileName(), ctx.recordName()), ctx.Start.Line);
        return base.VisitChildren(ctx);
    }

    public override object? VisitDeleteStatement(CobolParserCore.DeleteStatementContext ctx)
    {
        IoDeclarativeInvalidKey(InvalidKeyVerb.Delete, ConditionalPhrases.HasFamily(ctx.conditionalPhrases(), ConditionalPhraseFamily.InvalidKey),
            _resolved.FileOf(ctx.fileName()), ctx.Start.Line);
        return base.VisitChildren(ctx);
    }

    public override object? VisitStartStatement(CobolParserCore.StartStatementContext ctx)
    {
        IoDeclarativeInvalidKey(InvalidKeyVerb.Start, ConditionalPhrases.HasFamily(ctx.conditionalPhrases(), ConditionalPhraseFamily.InvalidKey),
            _resolved.FileOf(ctx.fileName()), ctx.Start.Line);
        return base.VisitChildren(ctx);
    }

    /// <summary>Rule 1 of GR4 d — flag a statement that CAN be specified with an INVALID KEY phrase
    /// (<see cref="IoPhraseAdmission.AdmitsInvalidKey"/>: §2023:7.3.15.4 GR4d) "can be specified with an INVALID KEY
    /// phrase") but lacks it, when the unit has ANY open-mode USE declarative.</summary>
    private void IoDeclarativeInvalidKey(InvalidKeyVerb verb, bool phrasePresent, FileModel? file, int line)
    {
        if (!phrasePresent && HasModeDeclarative && IoPhraseAdmission.AdmitsInvalidKey(verb, file))
            FlagIoDeclarative(line, "an I-O statement without an INVALID KEY phrase");
    }

    private void FlagIoDeclarative(int line, string what)
        => Flag(FlagOption.Flag14IoDeclarative, line,
            $"{what} while an INPUT/OUTPUT/I-O/EXTEND USE declarative is in effect (it now executes on the exception)");

    /// <summary>The <see cref="FileModel"/> a WRITE/REWRITE targets, as the binder resolved its operand: the file the explicit
    /// <c>FILE file-name</c> names when it is written, else the file of which the record-name reference names a logical record
    /// (qualified or not: <c>REC IN F</c> names the same record as <c>REC</c> when it is unique;
    /// <c>StatementValidation.ResolveRecordName</c>), so the two forms of one WRITE find one file, in a program and in a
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
        FlagMove85(ctx);   // FLAG-85 b CORRESPONDING, c DE-EDITING, f MOVE
        var (send, recvs) = MoveOperands(ctx);
        if (send is not null && _resolved.ItemOf(send) is { } sendItem)
            foreach (var recv in recvs)
                if (_resolved.ItemOf(recv) is { } recvItem && ReferenceEquals(sendItem, recvItem)
                    && MoveToSameNameFlaggable(sendItem, operandsRefModified: ReferenceResolver.ReadWritten(send).IsReferenceModified || ReferenceResolver.ReadWritten(recv).IsReferenceModified))
                {
                    Flag(FlagOption.Flag02MoveToSameName, ctx.Start.Line,
                        "the MOVE whose sending and receiving operands are the same data description entry");
                    break;   // GR4 d flags the MOVE once, however many receivers share the sender's DDE
                }
        return base.VisitChildren(ctx);
    }

    /// <summary>The MOVE's sending operand (null when it is a literal / function activation — never the same DDE as
    /// a receiver) and its receiving operands, across BOTH forms: <c>MOVE CORRESPONDING a TO b</c> (the CORR keyword
    /// sits on the statement) and the plain <c>MOVE a TO b…</c> (one or more receivers).</summary>
    private static (CobolParserCore.DataReferenceContext? Send, IReadOnlyList<CobolParserCore.DataReferenceContext> Recvs)
        MoveOperands(CobolParserCore.MoveStatementContext ctx)
    {
        if (ctx.CORRESPONDING() is not null || ctx.CORR() is not null)   // MOVE CORRESPONDING dref TO dref
        {
            return ctx.dataReference() is { } s && ctx.receivingIdentifier()?.dataReference() is { } r
                ? (s, [r]) : (null, []);
        }
        var send = ctx.sendingOperand()?.dataReference();
        // A receiver that is no data reference (SELF, NULL, a view, an address-identifier) was refused at bind (kb/Work
        // PB1551) and shares no data description entry with anything.
        IReadOnlyList<CobolParserCore.DataReferenceContext> recvs = ctx.moveReceivingPhrase()?.receivingIdentifier()
            .Select(r => r.dataReference()).OfType<CobolParserCore.DataReferenceContext>().ToList() ?? [];
        return (send, recvs);
    }

    /// <summary>Whether a same-DDE MOVE operand triggers GR4 d: (1) the OPERANDS are category alphanumeric-edited (the
    /// ONE established test — <see cref="PicCategory.Alphanumeric"/> storage carrying an edit mask, §2023:13.18.40 — on an
    /// operand that is not reference-modified: for a reference-modified unique data item "the category
    /// alphanumeric-edited is considered class and category alphanumeric", §2023:8.4.3.3.4 GR6 a, so the operand's category
    /// is not the DDE's), or (2) the DDE includes a subordinate OCCURS…DEPENDING clause whose DEPENDING item is
    /// subordinate to it (§2023:13.18.38 — a group moved to itself whose length depends on a count inside the moved region;
    /// a property of the entry, which a reference modification does not change).
    /// <para>⛔ NATIONAL-EDITED IS DELIBERATELY ABSENT, and it is not the PB492 oversight it looks like: §2023:7.3.14.4
    /// GR4 d) 1. names "category alphanumeric-edited" and stops, while §2023:14.9.25.4 GR6b.1 — the rule about the
    /// same overlap — names "alphanumeric-edited or national-edited". The FLAG is narrower than the undefined
    /// behaviour it flags, in the printed standard, so this reads <see cref="PicInfo.EditMask"/> beside the
    /// ALPHANUMERIC category rather than <c>PicInfo.IsCharacterEdited</c>. Widening it would flag conforming
    /// source under a directive whose own rule does not cover it.</para></summary>
    private static bool MoveToSameNameFlaggable(DataItem item, bool operandsRefModified)
        => (!operandsRefModified && item.Pic is { Category: PicCategory.Alphanumeric, EditMask: not null })
        || (DataItem.OdoTableBeneath(item) is { OccursSpec.Depending: { } dep } && OdoModel.IsWithin(dep, item));

    // ── FLAG-02 e RANGE-EXCEPTION-FOR-INDEX (§2023:7.3.14.4 GR4e) — a Format-1 index-assignment (SET … TO) or Format-2
    //    index-arithmetic (SET … UP/DOWN BY) whose receiving field is an INDEX-NAME, flagged when EC-RANGE-INDEX
    //    checking is enabled. **Only an index-NAME receiver range-checks** (§2023:14.9.39.4 Format-1 GR2a / Format-2 GR4a):
    //    a class-index DATA item (USAGE INDEX) receiver copies its value UNCHANGED (Format-1 GR2b) and never raises
    //    EC-RANGE-INDEX, so it is NOT flagged. A receiver is an index-name iff its base name is in the current unit's
    //    INDEXED BY registry (ForestSlice.IndexNames); a data-name / pointer / capacity / dynamic-length receiver of
    //    the SHARED SET-TO / SET-UP/DOWN grammar (Formats 5/10/14/16) is intrinsically excluded (never an index-name). ──
    //    The one setToStatement rule carries every SET … TO shape (kb/Work PB4231); Format 1's is the one whose sender is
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

    /// <summary>The data-reference receivers of a SET (a non-receivable identifier form was refused at bind, kb/Work
    /// PB1551, and is no index-name).</summary>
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

    /// <summary>The item an entry with a written TYPE clause bound to, its description the type declaration's (§2023:13.18.57.4 GR1),
    /// or null for an entry written without one, whose description is its own clauses.</summary>
    private DataItem? TypedItem(CobolParserCore.DataDescriptionEntryContext ctx) =>
        _itemOf(ctx) is { WrittenTypeName: not null } item ? item : null;

    /// <summary>The entry's PICTURE string, VALUE clause, and USAGE clause (each null when absent), and whether it
    /// carries a BLANK WHEN ZERO clause — read once from the data-description clauses.</summary>
    private static (string? Picture, CobolParserCore.ValueClauseContext? Value, CobolParserCore.UsageClauseContext? Usage,
        bool BlankWhenZero) Clauses(CobolParserCore.DataDescriptionEntryContext ctx)
    {
        var list = ctx.dataDescriptionBody()?.dataDescriptionClauses()?.dataDescriptionClause();
        string? pic = null;
        CobolParserCore.ValueClauseContext? value = null;
        CobolParserCore.UsageClauseContext? usage = null;
        bool blankWhenZero = false;
        if (list is not null)
            foreach (var c in list)
            {
                if (c.pictureClause()?.PIC_STRING() is { } ps) pic = ps.GetText();
                if (c.valueClause() is { } vc) value = vc;
                if (c.usageClause() is { } uc) usage = uc;
                if (c.blankWhenZeroClause() is not null) blankWhenZero = true;
            }
        return (pic, value, usage, blankWhenZero);
    }

    /// <summary>Whether the entry's PICTURE classifies as <see cref="PicCategory.NumericEdited"/> via the ONE
    /// <see cref="PictureAnalyzer"/> (discard sink; §2023:13.18.40) — the category of the ITEM, not of the character-string
    /// alone: a BLANK WHEN ZERO clause on a numeric picture "defines the item as numeric-edited" (§2023:13.18.8.4 GR2), so
    /// the clause is threaded to the analyzer that applies that rule. The unit's CURRENCY SIGN set is threaded too
    /// (a picture editing with a non-default currency symbol is numeric-edited all the same), and so is
    /// DECIMAL-POINT IS COMMA, because the §2023:13.18.40.3 composition validator reads it: without it a grouped
    /// comma-mode picture (`9.999,99`) fails composition here and recovers to Alphanumeric, which would turn this
    /// classifier's answer from a rare false-negative into a systematic one (ISO §2023:13.18.40.3 SR13).</summary>
    private bool IsNumericEditedPicture(string picture, bool blankWhenZero)
        => PictureAnalyzer.Analyze(picture, Usage.Display, _discard, "a flagged VALUE clause",
                currencies: _procedure?.Configuration.CurrencySigns, blankWhenZero: blankWhenZero,
                decimalPointIsComma: _procedure?.Configuration.DecimalPointIsComma ?? false).Category
            == PicCategory.NumericEdited;

    /// <summary>Whether an item with NO PICTURE has no length from its USAGE either: DISPLAY (explicit or absent —
    /// the default) has no length without a PICTURE, while every other usage (COMP-*, INDEX, POINTER family, the
    /// float/binary families, …) implies a fixed length. Detected from the usage keyword text.</summary>
    private static bool UsageGivesNoLength(CobolParserCore.UsageClauseContext? usage)
        => usage is null || usage.GetText().ToUpperInvariant().EndsWith("DISPLAY", StringComparison.Ordinal);

    /// <summary>A real data-item level (1–49 or the independent 77) — excludes 66 (RENAMES), 78 (CONSTANT), and
    /// 88 (condition-name), none of which is a length-bearing data item.</summary>
    private static bool IsRealDataLevel(CobolParserCore.DataDescriptionEntryContext ctx)
    {
        int lvl = Level(ctx);
        return (lvl >= 1 && lvl <= 49) || lvl == 77;
    }

    private static int Level(CobolParserCore.DataDescriptionEntryContext ctx)
        => ctx.levelNumber().Value() ?? 0;

    /// <summary>Whether the entry is a GROUP item — the immediately-following sibling entry is a real subordinate
    /// data item (level 2–49, deeper than this entry). A following 66/88 entry is NOT a subordinate.</summary>
    private static bool HasSubordinates(CobolParserCore.DataDescriptionEntryContext ctx)
    {
        if (NextEntry(ctx) is not { } next) return false;
        int nl = Level(next);
        return nl > Level(ctx) && nl is >= 2 and <= 49;
    }

    /// <summary>The next sibling <c>dataDescriptionEntry</c> in the same container (entries are a FLAT list — data
    /// nesting is by level number, not parse structure), or null.</summary>
    private static CobolParserCore.DataDescriptionEntryContext? NextEntry(CobolParserCore.DataDescriptionEntryContext ctx)
    {
        if (ctx.Parent is not { } parent) return null;
        bool found = false;
        for (int i = 0; i < parent.ChildCount; i++)
        {
            var child = parent.GetChild(i);
            if (found && child is CobolParserCore.DataDescriptionEntryContext next) return next;
            if (ReferenceEquals(child, ctx)) found = true;
        }
        return null;
    }

    /// <summary>Whether a numeric-edited VALUE clause is a plain LITERAL (numeric or nonnumeric — the caller has
    /// already excluded figurative constants) that contains NO editing symbols (j VALUE-EDITING). A numeric literal
    /// never carries editing symbols (flagged); an alphanumeric (plain or hexadecimal) or national literal is
    /// scanned for the unambiguous numeric-editing insertion characters. Only a '0'- or 'B'-only insertion (ambiguous
    /// with a digit / a letter) escapes the scan — a rare false-negative for this advisory flag. A concatenation or
    /// boolean literal is not analyzed (not a numeric-editing value) and is not flagged. The characters scanned are
    /// the literal's VALUE — <see cref="CobolLiteral.Decode"/>, the one literal decoder: a doubled delimiter is one
    /// character (§2023:8.3.3.2.3 SR3, §2023:8.3.3.5.3 SR3 for a national literal; §2023:8.3.3.2.4 GR1: the delimiters are no part of
    /// the value), and an <c>X"2E"</c> hexadecimal literal is the
    /// <c>.</c> it denotes (§2023:8.3.3.2.4 GR4).</summary>
    private static bool LiteralHasNoEditingSymbols(CobolParserCore.ValueClauseContext value)
    {
        if (FirstDescendant<CobolParserCore.NonNumericLiteralContext>(value) is { } nn)
        {
            return CharacterLiteralText(nn) is { } text && !ContainsEditingSymbol(CobolLiteral.Decode(text));
        }
        return FirstDescendant<CobolParserCore.NumericLiteralContext>(value) is not null;
    }

    /// <summary>The source text of an alphanumeric (<c>"…"</c> or hexadecimal <c>X"…"</c>, §2023:8.3.3.2) or national
    /// (§2023:8.3.3.5) literal operand — the three tokens whose VALUE is a character string a detector reads — else null.
    /// The class is the one <see cref="QuotedLiteral"/> reader's (kb/Work PB2725): every quoted literal but a boolean one.</summary>
    private static string? CharacterLiteralText(CobolParserCore.NonNumericLiteralContext literal)
        => QuotedLiteral.In(literal) is { Class: not LiteralClass.Boolean } quoted ? quoted.Written : null;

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
