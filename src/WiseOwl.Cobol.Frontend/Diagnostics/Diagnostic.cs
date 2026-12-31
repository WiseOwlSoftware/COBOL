// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Editions.Diagnostics;

namespace WiseOwl.Cobol.Frontend.Diagnostics;

/// <summary>
/// A compiler diagnostic (error, warning, or informational message): the one record of a diagnostic, for every phase that
/// reports one, the front end's (<see cref="DiagnosticBag"/>), the binder's (<c>EditionContext</c>)
/// and a code-generation backend's (the seam's <c>BackendArtifact.Diagnostics</c>).
/// </summary>
/// <param name="Code">The diagnostic's code (<c>COBOL0001</c>; a backend's own identifier, such as Roslyn's <c>CS0103</c>), or empty for a
/// fault of the command line or of the host (<see cref="OfTheHost"/>).</param>
/// <param name="Severity">Error, warning or information.</param>
/// <param name="Message">The diagnostic's text. A character a reader cannot see is written in it as its code (<see cref="VisibleText"/>), whoever composed the
/// text and whatever source it quotes.</param>
/// <param name="Location">Where it lies: the file, physical line and column the user edits, or <see langword="null"/> for a
/// back end's diagnostic about the output as a whole (a file it could not write). The front end's and the binder's always have one.</param>
/// <param name="Span">The span of the offending text in the text that was read, where the reporter knows it.</param>
public sealed record Diagnostic(
    string Code,
    DiagnosticSeverity Severity,
    string Message,
    SourceLocation? Location,
    TextSpan Span)
{
    /// <summary>The diagnostic's text, every character of it visible (<see cref="VisibleText"/>).</summary>
    public string Message { get; init => field = VisibleText.Of(value); } = VisibleText.Of(Message);

    /// <summary>The edition flag this diagnostic is (an obsolete or removed construct, a nonstandard extension in use), stamped
    /// where the flag is raised (<see cref="EditionFlag"/>), or null for any other diagnostic. It
    /// is part of the record, never of its line: <see cref="Render"/> prints the code and the message alone.</summary>
    public EditionFlag? Flag { get; init; }

    /// <summary>Is this a warning only because the compilation is <c>--permissive</c>, of something no <see cref="Flag"/> names? Part of the record, never of
    /// its line.</summary>
    public bool ToleratedByPermissive { get; init; }

    /// <summary>The name of the nonstandard use this diagnostic reports, which <c>--strict</c> refuses: the construct of its <see cref="Flag"/>, or the code of
    /// one that only <c>--permissive</c> accepts. Null for a diagnostic of any other matter.</summary>
    public string? NonstandardUse => Flag is { IsNonstandard: true } flag ? flag.Construct : ToleratedByPermissive ? Code : null;

    /// <summary>Is this the edition gate's refusal of a construct the targeted edition lacks or removed
    /// (<see cref="Editions.ConstructRegistry.Check"/>), whatever code the construct's row gives it? Part of the record, never of its line.</summary>
    public bool RefusedByGate { get; init; }

    /// <summary>Does this diagnostic say that Wise Owl COBOL does not provide a facility? It states a fact of the implementation, and no edition's rule.
    /// Part of the record, never of its line.</summary>
    public bool StatesNotProvided { get; init; }

    /// <summary>The catalog descriptor this diagnostic was reported by, when its site reported it by one: the stable
    /// identity (<see cref="Editions.Diagnostics.DiagnosticDescriptor.Id"/>) and family key that <see cref="WarningSuppression"/> names
    /// beside the code, which several descriptors share. Null for a diagnostic reported by its code alone. Like <see cref="Flag"/>, part
    /// of the record and never of its line.</summary>
    public Editions.Diagnostics.DiagnosticDescriptor? Descriptor { get; init; }

    public bool IsError => Severity == DiagnosticSeverity.Error;

    /// <summary>An error of the compilation's command line or host and not of its source (a source file that is not there, an output
    /// the host refused to write): it has no code and names no source, and its line is <paramref name="message"/> alone.</summary>
    public static Diagnostic OfTheHost(string message) => new("", DiagnosticSeverity.Error, message, null, default);

    /// <summary>A warning about the command line, which names no source.</summary>
    public static Diagnostic OfTheCommandLine(string message) => new("", DiagnosticSeverity.Warning, message, null, default);

    /// <summary>Is this a fault of the command line or of the host (<see cref="OfTheHost"/>, <see cref="OfTheCommandLine"/>), and so nothing a source listing reports?</summary>
    public bool IsOfTheHost => Code.Length == 0;

    public override string ToString() => Render(Location, Severity, Code, Message);

    /// <summary>The one text of a diagnostic line: <c>file(line,col): error CODE: message</c>, or <c>error CODE: message</c>
    /// for a diagnostic that names no source position, or the message alone for one with no code (<see cref="OfTheHost"/>).</summary>
    public static string Render(SourceLocation? location, DiagnosticSeverity severity, string code, string message)
    {
        if (code.Length == 0) return severity is DiagnosticSeverity.Error ? message : $"{SeverityWord(severity)}: {message}";
        string sev = SeverityWord(severity);
        return location is { } at ? $"{at}: {sev} {code}: {message}" : $"{sev} {code}: {message}";
    }

    /// <summary>The one word a severity is printed as on a diagnostic line. The source listing, which references no compiler
    /// assembly, prints the same words (<c>TextListingRenderer.SeverityWord</c>), and <c>DiagnosticRecordsTests</c> holds the two
    /// equal for every severity.</summary>
    public static string SeverityWord(DiagnosticSeverity severity) => severity switch
    {
        DiagnosticSeverity.Error => "error",
        DiagnosticSeverity.Warning => "warning",
        DiagnosticSeverity.Info => "info",
        _ => throw new ArgumentOutOfRangeException(nameof(severity), severity, "a severity with no word"),
    };
}
