// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Reports;
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Compiler.Binding.StatementRules;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure;

/// <summary>
/// What a unit's binders share: the data model, the resolver, the diagnostic sink and edition surface (<see cref="Edition"/>), the
/// validation rules, and the position binding stands at. ONE instance per bound unit or class roster, built by
/// <see cref="StatementBindContext"/>, which holds the binders themselves. <see cref="ActiveScope"/> and <see cref="Enclosing"/> are
/// recomputed at each read, because the method overlay and the bind position change as the unit binds: never capture either.
/// </summary>
internal sealed class BinderContext(DataBinder data, ReferenceResolver refs) : IOperandFacts
{
    /// <summary>The unit's bound data model (files/reports/alphabets/options/collected facts).</summary>
    public DataBinder Data => data;

    /// <summary>The reference resolver in force (dataReference → <see cref="Place"/>): the unit's, or the one constructed for the clause or
    /// phrase now binding (<see cref="Resolving"/>). Read it at each use; a copy kept across a scope is the wrong one.</summary>
    public ReferenceResolver Refs => _resolving.Over(refs);

    private readonly Scoped<ReferenceResolver> _resolving = new();

    /// <summary>Puts <paramref name="resolver"/> in force until the returned scope is disposed: the references of one clause or phrase
    /// are resolved by a resolver constructed for where they are written (<see cref="ReferenceResolver.At"/>,
    /// <see cref="ReferenceResolver.Naming"/>).</summary>
    public Scoped<ReferenceResolver>.RestoreScope Resolving(ReferenceResolver resolver) => _resolving.Push(resolver);

    /// <summary>Binds with exactly <paramref name="counters"/> nameable as VARYING counters (§2023:13.18.64.3 SR2), in the report section
    /// clause now binding if there is one; null when the clause is of no entry that has a counter in scope.</summary>
    public Scoped<ReferenceResolver>.RestoreScope InVaryingScope(IReadOnlyList<VaryingCounterModel>? counters) =>
        Resolving(Refs.At(Refs.ReportSite with { Varyings = counters }));

    /// <summary>The ONE diagnostic sink AND edition surface (Error/Removed/Warning · DialectLevel ·
    /// CheckDigitCapacity) — every verbatim-moved gate, lifted check, and diagnostic flows through this
    /// single instance, preserving emission order.</summary>
    public EditionContext Edition => data.Edition;

    /// <summary>The USER's source line of a parse context's first token — the line in the file that
    /// physically holds it, through the preprocessing chain's origin map. This is what a bound node's
    /// <c>SourceLine</c> (the X3.23-1985 DEBUG-LINE) is built from; the raw <c>ctx.Start.Line</c> is the RESULTANT
    /// line and stays the anchor for the TURN / FLAG / REF-MOD-ZERO-LENGTH directive folds only.</summary>
    public int SourceLine(Antlr4.Runtime.ParserRuleContext c) => Edition.SourceLineOf(c.Start.Line);

    /// <summary>The ONE scope-aware name resolver (per binder — P6 Exec Step B).</summary>
    public SymbolTable Symbols => data.Symbols;

    /// <summary>The CURRENT resolution scope — recomputed per read (the method overlay changes as the OO
    /// roster binds); never capture this at construction.</summary>
    public Scope ActiveScope => data.ActiveScope;

    /// <summary>Compilation options (arithmetic mode for the composite cap, DEFAULT ROUNDED mode).</summary>
    public OptionsModel Options => data.Procedure.InForce(data.State.Configuration.Options);

    /// <summary>⛔ THE ARITHMETIC IN FORCE FOR ONE STATEMENT, decided before it binds because the result type
    /// and lane of what it binds depend on it: under ARITHMETIC IS STANDARD a statement every operation of which has an operand of
    /// usage binary-char … float-extended is evaluated by native arithmetic (§2002:8.8.1.3); one whose operations disagree is
    /// standard as a statement, and each operation decides its own (<see cref="OperationArithmetic"/>). The source element's own model is read
    /// (<see cref="ProcedureBindState.Options"/> over the unit's), not <see cref="Options"/>, so a nested statement decides its
    /// own. Its references are asked through the resolver's silent probe, so the statement's own bind still reports on them
    /// once. Null when the arithmetic is not STANDARD: the statement carries no decision.</summary>
    public bool? NativeArithmeticOperation(WiseOwl.Cobol.Frontend.Parsing.CobolParserCore.StatementContext statement) =>
        ArithmeticIsStandard
            ? NativeArithmeticOperations.StatementUsesNativeArithmetic(statement, this)
            : null;

    /// <summary>⛔ THE ARITHMETIC IN FORCE FOR ONE OPERATION: §2002:8.8.1.3 decides per operation, so an
    /// arithmetic expression or a numeric or integer function that is an operation of its own
    /// (<see cref="NativeArithmeticOperations.IsOwnOperation"/>) binds under the arithmetic its own operands put in force, whatever
    /// the statement's other operations use (<c>IF FL &gt; 1 AND D / 3 * 3 = 20</c>: the first native, the second standard). Null
    /// when the arithmetic is not STANDARD or <paramref name="node"/> is no operation of its own: it binds under what is in force.
    /// The expression binder and the intrinsic binder push it around the bind (<see cref="InOperationArithmetic"/>) and stamp it
    /// on the bound root (<c>BoundExpr.NativeArithmeticOperation</c>), which the numeric renderer pushes in turn.</summary>
    public bool? OperationArithmetic(Antlr4.Runtime.ParserRuleContext node) =>
        ArithmeticIsStandard && NativeArithmeticOperations.IsOwnOperation(node, this)
            ? NativeArithmeticOperations.UsesNativeArithmetic(node, this)
            : null;

    /// <summary>The data item a written operand denotes, asked silently: the resolver's probe for a data reference or an object property, the
    /// statement site's for the temporary a function or a method returns.</summary>
    DataItem? IOperandFacts.OperandItemOf(Antlr4.Runtime.ParserRuleContext operand) =>
        (operand is WiseOwl.Cobol.Frontend.Parsing.CobolParserCore.DataReferenceContext reference ? Refs.Probe(reference)?.Item : null)
        ?? Refs.Site?.ProbeActivationResult(operand);

    /// <summary>The intrinsic function a written reference names, asked silently of the statement site.</summary>
    IntrinsicSig? IOperandFacts.IntrinsicOf(Antlr4.Runtime.ParserRuleContext reference) => Refs.Site?.ProbeIntrinsic(reference);

    /// <summary>⛔ THE ARITHMETIC IN FORCE FOR ONE REPORT SUM CLAUSE: §2002:8.8.1.3 names "the SUM clause" among the operations
    /// that use native arithmetic when an operand has a usage of binary-char … float-extended, and §2023:13.18.54.4 GR9 sums the clause's
    /// addends together, so the clause is ONE operation (<see cref="NativeArithmeticOperations.SumClauseUsesNativeArithmetic"/>). Null when
    /// the arithmetic is not STANDARD: the clause binds and renders under what is in force.</summary>
    public bool? SumClauseArithmetic(IEnumerable<Antlr4.Runtime.Tree.IParseTree> written, IEnumerable<Antlr4.Runtime.Tree.IParseTree> sources) =>
        ArithmeticIsStandard
            ? NativeArithmeticOperations.SumClauseUsesNativeArithmetic(written, sources, this)
            : null;

    /// <summary>Puts the arithmetic <see cref="OperationArithmetic"/> decided in force for the operation now binding.</summary>
    public Scoped<bool>.RestoreScope InOperationArithmetic(bool native) => data.Procedure.NativeArithmeticOperation.Push(native);

    /// <summary>Whether the ARITHMETIC IS STANDARD clause governs the statement now binding (§2014:8.8.1.3: "Standard arithmetic is in effect when the
    /// ARITHMETIC IS STANDARD clause is specified in the OPTIONS paragraph"), whatever arithmetic its operands put in force for an operation.</summary>
    public bool ArithmeticIsStandard => data.Procedure.Options.Over(data.State.Configuration.Options).Arithmetic == ArithmeticMode.Standard;

    /// <summary>The group's <c>&gt;&gt;COBOL-WORDS</c> override (ISO §2023:7.3.10) — the intrinsic binder resolves a
    /// function-name synonym / removal through it. <c>Empty</c> when there is no directive.</summary>
    public WiseOwl.Cobol.Editions.CobolWordsMap CobolWords => data.CobolWords;

    /// <summary>The post-lex token decisions every fragment re-parse applies.</summary>
    public WiseOwl.Cobol.Frontend.Parsing.TokenRetypes Retypes => data.Retypes;

    // ── The statement rules more than one verb binder asks (Binding.StatementRules; a rules type one binder asks is that
    //    binder's own). Pure checks: each reports to Edition and returns the verdict; the verb binder owns the control flow.
    //    An edition edge inside a rule is DialectBehaviors' or the construct registry's, never a comparison of years. ──

    /// <summary>The one resolution of a statement's file-name and record-name operands.</summary>
    public FileOperandResolution FileOperands { get; } = new(data);

    /// <summary>The rules of a reference to a procedure.</summary>
    public ProcedureReferenceRules ProcedureReferences { get; } = new(data);

    /// <summary>The rules about a sort-merge file.</summary>
    public SortMergeRules SortMerge { get; } = new(data.Edition, data.Symbols);

    /// <summary>The composite-of-operands rule of the arithmetic statements.</summary>
    public ArithmeticCompositeRule Composite { get; } = new(data);

    /// <summary>The operand and phrase rules every verb binder states about its own statement.</summary>
    public StatementPhraseRules Phrases { get; } = new(data.Edition);

    /// <summary>The rules of the READ statement, which both access families bind.</summary>
    public ReadRules Read => field ??= new(Edition, Phrases);

    /// <summary>The per-unit SPECIAL-NAMES mnemonic registry (10h — ACCEPT-FROM and the WRITE SR13 /
    /// ADVANCING zero-advance legs share the ONE lazily built map).</summary>
    public MnemonicRegistry Mnemonics { get; } = new(data);

    /// <summary>The EC bind state (10r — the TurnState + PD-RAISING sets + USE-F3 cross-USE pairs + the seven
    /// EcFeatures accumulator bits), shared by <c>EcBinder</c> and the Declaratives half.</summary>
    public EcBindState EcState { get; } = new(data.Edition.DialectLevel);

    /// <summary>The out-of-line half of ISO §2023:14.9.28.3 SR8: the UNTIL EXIT statements and the
    /// VARYING / TEST PERFORM ranges recorded while the unit binds, answered once its procedures are bound.</summary>
    public UntilExitPlacement UntilExit { get; } = new();

    /// <summary>The PERFORM, SORT and MERGE ranges whose named procedures' span breaks a COBOL-85 segmentation restriction,
    /// recorded while the unit binds and decided over the bound procedures by
    /// <see cref="Segmentation.ReportProcedures"/>.</summary>
    public List<Segmentation.PendingRange> SegmentedRanges { get; } = [];

    /// <summary>⛔ THE RULES DECIDED OVER THE WHOLE BOUND PC SPACE, asked once per unit after its procedures (and their exception-checking
    /// handler paragraphs) are bound, because a range anywhere in <paramref name="paragraphs"/> may reach any paragraph: §2023:14.9.28.3
    /// SR8's out-of-line "under" (<see cref="UntilExit"/>) and the COBOL-85 segmentation restrictions on the procedures a
    /// PERFORM, SORT or MERGE names (<see cref="SegmentedRanges"/>). The program and the class bind both call it.</summary>
    public void DecideBoundRangeRules(IReadOnlyList<BoundParagraph> paragraphs)
    {
        UntilExit.Report(paragraphs, Edition);
        Segmentation.ReportProcedures(this, paragraphs);
    }

    /// <summary>The pc whose sentences are being bound (RESUME SR1/SR2 declarative context + the §2023:15.30.3 RV2
    /// location anchoring; 10r — the host's <c>_currentBindPc</c> relocated). −1 outside the bind loop.</summary>
    public int BindCursor { get; set; } = -1;

    /// <summary>The section whose paragraph is being bound (ISO §2023:8.4.2.2 — unqualified procedure names
    /// resolve in-section first; 10s — the host's <c>_currentSection</c> relocated). Set through
    /// <see cref="EnterMethodScope"/> during the bind loops; the SetAlter prepass saves/restores it.</summary>
    public SectionInfo? CurrentSection { get; set; }

    /// <summary>The OWNING method's paragraph/data scope while its statements bind (ISO §2023:11.7 — method-local
    /// procedure names; 10s — the host's <c>_currentMethodScope</c> relocated). Also the COLLECTION cursor
    /// while a method's paragraphs register. Null outside a method.</summary>
    public OoMethodScope? CurrentMethodScope { get; set; }

    /// <summary>The per-unit procedure table (paragraphs ∥ sections ∥ method scopes ∥ declaratives — ONE
    /// pc space) and its §2023:8.4.2.2 resolver (10t — table ownership relocated per the AS-BUILT plan).</summary>
    private ProcedureTableBuilder? _table;
    public ProcedureTableBuilder Table => _table ??= new(this);

    /// <summary>The mandatory-exception-phrase rule of COBOL-85 — one instance per unit, because it reads
    /// this unit's declaratives (<see cref="Table"/>) and its containers' (<see cref="ContainerUses"/>).</summary>
    private ExceptionPhraseRequirement? _exceptionPhrases;
    public ExceptionPhraseRequirement ExceptionPhrases => _exceptionPhrases ??= new(this);

    /// <summary>The GLOBAL USE declaratives of the containing programs (§1985:X.5.5.4 GR1b), nearest container first — read lazily by
    /// <see cref="ExceptionPhraseRequirement"/> because a container is bound before the programs it contains, and the answer
    /// is wanted only when a statement omits its phrase. Null for a program no other program contains (and in unit-test direct
    /// construction). Set once by <c>ProcedureBindPass.BindUnitProcedure</c>.</summary>
    public Func<IEnumerable<BoundDeclarative>>? ContainerUses { get; set; }

    // ── The placement-rule context: ONE "where am I bound?" probe, read by every syntax rule
    //    that says a statement "may be specified only in …". See EnclosingContext for the rule inventory. ──

    /// <summary>The kind of source element whose procedure division this binder binds (ISO §2023:14.2.2 SR10) — set
    /// once per unit by <c>ProcedureBindPass.BindUnitProcedure</c> from the unit's own facts. A METHOD body overrides it through
    /// <see cref="CurrentMethodScope"/> (see <see cref="SourceElement"/>), because a method's statements bind on
    /// a CLASS unit's binder.</summary>
    public SourceElementKind UnitKind { get; set; } = SourceElementKind.Program;

    /// <summary>The source element kind in force AT THE BIND CURSOR: a method body wherever a method scope is
    /// entered, and otherwise the unit's own kind.</summary>
    public SourceElementKind SourceElement =>
        CurrentMethodScope is not null ? SourceElementKind.MethodDefinition : UnitKind;

    /// <summary>The lexical enclosing-construct stack (innermost last) — pushed by <see cref="EnterConstruct"/>.
    /// A field rather than a local because the constructs nest across binder collaborators (an inline PERFORM in
    /// <c>ControlFlowBinder</c>, a WHEN phrase in <c>EcBinder</c>) and every verb must see the same stack.</summary>
    private readonly List<EnclosingFrame> _constructs = [];

    /// <summary>⛔ THE PLACEMENT-RULE PROBE. Recomputed per read from the live bind position, never cached.</summary>
    public EnclosingContext Enclosing => new(SourceElement, _constructs, DeclarativeAtCursor(),
        _table is not null && BindCursor >= 0 && _table.InDebuggingSection(BindCursor));

    /// <summary>The declarative section containing <see cref="BindCursor"/>, or null — ONE lookup, so a second
    /// placement rule cannot acquire a second, differently-guarded copy of it (it had exactly one asker, RESUME,
    /// and three rules that needed it and did not ask). Each declarative section is a contiguous pc run
    /// (<see cref="BoundDeclarative.Contains"/>), so the scan needs no "below EntryPc" bound — which a CLASS unit
    /// could not supply, since each METHOD's declaratives sit below that method's own entry.</summary>
    private BoundDeclarative? DeclarativeAtCursor()
    {
        if (_table is null || BindCursor < 0) return null;
        var declaratives = _table.Declaratives;
        for (int i = 0; i < declaratives.Count; i++)
            if (declaratives[i].Contains(BindCursor)) return declaratives[i];
        return null;
    }

    /// <summary>Push one lexical construct onto <see cref="Enclosing"/>'s stack for the extent of the returned
    /// token — <c>using var _ = ctx.EnterConstruct(EnclosingConstruct.InlinePerform);</c> around the bind of the
    /// construct's statement block.</summary>
    public ConstructScope EnterConstruct(EnclosingConstruct construct, bool specifiesVaryingOrTest = false)
    {
        _constructs.Add(new EnclosingFrame(construct, specifiesVaryingOrTest));
        return new ConstructScope(this);
    }

    /// <summary>The restore token of <see cref="EnterConstruct"/> — disposing pops exactly the frame it
    /// pushed.</summary>
    public readonly struct ConstructScope(BinderContext ctx) : IDisposable
    {
        public void Dispose() => ctx._constructs.RemoveAt(ctx._constructs.Count - 1);
    }

    /// <summary>Enter a per-pc bind position as ONE scoped operation (10s — replaces the ambient ordered
    /// quadruple mutation): section → method scope → the §2023:11.7.4 GR5 data shadowing
    /// (<c>Data.Procedure.ActiveMethodScope</c>) → cursor, set coherently and restored together on dispose.</summary>
    public BindPositionScope EnterMethodScope(SectionInfo? section, OoMethodScope? scope, int pc)
    {
        var token = new BindPositionScope(this, CurrentSection, CurrentMethodScope,
            Data.Procedure.ActiveMethodScope.Enter(scope?.Data), Data.Procedure.TemporaryOwner.Enter(scope?.Temporaries), BindCursor);
        CurrentSection = section;
        CurrentMethodScope = scope;
        BindCursor = pc;
        return token;
    }

    /// <summary>The restore token of <see cref="EnterMethodScope"/> — disposing re-establishes the PRIOR
    /// quadruple (so sequential per-iteration scopes leave the pre-loop state at loop exit).</summary>
    public readonly struct BindPositionScope(
        BinderContext ctx, SectionInfo? section, OoMethodScope? scope, Cursor<OoMethodDataScope?>.RestoreScope dataScope,
        Cursor<List<DataItem>?>.RestoreScope temporaries, int pc)
        : IDisposable
    {
        public void Dispose()
        {
            ctx.CurrentSection = section;
            ctx.CurrentMethodScope = scope;
            dataScope.Dispose();
            temporaries.Dispose();
            ctx.BindCursor = pc;
        }
    }

    /// <summary>The placement rule a misplaced USE statement breaks, as the edition in force numbers it, for the
    /// COBOL2377 message: asked here because naming the module needs the symbol table, which the statement binder's layer does
    /// not reach. From 2002 it is one rule, §2023:14.9.49.3 SR1. ANSI X3.23-1985 states it once per module that has a USE format:
    /// "A USE statement, when present, must immediately follow a section header in the declaratives portion of the Procedure
    /// Division" in the sequential, relative and indexed I-O modules (§1985:VII.4.6.3 SR1, §1985:VIII.4.8.3 SR1,
    /// §1985:IX.4.8.3 SR1), so a USE naming a file cites the module of that file's organization (<see cref="EditionCite"/>) and
    /// one naming an open mode cites each module; USE BEFORE REPORTING is the report writer's §1985:XIII.4.9.3 SR1, and USE FOR
    /// DEBUGGING the debug module's §1985:XV.3.2.3 SR1 ("Debugging section(s), if specified, must appear together immediately
    /// after the DECLARATIVES header").</summary>
    public string UsePlacementRule(Frontend.Parsing.CobolParserCore.UseStatementContext use)
    {
        var edition = Edition.Edition;
        if (use.BEFORE() is not null) return edition.Cite("§1985:XIII.4.9.3 SR1", "ISO §2023:14.9.49.3 SR1", y2002: "ISO §2002:14.8.45.2 SR1", y2014: "ISO §2014:14.9.45.2 SR1");
        if (use.DEBUGGING() is not null) return edition.Cite("§1985:XV.3.2.3 SR1", "ISO §2023:14.9.49.3 SR1", y2002: "ISO §2002:14.8.45.2 SR1", y2014: "ISO §2014:14.9.45.2 SR1");
        var rule = new EditionCite("ISO §2023:14.9.49.3 SR1", "§1985:VII.4.6.3 SR1", "§1985:VIII.4.8.3 SR1", "§1985:IX.4.8.3 SR1");
        return use.useOnTarget()?.fileName() is [var first, ..]
            && Symbols.IdentifyFile(first, report: false) is { } file
            ? rule.At(edition.Year, file.Organization)
            : rule.AtEveryOrganization(edition.Year);
    }
}
