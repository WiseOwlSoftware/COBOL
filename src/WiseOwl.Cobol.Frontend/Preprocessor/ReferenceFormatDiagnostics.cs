// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Text;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Frontend.Preprocessor;

/// <summary>
/// The per-COMPILATION diagnostics of reference format, the ones only the §2023:6.5 logical conversion can raise, because
/// only it sees the indicator area and the line boundaries: the edition gates of the fixed-form continuation mechanism
/// (registry rows <c>col7-continuation-obsolete-2023</c> / <c>fixed-form-word-continuation-removed-2023</c>), of the
/// floating comment indicator (<c>floating-comment-indicator-2002</c>), of the floating literal continuation indicator
/// (<c>floating-literal-continuation-2002</c>), of the debugging line (<c>debugging-line-removed-2014</c>) and of the
/// <c>&gt;&gt;SOURCE</c> directive, and the syntax rules of §2023:6.2.3.2 and §2023:6.3.5 on literal continuation. The edition
/// metadata stays registry-canonical, and the strict/permissive decision is the one <see cref="EditionSeverityPolicy"/>
/// (removed = error strict / warning permissive, obsolete = warning always; never a local
/// <c>if(permissive)</c>).
/// <para>One instance serves the whole compilation (the main source and every copybook, which is library text read
/// by the same §2023:6.5 walker) so a once-per-compilation gate fires once, not once per file. The file
/// is therefore an argument of each report, never state of the instance.</para>
/// </summary>
public sealed class ReferenceFormatDiagnostics(int dialectLevel, bool permissive, DiagnosticBag diagnostics,
    CompatibilityMode compatibility = CompatibilityMode.None)
{
    private bool _col7Flagged, _wordFlagged, _characterStringFlagged, _floatingCommentFlagged, _floatingContinuationFlagged, _debuggingLineFlagged,
        _floatingDebuggingFlagged, _hiddenDebuggingSectionFlagged;

    /// <summary>The debugging lines (physical file and line) the §2023:6.5 walk passed over because a literal awaited its
    /// continuation: comment lines when their source unit says no WITH DEBUGGING MODE, which is not known
    /// until the whole text is read, and then <see cref="OnSourceDebuggingLines"/> reports the ones it turns out are source.</summary>
    private readonly Dictionary<SourceOrigin, int> _debuggingLinesBetweenLiteralParts = [];   // each line's indicator column

    /// <summary>The floating comment indicators <see cref="SurvivingFloatingComments"/> found in the text the text stages finished
    /// with, held until <see cref="ReportSurvivingFloatingComments"/> learns which lines the program compiles as
    /// comment.</summary>
    private readonly List<SurvivingFloatingComment> _survivingFloatingComments = [];

    /// <summary>One <c>*&gt;</c> that survived the text stages: the line of the text the lexer reads it on (what the debugging
    /// comment treatment is decided in), where the source wrote it, and whether a character stands directly before it.</summary>
    internal readonly record struct SurvivingFloatingComment(int TextLine, string File, int Line, int Column, bool Unseparated);

    private EditionInfo Edition => EditionInfo.Of(dialectLevel, permissive, compatibility);

    /// <summary>Whether the edition has compiler directive lines (<see cref="EditionInfo.HasCompilerDirectives"/>), which decides
    /// whether a line that begins <c>&gt;&gt;</c> is a directive line or text.</summary>
    public bool HasCompilerDirectives => Edition.HasCompilerDirectives;

    private static Common.SourceLocation At(string file, int line, int column = 0) =>
        new SourceOrigin(file, line).ToLocation(column);

    /// <summary>Whether the floating comment indicator <c>*&gt;</c> is a comment in FIXED form at this edition: it is a
    /// COBOL-2002 introduction (row <c>floating-comment-indicator-2002</c>), and COBOL-85 has no such indicator,
    /// <c>*&gt;</c> there is "Any other sequence of contiguous COBOL characters except comment lines and the word 'COPY'"
    /// (§1985:III, "Text-word"), an ordinary text-word of the text COPY and REPLACE read. Free form is
    /// itself a 2002 introduction, reached below 2002 only by the documented <c>--source-format free</c> extension, whose
    /// one comment is the floating one, so it always reads it (<see cref="LogicalLineBuilder"/>).
    /// The one answer to the question, asked by the §2023:6.5 conversion that removes comments.</summary>
    public bool FixedFormReadsFloatingComments => ConstructRegistry.IsAvailable(Edition, Constructs.FloatingCommentIndicator2002);

    /// <summary>The CBL and PROCESS lines of a source text (<see cref="CompilerOptionLines"/>): one warning for all of them, at the first, naming the
    /// <paramref name="options"/> that change what a correct program does apart from the rest.</summary>
    internal void OnCompilerOptionLines(string file, int line, int column, IReadOnlyList<string> options)
    {
        var results = options.Where(CompilerOptionLines.MayChangeResults).ToList();
        string others = string.Join(", ", options.Where(static o => !CompilerOptionLines.MayChangeResults(o)));
        var message = results.Count == 0
            ? DiagnosticArms.CompilerOptionsIgnored.AllAreHarmless.With(options.Count == 0 ? "none is named" : others)
            : DiagnosticArms.CompilerOptionsIgnored.SomeMayChangeResults.With(string.Join(", ", results),
                others.Length == 0 ? "" : $" The others change nothing of what it does: {others}.");
        diagnostics.ReportWarning(message.Descriptor.Code, message.In(Edition), At(file, line, column), default);
    }

    /// <summary>Micro Focus' $SET lines of a text (<see cref="CompilerOptionLines.SetLinesIn"/>): one warning for the <paramref name="options"/> that are ignored.</summary>
    internal void OnSetOptionLines(string file, int line, int column, IReadOnlyList<string> options)
    {
        var results = options.Where(CompilerOptionLines.SetMayChangeResults).ToList();
        string others = string.Join(", ", options.Where(static o => !CompilerOptionLines.SetMayChangeResults(o)));
        var message = results.Count == 0
            ? DiagnosticArms.CompilerOptionsIgnored.AllSetOptionsAreHarmless.With(others)
            : DiagnosticArms.CompilerOptionsIgnored.SomeSetOptionsMayChangeResults.With(string.Join(", ", results),
                others.Length == 0 ? "" : $" The others change nothing of what it does: {others}.");
        diagnostics.ReportWarning(message.Descriptor.Code, message.In(Edition), At(file, line, column), default);
    }

    /// <summary>A floating comment indicator in program text (§2023:6.2.3.1): a COBOL-2002 introduction, so COBOL-85
    /// source has none (row <c>floating-comment-indicator-2002</c>). Gated once per compilation, at its first use.</summary>
    public void OnFloatingComment(string file, int line, int column)
        => GateOnce(ref _floatingCommentFlagged, Constructs.FloatingCommentIndicator2002, file, line, column);

    /// <summary>A COBOL-85 <c>*&gt;</c> that survived COPY, REPLACE and the directive stages into the text the lexer reads
    /// (<see cref="SurvivingFloatingComments"/>). It is held, not reported: whether it is program text is decided later, by
    /// <c>DebuggingLineRewriter</c>, which makes a debugging section's and a debugging line's text comment when no WITH
    /// DEBUGGING MODE applies (§1985:XV.2.1.3 GR2, §1985:VI.4.3.4 GR5), and a comment line may hold any character
    /// (§1985:III, "Comment Line").</summary>
    internal void NoteSurvivingFloatingComment(SurvivingFloatingComment comment) => _survivingFloatingComments.Add(comment);

    /// <summary>The COBOL-2002 introduction gate (<see cref="OnFloatingComment"/>, and COBOL2495 for an unseparated one), asked of
    /// every noted <c>*&gt;</c> that is program text: every one not on a line in <paramref name="commentTextLines"/>, the lines
    /// of the text <c>DebuggingLineRewriter</c> made comment. The reports stand at index <paramref name="placeAt"/> of the bag,
    /// where the lex and parse that ran since reported nothing yet: the text stages found the indicator, so it reads before
    /// the lexer's and the parser's own reports.</summary>
    internal void ReportSurvivingFloatingComments(IReadOnlySet<int> commentTextLines, int placeAt)
    {
        int reported = diagnostics.Diagnostics.Count;
        foreach (var c in _survivingFloatingComments)
        {
            if (commentTextLines.Contains(c.TextLine)) continue;
            OnFloatingComment(c.File, c.Line, c.Column);
            if (c.Unseparated) OnUnseparatedFloatingComment(c.File, c.Line, c.Column);
        }
        diagnostics.MoveTail(reported, placeAt);
    }

    /// <summary>Whether <see cref="ReportSurvivingFloatingComments"/> will report an ERROR for the same <paramref name="commentTextLines"/>:
    /// a noted <c>*&gt;</c> exists only where the edition has no such indicator (row <c>floating-comment-indicator-2002</c>
    /// NotYetIntroduced, always an error), so any one that is program text is. Asked before the lex and parse finish, whose
    /// word-character screen runs only for a compilation the binder will not see.</summary>
    internal bool HasProgramTextFloatingComment(IReadOnlySet<int> commentTextLines)
        => _survivingFloatingComments.Any(c => !commentTextLines.Contains(c.TextLine));

    /// <summary>A floating literal continuation indicator (§2023:6.2.3.1, §2023:6.5 GR4): introduced with the floating
    /// indicators at COBOL-2002 (row <c>floating-literal-continuation-2002</c>). Gated once per compilation, at its
    /// first use, in either reference format.</summary>
    public void OnFloatingLiteralContinuation(string file, int line, int column)
        => GateOnce(ref _floatingContinuationFlagged, Constructs.FloatingLiteralContinuation2002, file, line, column);

    /// <summary>A fixed-form debugging line (indicator <c>D</c>): §2023:6.2.2 lists no such indicator at COBOL-2023; the
    /// facility is obsolete at 2002 and removed at 2014 (row
    /// <c>debugging-line-removed-2014</c>). Gated once per compilation, at its first use.</summary>
    public void OnDebuggingLine(string file, int line)
        => GateOnce(ref _debuggingLineFlagged, Constructs.DebuggingLineRemoved2014, file, line, FixedFormLine.IndicatorColumn);

    /// <summary>A USE FOR DEBUGGING section that the source unit's lack of WITH DEBUGGING MODE makes comment (§1985:XV.2.1.3 GR2:
    /// "compiled as if they were comment lines"): no parse or bind sees it, yet the program holds the obsolete Debug module's declarative
    /// (§1985:p.XVII-86 (obsolete list item 18); row <c>use-for-debugging-removed-2002</c>). Gated once per compilation, at its first.</summary>
    public void OnHiddenDebuggingSection(string file, int line, int column)
        => GateOnce(ref _hiddenDebuggingSectionFlagged, Constructs.UseForDebuggingRemoved2002, file, line, column);

    /// <summary>A line with the 2002 floating debugging indicator <c>&gt;&gt;D</c> (clause 6.1.2), in either reference format:
    /// the same obsolete-at-2002, removed-at-2014 facility as the fixed indicator, but introduced with the floating
    /// indicators at 2002 (row <c>floating-debugging-indicator-2002</c>). Gated once per compilation, at
    /// its first use, at the indicator's column.</summary>
    public void OnFloatingDebuggingLine(string file, int line, int column)
        => GateOnce(ref _floatingDebuggingFlagged, Constructs.FloatingDebuggingIndicator2002, file, line, column);

    /// <summary>2002 clause 6.1.2.1 SR8: COBOL5770: the floating debugging indicator on a line that holds a fixed debugging
    /// indicator or a fixed continuation indicator. A 2002 rule: a COBOL-85 program has no floating debugging indicator,
    /// so its D line is a comment line and <c>&gt;&gt;D</c> is commentary text, never refused. Where the edition's gate refuses the indicator
    /// itself (COBOL-2014 and COBOL-2023, which have none) that report stands alone; under <c>--permissive</c> the indicator keeps its 2002
    /// meaning, this rule with it.</summary>
    public void OnFloatingDebuggingOnFixedIndicator(string file, int line, int column)
    {
        if (ConstructRegistry.GateErrorCodeAt(Edition, Constructs.FloatingDebuggingIndicator2002) is not null) return;
        diagnostics.ReportError(Editions.Diagnostics.DiagnosticCatalog.FloatingDebuggingOnFixedIndicator.Code,
            "a floating debugging indicator (>>D) shall not be specified on a line that contains a fixed debugging "
            + "indicator or a fixed continuation indicator (ISO §2002:6.1.2.1 SR8)", At(file, line, column), default);
    }

    /// <summary>ISO/IEC 1989:2002 clause 7.2.2 SR8 d), COBOL8092: a compiler directive written on a debugging line, reported at
    /// the directive indicator. A 2002 rule: the 2014 and 2023 texts have no debugging line to forbid it on, and COBOL-85 has no
    /// directive.</summary>
    public void OnDirectiveOnDebuggingLine(string file, int line, int column)
    {
        // The debugging line is obsolete (in force, warned) only in the 2002 window of the debugging-indicator row, the one edition
        // whose text carries SR8 d): the registry answers it, so no edition year is compared here.
        if (ConstructRegistry.VerdictAt(Edition, Constructs.FloatingDebuggingIndicator2002) is not { Availability: ConstructAvailability.Obsolete }) return;
        diagnostics.ReportError(Editions.Diagnostics.DiagnosticCatalog.DirectiveOnDebuggingLine.Code,
            "a compiler directive shall not be specified on a debugging line (ISO §2002:7.2.2 SR8 d)",
            At(file, line, column), default);
    }

    /// <summary>Whether the edition resolves the continuation of a literal before a debugging line can have the characteristics of a
    /// comment line: COBOL-2002's logical conversion (§2002:6.4 p1; §2002:6.2.7 p3), and the later editions, which have the conversion and
    /// no debugging line. COBOL-85 has no logical conversion.</summary>
    [EditionDerived]
    public bool ContinuationPrecedesDebuggingMode => Edition.HasLogicalConversion;

    /// <summary>COBOL3473 where <see cref="ContinuationPrecedesDebuggingMode"/>: a debugging line between the parts of a continued literal,
    /// refused whatever its unit's WITH DEBUGGING MODE says, at its indicator.</summary>
    public void OnDebuggingLineBetweenLiteralParts(string file, int line, int indicatorColumn, bool fixedForm)
        => diagnostics.ReportError(Editions.Diagnostics.DiagnosticCatalog.DebuggingLineBetweenLiteralParts.Code,
            "a debugging line (indicator D or >>D) shall not stand between the parts of a continued literal, with or without WITH "
            + "DEBUGGING MODE: only comment lines and blank lines may ("
            + (fixedForm ? Edition.CiteRuleFrom2002("§2002:6.2.4 p8", "§2023:6.3.5 p7", y2014: "§2014:6.3.4 p8")
                : Edition.CiteRuleFrom2002("§2002:6.3.1 p4", "§2023:6.4.2", y2014: "§2014:6.4.1"))
            + Edition.CiteFrom2002(
                "), and the parts of a literal are joined (ISO §2002:6.4 p1) before a debugging line has the characteristics of a comment line "
                    + (fixedForm ? "(ISO §2002:6.2.7 p3)" : "(ISO §2002:6.3.4 p3)"),
                ")", y2014: ")")
            + ". Write the debugging line before the literal or after it",
            At(file, line, indicatorColumn), default);

    /// <summary>A debugging line written between the parts of a continued literal, passed over by the logical conversion
    /// as it would a comment line. Whether it is one is decided later, per source unit, by
    /// <c>DebuggingLineRewriter</c>; <see cref="OnSourceDebuggingLines"/> reports it if the unit's mode makes it source.</summary>
    public void NoteDebuggingLineBetweenLiteralParts(string file, int line, int indicatorColumn)
        => _debuggingLinesBetweenLiteralParts[new SourceOrigin(file, line)] = indicatorColumn;

    /// <summary>§2023:6.3.5 p7 - COBOL3473: every debugging line in <paramref name="sourceLines"/> (the origins of the lines
    /// <c>DebuggingLineRewriter</c> kept as source) that stands between the parts of a continued literal. Only a comment
    /// line or a blank line may; a source line there is what GnuCOBOL rejects with -fdebugging-line ("continuation
    /// character expected"). Reported at the line's indicator.</summary>
    public void OnSourceDebuggingLines(IEnumerable<SourceOrigin> sourceLines)
    {
        foreach (var origin in sourceLines)
            if (_debuggingLinesBetweenLiteralParts.TryGetValue(origin, out int indicatorColumn))
                diagnostics.ReportError(Editions.Diagnostics.DiagnosticCatalog.DebuggingLineBetweenLiteralParts.Code,
                    "a debugging line (indicator D or >>D) is source under WITH DEBUGGING MODE, and a source line shall not stand "
                    + "between the parts of a continued literal: only comment lines and blank lines may ("
                    + Edition.CiteRule("§1985:IV.7.2.2", "§2023:6.3.5 p7", y2002: "§2002:6.2.4 p8", y2014: "§2014:6.3.4 p8") + ")",
                    At(origin.File, origin.Line, indicatorColumn), default);
    }

    /// <summary>A fixed-form continuation line (a hyphen in the indicator area) whose text begins in area A:
    /// X3.23-1985 continues an entry in area B and requires "Area A of a continuation line [to] be
    /// blank"; ISO/IEC 1989:2002 removed the areas (§2023:6.3.1), so it is the <c>fixed-form-text-in-area-a-2002</c> row's
    /// text-in-area-A rule applied to the one line the area pass cannot place by a token (a continued literal's tail
    /// is no token's start). Every such line is reported, at the first character of its text.</summary>
    public void OnContinuationTextInAreaA(string file, int line, int column)
        => ConstructRegistry.Check(Edition, new BagSink(diagnostics, At(file, line, column)), Constructs.FixedFormTextInAreaA2002,
            "text of a continuation line (a hyphen in column 7) that begins in area A");

    private void GateOnce(ref bool flagged, string constructId, string file, int line, int column)
    {
        if (flagged) return;
        flagged = true;
        var row = ConstructRegistry.Find(constructId)!;
        ConstructRegistry.Check(Edition, new BagSink(diagnostics, At(file, line, column)), row.Id, row.Display);
    }

    /// <summary>A syntax rule of the floating indicators, whose numbers every edition that has them shares.</summary>
    private string Floating(string rule) => Edition.CiteRuleFrom2002($"§2002:6.1.2.1 {rule}", $"§2023:6.2.3.2 {rule}", y2014: $"§2014:6.2.2.1 {rule}");

    /// <summary>§2023:6.2.3.2 SR2: "The floating comment indicator of an inline comment shall be preceded by a
    /// separator space": COBOL2495. The text from the indicator on is still taken as the comment.</summary>
    public void OnUnseparatedFloatingComment(string file, int line, int column)
        => diagnostics.Report(Editions.Diagnostics.DiagnosticCatalog.FloatingCommentNotSeparated.Code,
            EditionSeverityPolicy.For(RelaxedRules.CommentWithoutSpace, Edition), EditionSeverityPolicy.Words(RelaxedRules.CommentWithoutSpace, Edition,
            $"the floating comment indicator *> shall be preceded by a separator space ({Floating("SR2")}); write a "
            + "space before it"), At(file, line, column), default);

    /// <summary>§1985:IV.2.1.6: "The separator period, when used in the formats, has the status of a required word": COBOL7166,
    /// for a fixed-form comment-entry paragraph header (AUTHOR, INSTALLATION, DATE-WRITTEN, DATE-COMPILED, SECURITY) with no
    /// separator period after the word.</summary>
    public void OnCommentEntryHeaderWithoutPeriod(string file, int line, int column, string word)
        => diagnostics.Report(Editions.Diagnostics.DiagnosticCatalog.CommentEntryHeaderWithoutPeriod.Code,
            EditionSeverityPolicy.For(RelaxedRules.CommentEntryHeaderWithoutPeriod, Edition), EditionSeverityPolicy.Words(RelaxedRules.CommentEntryHeaderWithoutPeriod, Edition,
            $"the paragraph header {word.ToUpperInvariant()} has no separator period; a paragraph header is a reserved word followed by "
            + "the separator period (§1985:IV.2.1.6)"), At(file, line, column), default);

    /// <summary>§1985:VI.3.2.1.2 SR1 (and §1985:VI.3.4.3 SR1 for DATE-COMPILED): "The continuation of the comment-entry by
    /// the use of the hyphen in the indicator area is not permitted", COBOL7165, for the continuation line of a comment-entry.
    /// The line is still discarded with the rest of the entry.</summary>
    public void OnCommentEntryContinued(string file, int line)
        => diagnostics.ReportError(Editions.Diagnostics.DiagnosticCatalog.CommentEntryContinued.Code,
            "a comment-entry is continued by a hyphen in the indicator area; the continuation of a comment-entry by the hyphen "
            + "is not permitted, the entry may be contained on one or more lines (§1985:VI.3.2.1.2 SR1)",
            At(file, line, FixedFormLine.IndicatorColumn), default);

    /// <summary>§2023:6.2.3.2 SR3: "All the characters forming a multiple-character floating indicator shall be
    /// specified on the same line": COBOL2496, for a continuation line that completes one begun at the end of
    /// the latest logical line.</summary>
    public void OnSplitFloatingIndicator(string file, int line, string indicator)
        => diagnostics.ReportError(Editions.Diagnostics.DiagnosticCatalog.FloatingIndicatorSplit.Code,
            $"the floating indicator {indicator} is split across a continued line and its continuation line; all the "
            + "characters of a multiple-character floating indicator shall be on the same line (ISO §2023:6.2.3.2 SR3)",
            At(file, line, FixedFormLine.IndicatorColumn), default);

    /// <summary>Whether the edition has the invocation operator <c>::</c> (§2002:8.7.4), a COBOL-2002 introduction: at COBOL-85 two
    /// contiguous colons are two separators.</summary>
    public bool HasInvocationOperator => ConstructRegistry.IsAvailable(Edition, Constructs.InlineMethodInvocation2002);

    /// <summary>§2023:6.3.5 p6: COBOL2688: a continuation line completes a multiple-character separator or invocation
    /// operator (<c>==</c>, <c>::</c>, an opening delimiter such as <c>X"</c>) begun at the end of the latest logical line. COBOL-85 states it of the one such
    /// separator it has, the pseudo-text delimiter, in §1985:IV.7.2.2.</summary>
    public void OnSplitSeparator(string file, int line, string token)
        => diagnostics.ReportError(Editions.Diagnostics.DiagnosticCatalog.MultipleCharacterTokenSplit.Code,
            $"{token} is split across a continued line and its continuation line; "
            + Edition.Cite(
                "both characters composing the separator '==' must be on the same line (§1985:IV.7.2.2)",
                "all the characters of a multiple-character separator or operator shall be on the same line (ISO §2023:6.3.5 p6)",
                y2002: "all the characters of a multiple-character separator or operator shall be on the same line (ISO §2002:6.2.4 p7)",
                y2014: "all the characters of a multiple-character separator or operator shall be on the same line (ISO §2014:6.3.4 p7)"),
            At(file, line, FixedFormLine.IndicatorColumn), default);

    /// <summary>§2023:6.2.3.2 SR6 / §2023:6.3.5 p4 / §2023:6.4.2, COBOL2684: the first nonblank character of a literal's
    /// continuation line is not the quotation symbol of its opening delimiter.</summary>
    public void OnContinuationQuote(string file, int line, int column, char quote)
        => diagnostics.ReportError(Editions.Diagnostics.DiagnosticCatalog.LiteralContinuationQuote.Code,
            $"the first nonblank character of a continuation line of a literal shall be {QuoteName(quote)}, the quotation "
            + $"symbol used in the literal's opening delimiter ({Edition.CiteRule("§1985:IV.7.2.2", "§2023:6.2.3.2 SR6",
                y2002: "§2002:6.1.2.1 SR6",
                y2014: "§2014:6.2.2.1 SR6")})", At(file, line, column), default);

    /// <summary>§2023:6.3.6 / §2023:6.3.5 p4: COBOL2684 for the continuation line of a literal that holds the fixed continuation
    /// indicator and nothing else: the hyphen keeps it from being a blank line, and it has no quotation symbol.</summary>
    public void OnContinuationWithoutQuote(string file, int line, char quote)
        => diagnostics.ReportError(Editions.Diagnostics.DiagnosticCatalog.LiteralContinuationQuote.Code,
            "the hyphen in the indicator area makes this line the continuation line of a literal, for a blank line holds only spaces "
            + $"from margin C to margin R ({Edition.CiteRule("§1985:IV.7.2.3", "§2023:6.3.6", y2002: "§2002:6.2.5 p1", y2014: "§2014:6.3.5 p1")}), and "
            + $"nothing follows the hyphen; the first nonblank character of a continuation line of a literal shall be {QuoteName(quote)}, the "
            + $"quotation symbol used in the literal's opening delimiter ({Edition.CiteRule("§1985:IV.7.2.2", "§2023:6.2.3.2 SR6",
                y2002: "§2002:6.1.2.1 SR6",
                y2014: "§2014:6.2.2.1 SR6")})", At(file, line, FixedFormLine.IndicatorColumn), default);

    /// <summary>§2023:6.3.5 p5: COBOL2685: a national literal continued by the fixed continuation indicator.</summary>
    public void OnNationalFixedContinuation(string file, int line)
        => diagnostics.ReportError(Editions.Diagnostics.DiagnosticCatalog.NationalLiteralFixedContinuation.Code,
            "a national literal may be continued only with a floating literal continuation indicator, not the fixed "
            + $"continuation indicator ({Edition.CiteRuleFrom2002("§2002:6.2.4 p6", "§2023:6.3.5 p5", y2014: "§2014:6.3.4 p6")})", At(file, line, FixedFormLine.IndicatorColumn), default);

    /// <summary>§2023:6.2.3.2 SR5: COBOL2686: a floating literal continuation indicator on a line whose fixed continuation
    /// indicator continues a literal.</summary>
    public void OnFloatingOnFixedContinuation(string file, int line, int column)
        => diagnostics.ReportError(Editions.Diagnostics.DiagnosticCatalog.FloatingContinuationOnFixedContinuation.Code,
            "a floating literal continuation indicator shall not be specified on a line that contains a fixed literal "
            + $"continuation indicator ({Floating("SR5")})", At(file, line, column), default);

    /// <summary>§2023:6.2.3.2 SR4: COBOL2687: a literal continued with both forms of continuation.</summary>
    public void OnTwoContinuationForms(string file, int line, int column)
        => diagnostics.ReportError(Editions.Diagnostics.DiagnosticCatalog.LiteralContinuedTwoForms.Code,
            "a literal shall not be continued with more than one form of continuation: the fixed indicator and the "
            + $"floating indicator are both used on it ({Floating("SR4")})", At(file, line, column), default);

    /// <summary>§2023:6.3.7.3 / §2023:6.4.4.3: COBOL2689: an inline comment on a line that holds a floating literal
    /// continuation indicator.</summary>
    public void OnCommentAfterFloatingContinuation(string file, int line, int column)
        => diagnostics.ReportError(Editions.Diagnostics.DiagnosticCatalog.FloatingContinuationComment.Code,
            "an inline comment shall not be written on a line that contains a floating literal continuation indicator "
            + $"({Edition.CiteRuleFrom2002("§2002:6.2.6.2, §2002:6.3.3.2", "§2023:6.3.7.3, §2023:6.4.4.3", y2014: "§2014:6.3.6.2, §2014:6.4.3.2")})", At(file, line, column), default);

    /// <summary>§2023:6.4.2: COBOL2690: the continued line or a continuation line of a literal holds no literal
    /// content.</summary>
    public void OnEmptyLiteralPart(string file, int line, int column)
        => diagnostics.ReportError(Editions.Diagnostics.DiagnosticCatalog.LiteralContinuationPartEmpty.Code,
            "at least one character of the literal content shall be specified on the continued line and on each "
            + $"continuation line ({Edition.CiteRuleFrom2002("§2002:6.3.1", "§2023:6.4.2", y2014: "§2014:6.4.1")})", At(file, line, column), default);

    /// <summary>§2023:7.3.3 SR2: COBOL2691: a compiler directive written after program text on its line.</summary>
    public void OnDirectiveAfterProgramText(string file, int line, int column)
        => diagnostics.ReportError(Editions.Diagnostics.DiagnosticCatalog.DirectiveAfterProgramText.Code,
            "a compiler directive shall be preceded only by zero, one, or more space characters; write it on a line of "
            + $"its own ({Edition.CiteRuleFrom2002("§2002:7.2.2 SR2", "§2023:7.3.3 SR2", y2014: "§2014:7.3.2 SR2")})", At(file, line, column), default);

    /// <summary>§2023:7.3.3 SR1: COBOL2696: a continuation line (a fixed-form hyphen in column 7, or the line after a
    /// floating literal continuation indicator) follows a compiler directive line. It is not joined: the directive
    /// stays what its own line says, and the continuation line is dropped.</summary>
    public void OnDirectiveContinued(string file, int line, int column)
        => diagnostics.ReportError(Editions.Diagnostics.DiagnosticCatalog.DirectiveContinued.Code,
            "this line continues the compiler directive on the line above; a compiler directive shall be specified on "
            + $"one line ({Edition.CiteRuleFrom2002("§2002:7.2.2 SR1", "§2023:7.3.3 SR1", y2014: "§2014:7.3.2 SR1")})", At(file, line, column), default);

    /// <summary>§2023:6.1 SR3a: COBOL2653: a free-form line of more than 255 character positions.
    /// Every such line is reported, at the first position past the limit; it is then read in full.</summary>
    public void OnFreeFormLineTooLong(string file, int line, int positions)
        => diagnostics.ReportError(Editions.Diagnostics.DiagnosticCatalog.FreeFormLineTooLong.Code,
            $"this free-form line has {positions} character positions; "
            + $"{Edition.CiteRuleFrom2002("§2002:6 SR3a", "§2023:6.1 SR3a", y2014: "§2014:6.1 SR3a")} allows at most "
            + $"{LogicalLineConverter.FreeFormMaxPositions} (a tab counts the positions it advances over, DOC-A.1-157)",
            At(file, line, LogicalLineConverter.FreeFormMaxPositions), default);

    /// <summary>§2023:6.3.3 / §2023:6.2.2: COBOL2616: the indicator area holds a character that is not a fixed indicator.
    /// Every such line is reported; it is then read as a source line.</summary>
    public void OnInvalidIndicator(string file, int line, Rune indicator)
        => diagnostics.ReportError(Editions.Diagnostics.DiagnosticCatalog.FixedIndicatorInvalid.Code,
            $"the indicator area (column 7) holds '{indicator}', which is not a fixed indicator: "
            + Edition.CiteRule("§1985:IV.7.2.2 and §1985:IV.7.2.4 list * and / (comment line), - (continuation line) and space (source line), "
                    + "and the Debug module's D (debugging line)",
                "§2023:6.2.2 lists *, / (comment line), - (continuation line) and space (source line)",
                y2002: "§2002:6.1.1 lists *, / (comment line), - (continuation line) and space (source line)",
                y2014: "§2014:6.2.1 lists *, / (comment line), - (continuation line) and space (source line)")
            + "; a NIST CCVS program's column-7 conventions are honored under --nist", At(file, line, FixedFormLine.IndicatorColumn), default);

    /// <summary>Any col-7 '-' continuation: obsolete at 2023 (Annex F.2 item 4; registry row
    /// <c>col7-continuation-obsolete-2023</c>, whose verdict gives the severity, the code and the edition flag).</summary>
    public void OnContinuation(string file, int line)
    {
        if (_col7Flagged || ConstructRegistry.VerdictAt(Edition, Constructs.Col7ContinuationObsolete2023) is not { } verdict) return;
        _col7Flagged = true;
        diagnostics.Report(verdict,
            "the fixed continuation indicator (hyphen in column 7) is obsolete as of COBOL-2023 "
            + "(ISO §2023:F.2 item 4; use the floating continuation indicator) — first use at line " + line,
            At(file, line, FixedFormLine.IndicatorColumn), default);
    }

    /// <summary>What the edition says of breaking <paramref name="element"/>, written <paramref name="text"/>, over a hyphen
    /// continuation. The opening delimiter of a literal is never broken where the edition has it (<c>X"</c> is none at COBOL-85,
    /// where the literal has its own refusal). A COBOL word is archaic to break at 2002 and 2014 ("Continuation of COBOL words",
    /// §2002:G.1 item 1, §2014:F.1 item 1) and removed at 2023 (Annex E.2 item 1 bullet 2). A numeric literal and a
    /// PICTURE character-string may be broken to 2014 with no warning, because the archaic item names COBOL words only; at 2023
    /// no rule lets them be broken, for §2023:6.3.5 indicates the continuation of "an alphanumeric, boolean, or national literal"
    /// and of nothing else. The registry rows give the severity, the code and the edition flag, each once a file, and the text is
    /// joined whatever they say.</summary>
    internal void OnBrokenElement(string file, int line, BrokenElement element, string text)
    {
        switch (element)
        {
            case BrokenElement.OpeningDelimiter when Edition.HasLogicalConversion:
                OnSplitSeparator(file, line, text);
                break;
            case BrokenElement.CobolWord when !_wordFlagged
                    && ConstructRegistry.VerdictAt(Edition, Constructs.FixedFormWordContinuationRemoved2023) is { } verdict:
                _wordFlagged = true;
                string standing = verdict.Availability == ConstructAvailability.Removed
                    ? "was removed in COBOL-2023 (ISO §2023:E.2 item 1 bullet 2)"
                    : $"is archaic ({Edition.CiteRuleFrom2002("§2002:G.1 item 1", "§2023:E.2 item 1", y2014: "§2014:F.1 item 1")}) and removed in COBOL-2023";
                diagnostics.Report(verdict, $"continuation of a COBOL word in fixed-form reference format {standing} — first use at line "
                    + line, At(file, line, FixedFormLine.IndicatorColumn), default);
                break;
            case BrokenElement.NumericLiteral or BrokenElement.PictureString when !_characterStringFlagged
                    && ConstructRegistry.VerdictAt(Edition, Constructs.FixedFormNumericOrPictureContinuationRemoved2023) is { } verdict:
                _characterStringFlagged = true;
                diagnostics.Report(verdict, (element == BrokenElement.NumericLiteral ? "the numeric literal " : "the PICTURE character-string ")
                    + text + " is broken across a continued line and its continuation line; from COBOL-2023 only an alphanumeric, a "
                    + "boolean or a national literal may be continued (ISO §2023:6.3.5) — first use at line " + line,
                    At(file, line, FixedFormLine.IndicatorColumn), default);
                break;
        }
    }

    /// <summary>
    /// The <c>&gt;&gt;SOURCE FORMAT</c> directive's operand check and row check (ISO §2023:7.3.24; registry row
    /// <c>source-format-directive-2002</c>). The logical conversion consumes the line only where the edition has compiler
    /// directives (2002 on, <c>EditionInfo.HasCompilerDirectives</c>); below that the line is ordinary text
    /// and the conditional-compilation driver emits the COBOL0900 introduction gate, so the row check
    /// here passes in every case it is reached.
    /// Every occurrence is reported: a format switch is not a once-per-file fact like the continuation gates.
    /// <para>The operand is checked here for the same reason and from the same row: §2023:7.3.24.2
    /// admits FIXED or FREE and nothing else, and the logical conversion is the only stage that sees the line. One producer
    /// (COBOL1911) for every directive whose operand is a closed word set.</para>
    /// </summary>
    public void OnSourceFormatDirective(string file, int line, WiseOwl.Cobol.Editions.CompilerDirectiveLine directive, int column)
    {
        var sink = new BagSink(diagnostics, At(file, line, column));
        CompilerDirectiveCatalog.CheckRow(Constructs.SourceFormatDirective2002, Edition, sink);
        CompilerDirectiveCatalog.CheckOperand(LogicalLineConverter.SourceFormatWord, directive.Operand, Edition,
            new DirectivePosition(At(file, line, column), directive, offset => At(file, line, column + offset)).OperandSink(diagnostics));
    }

    /// <summary>A <c>&gt;&gt;POP SOURCE</c> that finds no saved format (§2023:7.3.20.4 GR2), said by the stage that holds the saved
    /// formats, in every path of an IF or EVALUATE directive.</summary>
    public void OnUnsuccessfulPopSource(string file, int line, string operand, int column) =>
        DirectiveStateStack.ReportUnsuccessfulPop(diagnostics, Edition, operand, At(file, line, column));

    private static string QuoteName(char quote) => quote == '"' ? "a quotation mark (\")" : "an apostrophe (')";
}
