// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Frontend.Preprocessor;

/// <summary>
/// ONE run of the text-manipulation stage (ISO §2023:7.2.1): the walk of a text's lines, INTERLEAVED with COPY expansion, that
/// meets every compiler directive line. All directive state — the compilation variables, the
/// <c>&gt;&gt;IF</c>/<c>&gt;&gt;EVALUATE</c> frame stack, the <see cref="FlagState.Scan"/>, the shared evaluator —
/// lives here so it is threaded through the recursive COPY expansion (a copybook <c>&gt;&gt;DEFINE</c> is visible
/// to following source, per Step-2 encounter order). <see cref="Render(MappedText, DivisionCursor)"/> uses a LOCAL output/block buffer per
/// call so recursion into a copybook does not clobber the caller's output while sharing this directive state.
///
/// <para>The walk runs on free-form normalized text, before COPY expansion, so an <c>&gt;&gt;IF</c> may gate COPY statements in its
/// branches ("text-1/text-2" may be any source lines, including un-expanded COPY and, in omitted branches, non-COBOL, so it MUST
/// precede the main parse). What each directive does is its own type's: <see cref="LineSelection"/> (IF and EVALUATE),
/// <see cref="DefineDirective"/>, <see cref="DisplayDirective"/>; their operands are read by <see cref="DirectiveEvaluator"/>, whose
/// ANTLR grammar is the single source of truth for directive-expression syntax.</para>
///
/// <para>Because this is the one place that sees every directive line, it owns THE EDITION GATE of the whole §2023:7.3 family.
/// §2023:7.3.2 gives ONE general format for every compiler directive —
/// <c>&gt;&gt;compiler-instruction</c> — and §2023:7.3.3 SR6 opens compiler-instruction with a compiler-directive word
/// (§2023:8.12), so "may this word head a <c>&gt;&gt;</c> line at the targeted edition" is one question asked once,
/// here, against <see cref="CompilerDirectiveCatalog"/> (the <c>directiveWords</c> column of
/// <c>constructs/</c>, inverted). It answers for the consumed directives, the ones a downstream stage owns,
/// and the conditional-compilation directives alike. The roster has an edition column, so a directive word is refused
/// at an edition that lacks it (at <c>--std 85</c>, an edition with no compiler directives at all, every one is).
/// <c>&gt;&gt;SOURCE FORMAT</c> is
/// gated here too: at an edition without compiler directives <see cref="LogicalLineConverter"/> recognizes no
/// directive line, so the line reaches this driver; from 2002 that stage consumes it and checks the operand.</para>
/// </summary>
internal sealed class TextManipulationRun
{
    private readonly IReadOnlySet<string> _leave;
    private readonly CompilationVariableTable _variables = new();
    private readonly FlagState.Scan _flagScan = new();
    // §2023:7.3.20 / §2023:7.3.22: THIS stage's share of the directive state a PUSH saves and a POP
    // restores — the compilation-variable table (every instance at once, §2023:7.3.22.4 GR3) and the running FLAG
    // options — carried by the ONE DirectiveStateStack mechanism, fed in encounter order so a copybook's
    // PUSH/POP act where they are met. The unsuccessful-POP warning is not issued here: the post-COPY
    // DirectiveSiteProcessor sees every PUSH/POP of the final text and issues it once, and the format stage a POP SOURCE's.
    private readonly DirectiveStateStack _directiveState = new();
    private readonly DirectiveDiagnostics _diag;
    private readonly LineSelection _selection;
    private readonly DefineDirective _define;
    private readonly DisplayDirective _display;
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
    public IReadOnlyList<CompilationVariableEvent> CompilationVariables => _variables.Events;

    // The targeted edition, which THE compiler-directive introduction/removal gate below reads.
    // The severity axis rides along because a REMOVED directive is an error strict /
    // a warning permissive (EditionSeverityPolicy), while an unintroduced one is an error on both.
    private readonly int _dialectLevel;
    private readonly EditionInfo _edition;
    private readonly DiagnosticBag? _bag;
    private readonly OmittedDirectives _omittedDirectives;

    /// <summary>The well-formed COBOL-WORDS directives met in omitted branches.</summary>
    public IReadOnlyList<OmittedCobolWords> OmittedCobolWords => _omittedDirectives.CobolWords;

    public TextManipulationRun(IReadOnlySet<string>? leaveDirectives, DiagnosticBag? diagnostics, string? sourcePath,
        CopyProcessor? copy, int dialectLevel, bool permissive, CompilationInputs? inputs, IReadOnlyList<KeyedDirectiveOp> implicitOps)
    {
        _implicitOps = implicitOps;
        _leave = leaveDirectives ?? new HashSet<string>(CobolKeywords.Comparer);
        _dialectLevel = dialectLevel;
        _edition = EditionInfo.Of(dialectLevel, permissive);
        _bag = diagnostics;
        _copy = copy;
        _trace = copy?.Trace ?? TextStageTrace.None;
        _diag = new DirectiveDiagnostics(diagnostics, sourcePath, _edition);
        var screen = new DirectiveFragmentScreen(_edition, _flagScan, _variables, _diag);
        var evaluator = new DirectiveEvaluator(_edition, _variables, screen, _diag);
        // The compilation's ambient-input gateway — a PARAMETER value is read from the
        // environment THROUGH it, so the variable and its value are part of the compilation's recorded inputs.
        inputs ??= new CompilationInputs();
        _selection = new LineSelection(_edition, _flagScan, evaluator, _diag);
        _define = new DefineDirective(_edition, _variables, evaluator, _diag, inputs);
        _display = new DisplayDirective(evaluator, screen, _diag, inputs, diagnostics, _trace);
        _omittedDirectives = new OmittedDirectives(_edition, _diag.IsReservedName);
        _directiveState
            .Carry(Constructs.ListingDirective2002, new DirectiveValueCarrier<bool>(() => _listingOn, SetListingFromPop))
            .Carry(Constructs.DefineDirective2002, _variables.Carrier)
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
        var (textId, outerText) = _selection.EnterText();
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
                if (_selection.Emitting) { block.Add(line); blockOrigins.Add(origin); }
                else { Flush(); output.Add(""); outputOrigins.Add(origin.AsOmitted()); }
                continue;
            }

            if (!trimmed.StartsWith(">>", StringComparison.Ordinal))
            {
                _selection.MeetText(trimmed);
                if (_selection.Emitting) { block.Add(line); blockOrigins.Add(origin); }   // accumulate; COPY expands at Flush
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
            bool emitting = _selection.Emitting;
            var (keyword, rest) = SplitDirective(trimmed);
            int reportedBefore = _bag?.Diagnostics.Count ?? 0;
            JudgeDirective(keyword, rest, emitting);
            string emit = "";   // directives are consumed by default (output blank line)
            switch (keyword)
            {
                case "IF": _selection.OpenIf(rest, at); break;
                case "ELSE": _selection.Else(); break;
                case "END-IF": _selection.EndIf(); break;
                case "EVALUATE": _selection.OpenEvaluate(rest, at); break;
                case "WHEN": _selection.When(rest, line, origin, at); break;
                case "END-EVALUATE": _selection.EndEvaluate(); break;
                case "DEFINE":
                    // A DEFINE in an omitted branch has no effect. One that changed the table is an EVENT of the
                    // compilation-variable timeline, recorded at this directive's output-frame line (the encounter's,
                    // below) so the CONSTANT FROM and directive-literal uses can read the table as of their own line
                    // (§2023:7.3.11.4 GR1).
                    if (_define.ApplyDefine(rest, apply: emitting) is { } effect) _variables.Record(_renderBase + output.Count, effect);
                    changesState = emitting;
                    break;
                case "DISPLAY":
                    // §2023:7.3.12.4 GR1: the operands are transferred when the directive is processed — in an emitting branch
                    // only, like every directive (an omitted branch is not compiled). The line itself is consumed.
                    // In an omitted branch nothing is transferred, and the operands and the UPON phrase are asked their rules (§2023:7.2.1).
                    _display.ApplyDisplay(rest, compiled: emitting, origin.Origin);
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
        _selection.LeaveText(textId, outerText);
        return new MappedText(string.Join('\n', output), outputOrigins.ToArray());
    }

    /// <summary>
    /// THE edition gate for EVERY compiler directive, and the check of its operand.
    /// ISO §2023:7.3.2 gives ONE general format for all of them — <c>&gt;&gt;compiler-instruction</c> — and
    /// §2023:7.3.3 SR6 opens compiler-instruction with a compiler-directive word (§2023:8.12). So "may this
    /// word head a &gt;&gt; line at the targeted edition" is one question with one answer per directive,
    /// asked HERE, once, for the whole family: the recognized-and-consumed directives, the ones a
    /// downstream stage owns (_leave), and the conditional-compilation directives handled by the
    /// walk's switch alike. It routes through the ONE ConstructRegistry funnel, so the introduction
    /// edge is COBOL0900, a removal COBOL0902 and an obsolete use COBOL0903, with the
    /// §2023:4.2 severity decided by the ONE EditionSeverityPolicy — never a local <c>if (dialect &lt; N)</c>.
    /// A directive in an OMITTED branch is not compiled, but its SYNTAX is judged (§2023:7.2.1): the
    /// standard requires "compiler directives" to be "syntactically correct in the initial source text and
    /// library text", and the false path of an IF or EVALUATE is part of that text. So the WORD is asked there
    /// too: one the targeted edition has no directive for heads no compiler-instruction (SR6), and it is refused
    /// as in a compiled branch, a word no edition has in the walk's default arm (kb/Work PB8235). An obsolete
    /// directive is one the edition has, and its COBOL0903 stays with the compiled branches. The OPERAND below is
    /// asked of every directive line whichever branch it is in, and the conditional-compilation arms parse
    /// their operands in an omitted branch too (they only EVALUATE them in a compiled one).
    /// </summary>
    private void JudgeDirective(string keyword, string rest, bool emitting)
    {
        if (_bag is null) return;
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
        (int firstEncounter, int firstVariable, int firstText) = (_encounters.Count, _variables.Events.Count, _libraryTexts.Count);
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
        _variables.MoveEvents(firstVariable, Moved);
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

    /// <summary>The upper-cased directive keyword and its operand, through the ONE compiler-directive line parse
    /// (<see cref="CompilerDirectiveLine"/>) — which is also what removes a §2023:7.3.3 SR3/SR4 trailing
    /// inline comment, so <c>&gt;&gt;IF X *&gt; why</c> reaches the evaluator as <c>X</c>. A line that is not a
    /// directive (a bare <c>&gt;&gt;</c>) yields an empty keyword, which is no directive's.</summary>
    private static (string keyword, string rest) SplitDirective(string trimmed) =>
        CompilerDirectiveLine.TryParse(trimmed, out var d) ? (d.Word, d.Operand) : ("", "");
}
