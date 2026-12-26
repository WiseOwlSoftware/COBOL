// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;                // ParserRuleContext — the source-element walk
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Bound;        // BoundDeclarative (a unit's or method's USE declaratives)
using WiseOwl.Cobol.Compiler.Binding.Model;        // Usage / PicCategory / PicInfo
using WiseOwl.Cobol.Compiler.Binding.Passes;       // GroupBindContext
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
/// resolved the node to (<see cref="ResolvedOperands"/>), never a name. The rules of a directive or of one clause are types of their
/// own, which this one walk asks: <see cref="Flag85Rules"/>, <see cref="NativeArithmeticFlagRules"/>, <see cref="ValueClauseFlagRules"/>
/// and <see cref="FileStatusFlagRules"/>. Design SSOT:
/// <c>docs/rearchitecture/DESIGN-flag-directives.md</c>.
/// </summary>
internal sealed class FlagConformancePass : CursorFollowingVisitor   // the cursor follows the walk
{
    private readonly FlagContext _flags;
    private readonly ValueClauseFlagRules _values;
    private readonly FileStatusFlagRules _fileStatus;
    private readonly Flag85Rules _flag85;
    private readonly NativeArithmeticFlagRules _nativeArithmetic;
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

    private FlagConformancePass(FlagContext flags, IDiagnosticSink sink, OnOffDirectiveState refModZl, GroupChecking checking,
        IReadOnlySet<object> activationSites, DescribedEntries entries) : base(sink)
    {
        _flags = flags;
        _values = new ValueClauseFlagRules(flags, entries);
        _fileStatus = new FileStatusFlagRules(flags);
        _flag85 = new Flag85Rules(flags);
        _nativeArithmetic = new NativeArithmeticFlagRules(flags);
        _refModZl = refModZl;
        _checking = checking;
        _turn = checking.Directives;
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
        var pass = new FlagConformancePass(new FlagContext(flag, sink.Edition, sink, resolved), sink, group.Session.RefModZeroLength, group.Session.Checking,
            activationSites, entries);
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
                _flags.FlagAtLine(FlagOption.Flag02EcProgramExceptions, line,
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
        var (enclosing, enclosingProcedure) = (_currentElement, _flags.Procedure);
        _currentElement = element;
        if (recordedAt is not null && _flags.Resolved.ElementOf(recordedAt) is { } procedure) _flags.Procedure = procedure;
        try { return base.VisitChildren(ctx); }
        finally { (_currentElement, _flags.Procedure) = (enclosing, enclosingProcedure); }
    }

    /// <summary>GR4 d's two questions of the USE declaratives a statement of the current element can select, asked of the Format-1 ones
    /// (<see cref="BoundDeclarative.ModeIndex"/> is the <see cref="FileOpenMode"/> ordinal; null for a file-name-targeted or
    /// Format-3/4 declarative, which GR4 d does not consider): whether ANY is an open-mode declarative (USE … ON
    /// INPUT/OUTPUT/I-O/EXTEND — the INVALID-KEY rule), and whether an INPUT or I-O one is (the AT-END rule).</summary>
    private bool HasModeDeclarative => _flags.Procedure?.Declaratives.Any(d => d.ModeIndex is not null) == true;

    private bool HasReadModeDeclarative => _flags.Procedure?.Declaratives.Any(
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
        _flag85.CheckFunctionReference(reference);        // g NUMVAL, e FUNCTION-ARGUMENT
        _nativeArithmetic.CheckOwnOperation(reference);
        _flag85.CheckZeroLengthReference(reference);      // k ZERO-LENGTH
    }

    private void NoteActivation()
    {
        if (_currentElement is not null) _currentElement.CallsOrInvokes = true;
    }

    // ── FLAG-14 h READ-PREVIOUS (§2023:7.3.15.4 GR4h) — a READ … PREVIOUS (sequential or keyed; the parse rule is
    //    common). Purely syntactic. ──
    public override object? VisitReadStatement(CobolParserCore.ReadStatementContext ctx)
    {
        if (ctx.readDirection()?.PREVIOUS() is not null)
            _flags.Flag(FlagOption.Flag14ReadPrevious, ctx.Start.Line, "the READ PREVIOUS statement");

        // d I-O-DECLARATIVE — a READ retrieving SEQUENTIALLY (a NEXT/PREVIOUS direction, or the file's access mode is
        // sequential) is AT-END-capable: flag it lacking AT END when an INPUT/I-O declarative is present. Otherwise
        // it is a random (keyed) read → INVALID-KEY-capable: flag it lacking INVALID KEY when any open-mode
        // declarative is present. A file that does not resolve stays unflagged (no organization ⇒ neither branch fires).
        var file = _flags.Resolved.FileOf(ctx.fileName());
        _flag85.CheckRead(file, ctx.Start.Line);   // FLAG-85 k ZERO-LENGTH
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
            // REEL specifies the UNIT phrase and flags identically.
            if (opt.REEL() is not null || opt.UNIT() is not null || (opt.NO() is not null && opt.REWIND() is not null))
            {
                _flags.Flag(FlagOption.Flag02IoStatus07, ctx.Start.Line, "the CLOSE WITH NO REWIND / UNIT statement");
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
            _flags.Flag(FlagOption.Flag14RefModZeroLength, line,
                "the reference modification (>>REF-MOD-ZERO-LENGTH unspecified and EC-BOUND-REF-MOD checking on)");
    }

    // ── The rules of the FLAG-85, FLAG-NATIVE-ARITHMETIC, VALUE-clause and FILE STATUS options: this walk meets the construct and asks them.
    //    One walk, because diagnostics are reported in the order they are found. ──
    public override object? VisitStatement(CobolParserCore.StatementContext ctx)
    {
        bool enclosing = _flag85.OpenStatement();
        try { return base.VisitChildren(ctx); }
        finally { _flag85.CloseStatement(enclosing); }
    }

    public override object? VisitDataDescriptionEntry(CobolParserCore.DataDescriptionEntryContext ctx)
    {
        _values.CheckDataDescription(ctx);
        return base.VisitChildren(ctx);
    }

    public override object? VisitReportGroupEntry(CobolParserCore.ReportGroupEntryContext ctx)
    {
        _values.CheckReportGroup(ctx);
        return base.VisitChildren(ctx);
    }

    public override object? VisitCondition(CobolParserCore.ConditionContext ctx)
    {
        _fileStatus.CheckCondition(ctx);
        return base.VisitChildren(ctx);
    }

    public override object? VisitEvaluateStatement(CobolParserCore.EvaluateStatementContext ctx)
    {
        _fileStatus.CheckEvaluate(ctx);
        return base.VisitChildren(ctx);
    }

    public override object? VisitAddStatement(CobolParserCore.AddStatementContext ctx)
    {
        _flag85.CheckAdd(ctx);
        _nativeArithmetic.CheckOperation(ctx, ctx.Start.Line);
        return base.VisitChildren(ctx);
    }

    public override object? VisitSubtractStatement(CobolParserCore.SubtractStatementContext ctx)
    {
        _flag85.CheckSubtract(ctx);
        _nativeArithmetic.CheckOperation(ctx, ctx.Start.Line);
        return base.VisitChildren(ctx);
    }

    public override object? VisitMultiplyStatement(CobolParserCore.MultiplyStatementContext ctx)
    {
        _nativeArithmetic.CheckOperation(ctx, ctx.Start.Line);
        return base.VisitChildren(ctx);
    }

    public override object? VisitDivideStatement(CobolParserCore.DivideStatementContext ctx)
    {
        _flag85.CheckDivide(ctx);
        _nativeArithmetic.CheckOperation(ctx, ctx.Start.Line);
        return base.VisitChildren(ctx);
    }

    public override object? VisitComputeStatement(CobolParserCore.ComputeStatementContext ctx)
    {
        _nativeArithmetic.CheckOperation(ctx, ctx.Start.Line);
        return base.VisitChildren(ctx);
    }

    public override object? VisitArithmeticExpression(CobolParserCore.ArithmeticExpressionContext ctx)
    {
        _nativeArithmetic.CheckOwnOperation(ctx);
        return base.VisitChildren(ctx);
    }

    public override object? VisitReportSumClause(CobolParserCore.ReportSumClauseContext ctx)
    {
        _nativeArithmetic.CheckOperation(ctx, ctx.Start.Line);
        return base.VisitChildren(ctx);
    }

    public override object? VisitSetBooleanStatement(CobolParserCore.SetBooleanStatementContext ctx)
    {
        _flag85.CheckSetBoolean(ctx);
        return base.VisitChildren(ctx);
    }

    public override object? VisitAlphabetClause(CobolParserCore.AlphabetClauseContext ctx)
    {
        _flag85.CheckAlphabet(ctx);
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
            _flags.Flag(FlagOption.Flag14CompileTimeArithmeticExpressions, ctx.Start.Line,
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
            _flags.Flag(FlagOption.Flag14WriteEndOfPage, ctx.Start.Line,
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
            _flags.Resolved.FileOf(ctx.fileName()), ctx.Start.Line);
        return base.VisitChildren(ctx);
    }

    public override object? VisitStartStatement(CobolParserCore.StartStatementContext ctx)
    {
        IoDeclarativeInvalidKey(InvalidKeyVerb.Start, ctx.conditionalPhrases(),
            _flags.Resolved.FileOf(ctx.fileName()), ctx.Start.Line);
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
        => _flags.Flag(FlagOption.Flag14IoDeclarative, line,
            $"{what} while an INPUT/OUTPUT/I-O/EXTEND USE declarative is in effect (it now executes on the exception)");

    /// <summary>The <see cref="FileModel"/> a WRITE/REWRITE targets, as the binder resolved its operand: the file the explicit
    /// <c>FILE file-name</c> names when it is written, else the file of which the record-name reference names a logical record
    /// (qualified or not: <c>REC IN F</c> names the same record as <c>REC</c> when it is unique;
    /// <c>FileOperandResolution.ResolveRecordName</c>), so the two forms of one WRITE find one file, in a program and in a
    /// method alike. Null when the binder resolved no file.</summary>
    private FileModel? TargetFile(CobolParserCore.FileNameContext? file, CobolParserCore.RecordNameContext? record)
        => _flags.Resolved.FileOf(file is not null ? file : record?.dataReference());

    // ── FLAG-02 f TERMINATE-WITH-VARYING (§2023:7.3.14.4 GR4f) — a TERMINATE of a report whose description contains a
    //    VARYING clause (§2023:13.18.64). Flagged once per TERMINATE when any named report carries a VARYING; each named
    //    report is the one the binder resolved the report-name to (its own, or a container's GLOBAL one). ──
    public override object? VisitTerminateStatement(CobolParserCore.TerminateStatementContext ctx)
    {
        foreach (var report in ctx.reportName())
            if (_flags.Resolved.ReportOf(report) is { HasVarying: true })
            {
                _flags.Flag(FlagOption.Flag02TerminateWithVarying, ctx.Start.Line,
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
        _flag85.CheckMove(ctx);   // FLAG-85 b CORRESPONDING, c DE-EDITING, f MOVE, k ZERO-LENGTH
        // The pairs the binder moved, of either format; with the CORRESPONDING phrase its two groups as written are operands too.
        // GR4 d flags the MOVE once, however many pairs share a data description entry.
        if (_flags.Resolved.PairsOf(ctx).Any(pair => pair.Sending is BoundFieldOperand { Place: var sending }
                && ReferenceEquals(sending.Item, pair.Receiving.Item)
                && MoveToSameNameFlaggable(sending.Item, operandsRefModified: sending is RefModPlace || pair.Receiving is RefModPlace))
            || ctx.sendingIdentifier()?.dataReference() is { } from && ctx.receivingIdentifier()?.dataReference() is { } to
                && _flags.Resolved.ItemOf(from) is { } group && ReferenceEquals(group, _flags.Resolved.ItemOf(to))
                && MoveToSameNameFlaggable(group, operandsRefModified: false))
            _flags.Flag(FlagOption.Flag02MoveToSameName, ctx.Start.Line,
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
            if (!_flags.Resolved.IsIndexName(recv)) continue;
            if (_turn.Enabled("EC-RANGE-INDEX", null, line))
                _flags.Flag(FlagOption.Flag02RangeExceptionForIndex, line,
                    "the SET of an index-name while EC-RANGE-INDEX checking is enabled");
            break;   // GR4 e flags the SET once, however many receivers are index-names
        }
    }
}
