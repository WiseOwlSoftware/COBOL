// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Reports;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Common;
using Diagnostic = WiseOwl.Cobol.Frontend.Diagnostics.Diagnostic;
using DiagnosticSeverity = WiseOwl.Cobol.Editions.Diagnostics.DiagnosticSeverity;
using WarningSuppression = WiseOwl.Cobol.Frontend.Diagnostics.WarningSuppression;
using WiseOwl.Cobol.Frontend.Parsing;
using Core = WiseOwl.Cobol.Frontend.Parsing.CobolParserCore;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.Values.Numeric;

using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>
/// The per-compilation edition context: the bind-side half of the four-compilers-in-one design. It combines two
/// things: an immutable <see cref="Editions.EditionInfo"/> value (the single source of the targeted ISO edition,
/// 85 / 2002 / 2014 / 2023, the CLI's <c>--std</c>, and the strict/permissive <c>--permissive</c> axis) and the bind's
/// diagnostic sink, which keeps each diagnostic as a record (<see cref="Records"/>) and renders the
/// <see cref="Diagnostics"/> / <see cref="Warnings"/> channels from them. The one
/// <see cref="Editions.ConstructRegistry.Check"/> funnel (in <c>WiseOwl.Cobol.Editions</c>, below the frontend)
/// reports here through <see cref="IDiagnosticSink"/>, so the frontend and the compiler do not each re-encode the
/// severity policy.
/// </summary>
/// <remarks>
/// Two channels, one policy seam:
/// <list type="bullet">
/// <item><see cref="Diagnostics"/> is errors only: <see cref="CompilerDriver"/> fails the compile on any entry,
/// so nothing below error severity may ever appear there.</item>
/// <item><see cref="Warnings"/> is the non-failing channel (obsolete/archaic 0903 flags; removed constructs under
/// permissive). The driver surfaces it on every <see cref="CompilerDriver.Result"/>, success or not.</item>
/// <item><see cref="Removed"/> is the one severity decision for removed-construct gating: error when strict,
/// warning when permissive, one policy, several emit sites. The layer-neutral twin
/// is <see cref="Editions.EditionSeverityPolicy"/>, which also decides a relaxed rule (<see cref="Relaxed"/>) and which <see cref="Report(in EditionDiagnostic)"/> bridges back onto these channels.</item>
/// </list>
/// </remarks>
public sealed class EditionContext(EditionInfo edition) : IDiagnosticSink, IRefusalLedger
{
    /// <summary>The immutable edition value: the single source of the dialect year + the permissive axis.
    /// It is one of <see cref="Editions.EditionInfo.All"/>'s: <see cref="Editions.EditionInfo.Of(int, Editions.Acceptance, Editions.CompatibilityMode)"/> makes no other.</summary>
    public EditionInfo Edition { get; } = edition;

    /// <summary>This context AS the structured report channel handed to
    /// <see cref="Editions.ConstructRegistry.Check"/> (it bridges to this context's diagnostic channels via
    /// <see cref="Report(in EditionDiagnostic)"/>).</summary>
    public IDiagnosticSink Sink => this;

    /// <summary>The targeted ISO edition year (85 / 2002 / 2014 / 2023): delegated to <see cref="Edition"/>.</summary>
    public int DialectLevel => Edition.Year;

    /// <summary>The gate first and alone: whether construct <paramref name="construct"/>'s edition
    /// gate reports an error at the edition in force, the construct is not the targeted edition's language, so its gate's
    /// report is the one report, and no rule of the edition that introduced it is asked of it. The gate's own reading
    /// (<see cref="ConstructRegistry.GateErrorCodeAt"/>), so a stage that stands down never disagrees with the report.</summary>
    public bool GateRefuses(string construct) => ConstructRegistry.GateErrorCodeAt(Edition, construct) is not null;


    /// <summary>The severity axis: strict (default) rejects removed
    /// constructs; permissive accepts them with a warning and the pre-removal semantics (the migration mode).
    /// Introduction gating (a construct NEWER than the edition, 0900) is an error on both axes.</summary>
    public bool Permissive => Edition.Permissive;

    /// <summary>The bind's diagnostics as records, errors and warnings in the order they were
    /// reported: each the front end's <see cref="Diagnostic"/> (code, severity, message and the physical location the cursor
    /// names, which keeps the resultant line it was located from). <see cref="Diagnostics"/> and <see cref="Warnings"/> are
    /// views of them rendered by the one <see cref="Diagnostic.Render"/>, and the source listing places each by its location.
    /// Errors are added only by <see cref="RecordErrorOnce"/> and warnings only by <see cref="AddWarningOnce"/>;
    /// <see cref="WithdrawWarningsOf"/> and <see cref="WithdrawReportsBehindAGate"/> remove records.</summary>
    public IReadOnlyList<Diagnostic> Records => _records;

    private readonly List<Diagnostic> _records = [];
    private int _errorCount;

    /// <summary>Bind-time rejection diagnostics, rendered (a view of <see cref="Records"/>). Any entry fails the compilation
    /// (CompilerDriver → BindError).</summary>
    public IReadOnlyList<string> Diagnostics => Rendered(DiagnosticSeverity.Error);

    /// <summary>Non-failing edition diagnostics (obsolete/archaic flags; removed constructs under
    /// <see cref="Permissive"/>), rendered (a view of <see cref="Records"/>). Printed to stderr by the CLI, carried on
    /// <see cref="CompilerDriver.Result"/>; never fails a compile.</summary>
    public IReadOnlyList<string> Warnings => Rendered(DiagnosticSeverity.Warning);

    private string[] Rendered(DiagnosticSeverity severity) =>
        [.. _records.Where(d => d.Severity == severity).Select(d => d.ToString())];

    /// <summary>True when any failing diagnostic has been recorded (the CompilerDriver fail-fast gate).</summary>
    public bool HasErrors => _errorCount > 0;

    /// <summary>How many errors stand so far: two readings around a bind say whether that bind reported one.</summary>
    internal int ErrorCount => _errorCount;

    /// <summary>The fixed-point digit capacity of the targeted edition: 18 at COBOL-85, 31 at 2002+ (ISO
    /// §2023:8.3.3.3.2 fixed-point literals 1-31 digits; the §2023:14.7 composite-of-operands rules; PICTURE digit
    /// positions), delegated to <see cref="Edition"/>.</summary>
    [EditionDerived]
    public int MaxDigits => Edition.MaxDigits;

    // ── The diagnostic cursor and the source-line map ──────────────────────────────────────────
    // A bind-time diagnostic carries a file, a line and a column, though the
    // report sites pass no location and the channel accepts none. The mechanism is structural: the walkers
    // (StatementBinder per statement, DataBinder per entry, the parse-tree conformance arms per node) position the
    // cursor with `using var _ = edition.At(ctx)`, and Error/Warning stamp the location automatically, so a new
    // report site cannot forget it. The cursor is in resultant-text space (the ANTLR token line after
    // COPY / REPLACE / continuation joins); the record maps it to the file and line the user edits through
    // LineMap, the origin table the preprocessing chain built (FrontendResult.LineMap). SourceLineOf is the same map for
    // the bound tree's user-facing lines (DEBUG-LINE, EXCEPTION-LOCATION's third part).

    /// <summary>The resultant-line → source-origin map of the compilation unit being bound; the driver sets it from
    /// the frontend. Null = the identity map on <see cref="SourceFile"/> (a unit-test bind without a frontend).</summary>
    public SourceLineMap? LineMap { get; set; }

    /// <summary>The main source file: the identity origin when no <see cref="LineMap"/> is set.</summary>
    public string SourceFile { get; set; } = "<source>";

    /// <summary>The sources of a compilation of several, in the order given; none for a compilation of one
    /// (<see cref="Frontend.Pipeline.FrontendResult.Sources"/>).</summary>
    public IReadOnlyList<Frontend.Pipeline.SourcePart> Sources { get; init; } = [];

    /// <summary>The source file whose text, with the library text its COPY statements bring in, holds the resultant line <paramref name="resultantLine"/>:
    /// never a copybook, unlike the file of <see cref="OriginOf"/>.</summary>
    public string SourceAt(int resultantLine) => Sources.LastOrDefault(s => s.FirstLine <= resultantLine)?.Path ?? SourceFile;

    /// <summary>Whether a REPOSITORY specifier finds a definition of a later source of <see cref="Sources"/>, as one of the external repository: only a
    /// compilation that updates the repository has it there (§2023:8.4.6.7). The option as given, unlike <see cref="RepositoryUpdate"/>: a
    /// compilation that only checks answers as the one that writes.</summary>
    public bool LaterSourcesAnswer { get; init; } = true;

    /// <summary>Where each token of the unit being bound stands with respect to the areas of a fixed-form line; the driver sets it from the frontend (<c>FrontendResult.Areas</c>), beside <see cref="LineMap"/>, whose map it
    /// composes. Null = no source text was read (a unit-test bind without a frontend), so no position has an area.</summary>
    public Frontend.Preprocessor.FixedFormAreas? Areas { get; set; }

    /// <summary>The text-name and library-name each COPY statement of the compilation wrote as a COBOL word; the
    /// driver sets it from the frontend (<c>FrontendResult.CopyNames</c>). Below COBOL-2002 each is a user-defined word of the program it
    /// stands in (<see cref="CopyNameCensus"/>). Empty when the source has no COPY statement or a binder no frontend made.</summary>
    public IReadOnlyList<Frontend.Preprocessor.CopyNameUse> CopyNames { get; set; } = [];

    /// <summary>The compilation's DISPLAY over-punch convention: the CLI's <c>--sign-encoding</c>
    /// (Annex A.1 items 177/178, ISO §2023:13.18.52.4 GR4 / GR5 b). Not a dialect axis: every
    /// edition leaves the representation to the implementor, so the option is orthogonal to <see cref="Edition"/>
    /// exactly as <see cref="LineMap"/> and <see cref="SourceFile"/> are. It rides here because this is the one
    /// per-compilation object <c>CompilerDriver</c> hands to bind, and <c>DataBinder.Edition</c> carries it on to
    /// the emitter (<c>EmitContext.SignEncoding</c>), which is where a <c>NumProfile</c> and a class-condition call
    /// are written. Defaults to <see cref="Runtime.Values.Numeric.SignEncoding.Ibm"/> (the documented default) so every direct
    /// test construction and every unflagged compile is unchanged.</summary>
    public SignEncoding SignEncoding { get; set; } = SignEncoding.Ibm;

    /// <summary>The form the compilation's DISPLAY statements give a numeric operand: the CLI's
    /// <c>--numeric-display</c> (ISO §2023:14.9.11.4 GR1, Annex A.1 item 56). Not a
    /// dialect axis, for the reason <see cref="SignEncoding"/> is not: every edition leaves the device conversion to the
    /// implementor. It rides this per-compilation object to the emitter (<c>EmitContext.NumericDisplay</c>), where
    /// <c>AcceptDisplayEmitter</c> chooses which runtime conversion the operand is emitted against. Defaults to
    /// <see cref="NumericDisplayForm.Decimal"/>, the documented default.</summary>
    public NumericDisplayForm NumericDisplay { get; set; } = NumericDisplayForm.Decimal;

    /// <summary>Whether the compilation updates the external repository, the CLI's <c>--repository-update on|off</c>
    /// (ISO §2023:8.13: "The implementor shall provide a mechanism that allows the user to specify whether to update the external
    /// repository when a compilation unit is compiled"): ON writes the signature attributes of
    /// every published unit (<c>HasSignatures</c>), OFF only the index, the unit identities, the registrar and the host
    /// entries. Not a dialect axis and not semantic (it decides what the build writes, never what a
    /// source means). It rides this per-compilation object to the binder, which writes each published unit's record at the
    /// end of the bind (<c>RepositoryPublication</c>) and states it on the bound compilation
    /// (<c>BoundCompilation.PublishesSignatures</c>), the one fact every backend reads. Defaults to on, the documented
    /// default.</summary>
    public bool RepositoryUpdate { get; set; } = true;

    /// <summary>Whether each published class that is not FINAL carries its definition, the CLI's <c>--repository-definitions on|off</c>:
    /// read by <c>RepositoryPublication</c> under
    /// <see cref="RepositoryUpdate"/>. Not semantic (it decides what the build writes). Defaults to off, the documented default.</summary>
    public bool RepositoryDefinitions { get; set; }

    /// <summary>Which tokens of the text being compiled the client wrote into an expansion: the screens of the bind
    /// report a fault of one of them once, where the group wrote it, and never again in the expansion's text
    /// (<see cref="ClientWrittenTokens"/>).</summary>
    public ClientWrittenTokens ClientWritten { get; init; } = ClientWrittenTokens.FlaggedOnly;

    /// <summary>The compilation's listing reads the finished symbol table:
    /// the bind finishes it (<c>CompilationGroupBinder.Symbols</c>) only then, so a compilation without a listing of the symbol table's
    /// sections does no symbol-table work. An OUTPUT selection: it decides what the build writes, never what a source means.</summary>
    public bool RecordsSymbols { get; init; }

    /// <summary>The finished symbol table holds every declared name, not only the program entries:
    /// only the data map reads them, so the program map alone finishes the program entries and no more.</summary>
    public bool RecordsNames { get; init; }

    /// <summary>The symbol table records every reference the program wrote, its occurrences:
    /// only the cross-reference and the lines' name uses read them, so a compilation whose listing does not ask
    /// for the cross-reference records none and allocates nothing for them.</summary>
    public bool RecordsReferences { get; init; }

    /// <summary>The statement funnel also checks, for every statement, that each store position its operands hold pairs with an occurrence
    /// (<c>EntryStore.VerifyPairing</c>): the completeness oracle's check, walking each statement's fields, so no compilation
    /// but the oracle's asks it.</summary>
    internal bool VerifiesStorePairing { get; init; }

    /// <summary>Where the statement funnel lists each data reference a statement writes that its bind recorded as nothing
    /// (<see cref="ResolvedOperands.Records"/>): a rule asked of the record would pass over it in silence. Null except in the
    /// conformance tests, whose every compile asks it (<c>CompiledProgramCache.CompileCold</c>).</summary>
    internal ICollection<string>? UnrecordedReferences { get; init; }

    /// <summary>The compilation's §2023:4.2.10 warning mechanism is on, the CLI's <c>--flag-extensions</c>: "An implementation shall provide a warning mechanism that optionally may be invoked by the user at
    /// compile time to indicate use of a nonstandard extension in a compilation group". Orthogonal to
    /// <see cref="Edition"/> and to <see cref="Permissive"/> (a user can flag extensions at any edition, strict or
    /// permissive), and read by <see cref="Extension(NonstandardExtension, string)"/> alone. Off by default, so an unflagged compile emits nothing
    /// new.</summary>
    public bool FlagExtensions { get; set; }

    /// <summary>The warnings this compilation does not record (<c>--suppress</c>; <see cref="WarningSuppression"/>), asked
    /// by <see cref="AddWarningOnce"/>, the one way a warning is kept. An error is never muted.</summary>
    public WarningSuppression Suppression { get; init; } = WarningSuppression.None;

    /// <summary>The §2023:4.2.2 conformance-checking suboption (<c>--conformance-checking on|off</c>): "This warning
    /// mechanism shall provide a suboption for selection or suppression of checking for violations of the set of conformance rules
    /// specified in 14.8.2, Parameters and 14.8.3, Returning items, and in 9.3.8.2.3, Conformance between interfaces." When false the
    /// binder asks none of those rules (<c>ParameterConformance</c>, <c>OoConformance</c>): the activation is bound as for any
    /// callee and the standard defines no result for a nonconforming one. On by default.</summary>
    public bool ConformanceChecking { get => _conformanceChecking && _probing == 0; init => _conformanceChecking = value; }
    private readonly bool _conformanceChecking = true;

    private int _probing;

    /// <summary>Ask whether an invocation matches a method, without saying anything: while the scope is open nothing is recorded
    /// (<see cref="Muted"/>) and the conformance rules are not asked (<see cref="ConformanceChecking"/>), because method
    /// resolution asks the match alone (§2023:9.3.6) and the conformance is asked of the method it binds. Opened by the method search
    /// (<c>MethodSearchBinder.OoBindSearchedInvoke</c>), which then binds the selected method outside it.
    /// <para>What a trial meets belongs to no statement: when the scope closes, the statement ledgers (<see cref="ErrorsRecorded"/>, the refusals, the
    /// unbuilt operands, the deferrals) stand where they stood when it opened, a written reference refused in it is not yet reported
    /// (<see cref="KeepsReports"/>), and a temporary made in it is declared nowhere (<see cref="CompilerTemps.Create"/>). So the binding that stands
    /// answers for everything as if no trial had been made.</para></summary>
    internal ProbeScope Probing()
    {
        _probing++;
        _muted++;
        return new ProbeScope(this);
    }

    /// <summary>Whether an operand is being bound on trial (<see cref="Probing"/>).</summary>
    internal bool OnTrial => _probing != 0;

    /// <summary>Whether a diagnostic made now is kept: false in a <see cref="Probing"/> and in a <see cref="Muted"/> scope. A memory of what was
    /// reported (<see cref="ReferenceReports"/>) is written only while it is true, or the report that stands would be taken for a repetition.</summary>
    internal bool KeepsReports => _muted == 0;

    /// <summary>Closes a <see cref="Probing"/> scope.</summary>
    internal readonly struct ProbeScope(EditionContext context) : IDisposable
    {
        private readonly int _errors = context.ErrorsRecorded, _refusals = context._refusalsBound, _unbuilt = context._unbuilt.Count,
            _deferred = context._expansionDeferred.Count;
        private readonly bool _restsOnRefusedClause = context.RestsOnRefusedClause;

        public void Dispose()
        {
            context._probing--;
            context._muted--;
            context.ErrorsRecorded = _errors;
            context._refusalsBound = _refusals;
            context._unbuilt.RemoveRange(_unbuilt, context._unbuilt.Count - _unbuilt);
            context._expansionDeferred.RemoveRange(_deferred, context._expansionDeferred.Count - _deferred);
            context.RestsOnRefusedClause = _restsOnRefusedClause;
        }
    }

    /// <summary>The <see cref="IDiagnosticSink.Cursor"/>: real here (the interface default is a no-op).</summary>
    public DiagnosticCursor Cursor { get; set; }

    /// <summary>The source origin (file, 1-based physical line) of resultant line <paramref name="resultantLine"/>:
    /// the one mapping every user-facing consumer of a token line goes through.</summary>
    public SourceOrigin OriginOf(int resultantLine) =>
        LineMap?.Origin(resultantLine) ?? new SourceOrigin(SourceFile, resultantLine);

    /// <summary>The user's source line for resultant line <paramref name="resultantLine"/> (the line in the file that
    /// physically holds it, the main source or a copybook).</summary>
    public int SourceLineOf(int resultantLine) => OriginOf(resultantLine).Line;

    /// <summary>Resultant line <paramref name="resultantLine"/> as a message names it: <c>line 10</c> of the source, <c>line 3 of CP.cpy</c> where a
    /// COPY statement brought the line in. Every message that names a line in its text writes it with this; the line of a token counts the lines
    /// COPY brought in, which is no line of a file.</summary>
    public string LineWords(int resultantLine)
    {
        var origin = OriginOf(resultantLine);
        return string.Equals(origin.File, SourceFile, StringComparison.Ordinal) ? $"line {origin.Line}" : $"line {origin.Line} of {Path.GetFileName(origin.File)}";
    }

    /// <summary>The one record of a diagnostic, for the current cursor: at the location the cursor
    /// names (<see cref="LocationOf(DiagnosticCursor)"/>, which keeps its resultant line), or at the start of the text
    /// (<see cref="DiagnosticCursor.StartOfText"/>) when no cursor is set, so every record this context makes has a location and a new
    /// producer cannot print one without a file and a line. A diagnostic about the text of a skeleton read from the repository
    /// (<see cref="DiagnosticRegion.IsRepositoryText"/>) is located at the EXPANDS entry and names the expansion after the message,
    /// exactly as the report of an expansion's own compilation is (<c>ExpansionAssemblies.AtTheEntry</c>), because the positions of
    /// its tokens are places in a text this compilation never read as a file. Its line is
    /// <see cref="Diagnostic.Render"/>'s. <paramref name="flag"/> is the edition flag the diagnostic is, when it is one
    /// (<see cref="Diagnostic.Flag"/>).</summary>
    private Diagnostic Record(DiagnosticSeverity severity, string code, string message, EditionFlag? flag = null)
    {
        message = Edition.CitingInForce(message);   // its citations the edition in force's
        var at = Cursor.IsSet ? Cursor : DiagnosticCursor.StartOfText;
        if (at.Region is { IsRepositoryText: true } region)
        {
            message = $"{message} {DiagnosticRegion.InTheExpansion(region.Name)}";
            at = region.ReportedAt;
        }
        return new Diagnostic(code, severity, message, LocationOf(at), default) { Flag = flag };
    }

    /// <summary>What makes two reports of <paramref name="line"/> one fact. The rendered line, except for the text of
    /// a skeleton read from the repository: every diagnostic of it renders at the EXPANDS entry, so two distinct places of the text that raise
    /// the same words render alike, and the place in the text (the token's own column in the recorded text, which is one line) keeps them two,
    /// as the expansion's own compilation, which reads the text at its own positions, reports them.</summary>
    private string KeyOf(string line) =>
        Cursor.Region is { IsRepositoryText: true } ? $"{line}\n{Cursor.Line}:{Cursor.Column}" : line;

    /// <summary>The file, physical line and column the user edits for resultant line <paramref name="resultantLine"/>
    /// at 0-based resultant <paramref name="column"/>: a fixed-form line's program text keeps the
    /// columns it was written in, and a joined continuation fragment names its own line.</summary>
    public SourceLocation LocationOf(int resultantLine, int column) =>
        LineMap?.Locate(resultantLine, column, SourceFile) ?? new SourceOrigin(SourceFile, resultantLine).ToLocation(column);

    /// <summary>The place <paramref name="cursor"/> names in the text the user edits: where the word is written when a text stage consumed
    /// it (<see cref="DiagnosticCursor.Consumed"/>), located from the resultant line its statement left behind, else the physical place of the
    /// resultant position.</summary>
    private SourceLocation LocationOf(DiagnosticCursor cursor) => cursor.Consumed is { } word
        ? new SourceOrigin(word.File, word.Line).ToLocation(word.Column).LocatedFrom(cursor.Line, LineMap?.Frame ?? 0)
        : LocationOf(cursor.Line, cursor.Column);

    /// <summary>The cursor of a name a COPY statement wrote: the resultant line the statement left behind, which places it in its
    /// program unit, and the place of the word itself, where a diagnostic about it stands.</summary>
    internal DiagnosticCursor CursorOf(Frontend.Preprocessor.CopyNameUse use)
    {
        int line = LineMap?.ResultantLineOf(use.Statement) is > 0 and var found ? found : use.Statement.Line;
        return new DiagnosticCursor(line, 0) { Consumed = new(use.WrittenAt.FileName, use.WrittenAt.Line + 1, use.WrittenAt.Column) };
    }

    /// <summary>Record an error by its code (fails the compile): an edition verdict's, whose code and flag are the verdict's.</summary>
    private void AddError(string code, string message, EditionFlag? flag = null) =>
        AddError(Record(DiagnosticSeverity.Error, code, message, flag));

    /// <summary>Count the error <paramref name="record"/> (<see cref="ErrorsRecorded"/>) and keep it: into the open <see cref="Gather"/>, or
    /// once (<see cref="RecordErrorOnce"/>).</summary>
    private void AddError(Diagnostic record)
    {
        if (DeferTo is { } lane) { lane.Entries.Add((record, true, Cursor)); return; }
        ErrorsRecorded++;
        if (_muted == 0 && _gathered is { } gathered) gathered.Add(record);
        else RecordErrorOnce(record);
    }

    /// <summary>Keep an error record once (the rule <see cref="_reported"/> keeps), unless a <see cref="Muted"/> scope is open.</summary>
    private void RecordErrorOnce(Diagnostic record)
    {
        if (_muted == 0 && _reported.Add(KeyOf(record.ToString())))
        {
            _records.Add(record);
            _errorCount++;
        }
    }

    /// <summary>The lane a fused parse-tree walk is reporting into (<see cref="FusedRuleWalk"/>): while set,
    /// every error and warning is held in the lane with its cursor instead of reaching the log, so the screens that share one walk can
    /// be replayed (<see cref="Replay"/>) in the order their separate walks reported in. Null outside such a walk.</summary>
    internal DeferredDiagnostics? DeferTo { get; set; }

    /// <summary>Replay the lane's diagnostics through the ordinary recording path (error counting, once-only keys, suppression, gathering),
    /// each under the cursor it was reported at, exactly as if the screen had reported them in a walk of its own at this point.</summary>
    internal void Replay(DeferredDiagnostics lane)
    {
        var saved = Cursor;
        foreach (var (record, isError, cursor) in lane.Entries)
        {
            Cursor = cursor;
            if (isError) AddError(record); else AddWarningOnce(record);
        }
        Cursor = saved;
    }

    /// <summary>The records the innermost open <see cref="Gather"/> holds back, or null when none is open.</summary>
    private List<Diagnostic>? _gathered;

    /// <summary>One clause, one finding. Run <paramref name="screen"/> and hold back the errors and warnings it
    /// reports, so a caller that screens several operands of one clause of a general format can report the clause's findings
    /// rather than one per operand it walked: a level-88 <c>literal-2 THROUGH literal-3</c> is one value specification of the
    /// format (§2023:13.18.63.2 Format 3, §1985:VI.5.15.2 Format 2; its connective is §2023:13.18.63.3 SR28 and
    /// §1985:VI.5.15.3 SR1), so the same rule broken by both of its endpoints is one diagnostic that names both. Every held record reaches the log only through <see cref="Report(Diagnostic)"/>.
    /// <see cref="ErrorsRecorded"/> still counts each call, as it does under <see cref="Muted"/>.</summary>
    internal IReadOnlyList<Diagnostic> Gather(Action screen)
    {
        var saved = _gathered;
        List<Diagnostic> mine = [];
        _gathered = mine;
        try { screen(); }
        finally { _gathered = saved; }
        return mine;
    }

    /// <summary>Report a record a <see cref="Gather"/> held back (or a merge of several), by the rules a direct report keeps:
    /// once per rendered line, nothing under <see cref="Muted"/>, and into an enclosing <see cref="Gather"/> when one is open.</summary>
    internal void Report(Diagnostic record)
    {
        if (_muted == 0 && _gathered is { } gathered) gathered.Add(record);
        else if (record.IsError) RecordErrorOnce(record);
        else AddWarningOnce(record);
    }

    // ── The refusal ledger ─────────────────────────────────────────────────────────────────
    // A bound node that stands for something the binder could not give a meaning to, a refused statement
    // (BoundRejected), a refused or unbuilt operand (BoundExprError / BoundOperandError / BoundBoolError), a
    // refused condition (BoundConditionError), is lowered by the emitter to a run-time abort. Such a node is
    // harmless only when the compile fails (a refusal: its error was reported) or when the gap is announced (an
    // unbuilt shape: COBOL1756). Without a tie between the node and either, an operand error built with no report
    // (a STRING sending ALL literal, §2023:14.9.43.3 SR2) would compile clean and abort the run unit. So every
    // such node is obtainable only through a factory that records itself here, and StatementBinder.BindStatement (the one
    // funnel every statement passes) reads the ledger: a refusal with no error during the statement fails the
    // compile (COBOL2362), an unbuilt operand in a statement that drew no error is announced (COBOL1756).

    /// <summary>The count of errors reported (every error-channel call, <see cref="Error(DiagnosticMessage)"/> among them), plus every
    /// <see cref="NoteCauseReportedAtEntry(IEnumerable{object})"/> answer that found
    /// its report in the ledger, a de-duplicated repeat included, so a
    /// parameterized expansion that re-binds a line and re-finds its error (where the text is
    /// dropped as the same fact) still counts as "this statement drew an error".</summary>
    public int ErrorsRecorded { get; private set; }

    /// <summary>Refusal nodes bound and not yet answered for by a statement, see <see cref="NoteRefusal"/>.</summary>
    private int _refusalsBound;

    /// <summary>The refusal ledger's high-water mark, taken by the funnel before a statement binds.</summary>
    internal int RefusalMark => _refusalsBound;

    /// <summary>Whether a refusal node was bound since <paramref name="mark"/>, and the ledger cut back to it: a
    /// statement answers for its own refusals once, as for its unbuilt operands and its deferrals. A nested statement's refusals are answered by its own funnel (reported, or the shadow of a
    /// deferral it took) so the statement enclosing it never answers for them again: otherwise a compound statement
    /// (IF, EVALUATE, an inline PERFORM) around a deferred object property would draw a false COBOL2362.</summary>
    internal bool TakeRefusalsSince(int mark)
    {
        bool any = _refusalsBound > mark;
        _refusalsBound = mark;
        return any;
    }

    /// <summary>The refusal ledger: the declarations (by identity) whose refusal was reported where they are written, the one
    /// record a reference to a refused declaration answers through (<see cref="NoteCauseReportedAtEntry(IEnumerable{object})"/>).
    /// A reference resolves its NAME to the declaration(s) the name table holds for
    /// it, then asks the ledger: a name is never the key, so a refused declaration in one source element never silences a reference
    /// to a different declaration of the same spelling. An entry is the object that stands for one declaration:
    /// <list type="bullet">
    /// <item>a <see cref="Model.DataItem"/>, a REDEFINES or RENAMES entry, a leaf whose own entry was refused, a subject whose SAME AS
    /// or TYPE composition was refused (it declares none of the subordinates the clause would have copied);</item>
    /// <item>a <see cref="DeclaredConstant"/> whose entry yielded no value;</item>
    /// <item>a REPOSITORY entry (<see cref="Antlr4.Runtime.ParserRuleContext"/>), a class, interface, program or function specifier
    /// refused by its AS literal (§2023:12.3.8.3 SR2) or answered by no provider (REPO-1);</item>
    /// <item>a <see cref="BoundUnit"/>, a function definition or prototype written without RETURNING (§2023:14.2.2 SR3), or one whose header
    /// names an operand that was refused;</item>
    /// <item>a SCREEN SECTION the gate of its edition refused; a <see cref="WiseOwl.Cobol.Compiler.Binding.Bound.Screens.ScreenModel"/> record one of whose entries is
    /// refused, whose layout is not the program's;</item>
    /// <item>a method symbol: a property method whose header is not the one its phrase asks for (§2023:11.7.3 SR6, SR7), or any method whose header
    /// names an operand that was refused.</item>
    /// </list>
    /// A data item whose description is refused needs no entry: the marker its profile carries (<see cref="Model.PicInfo.IsRecovery"/>) is
    /// the record, through every copy of the description (<see cref="IsEntryRefusalReported"/>).</summary>
    private readonly HashSet<object> _entryRefusalsReported = new(ReferenceEqualityComparer.Instance);

    /// <summary>Record that <paramref name="entry"/> was refused and the refusal reported by the <see cref="Error(DiagnosticMessage)"/>
    /// call the caller made while deciding it, at the entry. Called at the site that decides the refusal, never by a
    /// reference.</summary>
    internal void NoteEntryRefusalReported(object entry) => _entryRefusalsReported.Add(entry);

    /// <summary>Answer for a reference to a refused declaration whose only cause was reported earlier, where the declaration is
    /// written: a second report here would be a cascade of the first, but the statement funnel still wants "this statement drew an
    /// error" before it accepts a refusal node. True, and counted as an error recorded, only when the ledger
    /// (<see cref="NoteEntryRefusalReported"/>) holds one of <paramref name="entries"/> (the declarations the reference's name
    /// resolves to, and the entries their refusal can come from), so the reference is a silent consequence of the one report. False
    /// when none is on the ledger: the caller then reports the refusal itself, or reports nothing and the statement funnel's
    /// COBOL2362 net names the refusal no rule reported. <see cref="ErrorsRecorded"/> is never raised without a report behind
    /// it.</summary>
    internal bool NoteCauseReportedAtEntry(IEnumerable<object> entries)
    {
        if (!entries.Any(IsEntryRefusalReported)) return false;
        ErrorsRecorded++;
        return true;
    }

    /// <summary><see cref="NoteCauseReportedAtEntry(IEnumerable{object})"/> for one entry; false for none.</summary>
    internal bool NoteCauseReportedAtEntry(object? entry) => entry is not null && NoteCauseReportedAtEntry([entry]);

    /// <summary>Whether <paramref name="entry"/>'s refusal was reported, asked without
    /// answering for anything: the question a probe asks (a probe records nothing). Two records say so: the ledger
    /// (<see cref="NoteEntryRefusalReported"/>), and the marker a refused declaration itself carries: a refused description on the item, which
    /// the end of the group bind holds to a report (<c>CompilationGroupBinder.Bind</c>), a class or interface name of its USAGE clause that names
    /// nothing, a file whose kind is undecided (<see cref="Model.FileModel.KindUndecided"/>), a report described twice (<see cref="ReportModel.DescribedTwice"/>), and a refused INHERITS clause on a class or interface. Both records are read here, or a REDEFINES class that a refused description leaves
    /// without an area would answer each reference to its members with the internal-error net COBOL2362. A member a TYPE or SAME AS clause copies
    /// answers with the entry it is a copy of (<see cref="Model.DataItem.ClonedFrom"/>), where a fault of its description is reported once.</summary>
    internal bool IsEntryRefusalReported(object entry) =>
        _entryRefusalsReported.Contains(entry)
        || entry is Model.DataItem { ClonedFrom: { } written } && IsEntryRefusalReported(written)
        || entry is Model.DataItem { Pic.IsRecovery: true } or Model.DataItem { Pic.ObjectRef.NameRefused: true }
            or Model.DataItem { DescriptionRefused: true } or Model.DataItem { OccursRefused: true } or Model.DataItem { LevelRefused: true }
            or Model.FileModel { KindUndecided: true } or ReportModel { DescribedTwice: true }
            or Model.OoClassSymbol { LineageUndecided: true } or Model.OoInterfaceSymbol { ClosureUndecided: true };

    private readonly List<string> _unbuilt = [];

    /// <summary>Record that a refusal node was bound: the source is wrong and the site says it reported why.
    /// The per-statement check is the funnel's; this one is the backstop for a node built outside any statement:
    /// with no error recorded at all, the compile is failed under <paramref name="unreported"/> (an internal-error
    /// descriptor) rather than let the node reach the generated program.</summary>
    public void NoteRefusal(DiagnosticDescriptor unreported, string feature)
    {
        _refusalsBound++;
        // A refusal node a verb binder built over an operand an expansion owns (an open deferral, below) is the
        // deferral's shadow, and the funnel defers its statement; it reported nothing because nothing is wrong yet.
        if (ErrorsRecorded == 0 && _expansionDeferred.Count == 0) 
            Error(DiagnosticArms.UnreportedRefusal.RefusedWithoutDiagnosticNamingRuleBreaks.For(unreported), feature);
    }

    /// <summary>Whether a statement was bound as a refusal that rests on a clause refused elsewhere (<c>BoundRejected.OnRefusedClause</c>).</summary>
    internal bool RestsOnRefusedClause { get; private set; }

    /// <summary>Record that a statement was refused because a clause it depends on was. The clause's report can come after the statement is bound
    /// (an edition gate reports the clause's construct), so the question whether anything was reported waits for the end of the group bind
    /// (<c>CompilationGroupBinder.Bind</c>).</summary>
    public void NoteRestsOnRefusedClause() => RestsOnRefusedClause = true;

    /// <summary>Record an operand shape Wise Owl COBOL has not built (not a source error): announced once per
    /// statement by the funnel as COBOL1756, exactly as a statement-level <c>BoundUnsupported</c> is.</summary>
    public void NoteUnbuilt(string feature) => _unbuilt.Add(feature);

    private readonly List<string> _expansionDeferred = [];

    /// <summary>The expansion-deferral ledger. A site binding a parameterized definition as itself
    /// that meets a question only an expansion can answer (a method selected through a
    /// parameter-name, the description of what it returns) records it here and answers with no diagnostic, because
    /// ISO §2023:9.3.8.2.4 asks it "as if the actual parameter classes or interfaces were substituted", and every expansion
    /// re-binds the line with its actual. The funnel (<c>StatementBinder.BindStatement</c>) takes the entry and keeps a
    /// <c>BoundDeferredToExpansion</c> for the statement; the refusal ledger's checks stand aside for it (the verb binder
    /// may have built a refusal node over the deferred operand). Reachable only from a formal description
    /// (<c>ObjectRefDescriptor.Formal</c>), which only a skeleton's own binders produce.</summary>
    internal void NoteExpansionDeferred(string construct) => _expansionDeferred.Add(construct);

    /// <summary>The expansion-deferral ledger's high-water mark, taken by the funnel before a statement binds.</summary>
    internal int ExpansionDeferredMark => _expansionDeferred.Count;

    /// <summary>The first deferral recorded since <paramref name="mark"/> (or null), and the ledger cut back to it: a
    /// statement answers for its own deferrals once, as for its unbuilt operands.</summary>
    internal string? TakeExpansionDeferredSince(int mark)
    {
        if (_expansionDeferred.Count <= mark) return null;
        string first = _expansionDeferred[mark];
        _expansionDeferred.RemoveRange(mark, _expansionDeferred.Count - mark);
        return first;
    }

    /// <summary>The unbuilt-operand ledger's high-water mark, taken by the funnel before a statement binds.</summary>
    internal int UnbuiltMark => _unbuilt.Count;

    /// <summary>The first unbuilt operand recorded since <paramref name="mark"/> (or null), and the ledger cut back
    /// to <paramref name="mark"/>: a statement answers for its own operands exactly once.</summary>
    internal string? TakeUnbuiltSince(int mark)
    {
        if (_unbuilt.Count <= mark) return null;
        string first = _unbuilt[mark];
        _unbuilt.RemoveRange(mark, _unbuilt.Count - mark);
        return first;
    }

    /// <summary>A diagnostic is a fact about a source position, and the same fact reported twice is one fact.
    /// The case that makes this reachable by construction is a parameterized class or interface:
    /// each expansion re-binds the definition's own source lines (§2023:12.3.8.4 GR5, the expansion is the definition
    /// with its formals replaced), so a defect in a line no formal touches is found once per expansion, at the
    /// same position with the same words. A diagnostic that does depend on the actual parameters differs in its
    /// text and is kept for each expansion, which is exactly the per-expansion report a user needs. The position is
    /// the one <see cref="KeyOf"/> names, which for the text of a skeleton read from the repository is the place in
    /// that text, not the EXPANDS entry every such diagnostic is printed at. <see cref="Error(DiagnosticMessage)"/>
    /// and <see cref="AddWarningOnce"/> apply it, each to its record's rendered line.</summary>
    private readonly HashSet<string> _reported = new(StringComparer.Ordinal);

    /// <summary>Record a warning once (the rule <see cref="_reported"/> keeps), remembering the ones the text of a skeleton read from
    /// the repository raised, by region, so <see cref="WithdrawWarningsOf"/> can withdraw them. Such a warning is that region's alone:
    /// it is located at the region's EXPANDS entry with the expansion's name (<see cref="Record"/>), which no other text's is.</summary>
    private void AddWarningOnce(Diagnostic record)
    {
        if (DeferTo is { } lane) { lane.Entries.Add((record, false, Cursor)); return; }
        if (_muted != 0 || Suppression.Mutes(record) && !(Edition.Strict && record.NonstandardUse is not null)) return;
        if (_gathered is { } gathered) { gathered.Add(record); return; }
        string key = KeyOf(record.ToString());
        if (!_reported.Add(key)) return;
        _records.Add(record);
        if (Cursor.Region is { IsRepositoryText: true } region)
        {
            if (!_regionWarnings.TryGetValue(region, out var raised)) _regionWarnings[region] = raised = [];
            raised.Add((key, record));
        }
    }

    /// <summary>The warnings each region of repository text raised (<see cref="AddWarningOnce"/>), as their once-key and record.</summary>
    private readonly Dictionary<DiagnosticRegion, List<(string Key, Diagnostic Record)>> _regionWarnings = [];

    /// <summary>The group does not answer for an expansion's text when another compilation does. Withdraw the
    /// warnings raised while binding and screening the text of <paramref name="region"/>, an expansion of a skeleton read from the
    /// repository that this compilation does not compile: one placed in an assembly of its own, whose own compilation reports every warning
    /// of the text at the EXPANDS entry under the state the skeleton was published with (<c>ExpansionAssemblies.Write</c>), and one imported
    /// from the repository, which the compilation that made it reported (<c>ExpansionPlacementPass</c>). The group's bind of that text, which
    /// it needs only to type its callers, would otherwise report each again, under the group's state. A region of the user's own text (a
    /// skeleton written in this group, <see cref="DiagnosticRegion.IsRepositoryText"/> false) is never withdrawn: the group reports it where
    /// the user wrote it, whichever compilation compiles the expansion. Errors are not withdrawn: an error of the group's bind stops the
    /// compilation before the other one runs.</summary>
    public void WithdrawWarningsOf(DiagnosticRegion region)
    {
        if (!_regionWarnings.Remove(region, out var raised)) return;
        foreach (var (key, record) in raised)
        {
            _records.RemoveAt(_records.FindIndex(r => ReferenceEquals(r, record)));
            _reported.Remove(key);
        }
    }

    /// <summary>The edition gate's message stands alone. A construct the targeted edition lacks is refused by its gate
    /// (<see cref="Diagnostic.RefusedByGate"/>), and the syntax rules of that construct are the rules of the
    /// editions that have it, so a report that cites only such rules (<see cref="EditionInfo.CitesOnlyOtherEditions"/>) inside the
    /// same entry or statement states no violation at the targeted edition: it is withdrawn. The binder binds the construct as the edition
    /// that has it does, whichever verb or clause it belongs to, so the rule is applied here once, when every report of the group is made, and
    /// never at the rules one by one. A gate that only warns (a removed construct under <c>--permissive</c>) refuses nothing: the
    /// construct keeps the semantics and the rules it had, and a report of one stands. A report that Wise Owl COBOL does not provide a facility
    /// (<see cref="Diagnostic.StatesNotProvided"/>) stands too: it is true at every edition.</summary>
    /// <param name="texts">The trees of the group's texts, whose entries and statements the reports stand in.</param>
    internal void WithdrawReportsBehindAGate(IReadOnlyList<Antlr4.Runtime.Tree.IParseTree> texts)
    {
        List<int> gates = [.. _records.Where(r => r.RefusedByGate).Select(LineOf)];
        if (gates.Count == 0) return;
        var behind = _records.Where(r => r.IsError && r is { RefusedByGate: false, StatesNotProvided: false } && r.Code != EditionCodes.ReservedWord && Edition.CitesOnlyOtherEditions(r.Message)).ToList();
        if (behind.Count == 0) return;
        var units = new List<(int First, int Last)>();
        foreach (var text in texts) EntriesAndStatements(text, units);
        foreach (var report in behind)
        {
            int line = LineOf(report);
            (int First, int Last) around = (line, line);
            int size = int.MaxValue;
            foreach (var unit in units)
                if (unit.First <= line && line <= unit.Last && unit.Last - unit.First < size)
                    (around, size) = (unit, unit.Last - unit.First);
            if (!gates.Exists(gate => around.First <= gate && gate <= around.Last)) continue;
            _records.RemoveAt(_records.FindIndex(r => ReferenceEquals(r, report)));
            _errorCount--;
        }

        static int LineOf(Diagnostic record) => record.Location is { } at ? at.ResultantLine > 0 ? at.ResultantLine : at.Line + 1 : 0;
    }

    /// <summary>The resultant lines of each statement of <paramref name="text"/>, and of each entry, paragraph or sentence that ends at a
    /// separator period, added to <paramref name="units"/>.</summary>
    private static void EntriesAndStatements(Antlr4.Runtime.Tree.IParseTree text, List<(int First, int Last)> units)
    {
        var pending = new Stack<Antlr4.Runtime.Tree.IParseTree>();
        pending.Push(text);
        while (pending.TryPop(out var node))
        {
            if (node is not Antlr4.Runtime.ParserRuleContext { ChildCount: > 0 } rule) continue;
            if (rule is { Start: { } first, Stop: { } last }
                && (rule is Core.StatementContext || rule.GetChild(rule.ChildCount - 1) is Antlr4.Runtime.Tree.ITerminalNode { Symbol.Type: CobolLexer.DOT }))
                units.Add((first.Line, last.Line));
            for (int i = 0; i < rule.ChildCount; i++) pending.Push(rule.GetChild(i));
        }
    }

    /// <summary>The depth of open <see cref="Muted"/> scopes: while it is above zero no diagnostic is recorded.</summary>
    private int _muted;

    /// <summary>Record nothing while the scope is open, when <paramref name="when"/>, for a pass that must still apply
    /// the clauses of an entry whose facts another entry already answers for. A TYPE or SAME AS copy
    /// reproduces a description that was screened where it is written (ISO §2023:13.18.57.4 GR1 and §2023:13.18.49.4 GR1: "as
    /// though … coded in place"), so a defect inside the copy is the declaration's, reported once, at the declaration;
    /// the copy's own screens would repeat it at every reference, naming the subject where the declaration is named.
    /// The walk that screens and applies in one body (<c>DescriptionInheritance.UsageInheritanceWalk</c>) opens this scope around the
    /// screens of such an entry and keeps the application. <see cref="ErrorsRecorded"/> still counts the call, and a
    /// muted fact is never one nobody reports: the caller shows that the declaration's own walk asks the same question.
    /// A struct, like <see cref="DiagnosticCursorScope"/>: the walk is per entry and must not allocate.</summary>
    internal MutedScope Muted(bool when)
    {
        if (when) _muted++;
        return new MutedScope(this, when);
    }

    /// <summary>Closes a <see cref="Muted"/> scope.</summary>
    internal readonly struct MutedScope(EditionContext context, bool active) : IDisposable
    {
        public void Dispose()
        {
            if (active) context._muted--;
        }
    }

    /// <summary>Report the message <paramref name="arm"/> states, of the diagnostic it belongs to, with the names and values only the site
    /// has (<see cref="DiagnosticArm.Render"/>).</summary>
    public void Error(DiagnosticArm arm, params ReadOnlySpan<object?> values) => Error(arm.With(values));

    /// <summary>Report what a rule answered is wrong. An arm, alone or with its values, is all a site can report a descriptor by: the text and
    /// its citations are the catalog's.</summary>
    public void Error(DiagnosticMessage message) =>
        AddError(Record(DiagnosticSeverity.Error, message.Descriptor.Code, message.In(Edition)) with { Descriptor = message.Descriptor });

    /// <summary>The binder's seam for a relaxed rule: report that <paramref name="rule"/> refuses what is written, an error, or where the
    /// compilation accepts it a warning that says what the program does (<see cref="EditionSeverityPolicy.Judge"/>).
    /// True when it is accepted: the caller then binds the relaxed reading; false when the refusal stands, and the caller recovers as from any
    /// other error. A null <paramref name="rule"/> is a refusal no register row names, an error whatever the options.</summary>
    internal bool Relaxed(RelaxedRule? rule, DiagnosticMessage refusal)
    {
        var (severity, message, flag) = EditionSeverityPolicy.Judge(rule, Edition, refusal.In(Edition));
        var record = Record(severity, refusal.Descriptor.Code, message, flag) with { Descriptor = refusal.Descriptor };
        if (severity == DiagnosticSeverity.Error) AddError(record); else AddWarningOnce(record);
        return severity != DiagnosticSeverity.Error;
    }

    /// <summary><see cref="Error(DiagnosticArm, ReadOnlySpan{object?})"/> for a facility Wise Owl COBOL does not provide
    /// (<see cref="Diagnostic.StatesNotProvided"/>).</summary>
    public void NotProvided(DiagnosticArm arm, params ReadOnlySpan<object?> values) => AddNotProvided(arm.Descriptor, arm.Render(Edition, values));

    private void AddNotProvided(DiagnosticDescriptor descriptor, string message) =>
        AddError(Record(DiagnosticSeverity.Error, descriptor.Code, message) with { Descriptor = descriptor, StatesNotProvided = true });

    /// <summary>Record a non-failing edition diagnostic by its code (the 0903 obsolete/archaic flags; removed constructs
    /// under <see cref="Permissive"/> via <see cref="Removed"/>).</summary>
    private void AddWarning(string code, string message, EditionFlag? flag = null) =>
        AddWarningOnce(Record(DiagnosticSeverity.Warning, code, message, flag));

    /// <summary>The <see cref="Error(DiagnosticArm, ReadOnlySpan{object?})"/> twin for a warning: Warning and Error offer the same shape, so a site
    /// that wants a warning never passes a descriptor's id where a code stands.</summary>
    public void Warning(DiagnosticArm arm, params ReadOnlySpan<object?> values) => Warning(arm.With(values));

    /// <summary>The <see cref="Error(DiagnosticMessage)"/> twin for a warning.</summary>
    public void Warning(DiagnosticMessage message) => AddWarning(message.Descriptor, message.In(Edition));

    private void AddWarning(DiagnosticDescriptor descriptor, string message) =>
        AddWarningOnce(Record(DiagnosticSeverity.Warning, descriptor.Code, message) with { Descriptor = descriptor });

    /// <summary>The one seam for a nonstandard extension in use (ISO §2023:4.2.10): every binder
    /// site that accepts a construct ISO does not define names it through here, with the register row's id
    /// (<see cref="ExtensionIds"/>), at the one place the construct is accepted. Under <see cref="FlagExtensions"/> it
    /// writes the named warning <see cref="DiagnosticCatalog.NonstandardExtensionUsed"/> (COBOL2894), once per
    /// occurrence, which a strict compilation refuses (<see cref="Frontend.Diagnostics.WarningPromotion"/>); otherwise it keeps the finding
    /// (<see cref="UnreportedExtensions"/>). The row, not the site, says whether the extension is flaggable: §2023:4.2.10
    /// "shall flag only extensions that are syntactically distinguishable", so a row that is not
    /// <see cref="NonstandardExtension.Distinguishable"/> or is only <see cref="ExtensionSupport.RefusedByName"/> is a
    /// defect to name here (and throws, as an unknown id does, a compiler bug, not a user error).</summary>
    /// <param name="id">The row's <see cref="NonstandardExtension.Id"/> (an <see cref="ExtensionIds"/> constant).</param>
    /// <param name="seen">The occurrence as the message should name it ("data item 'X': USAGE COMP-3").</param>
    public void Extension(string id, string seen) => Extension(NonstandardExtensionRegister.Get(id), seen);

    /// <summary><see cref="Extension(string, string)"/> for a caller that already holds the row: the usage funnel,
    /// which finds it by spelling.</summary>
    public void Extension(NonstandardExtension row, string seen)
    {
        if (row.Support != ExtensionSupport.Accepted || !row.Distinguishable)
            throw new InvalidOperationException(
                $"nonstandard extension '{row.Id}' is not an accepted, syntactically distinguishable construct, so "
                + "no binder site may flag it (ISO §2023:4.2.10: the warning mechanism flags only those)");
        // A construct the targeted edition's text defines is no extension there (NonstandardExtension.StandardFrom).
        if (!row.IsExtensionAt(DialectLevel)) return;
        var flag = EditionFlag.Of(row, DialectLevel);
        if (EditionSeverityPolicy.ForExtension(Edition, FlagExtensions) is null)
        {
            if (KeepsReports) _unreportedExtensions.Add(flag);
            return;
        }
        AddWarning(DiagnosticCatalog.NonstandardExtensionUsed.Code, $"{seen} is a nonstandard extension — {row.Display}; "
            + $"from {row.Origin}. {Edition.Cite("ANSI X3.23-1985", "ISO/IEC 1989", y2002: "ISO/IEC 1989", y2014: "ISO/IEC 1989")} does not define it "
            + $"({Edition.Cite("§1985:I.1.5.2.5.2", "§2023:4.2.10", y2002: "§2002:3.1.8", y2014: "§2014:3.2.9")}). Standard form: {row.StandardAt(Edition)} "
            + "(Wise Owl COBOL's conformance statement, section 3.2)", flag);
    }

    private readonly HashSet<EditionFlag> _unreportedExtensions = [];

    /// <summary>The vendor features the program uses that nobody asked a report of: what <c>--flag-extensions</c> would name, each once.</summary>
    internal IReadOnlyCollection<EditionFlag> UnreportedExtensions => _unreportedExtensions;

    /// <summary>The severity seam for removed-construct gating: a construct the targeted edition removed
    /// is an error under strict, a warning (with the pre-removal semantics preserved) under
    /// <see cref="Permissive"/>. Every removed/reserved-word emit site routes its severity decision through
    /// here, never a local strictness test.</summary>
    // This seam also carries documented dialect-leniency gating (e.g. §2023:11.7.3 SR4a
    // redefinition-without-OVERRIDE, 0837: error when strict; warning plus inference of the override by name match
    // under --permissive), not only removed-construct gating: one policy seam, never a
    // parallel Lenient() method or a local Permissive test.
    public void Removed(string code, string message)
    {
        if (Permissive) AddWarningOnce(Record(DiagnosticSeverity.Warning, code, message) with { ToleratedByPermissive = true });
        else AddError(code, message);
    }

    /// <summary>The warning of a form that only <c>--permissive</c> accepts, whose refusal the caller words itself.</summary>
    public void Tolerated(DiagnosticArm arm, params ReadOnlySpan<object?> values) =>
        AddWarningOnce(Record(DiagnosticSeverity.Warning, arm.Descriptor.Code, arm.Render(Edition, values)) with { Descriptor = arm.Descriptor, ToleratedByPermissive = true });

    /// <summary>The one seam for a declined optional/processor-dependent element: every Annex A.3/A.4
    /// facility this implementation does not claim is named through here, at bind, once per occurrence.
    /// <para>The descriptor's <see cref="DiagnosticDescriptor.Severity"/> chooses the disposition, so the
    /// policy lives in the catalogue (where it is documented and drift-tested) and never in a local test at
    /// the site: <see cref="DiagnosticSeverity.Warning"/> ⇒ accept-inert (the facility is additive, the program
    /// compiles, runs, and the facility does nothing: COBOL1778, satisfying §2023:4.2.6 ¶3's
    /// mandatory compile-time warning mechanism for its Annex A.3 element; the descriptor's <c>Annex</c> datum names the licence);
    /// <see cref="DiagnosticSeverity.Error"/> ⇒ refuse (an inert
    /// compile would change the answer, so Annex A.4.1's "shall accept the syntax … only when support … is
    /// claimed" applies to an optional element, and §2023:4.2.6 ¶3's "The implementor is not required to produce
    /// executable code when unsupported processor-dependent language elements are used" to a
    /// processor-dependent one: COBOL1705/1706).</para>
    /// <para>The disposition splits on whether an inert reading exists, not on which annex lists the element, and
    /// that is why there is one method and not two: a facility whose absence leaves every program-visible value
    /// unchanged is accepted-and-named, and one whose absence would change the answer is refused-and-named.
    /// The rule is not "an Annex A.3 processor-dependent facility is accepted-and-warned under §2023:4.2.6,
    /// while an Annex A.4 optional module that is Not claimed is refused".
    /// COBOL0806 is the counterexample: ARITHMETIC IS STANDARD-BINARY is Annex A.3 item 2 and is refused, because an inert
    /// compile would compute by another arithmetic than the one
    /// written. What the annex still decides is the posture
    /// clause the message cites: <see cref="DiagnosticDescriptor.Annex"/> → <c>PostureClause</c>.
    /// Both dispositions are "name the facility, then bind to a no-op or refuse"; only the severity differs, so
    /// the severity lives in the descriptor and every declined site (A.3 and A.4, data surface and statement
    /// surface) calls this, never a local <c>if (severity == …)</c>
    /// and never a second Report/Declined twin.</para>
    /// <para>Not routed through <see cref="Removed"/>: that is the strict/permissive migration seam for
    /// constructs an edition removed. A declined optional element has no pre-removal semantics to preserve, and every
    /// refused decline would REBIND the source to a different construct if it were accepted: an inert FORMAT clause changes
    /// which bytes reach the medium (1705), an inert WRITE FILE writes the wrong record (1706). So <c>--permissive</c>
    /// moves none of them in either direction.</para>
    /// <para><paramref name="seen"/> is the site's naming of which element of the module was written (the
    /// module owns the code, the site owns the spelling); omit it and the descriptor's own
    /// <see cref="DiagnosticDescriptor.Title"/> is the whole message.</para>
    /// <para>A site whose binding depends on the posture (it binds the element inert when accepted and drops it
    /// when refused) asks <see cref="Refuses"/>, the same rule this method applies, and never re-reads the
    /// descriptor's severity itself.</para></summary>
    public void Declined(DiagnosticDescriptor descriptor, string? seen = null)
    {
        // The descriptor's words in the edition in force: at 85 its 1985 ground when it has one, at 2002 and
        // 2014 that edition's posture where it differs from 2023's (a facility 2002 lists as processor-dependent and 2023 makes optional).
        string title = Edition.Cite(descriptor.Title1985 ?? descriptor.Title, descriptor.Title,
            y2002: descriptor.Title2002 ?? descriptor.Title, y2014: descriptor.Title2014 ?? descriptor.Title);
        // The site's naming of the element is stated in the edition in force on its own, so an edition-chosen title beside it
        // (which names that edition's annex) never keeps a 2023 citation of the phrase from reading as the edition's.
        string message = seen is null ? title : $"{Edition.CitingInForce(seen)}: {title}";
        if (Refuses(descriptor)) AddNotProvided(descriptor, message);
        else AddWarning(descriptor, message);
    }

    /// <summary>The one refuse rule for a declined element: an <see cref="DiagnosticSeverity.Error"/> descriptor refuses, and a
    /// <see cref="DiagnosticSeverity.Warning"/> one accepts the element inert. <see cref="Declined"/> reports by it, and a site that must
    /// also bind by the posture (EcNameResolution.Advise: an accepted exception-name resolves, a refused one does not) reads it here,
    /// never the descriptor's severity itself.</summary>
    public bool Refuses(DiagnosticDescriptor descriptor) => descriptor.Severity == DiagnosticSeverity.Error;

    /// <summary>The <see cref="IDiagnosticSink"/> bridge: record a structured <see cref="EditionDiagnostic"/>
    /// as one of this context's diagnostics: an <see cref="DiagnosticSeverity.Error"/>
    /// is recorded as an error (fails the compile), a <see cref="DiagnosticSeverity.Warning"/> as
    /// a warning. This is how the layer-neutral <see cref="Editions.ConstructRegistry.Check"/> reports, each
    /// diagnostic carrying the edition flag the verdict made (<see cref="EditionDiagnostic.Flag"/>).</summary>
    public void Report(in EditionDiagnostic d)
    {
        switch (d.Severity)
        {
            case DiagnosticSeverity.Error:
                AddError(Record(DiagnosticSeverity.Error, d.Code, d.Message, d.Flag) with { RefusedByGate = ConstructRegistry.Find(d.ConstructId) is not null || IntrinsicAvailability.IsWindowCode(d.Code) });
                break;
            case DiagnosticSeverity.Warning: AddWarningOnce(Record(DiagnosticSeverity.Warning, d.Code, d.Message, d.Flag) with { ToleratedByPermissive = d.ToleratedByPermissive }); break;
            default:
                // The binder's records have the two failing / non-failing channels only; EditionSeverityPolicy produces no
                // other severity, so an informational edition diagnostic is a new policy row that must name its channel here.
                throw new System.Diagnostics.UnreachableException($"EditionContext.Report: {d.Code} has severity {d.Severity}, which no binder channel carries");
        }
    }

    /// <summary>The one home of SR14's RANGE, both ends (ISO §2023:13.18.40.3 SR14: "the number of digit positions
    /// described by character-string-1 shall range from 1 through 31"): fewer than one is
    /// <see cref="DiagnosticCatalog.DigitCapacityUnder1"/>, 19-31 digits require COBOL-2002+ (COBOL-85's own limit
    /// is 18, §2023:8.3.3.3.2), more than 31 is invalid at every edition. The lower bound is not the caller's skip
    /// guard (<c>DigitPositions &gt; 0</c>): that would make the exact condition SR14 forbids the condition that skips
    /// its check. The composition validator's SR12 a) (COBOL1934) stops most digit-position-less pictures first
    /// (<c>PIC S</c>, <c>PIC V</c>, a lone <c>$</c>), but not <c>PIC LL EDITING L IS ":"</c>: two simple insertion
    /// character-1 satisfy SR12 a's "at least two occurrences of … character-1" and describe no digit position, so a skip guard
    /// of <c>DigitPositions &gt; 0</c> would exempt it. Here is where SR14 itself refuses it.</summary>
    /// <returns><see langword="true"/> when the count was refused (the error has been reported), so the caller can bind
    /// the entry as the recovery profile it now is.</returns>
    public bool CheckDigitCapacity(int digits, string what)
    {
        if (digits < 1)
        {
            Error(DiagnosticArms.DigitCapacityUnder1.DigitPositionsNumberDigitPositionsNumeric, what, digits);
            return true;
        }
        if (Edition.DigitCapacityFinding(digits) is not { } excess) return false;
        if (excess == DiagnosticCatalog.DigitCapacityOver31)
            Relaxed(Edition.DigitCapacityRelaxation(digits), DiagnosticArms.DigitCapacityOver31.DigitPositions.For(excess).With(what, digits));
        else
            Error(DiagnosticArms.DigitCapacityOver31.DigitPositionsCobol85LimitsFixed.For(excess), what, digits, DialectLevel);
        return !Edition.AcceptsDigits(digits);
    }
}
