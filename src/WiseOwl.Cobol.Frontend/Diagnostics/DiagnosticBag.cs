// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Editions.Diagnostics;

namespace WiseOwl.Cobol.Frontend.Diagnostics;

/// <summary>
/// Collects diagnostics during compilation. Passed through all compiler phases.
/// </summary>
public sealed class DiagnosticBag
{
    private readonly List<Diagnostic> _diagnostics = [];

    public IReadOnlyList<Diagnostic> Diagnostics => _diagnostics;

    /// <summary>The warnings this compilation does not record (<c>--suppress</c>; <see cref="WarningSuppression"/>). Every
    /// way into the bag asks it.</summary>
    public WarningSuppression Suppression { get; init; } = WarningSuppression.None;
    public bool HasErrors => _diagnostics.Exists(d => d.IsError);

    /// <summary>The edition the compilation targets, whose citations every diagnostic recorded here states
    /// (<see cref="Editions.EditionInfo.CitingInForce"/>), or null for a speculative pass's bag, whose diagnostics
    /// reach the compilation's own bag through <see cref="Add"/> or <see cref="AddBeforeEffects"/> and are stated there.</summary>
    public Editions.EditionInfo? Edition { get; init; }

    /// <summary><paramref name="diagnostic"/> citing the edition in force.</summary>
    private Diagnostic InForce(Diagnostic diagnostic) =>
        Edition is { } edition && edition.CitingInForce(diagnostic.Message) is var message && !ReferenceEquals(message, diagnostic.Message)
            ? diagnostic with { Message = message }
            : diagnostic;

    private readonly List<CompileOutputLine> _compileOutput = [];

    /// <summary>What the compilation itself transfers to its operator, in order: the lines the DISPLAY directive writes at
    /// compile time (ISO §2023:7.3.12.4 GR1). Not a diagnostic (a diagnostic names a defect at a position,
    /// and a transferred line is the program's own output) so it travels beside them on the sink every phase already
    /// holds, and the driver hands it to the CLI, which writes each line to the stream it names.</summary>
    public IReadOnlyList<CompileOutputLine> CompileOutput => _compileOutput;

    /// <summary>Transfer one line to <paramref name="stream"/> when the compilation's output is presented.</summary>
    public void Transfer(CompileOutputStream stream, string text) => _compileOutput.Add(new CompileOutputLine(stream, text));

    /// <summary>Carry <paramref name="lines"/> over from another bag (a speculative front-end pass whose result is the
    /// compilation's).</summary>
    public void AddCompileOutput(IEnumerable<CompileOutputLine> lines) => _compileOutput.AddRange(lines);

    /// <summary>Record a diagnostic; <paramref name="flag"/> is the edition flag it is, when it is one (an obsolete or removed
    /// construct's, from <see cref="Editions.ConstructRegistry.VerdictAt"/>).</summary>
    public void Report(string code, DiagnosticSeverity severity, string message,
        SourceLocation location, TextSpan span, Editions.EditionFlag? flag = null, bool toleratedByPermissive = false)
    {
        Add(new Diagnostic(code, severity, message, location, span) { Flag = flag, ToleratedByPermissive = toleratedByPermissive });
    }

    /// <summary>Record the report of construct verdict <paramref name="verdict"/> (<see cref="Editions.ConstructRegistry.VerdictAt"/>)
    /// in words of the reporting stage's own: its severity, its code and its flag are the verdict's.</summary>
    public void Report(Editions.EditionVerdict verdict, string message, SourceLocation location, TextSpan span) =>
        Report(verdict.Code, verdict.Severity, message, location, span, verdict.Flag);

    /// <summary>Report under <paramref name="code"/> what the one policy made of a refusal a relaxed rule may describe
    /// (<see cref="Editions.EditionSeverityPolicy.Judge"/>).</summary>
    public void Report(string code, (DiagnosticSeverity Severity, string Message, Editions.EditionFlag? Flag) judged, SourceLocation location) =>
        Report(code, judged.Severity, judged.Message, location, default, judged.Flag);

    public void ReportError(string code, string message, SourceLocation location, TextSpan span)
    {
        Report(code, DiagnosticSeverity.Error, message, location, span);
    }

    public void ReportWarning(string code, string message, SourceLocation location, TextSpan span)
    {
        Report(code, DiagnosticSeverity.Warning, message, location, span);
    }

    /// <summary>Record <paramref name="diagnostic"/>, unless it is a warning <see cref="Suppression"/> mutes.</summary>
    public void Add(Diagnostic diagnostic)
    {
        if (!Suppression.Mutes(diagnostic)) _diagnostics.Add(InForce(diagnostic));
    }

    /// <summary>
    /// Add <paramref name="causes"/> so that each reads before the first effect it can explain: the first diagnostic that stood
    /// at index <paramref name="from"/> or later when the call began and sits in the same file at or after the cause's own
    /// position. A cause with no such effect is appended. The bag otherwise keeps reports in the order they were made, and the
    /// compilation presents them by position (<see cref="DiagnosticOrder.BySource"/>); this is the one place a diagnosis found after the stage whose failure it explains (a word-character screen that needs the partial
    /// parse tree to know which tokens are words) is put where a reader meets it first. A tie in position puts
    /// the cause first: the cause outranks its effect. Causes that share an effect keep the order given: a
    /// cause is never an effect of another cause of the same call, so its place is decided against the diagnostics the bag held
    /// on entry, never against one this call inserted. Diagnostics of another file are never compared (the positions of two
    /// files do not order), and those before <paramref name="from"/> are never moved past.
    /// </summary>
    public void AddBeforeEffects(IEnumerable<Diagnostic> causes, int from)
    {
        int effectCount = _diagnostics.Count;
        // Each cause's place is an index into the bag as it stood on entry; effectCount means "after every effect".
        var placed = new List<(int At, Diagnostic Cause)>();
        foreach (var cause in causes)
        {
            if (Suppression.Mutes(cause)) continue;
            int at = effectCount;
            for (int i = from; i < effectCount; i++)
            {
                // A diagnostic with no location (none of the front end's: its reporters always name one) orders against nothing.
                if (_diagnostics[i].Location is not { } effect || cause.Location is not { } own) continue;
                if (effect.FileName == own.FileName
                    && (effect.Line, effect.Column).CompareTo((own.Line, own.Column)) >= 0)
                {
                    at = i;
                    break;
                }
            }
            placed.Add((at, InForce(cause)));
        }
        if (placed.Count == 0) return;

        // OrderBy is stable: causes that share a place stay in the order given.
        var byPlace = placed.OrderBy(p => p.At).ToList();
        var merged = new List<Diagnostic>(effectCount + byPlace.Count);
        for (int i = 0; i < from; i++) merged.Add(_diagnostics[i]);
        int next = 0;
        for (int i = from; i < effectCount; i++)
        {
            while (next < byPlace.Count && byPlace[next].At == i) merged.Add(byPlace[next++].Cause);
            merged.Add(_diagnostics[i]);
        }
        while (next < byPlace.Count) merged.Add(byPlace[next++].Cause);
        _diagnostics.Clear();
        _diagnostics.AddRange(merged);
    }

    /// <summary>Move the diagnostics at index <paramref name="tailStart"/> and after (reported last) to stand at index
    /// <paramref name="to"/> (at or before <paramref name="tailStart"/>), in their order: a gate whose answer waited on a later
    /// stage reads where the stage that found the text would have reported it.</summary>
    public void MoveTail(int tailStart, int to)
    {
        var tail = _diagnostics.GetRange(tailStart, _diagnostics.Count - tailStart);
        _diagnostics.RemoveRange(tailStart, tail.Count);
        _diagnostics.InsertRange(to, tail);
    }

    /// <summary>
    /// Report a frontend descriptor's diagnostic, an error (<see cref="DiagnosticDescriptor"/> says why every one is), with its
    /// message composed by <see cref="DiagnosticDescriptor.Format"/> from <paramref name="args"/>.
    /// </summary>
    public void Report(DiagnosticDescriptor descriptor, SourceLocation location, TextSpan span,
        params object[] args)
        => Add(new Diagnostic(descriptor.Code, DiagnosticSeverity.Error, descriptor.Format(args), location, span));
}
