// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Expressions;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Editions.Diagnostics;

namespace WiseOwl.Cobol.Frontend.Preprocessor;

/// <summary>
/// COBOL conditional compilation (ISO/IEC 1989:2023 §2023:7.3.11 DEFINE, §2023:7.3.16 IF, §2023:7.3.13 EVALUATE) — a
/// text-manipulation stage (§2023:7.2) that selectively includes source lines based on compilation variables. It runs on
/// free-form normalized text, before COPY expansion, so an <c>&gt;&gt;IF</c> may gate COPY statements in its
/// branches.
///
/// Two cleanly separated jobs (DESIGN-compile-time-expressions.md §2): (1) LINE SELECTION — walking the
/// <c>&gt;&gt;IF/&gt;&gt;ELSE/&gt;&gt;END-IF/&gt;&gt;EVALUATE/&gt;&gt;WHEN</c> nesting to decide which physical lines
/// survive; this stays a small line-inclusion state machine here because "text-1/text-2" may be any source lines,
/// including un-expanded COPY and (in omitted branches) non-COBOL, so it MUST precede the main parse. (2) EXPRESSION /
/// CONDITION EVALUATION — every <c>&gt;&gt;DEFINE</c> operand, <c>&gt;&gt;IF</c> cce, and <c>&gt;&gt;EVALUATE</c>/
/// <c>&gt;&gt;WHEN</c> operand is fragment-parsed by ANTLR (<see cref="DirectiveExpressionFragment"/>) and evaluated
/// by the ONE shared <see cref="CompileTimeExpressionEvaluator"/> — there is no hand-rolled tokenizer or condition
/// parser; the ANTLR grammar is the single source of truth for directive-expression syntax (§2023:7.3.6 arithmetic,
/// §2023:7.3.7 boolean, §2023:7.3.8 constant-conditional-expression). A formation violation is a loud <b>COBOL1619</b>,
/// never a silently mis-bound value.
///
/// A THIRD job it owns for the whole §2023:7.3 family, because this is the one place that sees every directive line:
/// (3) THE EDITION GATE. §2023:7.3.2 gives ONE general format for every compiler directive —
/// <c>&gt;&gt;compiler-instruction</c> — and §2023:7.3.3 SR6 opens compiler-instruction with a compiler-directive word
/// (§2023:8.12), so "may this word head a <c>&gt;&gt;</c> line at the targeted edition" is one question asked once,
/// here, against <see cref="WiseOwl.Cobol.Editions.CompilerDirectiveCatalog"/> (the <c>directiveWords</c> column of
/// <c>constructs/</c>, inverted). It answers for the consumed directives, the ones a downstream stage owns,
/// and the conditional-compilation directives alike. The roster has an edition column, so a directive word is refused
/// at an edition that lacks it (at <c>--std 85</c>, an edition with no compiler directives at all, every one is).
/// <c>&gt;&gt;SOURCE FORMAT</c> is
/// gated here too: at an edition without compiler directives <see cref="LogicalLineConverter"/> recognizes no
/// directive line, so the line reaches this driver; from 2002 that stage consumes it and checks the operand.
///
/// A FOURTH job, the one thing a directive does here that is not a change to the text or to a table: (4) THE DISPLAY
/// DIRECTIVE (§2023:7.3.12 — <c>ConditionalCompilationProcessor.Display.cs</c>). Its operands are read
/// by the one directive-expression grammar and evaluated by the shared evaluator like every other directive's, and what it
/// transfers is the compilation's compile-time output (<see cref="DiagnosticBag.CompileOutput"/>), not a diagnostic.
///
/// Blast radius is essentially nil: a source with no <c>&gt;&gt;</c> lines is reproduced byte-for-byte.
/// </summary>
public static partial class ConditionalCompilationProcessor
{
    /// <param name="text">The free-form-normalized source text.</param>
    /// <param name="leaveDirectives">The ISO §2023:7.3 directive keywords whose emitting-branch lines are LEFT IN the
    /// text for a downstream dedicated stage (the WiseOwl COBOL pipeline: TURN, PROPAGATE, REF-MOD-ZERO-LENGTH,
    /// FLAG-02/FLAG-14, COBOL-WORDS, LEAP-SECOND — <c>TextStages.LeftDirectives</c>); an omitted-branch line still
    /// drops with its branch. Null/empty consumes every recognized directive here. ONE set,
    /// not one bool per directive (a flag per directive does not scale).</param>
    public static string Process(string text, IReadOnlySet<string>? leaveDirectives = null,
        DiagnosticBag? diagnostics = null, string? sourcePath = null, int dialectLevel = 2023,
        bool permissive = false)
        => new Run(leaveDirectives, diagnostics, sourcePath, copy: null,
                dialectLevel, permissive, inputs: null, implicitOps: [])
            .Render(text);

    /// <summary>
    /// The MERGED text-manipulation driver (ISO §2023:7.2.1) — conditional compilation INTERLEAVED with COPY expansion
    /// so directives INSIDE copybooks are processed. On each emitting-branch region the driver expands its COPY
    /// statements (via <paramref name="copyProcessor"/>) and feeds each incorporated copybook back through the SAME
    /// driver (shared DEFINE / IF-EVALUATE / FlagScan state across the copybook boundary); an omitted-branch COPY is
    /// never expanded (so a false-path missing copybook raises no error). REPLACE (Step 3) is applied over the fully
    /// expanded text. <see cref="Process"/> is the same driver with no COPY processor (conditional compilation
    /// alone). Design SSOT: <c>docs/rearchitecture/DESIGN-cc-in-copy.md</c>.
    /// </summary>
    public static string ProcessWithCopy(string text, CopyProcessor copyProcessor,
        IReadOnlySet<string>? leaveDirectives, DiagnosticBag? diagnostics, string? sourcePath, int dialectLevel,
        bool permissive = false)
        => ProcessWithCopyMapped(MappedText.Identity(text, sourcePath ?? "<source>"), copyProcessor,
            leaveDirectives, diagnostics, sourcePath, dialectLevel, permissive).Text;

    /// <summary>The MAPPED driver: the same interleaved CC + COPY + REPLACE manipulation over a text
    /// that carries its per-line origins, returning the resultant text with ITS origins — main-source lines keep
    /// their physical line, copied lines carry the copybook's path and line, so every downstream position (the
    /// parser's, the binder's, EXCEPTION-LOCATION's) can name what the user edits.</summary>
    public static MappedText ProcessWithCopyMapped(MappedText text, CopyProcessor copyProcessor,
        IReadOnlySet<string>? leaveDirectives, DiagnosticBag? diagnostics, string? sourcePath, int dialectLevel,
        bool permissive = false, CompilationInputs? inputs = null)
        => Manipulate(text, copyProcessor, leaveDirectives, diagnostics, sourcePath, dialectLevel,
            permissive, inputs, implicitOps: []).Text;

    /// <summary>The mapped driver with its STATE ENCOUNTERS: the resultant text, plus — for every
    /// <c>&gt;&gt;</c> line the driver met and, with a listing, every library text's start and end, in encounter order — the
    /// resultant line it stands on and whether it changed the state this driver holds. <paramref name="implicitOps"/> is the §2023:14.9.28.4 GR14 implicit PUSH ALL /
    /// POP ALL program a PREVIOUS run's parse placed (<see cref="ConditionalCompilationResult.KeyImplicitOps"/>),
    /// each applied immediately before the state encounter it is keyed to (a directive, or a library text's start or end);
    /// empty on the first run.</summary>
    public static ConditionalCompilationResult Manipulate(MappedText text, CopyProcessor copyProcessor,
        IReadOnlySet<string>? leaveDirectives, DiagnosticBag? diagnostics, string? sourcePath, int dialectLevel,
        bool permissive, CompilationInputs? inputs, IReadOnlyList<KeyedDirectiveOp> implicitOps)
    {
        var run = new Run(leaveDirectives, diagnostics, sourcePath, copyProcessor,
            dialectLevel, permissive, inputs, implicitOps);
        var expanded = run.Render(text, new DivisionCursor(startsInIdentificationDivision: true, EditionInfo.Of(dialectLevel, permissive).HasCompilerDirectives));   // a source text begins in an IDENTIFICATION DIVISION
        var edition = EditionInfo.Of(dialectLevel, permissive);
        // Step 3 — REPLACE over the expanded compilation group; a listing records the output-frame line and the physical line
        // of each match, which ToResultantFrame below carries to the resultant frame (DESIGN-listing.md section 4.4).
        var trace = copyProcessor.Trace;
        var replacements = new ReplacementsInForce(edition, copyProcessor.InclusionReplacements);
        var resultant = ReplaceStatementProcessor.ApplyReplaceStatements(expanded, edition, diagnostics, copyProcessor.ReferenceFormats,
            trace.Records ? at => trace.ReplacedByReplace(expanded.LineIndexAt(at), expanded.PointAt(at).Origin) : null,
            inForce: replacements);
        IReadOnlyList<(int Inclusion, int First, int Last)> LibraryTexts(int[] resultantLine) =>
            [.. run.LibraryTexts.Where(t => t.Count > 0).Select(t => (t.Inclusion, resultantLine[t.First] + 1, resultantLine[t.First + t.Count - 1] + 1))];
        if (run.Encounters.Count == 0 && !copyProcessor.Trace.Records)
            return new ConditionalCompilationResult(resultant, [], [])
            {
                OmittedCobolWords = run.OmittedCobolWords,
                LibraryTexts = new(() => LibraryTexts(ReplaceStatementProcessor.ReplaceLineMap(expanded, edition))),
                InclusionFormats = copyProcessor.InclusionFormats, Replacements = replacements,
            };
        // Each encounter's line in the driver's OUTPUT frame, carried through REPLACE (which may drop and join lines)
        // to the RESULTANT frame the parser's tokens use — and each compilation-variable event's, which is an encounter's,
        // and each inclusion range the source listing reads (DESIGN-listing.md section 4.4).
        int[] resultantLine = ReplaceStatementProcessor.ReplaceLineMap(expanded, edition);
        if (copyProcessor.Trace.Records) copyProcessor.Trace.ToResultantFrame(resultantLine);
        var encounters = run.Encounters
            .Select(e => new StateEncounter(resultantLine[e.Line] + 1, e.ChangesState)).ToArray();
        var compilationVariables = run.CompilationVariables
            .Select(e => e with { Line = resultantLine[e.Line] + 1 }).ToArray();
        return new ConditionalCompilationResult(resultant, encounters, compilationVariables)
        {
            OmittedCobolWords = run.OmittedCobolWords,
            LibraryTexts = new(() => LibraryTexts(resultantLine)),
            InclusionFormats = copyProcessor.InclusionFormats, Replacements = replacements,
        };
    }

    /// <summary>
    /// ONE run of the conditional-compilation state machine (ISO §2023:7.3.11/§2023:7.3.16 line selection), optionally
    /// INTERLEAVED with COPY expansion (§2023:7.2.1). All directive state — the <c>defines</c> map, the
    /// <c>&gt;&gt;IF</c>/<c>&gt;&gt;EVALUATE</c> frame stack, the <see cref="FlagState.Scan"/>, the shared evaluator —
    /// lives here so it is threaded through the recursive COPY expansion (a copybook <c>&gt;&gt;DEFINE</c> is visible
    /// to following source, per Step-2 encounter order). <see cref="Render"/> uses a LOCAL output/block buffer per
    /// call so recursion into a copybook does not clobber the caller's output while sharing this directive state.
    /// </summary>
    // The EVALUATE and IF directives' general formats and syntax rules at the edition in force, without the "ISO " prefix.
    private static string EvaluateFormat(EditionInfo edition) =>
        edition.CiteFrom2002("§2002:7.2.10.1", "§2023:7.3.13.2", y2014: "§2014:7.3.10.1");

    private static string EvaluateRule(EditionInfo edition, string sr) =>
        edition.CiteFrom2002($"§2002:7.2.10.2 {sr}", $"§2023:7.3.13.3 {sr}", y2014: $"§2014:7.3.10.2 {sr}");

    private static string IfFormat(EditionInfo edition) =>
        edition.CiteFrom2002("§2002:7.2.13.1", "§2023:7.3.16.2", y2014: "§2014:7.3.14.1");

    private static string IfRule(EditionInfo edition, string sr) =>
        edition.CiteFrom2002($"§2002:7.2.13.2 {sr}", $"§2023:7.3.16.3 {sr}", y2014: $"§2014:7.3.14.2 {sr}");

    private sealed class Run
    {
        private readonly IReadOnlySet<string> _leave;
        private readonly Dictionary<string, CtValue> _defines = new(CobolNames.Comparer);
        // the names whose last >>DEFINE in a compiled branch was REFUSED (malformed, a directive word, an
        // operand that did not evaluate): reported once at that directive, so a later operand naming one fails silently
        // instead of reporting "not a previously-defined compilation variable". Saved and restored with `_defines`.
        private readonly HashSet<string> _refusedDefines = new(CobolNames.Comparer);
        private readonly FlagState.Scan _flagScan = new();
        // §2023:7.3.20 / §2023:7.3.22: THIS stage's share of the directive state a PUSH saves and a POP
        // restores — the compilation-variable table (every instance at once, §2023:7.3.22.4 GR3) and the running FLAG
        // options — carried by the ONE DirectiveStateStack mechanism, fed in encounter order so a copybook's
        // PUSH/POP act where they are met. The unsuccessful-POP warning is not issued here: the post-COPY
        // DirectiveSiteProcessor sees every PUSH/POP of the final text and issues it once, and the format stage a POP SOURCE's.
        private readonly DirectiveStateStack _directiveState = new();
        private readonly DirectiveDiag _diag;
        private readonly CompileTimeExpressionEvaluator _evaluator;
        private readonly Stack<Frame> _stack = new();
        // the library-text identity of the text Render is now walking (1 = the source text, then one
        // fresh id per incorporated copybook), which every frame records when it opens.
        private int _textCounter;
        private int _currentText;
        // COPY interleave context (null = pure CC, the Process entry): the copybook engine + the per-group include
        // set + the current nesting depth (threaded through the recursion for the SR1 circular / depth-20 guards).
        private readonly CopyProcessor? _copy;
        private readonly HashSet<string> _alreadyIncluded = new(CobolNames.Comparer);
        private int _depth;
        // the §2023:14.9.28.4 GR14 implicit-op program, keyed to state encounters, and the
        // encounters themselves (Line = 0-based line in THIS run's output frame). _renderBase is the output-frame line
        // at which the Render now running begins (0 for the source; a copybook's is its splice point), and
        // _flushBase the output-frame line at which the block now being COPY-expanded begins.
        private readonly IReadOnlyList<KeyedDirectiveOp> _implicitOps;
        private int _nextImplicitOp;
        private readonly List<StateEncounter> _encounters = [];
        // every change a DEFINE made to `_defines`, in encounter order (Line = 0-based line in THIS
        // run's output frame, like an encounter's): the compilation-variable TIMELINE the later stages read.
        private readonly List<CompilationVariableEvent> _compilationVariables = [];
        private int _renderBase;
        private int _flushBase;
        // The LISTING directive's state (§2023:7.3.18.3 GR2: "The default LISTING directive is '>>LISTING ON'"), held by THIS
        // stage, the one that meets the directive, the PUSH / POP that save and restore it (§2023:7.3.22.4 GR2) and the end of
        // each library text (§2023:7.2.3.4 GR5). Every change is recorded into the trace, which the listing replays
        // (DESIGN-listing.md sections 4.4 and 4.5); with no listing (TextStageTrace.None) nothing reads it, as §2023:7.3.18.3 GR1
        // asks: "If the compiler does not produce a source listing, the LISTING directive shall be ignored".
        private bool _listingOn = true;
        private readonly TextStageTrace _trace;
        // Where a POP that restores the LISTING state stands: the written directive's physical origin, or, for an implicit
        // POP ALL (§2023:14.9.28.4 GR14), the op's resultant line (0 while a written op is applied).
        private SourceOrigin _popAt;
        private int _implicitPopLine;

        /// <summary>Every <c>&gt;&gt;</c> line met and, with a listing, every library text's start and end, in encounter order;
        /// <see cref="StateEncounter.Line"/> is the 0-based line of this run's OUTPUT frame.</summary>
        public IReadOnlyList<StateEncounter> Encounters => _encounters;

        private readonly List<(int Inclusion, int First, int Count)> _libraryTexts = [];

        /// <summary>Every library text rendered: its inclusion number, and the 0-based line of this run's OUTPUT frame it begins at
        /// and how many it has.</summary>
        public IReadOnlyList<(int Inclusion, int First, int Count)> LibraryTexts => _libraryTexts;

        /// <summary>Every change a DEFINE made to the compilation-variable table, in encounter order;
        /// <see cref="CompilationVariableEvent.Line"/> is the 0-based line of this run's OUTPUT frame.</summary>
        public IReadOnlyList<CompilationVariableEvent> CompilationVariables => _compilationVariables;

        // The targeted edition. TWO rules read it: the §2023:8.3.2.1 word-length ceiling for >>DEFINE names (a
        // compilation-variable-name never reaches the tree-walk funnel, so this stage enforces it itself —
        // CobolWordRule, kb/Work R05's sweep) and THE compiler-directive introduction/removal gate below.
        // The severity axis rides along because a REMOVED directive is an error strict /
        // a warning permissive (EditionSeverityPolicy), while an unintroduced one is an error on both.
        private readonly int _dialectLevel;
        private readonly EditionInfo _edition;
        private readonly DiagnosticBag? _bag;
        // The compilation's ambient-input gateway — a >>DEFINE … PARAMETER value is read from the
        // environment THROUGH it, so the variable and its value are part of the compilation's recorded inputs.
        private readonly CompilationInputs _inputs;
        // The operands of the directives that conditional compilation leaves out, asked of their written form alone
        // (CompileTimeExpressionEvaluator.ReadsNoNames).
        private readonly CompileTimeExpressionEvaluator _omittedEvaluator;
        private readonly OmittedDirectives _omittedDirectives;

        /// <summary>The well-formed COBOL-WORDS directives met in omitted branches.</summary>
        public IReadOnlyList<OmittedCobolWords> OmittedCobolWords => _omittedDirectives.CobolWords;

        /// <summary>The evaluator of a directive's operands: <paramref name="compiled"/> when the directive is in a selected branch.</summary>
        private CompileTimeExpressionEvaluator EvaluatorFor(bool compiled) => compiled ? _evaluator : _omittedEvaluator;

        public Run(IReadOnlySet<string>? leaveDirectives,
            DiagnosticBag? diagnostics, string? sourcePath, CopyProcessor? copy,
            int dialectLevel, bool permissive, CompilationInputs? inputs, IReadOnlyList<KeyedDirectiveOp> implicitOps)
        {
            _implicitOps = implicitOps;
            _inputs = inputs ?? new CompilationInputs();
            _leave = leaveDirectives ?? new HashSet<string>(CobolKeywords.Comparer);
            _dialectLevel = dialectLevel;
            _edition = EditionInfo.Of(dialectLevel, permissive);
            _bag = diagnostics;
            _diag = new DirectiveDiag(diagnostics, sourcePath, _flagScan, _edition, _refusedDefines.Contains);
            // The ONE shared compile-time expression evaluator (ledger C2). Name resolution reads the CURRENT
            // `_defines` (a directive may reference a variable an earlier directive — or a copybook — set); the
            // frontend routes every formation diagnostic to COBOL1619; a directive operand is dot-decimal (§2023:5.3).
            _omittedDirectives = new OmittedDirectives(_edition, _diag.IsReservedName);
            var vocabulary = new CtOperandVocabulary("previously defined numeric compilation variables", "ISO " + _edition.CiteFrom2002("§2002:7.2.5.1 SR1b", "§2023:7.3.6.2 SR1b", y2014: "§2014:7.3.5.1 SR1b") + "");
            _omittedEvaluator = new CompileTimeExpressionEvaluator(_edition, _ => null, _diag, vocabulary, decimalPointIsComma: false) { ReadsNoNames = true };
            _evaluator = new CompileTimeExpressionEvaluator(
                edition: _edition,
                resolveName: w => _defines.TryGetValue(w.GetText(), out var v) ? v : null,
                isRefusedName: _refusedDefines.Contains,
                diag: _diag,
                vocab: vocabulary,
                decimalPointIsComma: false);
            _copy = copy;
            _trace = copy?.Trace ?? TextStageTrace.None;
            _directiveState
                .Carry(Constructs.ListingDirective2002, new DirectiveValueCarrier<bool>(() => _listingOn, SetListingFromPop))
                .Carry(Constructs.DefineDirective2002, new DirectiveValueCarrier<(Dictionary<string, CtValue> Defines, HashSet<string> Refused)>(
                    () => (new Dictionary<string, CtValue>(_defines, CobolNames.Comparer), new HashSet<string>(_refusedDefines, CobolNames.Comparer)),
                    saved =>
                    {
                        _defines.Clear(); foreach (var (k, v) in saved.Defines) _defines[k] = v;
                        _refusedDefines.Clear(); _refusedDefines.UnionWith(saved.Refused);
                    }))
                .Carry(Constructs.Flag02Directive2014, _flagScan.CarrierFor(FlagDirective.Flag02))
                .Carry(Constructs.Flag14Directive2023, _flagScan.CarrierFor(FlagDirective.Flag14));
        }

        /// <summary>A POP restored the LISTING state <paramref name="on"/> (§2023:7.3.20.4 GR1): the trace records the change
        /// where the POP stands, so the listing governs the lines after it by the restored state.</summary>
        private void SetListingFromPop(bool on)
        {
            if (on == _listingOn) return;
            _listingOn = on;
            if (!_trace.Records) return;
            if (_implicitPopLine > 0) _trace.ListingImplicitlyPopped(_implicitPopLine, on);
            else _trace.ListingPopped(_popAt, on);
        }

        /// <summary>Apply every implicit op (§2023:14.9.28.4 GR14) keyed before encounter <paramref name="encounter"/>, each at
        /// the resultant line it names; <see cref="int.MaxValue"/> applies every op left.</summary>
        private void ApplyImplicitOpsBefore(int encounter)
        {
            while (_nextImplicitOp < _implicitOps.Count && _implicitOps[_nextImplicitOp].BeforeEncounter <= encounter)
            {
                var keyed = _implicitOps[_nextImplicitOp++];
                _implicitPopLine = keyed.Op.Line;
                _directiveState.Apply(keyed.Op);
                _implicitPopLine = 0;
            }
        }

        /// <summary>Meet a library text's start or end at output-frame line <paramref name="line"/>:
        /// §2023:7.2.3.4 GR5 reads the LISTING state there, so the implicit ops that stand before it act first, as at a
        /// directive. Only while a listing records: without one nothing reads the LISTING state (§2023:7.3.18.3 GR1).</summary>
        private void MeetLibraryTextBoundary(int line)
        {
            ApplyImplicitOpsBefore(_encounters.Count);
            _encounters.Add(new StateEncounter(line, ChangesState: false));
        }

        /// <summary>Process <paramref name="text"/> (source or copybook) into the manipulated text, sharing this
        /// run's directive state. Consecutive emitting non-directive lines are accumulated into a block and flushed
        /// (COPY-expanded when interleaving) at each directive/omitted-line boundary — a COPY statement always lies
        /// wholly within one emitting block, so multi-line COPY REPLACING and mid-line COPY are handled by the
        /// copybook engine's char scan.</summary>
        public string Render(string text)
            => Render(MappedText.Identity(text, _diag.SourcePath ?? "<source>"), new DivisionCursor(startsInIdentificationDivision: true, _edition.HasCompilerDirectives)).Text;

        /// <summary>The MAPPED render: every output line carries the origin of the input line it came
        /// from — an omitted or directive line its own, a block its lines', a copybook expansion the copybook's.
        /// <paramref name="division"/> is the cursor of THIS text — the source text, which begins in an IDENTIFICATION
        /// DIVISION, or a copybook, which begins in the division its COPY statement stands in — and every block the text
        /// is flushed in reads it in turn, so a COPY after a directive line is judged by the whole text before it
        ///.</summary>
        public MappedText Render(MappedText input, DivisionCursor division)
        {
            // §2023:7.3.16.3 SR7 / §2023:7.3.13.3 SR9: every text this driver renders — the source text and
            // each incorporated copybook — is ONE library text, and the directives OPENED in it shall be closed in it.
            int textId = ++_textCounter;
            int outerText = _currentText;
            _currentText = textId;
            var lines = input.Text.Split('\n');
            var output = new List<string>(lines.Length);
            var outputOrigins = new List<LineOrigin>(lines.Length);
            var block = new List<string>();
            var blockOrigins = new List<LineOrigin>();
            string openStatementText = "";   // the text of a COPY / REPLACE statement still open at a directive line (§2023:7.3.3 SR8b)
            // The run of ordinary lines omitted since the last directive line, as written: the false path's text, which shall
            // still be syntactically correct (FalsePathSyntax; §2023:7.2.1).
            var omitted = new List<string>();
            var omittedOrigins = new List<LineOrigin>();

            void JudgeOmitted()
            {
                if (omitted.Count == 0) return;
                if (_bag is not null)
                    FalsePathSyntax.Check(new MappedText(string.Join('\n', omitted), omittedOrigins.ToArray()), _copy, _edition, _bag);
                omitted.Clear();
                omittedOrigins.Clear();
            }

            // The text of the COPY / REPLACE statement a directive line would interrupt: what was carried from the last
            // directive line plus the block accumulated since.
            string PendingStatementText()
                => string.Concat(openStatementText, openStatementText.Length > 0 ? "\n" : "", string.Join('\n', block));

            void Flush()
            {
                if (block.Count == 0) return;
                var blockText = new MappedText(string.Join('\n', block), blockOrigins.ToArray());
                block.Clear();
                blockOrigins.Clear();
                _flushBase = _renderBase + output.Count;
                MappedText expanded = _copy is null
                    ? blockText
                    : _copy.ExpandCopiesOneLevel(blockText, _alreadyIncluded, _depth, division, RenderCopybook);
                output.AddRange(expanded.Text.Split('\n'));
                outputOrigins.AddRange(expanded.Lines);
            }

            for (int i = 0; i < lines.Length; i++)
            {
                string line = lines[i];
                LineOrigin origin = input.Lines[i];
                string trimmed = line.TrimSpacesStart();
                // A directive is reported at its indicator, in the file, line and column the user edits.
                var at = origin.Locate(CompilerDirectiveLine.IndicatorIndex(line));
                _diag.StandOn(line, origin, at);

                // §2023:7.3.3 SR8b for the one directive this stage never sees: logical conversion DISCARDED a
                // >>SOURCE FORMAT line (§2023:6.5 GR1) and left this blank one, so the line is asked of the map of the text it
                // was read from. The block is not flushed — the discarded line takes nothing from the text —
                // so the question is asked of the statement text WITHOUT consuming it; the next directive line asks it again.
                if (trimmed.Length == 0 && _copy is not null && _copy.IsDiscardedFormatDirective(origin.Origin)
                    && StatementCursor.OpenStatementAt(PendingStatementText(), _edition) is { } within)
                    _diag.WithinStatement(within.Keyword, within.InPseudoText);

                // ⛔ COBOL-85 HAS NO COMPILER DIRECTIVE LINES (§1985:III.2 GRL4.3): a line there that begins `>>`
                // and lies inside the pseudo-text of a COPY or REPLACE statement is text — "Any other sequence of contiguous
                // COBOL characters ... bounded by separators" — which pseudo-text-1 and pseudo-text-2 may hold
                // (§1985:XII.3.3 SR3, SR4), not a directive for §2023:7.3.3 SR8b / §2023:7.2.4.3 SR10 to refuse. Outside
                // pseudo-text the line stays the one this loop gates: COBOL0900 names the directive.
                if (!_edition.HasCompilerDirectives && trimmed.StartsWith(">>", StringComparison.Ordinal)
                    && StatementCursor.OpenStatementAt(PendingStatementText(), _edition) is { InPseudoText: true })
                {
                    if (_stack.Count == 0 || _stack.Peek().Emitting) { block.Add(line); blockOrigins.Add(origin); }
                    else { Flush(); output.Add(""); outputOrigins.Add(origin.AsOmitted()); }
                    continue;
                }

                if (!trimmed.StartsWith(">>", StringComparison.Ordinal))
                {
                    // §2023:7.3.13.2: `>> EVALUATE` is followed directly by its first `>> WHEN` — text-1 belongs to a WHEN phrase,
                    // so program text between the two belongs to no phrase of the format (a blank line is no text, a blank debugging line included).
                    if (!LogicalLineConverter.HoldsNoProgramText(trimmed) && _stack.Count > 0 && _stack.Peek() is { Phase: FramePhase.EvaluateBeforeWhen } before
                        && !before.TextBeforeWhenReported)
                    {
                        before.TextBeforeWhenReported = true;
                        _diag.Structure($"text follows the >>EVALUATE opened at {DescribeStart(before)} before its first >>WHEN — "
                            + "text-1 belongs to a >>WHEN phrase and the general format writes no text between "
                            + $">>EVALUATE and its first >>WHEN (ISO {EvaluateFormat(_edition)})");
                    }
                    if (_stack.Count == 0 || _stack.Peek().Emitting) { block.Add(line); blockOrigins.Add(origin); }   // accumulate; COPY expands at Flush
                    else
                    {
                        // An omitted ordinary line (ISO §2023:7.3.16.4 GR 3, §2023:7.3.13.4 GR 4 and 5), marked so a diagnostic
                        // never asks of its text; its own text is judged with the rest of the run (JudgeOmitted).
                        Flush();
                        output.Add("");
                        outputOrigins.Add(origin.AsOmitted());
                        omitted.Add(line);
                        omittedOrigins.Add(origin);
                    }
                    continue;
                }

                JudgeOmitted();   // a directive line ends the run of omitted lines before it
                // §2023:7.3.3 SR8b: a compiler directive is not specified "within a source text manipulation
                // statement". The block flushed below ends at this line, so a COPY or REPLACE statement still open at the
                // end of it (no separator period yet) has this directive inside it. The question is asked of the text
                // since the statement began — carried across directive lines, so a statement split by several is
                // reported at each — and the directive then takes effect like any other (superset-continue).
                openStatementText = PendingStatementText();
                if (StatementCursor.OpenStatementAt(openStatementText, _edition) is { } open)
                {
                    _diag.WithinStatement(open.Keyword, open.InPseudoText);
                    openStatementText = openStatementText[open.Start..];
                }
                else openStatementText = "";

                // A directive ends the current emitting block (a COPY can never span a directive line). Flush FIRST
                // so the block's copybooks' own directives (a copybook >>DEFINE / >>IF) have already run — the
                // following directive's condition + emitting state see them (ISO §2023:7.2.1 Step-2 encounter order).
                Flush();
                _diag.StandOn(line, origin, at);   // Flush may have re-anchored _diag inside a copybook; restore for this line
                // §2023:14.9.28.4 GR14: an implicit PUSH ALL / POP ALL a previous parse placed before THIS
                // directive acts on the state here first, exactly as a written >>PUSH ALL / >>POP ALL would.
                ApplyImplicitOpsBefore(_encounters.Count);
                bool changesState = false;
                bool emitting = _stack.Count == 0 || _stack.Peek().Emitting;
                var (keyword, rest) = SplitDirective(trimmed);
                int reportedBefore = _bag?.Diagnostics.Count ?? 0;
                // ── THE edition gate for EVERY compiler directive ────────────────────────
                // ISO §2023:7.3.2 gives ONE general format for all of them — `>>compiler-instruction` — and
                // §2023:7.3.3 SR6 opens compiler-instruction with a compiler-directive word (§2023:8.12). So "may this
                // word head a >> line at the targeted edition" is one question with one answer per directive,
                // asked HERE, once, for the whole family: the recognized-and-consumed directives, the ones a
                // downstream stage owns (_leave), and the conditional-compilation directives handled by the
                // switch below alike. It routes through the ONE ConstructRegistry funnel, so the introduction
                // edge is COBOL0900, a removal COBOL0902 and an obsolete use COBOL0903, with the
                // §2023:4.2 severity decided by the ONE EditionSeverityPolicy — never a local `if (dialect < N)`.
                // A directive in an OMITTED branch is not compiled, but its SYNTAX is judged (§2023:7.2.1): the
                // standard requires "compiler directives" to be "syntactically correct in the initial source text and
                // library text", and the false path of an IF or EVALUATE is part of that text. So the WORD is asked there
                // too: one the targeted edition has no directive for heads no compiler-instruction (SR6), and it is refused
                // as in a compiled branch, a word no edition has in the switch's default arm (kb/Work PB8235). An obsolete
                // directive is one the edition has, and its COBOL0903 stays with the compiled branches. The OPERAND below is
                // asked of every directive line whichever branch it is in, and the conditional-compilation arms parse
                // their operands in an omitted branch too (they only EVALUATE them in a compiled one).
                if (_bag is not null)
                {
                    var sink = new BagSink(_bag, _diag.At);
                    if (emitting || (_edition.HasCompilerDirectives && !CompilerDirectiveCatalog.IsInForce(keyword, _edition)))
                        CompilerDirectiveCatalog.Check(keyword, _edition, sink);
                    // ── AND THE OPERAND, from the same row ───────────────────────────────
                    // §2023:7.3.3 SR6 composes compiler-instruction "as specified in the syntax of each directive",
                    // so "may this word head a >> line" and "may these words follow it" are two questions with
                    // one answer each per directive, asked at the same point. Both are asked here, so one spelling and
                    // one code serve every stage and the directives this stage consumes are checked too: >>SOURCE
                    // FORMAT UNKNOWN, >>LISTING GARBAGE and >>PUSH GARBAGE are refused.
                    // The closed-word-set rows answer here, through the ONE COBOL1911
                    // producer; a row whose operand a downstream stage parses is a declared no-op.
                    CompilerDirectiveCatalog.CheckOperand(keyword, rest, _edition, _diag.Position.OperandSink(_bag));
                    // The directives a DOWNSTREAM stage parses never reach that stage from an omitted branch (the line is
                    // consumed below), so the stage's own syntax-only entry asks their operand here.
                    if (!emitting) StageOperandChecks.CheckOmitted(keyword, rest, _dialectLevel, _bag, _diag.Position, _omittedDirectives);
                }
                string emit = "";   // directives are consumed by default (output blank line)
                switch (keyword)
                {
                    case "IF":
                    {
                        bool parentActive = _stack.Count == 0 || _stack.Peek().Emitting;
                        bool cond = EvaluateCceText(rest, EvaluatorFor(parentActive), _diag, ">>IF") && parentActive;   // an omitted one is asked its rules (§2023:7.2.1), and selects nothing
                        _stack.Push(new Frame { Kind = FrameKind.If, Phase = FramePhase.IfThen, TextId = _currentText,
                            ParentActive = parentActive, Emitting = cond, BranchTaken = cond, Start = at });
                        break;
                    }
                    case "ELSE":
                        if (PhraseFrame(FrameKind.If, "ELSE") is { } ifFrame)
                        {
                            if (ifFrame.Phase == FramePhase.IfElse)
                                _diag.Structure($">>ELSE: the >>IF opened at {DescribeStart(ifFrame)} already has its >>ELSE — "
                                    + $"the general format writes at most one (ISO {IfFormat(_edition)})");
                            else
                            {
                                ifFrame.Phase = FramePhase.IfElse;
                                ifFrame.Emitting = ifFrame.ParentActive && !ifFrame.BranchTaken;   // the ELSE body emits only if no prior branch did
                            }
                        }
                        break;
                    case "END-IF":
                        if (PhraseFrame(FrameKind.If, "END-IF") is not null) _stack.Pop();
                        break;
                    case "EVALUATE":
                    {
                        // Format 1: >>EVALUATE selection-subject   Format 2: >>EVALUATE TRUE
                        bool parentActive = _stack.Count == 0 || _stack.Peek().Emitting;
                        var f = new Frame { Kind = FrameKind.Evaluate, Phase = FramePhase.EvaluateBeforeWhen, TextId = _currentText,
                            ParentActive = parentActive, Emitting = false, BranchTaken = false,
                            Start = at, EvaluateFlagOn = _flagScan.IsOn(FlagOption.Flag14Evaluate) };   // c anchor (§2023:7.3.15.4 GR4c)
                        string subj = rest.TrimSpaces();
                        if (CobolKeywords.Same(subj, "TRUE")) f.TruthForm = true;
                        else f.Subject = EvaluateOperandText(subj, EvaluatorFor(parentActive), _diag, ">>EVALUATE");
                        _stack.Push(f);
                        break;
                    }
                    case "WHEN":
                        if (PhraseFrame(FrameKind.Evaluate, "WHEN") is { } evalFrame)
                        {
                            string obj = rest.TrimSpaces();
                            // §2023:7.3.13.3 SR5/SR6: `>>WHEN OTHER` is specified entirely on its line — OTHER and nothing else.
                            bool isOther = DirectivePhrase.Begins(obj, "OTHER", out string afterOther);
                            if (isOther)
                            {
                                if (afterOther.Length > 0)
                                {
                                    _diag.At = origin.Locate(line.LastIndexOf(afterOther, StringComparison.Ordinal));   // at the text itself
                                    _diag.Structure($">>WHEN OTHER: '{afterOther}' follows OTHER on the directive line — "
                                        + ">>WHEN OTHER shall be specified entirely on its line and text-2 shall begin on a new line "
                                        + $"(ISO {EvaluateRule(_edition, "SR5, SR6")})");
                                    _diag.At = at;
                                }
                                if (evalFrame.Phase == FramePhase.EvaluateOther)
                                    _diag.Structure($">>WHEN OTHER: the >>EVALUATE opened at {DescribeStart(evalFrame)} already has its "
                                        + $">>WHEN OTHER — the general format writes at most one, after every >>WHEN (ISO {EvaluateFormat(_edition)})");
                            }
                            else if (evalFrame.Phase == FramePhase.EvaluateOther)
                                _diag.Structure($">>WHEN: follows the >>WHEN OTHER of the >>EVALUATE opened at {DescribeStart(evalFrame)} — "
                                    + $">>WHEN OTHER is the last phrase before >>END-EVALUATE (ISO {EvaluateFormat(_edition)})");
                            // c EVALUATE: record the syntactic presence of a >>WHEN / >>WHEN OTHER (independent of which
                            // branch emits) — GR4 c flags a directive containing BOTH.
                            if (isOther) evalFrame.SawWhenOther = true; else evalFrame.SawWhen = true;
                            if (isOther)
                            {
                                evalFrame.Phase = FramePhase.EvaluateOther;
                                evalFrame.Emitting = evalFrame.ParentActive && !evalFrame.BranchTaken;     // OTHER fires only if nothing matched
                                evalFrame.BranchTaken |= evalFrame.Emitting;                               // a mis-ordered later WHEN cannot re-select
                            }
                            else
                            {
                                if (evalFrame.Phase == FramePhase.EvaluateBeforeWhen) evalFrame.Phase = FramePhase.EvaluateWhen;
                                // §2023:7.3.13.3 SR3/SR11/SR12/SR14-16 are properties of EVERY >>WHEN of the directive, not of the
                                // branch §2023:7.3.13.4 GR4 selects: the operand is parsed and category-checked
                                // whenever the directive itself is being compiled; only the EMIT decision is gated on an earlier match.
                                // A directive in an omitted branch is asked them of its written form, and selects nothing.
                                var evaluator = EvaluatorFor(evalFrame.ParentActive);
                                bool match = evalFrame.TruthForm
                                    ? EvaluateCceText(obj, evaluator, _diag, ">>WHEN")                    // Format 2: constant-conditional-expression
                                    : MatchWhen(ref evalFrame.Subject, obj, evaluator, _omittedEvaluator, _diag);   // Format 1: subject = object [THRU object3]
                                evalFrame.Emitting = match && evalFrame.ParentActive && !evalFrame.BranchTaken;
                                if (evalFrame.Emitting) evalFrame.BranchTaken = true;
                            }
                        }
                        break;
                    case "END-EVALUATE":
                        if (PhraseFrame(FrameKind.Evaluate, "END-EVALUATE") is { } endFrame)
                        {
                            // The braces of >>WHEN carry an ellipsis: one is written at least, and >>WHEN OTHER is another phrase.
                            if (!endFrame.SawWhen)
                                _diag.Structure($">>END-EVALUATE: the >>EVALUATE opened at {DescribeStart(endFrame)} has no >>WHEN "
                                    + $"{(endFrame.SawWhenOther ? "before its >>WHEN OTHER " : "")}— "
                                    + $"the general format writes one or more (ISO {EvaluateFormat(_edition)})");
                            // c EVALUATE (§2023:7.3.15.4 GR4 c; E.2 item 8) — flag the directive when it carried both a >>WHEN
                            // and a >>WHEN OTHER and FLAG-14 EVALUATE was ON at the >>EVALUATE line.
                            if (endFrame.SawWhen && endFrame.SawWhenOther && endFrame.EvaluateFlagOn)
                                _diag.FlagWarning(FlagOption.Flag14Evaluate, "the >>EVALUATE directive", endFrame.Start);
                            _stack.Pop();
                        }
                        break;
                    case "DEFINE":
                        // A DEFINE in an omitted branch has no effect. One that changed the table is an EVENT of the
                        // compilation-variable timeline, recorded at this directive's output-frame line (the encounter's,
                        // below) so the CONSTANT FROM and directive-literal uses can read the table as of their own line
                        // (§2023:7.3.11.4 GR1).
                        if (ApplyDefine(rest, _defines, EvaluatorFor(emitting), _diag, _dialectLevel, _inputs, apply: emitting) is var (defined, written, refused))
                        {
                            // The live set the evaluator reads and the timeline the later stages read record the SAME fact:
                            // this directive refused the name, or wrote it and ended any earlier refusal.
                            if (refused) _refusedDefines.Add(defined); else _refusedDefines.Remove(defined);
                            _compilationVariables.Add(new CompilationVariableEvent(_renderBase + output.Count, defined,
                                refused ? null : _defines.GetValueOrDefault(defined), written, refused));
                        }
                        changesState = emitting;
                        break;
                    case "DISPLAY":
                        // §2023:7.3.12.4 GR1: the operands are transferred when the directive is processed — in an emitting branch
                        // only, like every directive (an omitted branch is not compiled). The line itself is consumed.
                        // In an omitted branch nothing is transferred, and the operands and the UPON phrase are asked their rules (§2023:7.2.1).
                        ApplyDisplay(rest, EvaluatorFor(emitting), _diag, _inputs, _bag, _trace, origin.Origin);
                        break;
                    case "LISTING":
                        // §2023:7.3.18.3 GR4, GR5: OFF stops the listing of the source lines after it, ON (written, or implied by a
                        // bare >>LISTING: ON is un-underlined in §2023:7.3.18.2) resumes it; the line itself is always listed
                        // (GR3). Processed in an emitting branch only, like every directive; a malformed operand changes no
                        // state (COBOL1911 has said so above). The line is consumed.
                        if (emitting && CompilerDirectiveLine.TryParse(line, "LISTING", out string listingOperand)
                            && CompilerDirectiveCatalog.TryOperandWord("LISTING", listingOperand, out string listingWord)
                            && listingWord is "" or "ON" or "OFF")
                        {
                            _listingOn = listingWord != "OFF";
                            if (_trace.Records)
                            {
                                _trace.ListingDirective(origin.Origin, _listingOn);
                                changesState = true;   // a state a PUSH saves, which exists only while a listing is produced (GR1)
                            }
                        }
                        break;
                    case "PAGE":
                        // §2023:7.3.19.4 GR2: "If a source listing is being produced, a PAGE directive shall cause page ejection
                        // followed by listing of the PAGE directive"; GR3: with no listing it has no effect. The line is consumed.
                        if (emitting && _trace.Records) _trace.PageDirective(origin.Origin);
                        break;
                    default:
                        // A >> directive other than the conditional-compilation set handled above. Its edition
                        // gate already fired above; what is left here is the DISPOSITION of the line.
                        // A PUSH/POP acts on this stage's share of the directive state where it is met — in an
                        // emitting branch only, like every other directive — and its line then
                        // takes the ordinary disposition below (left for DirectiveSiteProcessor).
                        if (emitting && DirectiveStackOp.TryParse(line, 0, out var stackOp))
                        {
                            _popAt = origin.Origin;
                            _directiveState.Apply(stackOp);
                            changesState = true;
                        }
                        // A >> word that is no directive's (a typo like >>IFF), or no word at all, is refused in every branch and
                        // the line consumed: the rule is of the initial source text and library text (§2023:7.2.1). >>IMP is refused
                        // in a compiled branch alone: this implementor defines no IMP directive, but the word is a
                        // compiler-directive word whose syntax the standard leaves to the implementor (§2023:7.3.3 SR9), so
                        // no rule makes an omitted one incorrect (DOC-A.1-30).
                        if (_edition.HasCompilerDirectives && !CompilerDirectiveCatalog.IsDirective(keyword) && (emitting || keyword != "IMP"))
                            _diag.UnknownDirective(keyword);
                        if (!emitting) emit = "";
                        else if (_leave.Contains(keyword))
                        {
                            // A directive a downstream dedicated stage owns: the line SURVIVES for it. FLAG-02/FLAG-14
                            // additionally feed the running FLAG state for the frontend-inline options here (the
                            // post-COPY FlagDirectiveProcessor builds the bound-option FlagState from the same line).
                            if (FlagDirectiveLine.OfWord(keyword) is { } which and (FlagDirective.Flag02 or FlagDirective.Flag14))
                            {
                                if (FlagDirectiveLine.TryParse(which, rest, out var flagOpts, out bool flagOn, out _, out _))
                                {
                                    _flagScan.Apply(which, flagOpts, flagOn);
                                    changesState = true;
                                }
                            }
                            // §2023:7.3.10.4 GR2-GR4: the directive may respell a word the division cursor reads, and the line
                            // never reaches the blocks the COPY driver reads, so the cursor is told here.
                            if (keyword == "COBOL-WORDS") { division.NoteCobolWordsDirective(rest); _diag.NoteCobolWordsDirective(rest); }
                            emit = line;
                        }
                        // A recognized ISO §2023:7.3 directive with no downstream stage: CONSUME it (the program
                        // compiles with the default behaviour) — the roster is the construct catalogue rows, never a
                        // hand-kept name set. COBOL-85 has no directives: there a line that begins with >> and heads none is
                        // program text (§1985:III.2 GRL4.3), which a REPLACE statement may match, so it stays.
                        else if (!_edition.HasCompilerDirectives && !CompilerDirectiveCatalog.IsDirective(keyword)) emit = line;
                        else emit = "";
                        break;
                }
                // The literals of the operand and the separators beside them, for every directive and in every branch: the operand is
                // read by a parser that skips spaces, so a missing one never stops it. Asked last, of a line nothing else refused: a
                // separator the directive could not be read without (>>DEFINE V AS"X") is already the reported fault.
                if (_bag is not null && CompilerDirectiveCatalog.IsDirective(keyword) && !_bag.Diagnostics.Skip(reportedBefore).Any(d => d.IsError))
                    foreach (var v in InitialTextLiterals.OfDirectiveLine(line, keyword, _edition))
                        _bag.Report(v.Code, v.Severity, v.Message, origin.Locate(v.At), default, v.Flag);
                _encounters.Add(new StateEncounter(_renderBase + output.Count, changesState));
                output.Add(emit);
                outputOrigins.Add(emit.Length == 0 ? origin.AsConsumedDirective() : origin);
            }

            Flush();
            JudgeOmitted();
            // An implicit op keyed after the last encounter (§2023:14.9.28.4 GR14: the POP ALL before an END PERFORM no directive
            // and no library text follows) still acts on the LISTING state of the lines after it, which this stage records for
            // the listing.
            if (textId == 1 && _trace.Records) ApplyImplicitOpsBefore(int.MaxValue);
            // A directive OPENED in this text and still open at its end is unclosed: the source text is a compilation
            // group's end, a copybook's end is the end of its library text (§2023:7.3.16.3 SR7, §2023:7.3.13.3 SR9). Pop it, so
            // the text that follows the COPY is judged against the frames it opened itself.
            while (_stack.Count > 0 && _stack.Peek().TextId == textId)
            {
                var open = _stack.Pop();
                _diag.At = open.Start;
                _diag.Structure($"the >>{(open.Kind == FrameKind.If ? "IF" : "EVALUATE")} opened at {DescribeStart(open)} is not closed "
                    + $"by >>{(open.Kind == FrameKind.If ? "END-IF" : "END-EVALUATE")} in the same "
                    + (textId == 1 ? "source text" : "library text")
                    + (open.Kind == FrameKind.If ? $" (ISO {IfFormat(_edition)}, {IfRule(_edition, "SR7")})"
                        : $" (ISO {EvaluateFormat(_edition)}, {EvaluateRule(_edition, "SR9")})"));
            }
            _currentText = outerText;
            return new MappedText(string.Join('\n', output), outputOrigins.ToArray());
        }

        /// <summary>The frame a phrase directive (<c>&gt;&gt;ELSE</c>, <c>&gt;&gt;END-IF</c>, <c>&gt;&gt;WHEN</c>,
        /// <c>&gt;&gt;END-EVALUATE</c>) belongs to — the top frame when it is of <paramref name="kind"/> — or null after
        /// reporting that there is none (§2023:7.3.16.2 / §2023:7.3.13.2: a phrase follows its own opening directive). A phrase
        /// written in a different library text from its opening directive is reported too, but the frame is still
        /// returned so the stack keeps the nesting the source wrote (§2023:7.3.16.3 SR7, §2023:7.3.13.3 SR9).</summary>
        private Frame? PhraseFrame(FrameKind kind, string word)
        {
            string opener = kind == FrameKind.If ? "IF" : "EVALUATE";
            if (_stack.Count == 0 || _stack.Peek().Kind != kind)
            {
                _diag.Structure($">>{word} has no open >>{opener} directive to belong to"
                    + (_stack.Count > 0 ? $" (the innermost open directive is the >>{(_stack.Peek().Kind == FrameKind.If ? "IF" : "EVALUATE")} "
                        + $"opened at {DescribeStart(_stack.Peek())})" : "")
                    + (kind == FrameKind.If ? $" (ISO {IfFormat(_edition)})" : $" (ISO {EvaluateFormat(_edition)})"));
                return null;
            }
            var f = _stack.Peek();
            if (f.TextId != _currentText)
                _diag.Structure($">>{word} is written in a different library text from the >>{opener} opened at {DescribeStart(f)} — "
                    + "the phrases of one directive shall all be in the same library text or all in source text"
                    + (kind == FrameKind.If ? $" (ISO {IfRule(_edition, "SR7")})" : $" (ISO {EvaluateRule(_edition, "SR9")})"));
            return f;
        }

        private static string DescribeStart(Frame f) => $"{f.Start.FileName} line {f.Start.Line + 1}";

        /// <summary>Expand the library text of one resolved COPY statement through the SAME driver at <paramref name="depth"/> — its own
        /// directives + nested COPY are processed with this run's shared state; the depth is restored on return so
        /// the SR1/depth guards stay accurate across sibling copybooks. The copybook's text carries ITS origins
        /// (its path and physical lines). <paramref name="lineOffset"/> is the line of the block's
        /// expansion at which the copybook is spliced, so a directive inside it is recorded at its output-frame
        /// line.
        /// <para>⛔ THE LINES ARE SELECTED BEFORE THE REPLACING PHRASE COMPARES THEM, as they are before a REPLACE statement does: a
        /// line of a false path takes no part in the comparison or the replacement (<see cref="ReplaceSelected"/>). COBOL-85 has no
        /// conditional compilation and no directive line (§1985:III.2 GRL4.3), so its library text is replaced first and
        /// read as the text it then is.</para></summary>
        private MappedText RenderCopybook(CopyProcessor.OneCopyResult copy, int depth, int lineOffset, DivisionCursor division)
        {
            (int savedDepth, int savedRenderBase, int savedFlushBase) = (_depth, _renderBase, _flushBase);
            _depth = depth;
            _renderBase = _flushBase + lineOffset;   // the copybook's first line in the output frame
            // The LISTING state in effect for the COPY statement is the state AFTER the implicit ops that stand before it (an
            // END-PERFORM between the last directive and the COPY): GR5 below puts back this state, so it is read only once
            // they acted.
            if (_trace.Records) MeetLibraryTextBoundary(_renderBase);
            bool listingAtCopy = _listingOn;
            (int firstEncounter, int firstVariable, int firstText) = (_encounters.Count, _compilationVariables.Count, _libraryTexts.Count);
            var library = copy.LibraryText!;
            var result = !copy.Replaces ? Render(library, division)
                : !_edition.HasCompilerDirectives ? Render(_copy!.Replace(copy, library, report: true, MatchObserver(copy, library)), division)
                : ReplaceSelected(copy, Render(library, division), firstEncounter, firstVariable, firstText);
            // The empty piece after the text's final newline is the rest of the COPY statement's line, no line of the library text.
            _libraryTexts.Add((copy.Inclusion, _renderBase, result.Text.Length == 0 ? 0 : result.Lines.Length - (result.Text.EndsWith('\n') ? 1 : 0)));
            if (_trace.Records)
            {
                _trace.PlaceInclusion(_renderBase, result.Lines.Length);   // the source listing's inclusion range (DESIGN-listing.md section 4.4)
                // An implicit op inside the library text after its last directive acts before the text ends, where it stands.
                MeetLibraryTextBoundary(_renderBase + result.Lines.Length);
            }
            // §2023:7.2.3.4 GR5: "At the completion of copying the library text into the compilation group, the LISTING directive
            // that is in effect for the COPY statement itself is considered to be in effect, regardless of any LISTING
            // directives in the library text."
            if (_listingOn != listingAtCopy)
            {
                _listingOn = listingAtCopy;
                if (_trace.Records) _trace.ListingRestoredAtInclusionEnd(listingAtCopy);
            }
            (_depth, _renderBase, _flushBase) = (savedDepth, savedRenderBase, savedFlushBase);
            return result;
        }

        /// <summary>Apply the REPLACING phrase of <paramref name="copy"/> to <paramref name="selected"/>, its library text with the
        /// lines of every false path omitted. §2023:7.2.1 step 1 lets those lines "be omitted from the expanded compilation
        /// group", which is before step 2 replaces, and asks that "the final result is the same" however the steps are
        /// carried out; §2023:7.3.16.4 GR2 and GR3 and §2023:7.3.13.4 GR4 to GR6 omit them from the resultant text (§2002:7.1
        /// and §2014:7.2 the same). So no omitted text-word is compared (determination D-FALSE-PATH-NOT-COMPARED,
        /// docs/conformance/3/). What this run recorded inside the library text, from
        /// <paramref name="firstEncounter"/>, <paramref name="firstVariable"/> and <paramref name="firstText"/> on, moves to the lines the replaced text puts
        /// it on.</summary>
        private MappedText ReplaceSelected(CopyProcessor.OneCopyResult copy, MappedText selected, int firstEncounter, int firstVariable, int firstText)
        {
            var replaced = _copy!.Replace(copy, selected, report: true, MatchObserver(copy, selected));
            if (_encounters.Count == firstEncounter && _libraryTexts.Count == firstText || ReferenceEquals(replaced, selected)) return replaced;   // a variable's change is an encounter too
            int[] map = ReplacingMatcher.LineMap(selected, numbered => _copy.Replace(copy, numbered, report: false));
            int Moved(int line) => _renderBase + map[line - _renderBase];
            for (int i = firstEncounter; i < _encounters.Count; i++)
                _encounters[i] = _encounters[i] with { Line = Moved(_encounters[i].Line) };
            for (int i = firstVariable; i < _compilationVariables.Count; i++)
                _compilationVariables[i] = _compilationVariables[i] with { Line = Moved(_compilationVariables[i].Line) };
            for (int i = firstText; i < _libraryTexts.Count; i++)
                if (_libraryTexts[i] is { Count: > 0 } nested)
                {
                    int first = Moved(nested.First);
                    _libraryTexts[i] = nested with { First = first, Count = Moved(nested.First + nested.Count - 1) - first + 1 };
                }
            if (_trace.Records) _trace.MoveNestedInclusions(Moved);
            return replaced;
        }

        /// <summary>The listing's record of the lines of <paramref name="text"/> a REPLACING phrase changed (DESIGN-listing.md
        /// section 4.4); null for a compilation without a listing. A match in the text of a COPY nested in the library text
        /// (which §2023:7.2.3.4 GR10 forbids) is on no line of this inclusion.</summary>
        private Action<int>? MatchObserver(CopyProcessor.OneCopyResult copy, MappedText text)
            => !_trace.Records ? null : at =>
            {
                var origin = text.PointAt(at).Origin;
                if (origin.File == copy.CopybookPath) _trace.ReplacedByCopy(origin);
            };
    }

    private enum FrameKind { If, Evaluate }

    /// <summary>Where a frame is in its general format — §2023:7.3.16.2: <c>IF [ELSE] END-IF</c>;
    /// §2023:7.3.13.2: <c>EVALUATE WHEN… [WHEN OTHER] END-EVALUATE</c>. Every phrase directive is judged against the
    /// phase of the frame it arrives at, so a second <c>&gt;&gt;ELSE</c> or a <c>&gt;&gt;WHEN</c> after
    /// <c>&gt;&gt;WHEN OTHER</c> is a phase that has no arrow out, not a special case.</summary>
    private enum FramePhase { IfThen, IfElse, EvaluateBeforeWhen, EvaluateWhen, EvaluateOther }

    /// <summary>One <c>&gt;&gt;IF…&gt;&gt;END-IF</c> or <c>&gt;&gt;EVALUATE…&gt;&gt;END-EVALUATE</c> nesting level.</summary>
    private sealed class Frame
    {
        public FrameKind Kind;
        public FramePhase Phase;
        public int TextId;          // the library text (source text or one copybook incorporation) the directive was OPENED in — §2023:7.3.16.3 SR7 / §2023:7.3.13.3 SR9
        public bool TextBeforeWhenReported;   // the one "text between EVALUATE and its first WHEN" complaint per directive
        public bool ParentActive;   // is the enclosing context emitting? (a nested directive inside an omitted branch stays omitted)
        public bool Emitting;       // is THIS branch's text currently being included?
        public bool BranchTaken;    // IF: the IF arm was taken (drives ELSE); EVALUATE: some WHEN already matched (drives later WHEN/OTHER)
        public bool TruthForm;      // EVALUATE: true for Format 2 (>>EVALUATE TRUE), where each WHEN carries a constant-conditional-expression
        public CtValue? Subject;    // EVALUATE Format 1: the selection-subject value
        // FLAG-14 c EVALUATE (§2023:7.3.15.4 GR4c): flag a >>EVALUATE directive that carries BOTH a >>WHEN and a
        // >>WHEN OTHER — syntactic presence (independent of which branch emits). Captured at the >>EVALUATE line.
        public bool SawWhen;
        public bool SawWhenOther;
        public SourceLocation Start;   // where the opening directive is (its source file, physical line and column)
        public bool EvaluateFlagOn;   // FLAG-14 EVALUATE was ON at the >>EVALUATE directive's line (the GR2 anchor)
    }

    // ── DEFINE (§2023:7.3.11) ──────────────────────────────────────────────────────────────────────────────────────

    private enum DefineKind { Value, Off, Parameter }

    /// <summary>What one applied-or-refused <c>&gt;&gt;DEFINE</c> did to <paramref name="Name"/>: wrote it
    /// (<paramref name="Written"/> is the operand as written) or REFUSED it (<paramref name="Refused"/>; reported at the
    /// directive, table unchanged).</summary>
    private readonly record struct DefineEffect(string Name, string Written, bool Refused = false)
    {
        public static DefineEffect RefusalOf(string name) => new(name, "", Refused: true);
    }

    /// <summary>Split a <c>&gt;&gt;DEFINE compilation-variable-name [AS] { operand | PARAMETER | OFF } [OVERRIDE]</c>
    /// directive at the DIRECTIVE-SYNTAX level (name / AS / OFF / PARAMETER / OVERRIDE are directive keywords, not
    /// expression syntax); the OPERAND text is handed to the ANTLR fragment parse. §2023:7.3.11.2 makes AS optional and
    /// OVERRIDE a trailing phrase; OFF and PARAMETER are the two operand-less alternatives.</summary>
    /// <remarks><paramref name="define"/>.Name is "" until the first word is a valid
    /// compilation-variable-name, and set on EVERY return after that, a refusal included: the refused directive still names the variable.</remarks>
    private static bool TrySplitDefine(string rest, EditionInfo edition, out (string Name, DefineKind Kind, string Operand, bool Override) define,
        out string complaint, out string about)
    {
        define = ("", DefineKind.Value, "", false);
        about = "";   // the word the complaint is about, or empty for one about the directive
        var (name, body) = DirectivePhrase.TakeWord(rest);
        // §2023:7.3.11.2: compilation-variable-name-1 is required, and is ONE word — not a literal, not an expression.
        if (name.Length == 0) { complaint = "no compilation-variable-name-1 is written"; return false; }
        if (!IsCompilationVariableNameShape(name))
        {
            // A word that breaks the position rule is named by it, not by "no word at all".
            about = name;
            complaint = (CobolCharacterRepertoire.SeparatorPositionViolation(name, 2023)
                    ?? (CobolCharacterRepertoire.IsWordShape(name)
                        ? $"'{name}' holds no letter, and a user-defined word that is no paragraph-name, section-name or level-number shall hold at least one ("
                            + edition.CiteRuleFrom2002("§2002:8.3.1.1.1 p5", "§2023:8.3.2.2 p5", y2014: "§2014:8.3.1.1.1 p5") + ")"
                        : $"'{name}' is not a COBOL word"))
                + ", so it cannot be compilation-variable-name-1";
            return false;
        }
        define = (name, DefineKind.Value, "", false);   // the name is valid: any refusal below still names it
        if (DirectivePhrase.Begins(body, "AS", out string afterAs)) body = afterAs;   // AS is not underlined: an optional word (§2023:5.2.3)

        // { value-group [OVERRIDE] | OFF }: OFF is an alternative of the OUTER brace, so neither OVERRIDE nor any other
        // word may follow it (the old trailing-OVERRIDE strip ran before the OFF test and took
        // `OFF OVERRIDE` for OFF).
        if (DirectivePhrase.Begins(body, "OFF", out string after))
        {
            if (after.Length == 0) { define = (name, DefineKind.Off, "", false); complaint = ""; return true; }
            about = after;
            complaint = CobolKeywords.Same(after, "OVERRIDE")
                ? "the OVERRIDE phrase belongs to the value alternative — OFF is an alternative of its own and is not followed by OVERRIDE"
                : $"'{after}' follows OFF, which is an operand by itself";
            return false;
        }

        bool over = DirectivePhrase.Ends(body, "OVERRIDE", out string beforeOverride);
        if (over) body = beforeOverride;
        if (body.Length == 0)
        {
            complaint = over ? "OVERRIDE follows no operand" : "no operand follows the compilation-variable-name";
            return false;
        }
        define = CobolKeywords.Same(body, "PARAMETER")
            ? (name, DefineKind.Parameter, "", over)
            : (name, DefineKind.Value, body, over);
        complaint = "";
        return true;
    }

    /// <summary>A compilation-variable-name is a COBOL user-defined word (§2023:8.3.2.1): word characters — basic letters,
    /// digits, hyphen, underscore and the extended letters — neither beginning nor ending with a
    /// hyphen or underscore, at least one of them a letter (§2023:8.3.2.2). Which extended characters the edition permits is <see cref="CobolWordRule"/>'s.</summary>
    private static bool IsCompilationVariableNameShape(string w) => CobolCharacterRepertoire.IsLetteredWordShape(w);

    /// <summary>Check one <c>&gt;&gt;DEFINE</c> against its general format and, when <paramref name="apply"/> (the
    /// directive is in a compiled branch), apply it to <paramref name="defines"/>. Returns the <see cref="DefineEffect"/>
    /// the compilation-variable timeline records — the name the directive wrote, the operand
    /// as written, and whether the directive was REFUSED (each violation already reported) — or null when the directive
    /// wrote no name that takes effect (an omitted branch, or a name that is no word at all).</summary>
    private static DefineEffect? ApplyDefine(string rest, Dictionary<string, CtValue> defines,
        CompileTimeExpressionEvaluator evaluator, DirectiveDiag diag, int dialectLevel, CompilationInputs inputs, bool apply)
    {
        // The directive's own general format first: every violation names the rule and the directive
        // is not applied, so one malformed line cannot cascade into misleading "undefined variable" errors.
        // ⛔ A refusal still NAMES the variable: it changes no table entry, but it was reported once,
        // here, so it is returned as a refusal and a later operand that names the variable fails silently
        // (CompileTimeExpressionEvaluator's isRefusedName; CobolWordsDirectiveProcessor.Literal) instead of saying
        // that nobody ever wrote the name. A directive in an omitted branch is not applied, so it refuses nothing.
        if (!TrySplitDefine(rest, diag.Edition, out var define, out string complaint, out string about))
        {
            diag.DefineMalformed(complaint, about);
            return define.Name.Length > 0 && apply ? DefineEffect.RefusalOf(define.Name) : null;
        }
        var (name, kind, operand, over) = define;
        // §2023:7.3.11.3 SR1 (with §2023:7.3.3 SR7, SR9): the name shall not be a compiler-directive word — the ONE §2023:8.12
        // representation, asked of the same screen the defined condition uses.
        if (CompilerDirectiveWords.IsReserved(name, dialectLevel))
        {
            diag.DirectiveWordAsName(name, "a DEFINE directive", dialectLevel, CompilerDirectiveWords.Site.Define);
            return apply ? DefineEffect.RefusalOf(name) : null;
        }
        // §2023:8.3.2.1 SR1 of the compilation-variable-name, a user-defined word (§2023:8.3.2.2.3): a word the edition reserves
        // (§2023:8.9) is refused here, where it is written, and every later operand that names it fails silently (the refusal).
        if (diag.IsReservedName(name) && diag.ReservedName(name, "a DEFINE directive"))
            return apply ? DefineEffect.RefusalOf(name) : null;
        // §2023:8.3.2.1 applies to the compilation-variable-name — a word the tree-walk funnel never sees. Checked at
        // the DEFINITION site (the root: an over-long word can never become defined, so a reference-site spelling
        // is already diagnosed as an unknown variable). Report and continue, matching the funnel's posture.
        diag.CompilationVariableName(name);
        if (!apply)
        {
            // A DEFINE in an omitted branch changes nothing, but it is still a directive in the initial source text, so its
            // general format, its name and the syntax of its operand are held to §2023:7.3.11.2 / §2023:7.2.1 like any other's.
            if (kind == DefineKind.Value) EvaluateOperandText(operand, evaluator, diag, $">>DEFINE {name}", defineValue: true);
            return null;
        }
        switch (kind)
        {
            case DefineKind.Off:
                defines.Remove(name);   // GR2 — undefine
                return new DefineEffect(name, "");
            case DefineKind.Parameter:
            {
                // GR4 — the value is obtained from the operating environment by an implementor-defined method
                // (DOC-A.1-49, docs/CONFORMANCE.md): the environment variable named by the compilation-variable-name in
                // its canonical upper-case spelling — a COBOL word is case-insensitive (§2023:8.3.1), so two spellings of
                // one name read ONE variable. What the text IS — a numeric literal's spelling, one quoted
                // literal, any other text, or no value — is DefineParameterValue's; a numeric or quoted value
                // is then evaluated as the literal it spells, by the path a literal written in the directive takes, so the
                // value, the digit capacity and the screening are that path's. Unavailable ⇒ NOT defined.
                string? env = ParameterText(name, inputs);
                CtValue? pv = null;
                switch (env is null ? ParameterValueForm.NoValue : DefineParameterValue.Classify(env))
                {
                    case ParameterValueForm.Alphanumeric:
                        pv = CtValue.Alphanumeric(env!);
                        break;
                    case ParameterValueForm.NumericLiteral or ParameterValueForm.QuotedLiteral:
                        if (EvaluateOperandText(env!, evaluator, diag, $">>DEFINE {name} AS PARAMETER") is not { } literal)
                            return DefineEffect.RefusalOf(name);
                        pv = literal;
                        break;
                }
                // SR2 applies to the PARAMETER alternative like every other: without OVERRIDE, a name
                // already defined may be redefined only to the SAME value, and "no value" is not the same value.
                if (pv is null && !over && defines.ContainsKey(name)) diag.Report1618(name);
                if (pv is null) { defines.Remove(name); return new DefineEffect(name, ""); }
                AssignDefine(name, pv, over, defines, diag);
                return new DefineEffect(name, "");
            }
            default:
                if (EvaluateOperandText(operand, evaluator, diag, $">>DEFINE {name}", defineValue: true) is not { } v)
                    return DefineEffect.RefusalOf(name);
                AssignDefine(name, v, over, defines, diag);
                return new DefineEffect(name, operand);
        }
    }

    /// <summary>Bind <paramref name="name"/> to <paramref name="newVal"/>, enforcing §2023:7.3.11.3 SR2: without the
    /// OVERRIDE phrase a compilation variable already defined (and not OFF'd) may be redefined only to the SAME
    /// value (category-aware value equality — <c>AS 1</c> / <c>AS 01</c> / <c>AS 1.0</c> are the same). A differing
    /// no-OVERRIDE redefinition is COBOL1618 (superset-continue: the new value still binds).</summary>
    private static void AssignDefine(string name, CtValue newVal, bool over, Dictionary<string, CtValue> defines,
        DirectiveDiag diag)
    {
        if (!over && defines.TryGetValue(name, out var existing) && !existing.Equals(newVal))
            diag.Report1618(name);
        defines[name] = newVal;
    }

    // ── operand / cce evaluation via the ANTLR fragment parse + the shared evaluator ──────────────────────────

    /// <summary>Fragment-parse and evaluate one compile-time operand to a <see cref="CtValue"/>, or null (a
    /// syntax error is reported as COBOL1619; a formation error is reported by the evaluator).</summary>
    /// <param name="defineValue">The operand is the value of a <c>&gt;&gt;DEFINE</c>, whose format admits a boolean
    /// EXPRESSION only from COBOL-2023; an EVALUATE subject or WHEN object admits one from 2002.</param>
    /// <remarks>An operand in an omitted branch comes here with the evaluator that reads no names
    /// (<see cref="CompileTimeExpressionEvaluator.ReadsNoNames"/>), so it is asked the rules a compiled one is; its value is one only
    /// when no name decides it.</remarks>
    private static CtValue? EvaluateOperandText(string text, CompileTimeExpressionEvaluator evaluator,
        DirectiveDiag diag, string where, bool defineValue = false)
    {
        bool compiled = !evaluator.ReadsNoNames;
        if (ParseOperandFragment(text, diag, where, compiled) is not { } frag || !(compiled || diag.JudgesOmittedText)) return null;
        var operand = frag.compileTimeOperand();
        if (compiled) diag.FlagArithmetic(operand);   // b COMPILE-TIME-ARITHMETIC-EXPRESSIONS (§2023:7.3.15.4 GR4b) — evaluated context
        // A refusal of the DEFINE format still evaluates the operand, so every violation of it is reported, not the first
        // (as the operator gates above report and continue); the directive then defines nothing.
        var value = evaluator.EvaluateOperand(operand, where);
        return !defineValue || diag.GateDefineBooleanExpression(operand, value) ? value : null;
    }

    // ── ⭐ THE THREE DIRECTIVE-FRAGMENT PARSE FUNNELS ───────────────────────────────────────────
    // A directive operand is lexed apart from the unit, so no tree walk of the unit reaches it. Every fragment this stage
    // parses comes through one of these three, and each asks the same two things of it: is it SYNTACTICALLY a fragment
    // (COBOL1619 when not), and is every literal in it sound (the literal's own §2023:8.3.3 rules). A fragment that fails
    // either has no value and is returned as null — the "already reported" result every caller keeps. Each asks the edition
    // gates of the literals' formats and of the operators too, in every branch (DirectiveDiag.ScreenFragment); a gate leaves
    // the value intact. A fourth parse site calls a funnel, never DirectiveExpressionFragment.

    /// <summary>Report a directive fragment that does not parse. When it parses with some word the edition reserves read as a
    /// name (<paramref name="parses"/> of the text with that word replaced by a word no edition reserves), the fault is that word
    /// standing as a compilation-variable-name: §2023:8.3.2.1 SR1 bars a reserved word from a user-defined word, and a
    /// compilation-variable-name is one (§2023:8.3.2.2.3). Each such word is reported as COBOL0901, except one whose own DEFINE
    /// was refused and reported, which is silent; any other fragment is COBOL1619. One word at a time is tried, then every
    /// candidate together. A keyword the fragment grammar itself spells (UPON, IS, DEFINED, AND) is never taken for a name
    /// (<see cref="DirectiveExpressionFragment.SpellsKeyword"/>): there it is the directive's own word misplaced.</summary>
    private static void ReportUnparsed(string text, DirectiveDiag diag, string where, Func<string, bool> parses)
    {
        var candidates = DirectiveWords(text).Where(w => diag.IsReservedName(w) && !DirectiveExpressionFragment.SpellsKeyword(w))
            .Distinct(CobolNames.Comparer).ToList();
        List<string>? names = candidates.FirstOrDefault(w => parses(WithNameFor(text, [w]))) is { } one ? [one]
            : candidates.Count > 1 && parses(WithNameFor(text, candidates)) ? candidates : null;
        if (names is null) { diag.Malformed(where, text); return; }
        foreach (var w in names.Where(w => !diag.IsRefusedName(w))) diag.ReservedName(w, where);
    }

    /// <summary>The COBOL words of a directive fragment's text, outside its literals (a word glued to a quotation symbol is the
    /// literal's prefix, X"41").</summary>
    private static IEnumerable<string> DirectiveWords(string text)
    {
        for (int i = 0; i < text.Length; i++)
        {
            if (CobolSourceText.IsQuotationSymbol(text[i])) { CobolSourceText.LiteralContent(text, i, out int closing); i = closing; continue; }
            if (!CobolCharacterRepertoire.IsWordCharacter(text[i])) continue;
            int start = i;
            while (i < text.Length && CobolCharacterRepertoire.IsWordCharacter(text[i])) i++;
            bool prefix = i < text.Length && CobolSourceText.IsQuotationSymbol(text[i]);
            if (!prefix) yield return text[start..i];
            i--;
        }
    }

    /// <summary><paramref name="text"/> with every occurrence of <paramref name="words"/> outside a literal replaced by a word no
    /// edition reserves, so the fragment parses as it would had a user-defined word been written there.</summary>
    private static string WithNameFor(string text, IReadOnlyCollection<string> words)
    {
        var sb = new System.Text.StringBuilder(text.Length);
        for (int i = 0; i < text.Length; i++)
        {
            if (CobolSourceText.IsQuotationSymbol(text[i]))
            {
                CobolSourceText.LiteralContent(text, i, out int closing);
                int end = Math.Min(closing, text.Length - 1);
                sb.Append(text, i, end - i + 1);
                i = end;
                continue;
            }
            if (!CobolCharacterRepertoire.IsWordCharacter(text[i])) { sb.Append(text[i]); continue; }
            int start = i;
            while (i < text.Length && CobolCharacterRepertoire.IsWordCharacter(text[i])) i++;
            string word = text[start..i];
            sb.Append(words.Contains(word, CobolNames.Comparer) ? "WISEOWL-NAME" : word);
            i--;
        }
        return sb.ToString();
    }

    /// <summary>The compile-time operand fragment of <paramref name="text"/>, or null (reported) when it is malformed or
    /// holds a literal that breaks its own rules. <paramref name="compiled"/>: the directive is in a compiled branch.</summary>
    private static CobolParserCore.CompileTimeOperandFragmentContext? ParseOperandFragment(string text, DirectiveDiag diag,
        string where, bool compiled)
    {
        if (DirectiveExpressionFragment.ParseOperand(text, diag.Edition) is not { } frag)
        {
            ReportUnparsed(text, diag, where, t => DirectiveExpressionFragment.ParseOperand(t, diag.Edition) is not null);
            return null;
        }
        if (!compiled) diag.ScreenNames(frag, definedConditionsOnly: false);
        return diag.ScreenFragment(frag, text, compiled) ? frag : null;
    }

    /// <summary>The constant-conditional-expression fragment of <paramref name="text"/>; see <see cref="ParseOperandFragment"/>.</summary>
    private static CobolParserCore.ConstantConditionalExpressionFragmentContext? ParseCceFragment(string text,
        DirectiveDiag diag, string where, bool compiled)
    {
        if (DirectiveExpressionFragment.ParseCce(text, diag.Edition) is not { } frag)
        {
            ReportUnparsed(text, diag, where, t => DirectiveExpressionFragment.ParseCce(t, diag.Edition) is not null);
            return null;
        }
        diag.ScreenNames(frag, definedConditionsOnly: compiled);
        return diag.ScreenFragment(frag, text, compiled) ? frag : null;
    }

    /// <summary>The <c>&gt;&gt;DISPLAY</c> operand-list fragment of <paramref name="text"/>; see <see cref="ParseOperandFragment"/>.</summary>
    private static CobolParserCore.DisplayDirectiveFragmentContext? ParseDisplayFragment(string text, DirectiveDiag diag,
        string where, bool compiled)
    {
        if (DirectiveExpressionFragment.ParseDisplay(text, diag.Edition) is not { } frag)
        {
            ReportUnparsed(text, diag, where, t => DirectiveExpressionFragment.ParseDisplay(t, diag.Edition) is not null);
            return null;
        }
        if (!compiled)
            foreach (var operand in frag.displayDirectiveOperand())
                if (operand.compileTimeOperand() is { } compileTime) diag.ScreenNames(compileTime, definedConditionsOnly: false);
        return diag.ScreenFragment(frag, text, compiled) ? frag : null;
    }

    /// <summary>Fragment-parse and evaluate a constant-conditional-expression; a malformed cce / formation error
    /// yields false for line selection (and is reported).</summary>
    private static bool EvaluateCceText(string text, CompileTimeExpressionEvaluator evaluator,
        DirectiveDiag diag, string where)
    {
        bool compiled = !evaluator.ReadsNoNames;
        if (ParseCceFragment(text, diag, where, compiled) is not { } frag || !(compiled || diag.JudgesOmittedText)) return false;
        var cce = frag.constantConditionalExpression();
        if (compiled) diag.FlagArithmetic(cce);   // b COMPILE-TIME-ARITHMETIC-EXPRESSIONS (§2023:7.3.15.4 GR4b) — evaluated context
        return evaluator.EvaluateCce(cce, where) ?? false;
    }

    /// <summary>Format-1 WHEN match (§2023:7.3.13.4 GR4): subject == object, or (with THROUGH/THRU) the subject in the
    /// inclusive NUMERIC range [object, object3] (SR12 — a range requires numeric operands). Non-numeric equality
    /// is category-aware and length-sensitive (GR7).</summary>
    /// <param name="subject">The selection subject. One a compilation-variable-name in left-out text decides takes the category of
    /// the first object that has one, since every object is of the subject's category (§2023:7.3.13.3 SR11).</param>
    /// <param name="writtenForm">The evaluator that asks an operand the rules of its written form alone.</param>
    private static bool MatchWhen(ref CtValue? subject, string whenText, CompileTimeExpressionEvaluator evaluator,
        CompileTimeExpressionEvaluator writtenForm, DirectiveDiag diag)
    {
        var (loText, hiText) = DirectivePhrase.SplitAt(whenText, "THROUGH", "THRU");   // the range phrase (§2023:7.3.13.2)
        if (subject is null)
        {
            // The subject broke a rule (already reported), so there is none to compare with; the objects are asked their own
            // rules all the same.
            EvaluateOperandText(loText, writtenForm, diag, ">>WHEN");
            if (hiText is not null) EvaluateOperandText(hiText, writtenForm, diag, ">>WHEN");
            return false;
        }
        if (EvaluateOperandText(loText, evaluator, diag, ">>WHEN") is not { } lo) return false;
        // §2023:7.3.13.3 SR11 — all selection subjects and objects shall be of the same category.
        if (subject.IsOfAnotherCategoryThan(lo))
        {
            diag.Report(CtDiagCode.DirectiveRule,
                $">>WHEN: a selection object shall be of the same category as the selection subject (ISO {EvaluateRule(diag.Edition, "SR11")})");
            return false;
        }
        if (subject.Category == CtCategory.Unread) subject = CtValue.Unread(lo.Category);
        if (hiText is null) return subject.RelationalEquals(lo);   // GR4a — subject == object (boolean right-extends, §2023:8.8.4.2.8)
        if (EvaluateOperandText(hiText, evaluator, diag, ">>WHEN") is not { } hi) return false;
        // GR4b / SR12 — an inclusive NUMERIC range.
        if (subject.IsNonNumeric || lo.IsNonNumeric || hi.IsNonNumeric)
        {
            diag.Report(CtDiagCode.DirectiveRule, $">>WHEN: a THROUGH range requires numeric operands (ISO {EvaluateRule(diag.Edition, "SR12")})");
            return false;
        }
        if (subject.Category == CtCategory.Unread) subject = CtValue.Unread(CtCategory.Numeric);   // SR12 says so
        if (!subject.HasValue || !lo.HasValue || !hi.HasValue) return false;
        return CobolDec.Compare(subject.Number, lo.Number) >= 0 && CobolDec.Compare(subject.Number, hi.Number) <= 0;
    }

    // ── small directive-syntax helpers ────────────────────────────────────────────────────────────────────────

    /// <summary>The upper-cased directive keyword and its operand, through the ONE compiler-directive line parse
    /// (<see cref="CompilerDirectiveLine"/>) — which is also what removes a §2023:7.3.3 SR3/SR4 trailing
    /// inline comment, so <c>&gt;&gt;IF X *&gt; why</c> reaches the evaluator as <c>X</c>. A line that is not a
    /// directive (a bare <c>&gt;&gt;</c>) yields an empty keyword, which is no directive's.</summary>
    private static (string keyword, string rest) SplitDirective(string trimmed) =>
        CompilerDirectiveLine.TryParse(trimmed, out var d) ? (d.Word, d.Operand) : ("", "");

    /// <summary>The frontend diagnostic gateway: the shared evaluator's code-preserving reports (any
    /// <see cref="CtDiagCode"/>) and a fragment syntax error both route to COBOL1619 (the directive-expression
    /// violation); the §2023:7.3.11.3 SR2 redefinition is COBOL1618. <see cref="At"/> is set before each directive
    /// (the SOURCE origin of the directive line — the copybook's own file and line when the directive
    /// is inside copied text — never an index into the text being rendered).</summary>
    private sealed class DirectiveDiag(DiagnosticBag? bag, string? sourcePath, FlagState.Scan flagScan, EditionInfo edition,
        Func<string, bool>? isRefusedName = null)
        : ICtDiagnostics
    {
        /// <summary>The words a <c>&gt;&gt;COBOL-WORDS</c> directive of a compiled branch has named so far, upper-case. Such a
        /// directive may de-reserve a word (UNDEFINE, SUBSTITUTE; §2023:7.3.10.4 GR3, GR4), and it is resolved only after
        /// this stage, so a compilation-variable-name it names is not refused here for its §2023:8.9 reservation.</summary>
        private readonly HashSet<string> _cobolWordsNamed = new(StringComparer.Ordinal);

        /// <summary>A name that resolves to nothing because its own DEFINE was refused, and was reported there.</summary>
        public bool IsRefusedName(string name) => isRefusedName?.Invoke(name) ?? false;

        /// <summary>Record the words the literals of a compiled <c>&gt;&gt;COBOL-WORDS</c> directive's operand name.</summary>
        public void NoteCobolWordsDirective(string operand)
        {
            for (int i = 0; i < operand.Length; i++)
                if (CobolSourceText.IsQuotationSymbol(operand[i]))
                {
                    _cobolWordsNamed.Add(CobolNames.UpperFold(CobolSourceText.LiteralContent(operand, i, out int closing).Trim()));
                    i = closing;
                }
        }

        /// <summary>True when <paramref name="name"/>, written as a compilation-variable-name, is a word the edition reserves
        /// (§2023:8.9) and no <c>&gt;&gt;COBOL-WORDS</c> directive named: a compilation-variable-name is a user-defined word
        /// (§2023:8.3.2.2.3), and "Reserved words shall not be used as user-defined words or system-names" (§2023:8.3.2.1 SR1).</summary>
        public bool IsReservedName(string name)
        {
            string upper = CobolNames.UpperFold(name);
            return !_cobolWordsNamed.Contains(upper) && ReservedWordSet.Default.RejectsAt(upper, edition.Year);
        }

        /// <summary>COBOL0901 — <paramref name="name"/> (<see cref="IsReservedName"/>) written as a compilation-variable-name
        /// in <paramref name="where"/>, in the one §2023:8.9 sentence and at the word's own severity (an error, or a warning
        /// under <c>--permissive</c> for a word the edition added). True when it is an error, so the name takes no effect.</summary>
        public bool ReservedName(string name, string where)
        {
            string upper = CobolNames.UpperFold(name);
            var severity = EditionSeverityPolicy.For(ReservedWordSet.Default.UserWordVerdictAt(upper, edition.Year), edition);
            bag?.Report(EditionCodes.ReservedWord, severity,
                ReservedWordSet.UserWordViolationMessage(name, CobolWordsMap.Empty, edition.Year) + $": {where} writes it as a "
                + "compilation-variable-name, which is a user-defined word ("
                + edition.CiteRuleFrom2002("§2002:8.3.1.1.1.5", "§2023:8.3.2.2.3", y2014: "§2014:8.3.1.1.1.4") + ")", OperandAt(name), default);
            return severity == DiagnosticSeverity.Error;
        }

        /// <summary>The source file the directives are read from (the identity origin of unmapped text).</summary>
        public string? SourcePath => sourcePath;
        /// <summary>The edition the directives are compiled at, whose reserved words decide a compilation-variable-name.</summary>
        public EditionInfo Edition => edition;
        private readonly FlagState.Scan _flagScan = flagScan;
        /// <summary>Where the directive being processed is: its file, physical line and column.</summary>
        public SourceLocation At = new SourceOrigin(sourcePath ?? "", 1).ToLocation(0);

        /// <summary>Where the directive being read and the words of its operand stand.</summary>
        public DirectivePosition Position { get; private set; } = new(new SourceOrigin(sourcePath ?? "", 1).ToLocation(0));

        /// <summary>The directive being processed is <paramref name="line"/>, whose indicator is at <paramref name="at"/>.</summary>
        public void StandOn(string line, LineOrigin origin, SourceLocation at)
        {
            At = at;
            _ = CompilerDirectiveLine.TryParse(line, out var directive);
            int indicator = CompilerDirectiveLine.IndicatorIndex(line);
            Position = new DirectivePosition(at, directive, offset => origin.Locate(indicator + offset));
        }

        /// <summary>Where the directive being processed writes <paramref name="name"/>, one of its operands: the first word of that
        /// spelling after the directive's own word, or the indicator when the line does not write it.</summary>
        private SourceLocation OperandAt(string name) => Position.Word(name) ?? At;

        /// <summary>FLAG-14 b (§2023:7.3.15.4 GR4 b; E.2 item 6) — flag a compile-time arithmetic EXPRESSION (one with a
        /// real <c>addOp</c>/<c>mulOp</c>, not a bare literal) when COMPILE-TIME-ARITHMETIC-EXPRESSIONS is ON at the
        /// current directive line. Called on the already-parsed operand/cce fragment, in the evaluated context.</summary>
        public void FlagArithmetic(Antlr4.Runtime.Tree.IParseTree tree)
        {
            if (_flagScan.IsOn(FlagOption.Flag14CompileTimeArithmeticExpressions)
                && FlagOptions.IsFlaggableCompileTimeArithmetic(tree))
                FlagWarning(FlagOption.Flag14CompileTimeArithmeticExpressions, "a compile-time arithmetic expression", At);
        }

        /// <summary>The boolean-operator introduction gate over a directive fragment: a
        /// compile-time boolean expression is "formed in accordance with 8.8.2" (ISO §2023:7.3.7.2 SR1) OF THE TARGETED
        /// EDITION, so a B-SHIFT-* below COBOL-2023 is the same COBOL0900 its runtime twin draws — asked through
        /// the ONE body the compilation-unit walk uses (<see cref="BooleanOperatorGate"/>), once per fragment.</summary>
        public void GateBooleanOperators(Antlr4.Runtime.Tree.IParseTree fragment)
        {
            if (bag is not null) BooleanOperatorGate.Check(edition, new BagSink(bag, At), fragment);
        }

        /// <summary>The DEFINE format's own introduction gate: <c>boolean-expression-1</c> is an operand
        /// alternative of the DEFINE general format only in §2023:7.3.11.2 (SR4, GR7); §2002:7.2.9.1 and §2014:7.3.9.1 print
        /// arithmetic-expression-1, literal-1, PARAMETER and OFF, though a compile-time boolean expression is still admitted in
        /// an EVALUATE directive and a constant conditional expression (§2002:7.2.6) — so this is asked at the DEFINE operand
        /// alone, not through <see cref="GateBooleanOperators"/>' per-operator gate. A boolean LITERAL, or the name of a boolean
        /// variable standing for one, is literal-1 and is not an expression: an operator or parentheses make one (§2023:8.8.2). The
        /// grammar enters <c>booleanExpression</c> for both but a name in parentheses, whose category only its
        /// <paramref name="value"/> tells.
        /// Returns false, reported through the ONE <see cref="ConstructRegistry"/> funnel, when the edition lacks the
        /// alternative: the directive then matches no format and defines nothing.</summary>
        public bool GateDefineBooleanExpression(CobolParserCore.CompileTimeOperandContext operand, CtValue? value)
        {
            bool nameInParentheses = value is { Category: CtCategory.Boolean } && operand.arithmeticExpression() is { } ae
                && SoleOperand.DataRef(ae) is null;
            if ((operand.booleanExpression() is null && !nameInParentheses)
                || ConstructRegistry.IsAvailable(edition, Constructs.DefineBooleanExpression2023)) return true;
            if (bag is not null)
                ConstructRegistry.Check(edition, new BagSink(bag, At), Constructs.DefineBooleanExpression2023,
                    "the operand of a DEFINE directive");
            return false;
        }

        /// <summary>The logical-operator introduction gate over a constant-conditional-expression
        /// fragment: a >>IF operand is "a complex condition as specified in 8.8.4.9" (ISO §2023:7.3.8.2
        /// SR1 d)) of the targeted edition, so an XOR / EXCLUSIVE-OR connective below COBOL-2023 is the same
        /// COBOL0900 its runtime twin draws — asked through the ONE body the compilation-unit walk uses
        /// (<see cref="LogicalOperatorGate"/>), once per fragment.</summary>
        public void GateLogicalOperators(Antlr4.Runtime.Tree.IParseTree fragment)
        {
            if (bag is not null) LogicalOperatorGate.Check(edition, new BagSink(bag, At), fragment);
        }

        /// <summary>The relational-operator introduction gate over a constant-conditional-expression fragment:
        /// a >>IF operand is "formed according to the rules in 8.8.4.2" (ISO §2023:7.3.8.2 SR1a) of the
        /// targeted edition, so the symbol <c>&lt;&gt;</c> below COBOL-2014 is the same COBOL0900 its runtime twin draws
        /// — asked through the ONE body the compilation-unit walk uses (<see cref="RelationalOperatorGate"/>), once per
        /// fragment.</summary>
        public void GateRelationalOperators(Antlr4.Runtime.Tree.IParseTree fragment)
        {
            if (bag is not null) RelationalOperatorGate.Check(edition, new BagSink(bag, At), fragment);
        }

        /// <summary>The syntax-level screens of a parsed directive fragment, once per fragment, at the directive's line:
        /// the arithmetic operators' own separator context (§2023:8.7.1, through <see cref="SeparatorRule"/> — the ONE body
        /// the compilation-unit parse uses; it reports and leaves the value intact, as a format gate
        /// does), the operand's literals against their own §2023:8.3.3 syntax rules and the
        /// edition gates of their format, through the ONE body the compilation-unit walk uses
        /// (<see cref="LiteralScreen"/>), and the introduction gates of the boolean, logical and relational operators. An operator or
        /// a literal format the edition lacks is no part of its directive's syntax, and "compiler directives" shall be "syntactically
        /// correct in the initial source text and library text" (§2023:7.2.1; §2014:7.2; §2002:7.1), so the gates are asked in an
        /// omitted branch as in a compiled one (<see cref="JudgesOmittedText"/>). The digit capacity of a numeric literal is a
        /// limit of this compiler and no syntax rule, so it is asked in a compiled branch alone.
        /// True when every literal is sound; a fragment holding one that is not has no
        /// value and is never evaluated. With no bag the diagnostics have nowhere to go, but the verdict is still the
        /// rule's (the evaluator must not take an unsound literal's empty decoding for the operand's value).
        /// <paramref name="text"/> is the exact text the fragment was lexed from.</summary>
        public bool ScreenFragment(Antlr4.Runtime.Tree.IParseTree fragment, string text, bool compiled)
        {
            // A literal the directive line ends inside (§2023:6.4.2) has no value either.
            bool closed = LiteralScreen.ReportUnterminated(fragment, edition, v => Emit(v.Descriptor.Code, v.Message));
            foreach (var v in SeparatorRule.ArithmeticOperatorViolations(text, fragment, edition)) Emit(v.Descriptor.Code, v.Message);
            bool gated = compiled || JudgesOmittedText;
            if (!LiteralScreen.Run(fragment, edition, new BagSink(bag ?? new DiagnosticBag(), At), gated, limitDigits: compiled) || !closed)
                return false;
            if (gated)
            {
                GateBooleanOperators(fragment);
                GateLogicalOperators(fragment);
                GateRelationalOperators(fragment);
            }
            return true;
        }

        /// <summary>Whether the edition's directives are judged in an omitted branch. COBOL-85 has no compiler directives, so there the
        /// refused line that opened the branch is the whole report.</summary>
        public bool JudgesOmittedText => edition.HasCompilerDirectives;

        public void Report(CtDiagCode code, string message, string about = "") => Emit(about,
            code == CtDiagCode.DirectiveWordAsName
                ? Editions.Diagnostics.DiagnosticCatalog.DirectiveWordAsName.Code
                : Editions.Diagnostics.DiagnosticCatalog.DirectiveExpressionViolation.Code, message);

        /// <summary>COBOL2650 — a compilation-variable-name that is a §2023:8.12 compiler-directive word.</summary>
        public void DirectiveWordAsName(string name, string where, int edition, CompilerDirectiveWords.Site site) =>
            bag?.ReportError(Editions.Diagnostics.DiagnosticCatalog.DirectiveWordAsName.Code,
                $"'{name}' is a compiler-directive word ({EditionInfo.Designated(CompilerDirectiveWords.TableCitation(edition))}) and shall not be used as a "
                + $"compilation-variable-name in {where} ({EditionInfo.Designated(CompilerDirectiveWords.Citation(edition, site))})", OperandAt(name), default);

        /// <summary>COBOL2651 — a DEFINE directive that does not match its general format.</summary>
        public void DefineMalformed(string complaint, string about) =>
            Emit(about, Editions.Diagnostics.DiagnosticCatalog.DefineDirectiveMalformed.Code,
                $">>DEFINE is malformed: {complaint} — the general format is >>DEFINE compilation-variable-name-1 [AS] {{ {{ arithmetic-expression | "
                + edition.CiteFrom2002("literal | PARAMETER } [OVERRIDE] | OFF } (ISO §2002:7.2.9.1)",
                    "boolean-expression | literal | PARAMETER } [OVERRIDE] | OFF } (ISO §2023:7.3.11.2)",
                    y2014: "literal | PARAMETER } [OVERRIDE] | OFF } (ISO §2014:7.3.9.1)"));

        /// <summary>COBOL2698 — a DISPLAY directive's UPON phrase names no available compile-time device, or breaks the
        /// choice-indicator discipline of its format.</summary>
        public void DisplayUpon(string complaint) =>
            Emit(Editions.Diagnostics.DiagnosticCatalog.DisplayDirectiveUpon.Code,
                $">>DISPLAY UPON: {complaint} (ISO §2023:7.3.12.2, §2023:7.3.12.4 GR5)");

        /// <summary>COBOL2697 — the directive at <see cref="At"/> stands within an unfinished COPY or REPLACE
        /// statement.</summary>
        public void WithinStatement(string statementKeyword, bool inPseudoText) =>
            Emit(Editions.Diagnostics.DiagnosticCatalog.DirectiveWithinTextManipulationStatement.Code,
                $"a compiler directive is specified within a {statementKeyword} statement — the statement has no separator "
                + $"period before this line ({edition.CiteRuleFrom2002("§2002:7.2.2 SR8 b", "§2023:7.3.3 SR8 b", y2014: "§2014:7.3.2 SR8 b")})"
                + (inPseudoText
                    ? $"; the line stands inside pseudo-text, which {(statementKeyword == "COPY"
                        ? edition.CiteFrom2002("§2002:7.1.2.2 SR13", "§2023:7.2.3.3 SR10", y2014: "§2014:7.2.2.2 SR12")
                        : edition.CiteFrom2002("§2002:7.1.3.2 SR11", "§2023:7.2.4.3 SR10", y2014: "§2014:7.2.3.2 SR10"))} "
                    + "also forbids: \"Compiler directive lines shall not be specified within pseudo-text-1, pseudo-text-2, "
                    + "partial-word-1, or partial-word-2\""
                    : ""));

        public void Report1618(string name) => Emit(name, Editions.Diagnostics.DiagnosticCatalog.DefineNoOverrideRedefinition.Code,
            $">>DEFINE: compilation variable '{name}' is redefined to a different value without the OVERRIDE "
            + "phrase (ISO §2023:7.3.11.3 SR2)");

        /// <summary>COBOL2649 — a conditional-compilation directive breaks the structure of its general format
        ///.</summary>
        public void Structure(string message) =>
            Emit(Editions.Diagnostics.DiagnosticCatalog.DirectiveStructureViolation.Code, message);

        /// <summary>COBOL9509 — the word after the compiler directive indicator is no directive's; empty when there is none.</summary>
        public void UnknownDirective(string word) =>
            Emit(Editions.Diagnostics.DiagnosticCatalog.UnknownCompilerDirective.Code,
                (word.Length == 0 ? "the compiler directive indicator >> is followed by no directive word"
                    : word == "IMP" ? ">>IMP: the word IMP is reserved for a directive the implementor defines, and WiseOwl COBOL defines none"
                    : $">>{word} is not a compiler directive")
                + " (ISO " + edition.CiteFrom2002("§2002:7.2.2", "§2023:7.3.3", y2014: "§2014:7.3.2")
                + (word == "IMP" ? " SR9" : " SR6") + ")");

        public void Malformed(string where, string text) => Emit(Editions.Diagnostics.DiagnosticCatalog.DirectiveExpressionViolation.Code,
            $"{where}: malformed compile-time expression '{text}' (ISO " + edition.CiteFrom2002("§2002:7.2.5", "§2023:7.3.6", y2014: "§2014:7.3.5") + $" / " + edition.CiteFrom2002("§2002:7.2.6", "§2023:7.3.7", y2014: "§2014:7.3.6") + $" / " + edition.CiteFrom2002("§2002:7.2.7", "§2023:7.3.8", y2014: "§2014:7.3.7") + $")");

        /// <summary>Report the warning a frontend-inline FLAG option (b / c) draws at <paramref name="at"/>: the ONE
        /// <see cref="FlagOptions.Warning"/>, the compiler's <c>FlagConformancePass</c> reports for the bound options too.</summary>
        public void FlagWarning(FlagOption option, string where, SourceLocation at)
        {
            if (bag is not null) new BagSink(bag, at).Report(FlagOptions.Warning(option, where, edition));
        }

        /// <summary>COBOL1567 / COBOL2773 / COBOL2693 — the word length, the word characters and the letter of a
        /// compilation-variable-name, a user-defined word (§2023:8.3.2.2.3), under the codes and in the text the tree-walk funnel and
        /// the declaration funnel use (<see cref="CobolWordRule"/> owns the rules).</summary>
        public void CompilationVariableName(string name)
        {
            foreach (var (code, violation, flag) in CobolWordRule.UserDefinedWordViolations(name, "compilation-variable-name", edition))
                bag?.Report(code, DiagnosticSeverity.Error, violation, OperandAt(name), default, flag);
        }

        /// <summary>The compilation-variable-names of a parsed directive fragment, each a word the lexer made: <c>1-2</c> is one, and a
        /// numeric literal or an arithmetic expression (<c>1 - 2</c>, whose operator has its spaces) is none. In a compiled branch
        /// only the name of a defined condition is asked (<paramref name="definedConditionsOnly"/>): it is legal for a variable nobody
        /// defined, so nothing else judges it, where any other operand names a defined variable, whose DEFINE was judged, or is refused
        /// as undefined.</summary>
        public void ScreenNames(Antlr4.Runtime.Tree.IParseTree fragment, bool definedConditionsOnly)
        {
            if (fragment is CobolParserCore.CobolWordContext word
                && (!definedConditionsOnly || word.Parent is CobolParserCore.DefinedConditionContext))
                CompilationVariableName(CobolWordRule.WrittenSpelling(word, word.GetText()));
            for (int i = 0; i < fragment.ChildCount; i++) ScreenNames(fragment.GetChild(i), definedConditionsOnly);
        }

        private void Emit(string code, string message) =>
            bag?.ReportError(code, message, At, default);

        /// <summary>A report about the word <paramref name="about"/> of the operand, at that word; at the directive for an empty one.</summary>
        private void Emit(string about, string code, string message) =>
            bag?.ReportError(code, message, about.Length == 0 ? At : OperandAt(about), default);
    }
}
