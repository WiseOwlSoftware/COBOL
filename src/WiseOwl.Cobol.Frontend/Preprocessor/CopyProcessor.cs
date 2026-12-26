// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Diagnostics;
using DiagnosticSeverity = WiseOwl.Cobol.Editions.Diagnostics.DiagnosticSeverity;
using static WiseOwl.Cobol.Frontend.Preprocessor.ReplacingMatcher;
using static WiseOwl.Cobol.Frontend.Preprocessor.ReplacingOperandReader;
using static WiseOwl.Cobol.Frontend.Preprocessor.StatementCursor;

namespace WiseOwl.Cobol.Frontend.Preprocessor;

/// <summary>
/// The COPY statement (§2023:7.2.3): its parse, its rules, and the nesting driver that splices each library text into
/// the text before lexing (<see cref="ExpandCopiesOneLevel"/>, the COPY half of the §2023:7.2.1 text-manipulation driver).
/// Where library text is and its read are <see cref="CopyTextLocator"/>'s; a REPLACING phrase's operands are read by
/// <see cref="ReplacingOperandReader"/> and applied by <see cref="ReplacingMatcher"/>, the same two a REPLACE statement
/// (<see cref="ReplaceStatementProcessor"/>) uses (DESIGN-architecture-review §8.3).
/// </summary>
public sealed class CopyProcessor(
    IEnumerable<string>? searchPaths = null,
    DiagnosticBag? diagnostics = null,
    int dialectLevel = 85,
    bool permissive = false,
    CompilationInputs? inputs = null,
    bool ccvsIndicators = false,   // the --nist column-7 conventions for library text too
    ImplicitFormatOps? implicitFormatOps = null,   // §2023:14.9.28.4 GR14's implicit PUSH/POP ALL written in library text
    ReferenceFormatDiagnostics? referenceFormatGates = null,   // the compilation's ONE reference-format diagnostics, shared with the main source; none builds the processor's own
    SavedFormatFlow? savedFormats = null,   // the reference formats saved across COPY statements, as the previous run found them
    CommentEntryPins? commentEntryPins = null,   // the comment-entry candidates a previous run of the text stages proved to be program text
    TextStageTrace? trace = null)   // the run's trace for the source listing, or none (DESIGN-listing.md section 4.4)
{
    /// <summary>The trace this run's COPY statements are recorded into (DESIGN-listing.md section 4.4):
    /// <see cref="TextStageTrace.None"/> unless the compilation asked for a listing.</summary>
    public TextStageTrace Trace { get; } = trace ?? TextStageTrace.None;

    /// <summary>Where each COPY statement's library text is, probed and read through the compilation's ambient-input
    /// gateway; a caller that passes no <see cref="CompilationInputs"/> (a unit test) gets a private one.</summary>
    private readonly CopyTextLocator _locator = new(searchPaths, inputs ?? new CompilationInputs());

    // One report per compilation for the VCR-row-4 gate (COPY REPLACING non-pseudo-text, W3 — DEVLOG 598).
    private bool _nonPseudoTextFlagged;

    /// <summary>The VCR-row-4 gate: non-pseudo-text COPY REPLACING operands (identifier/literal/word forms)
    /// were REMOVED by ISO 2023 (Annex E.2 item 1 bullet 4 — "Removal of support for non-pseudo-text operands
    /// in the replacing phrase of the COPY statement"). Error strict / warning permissive at ≥2023, silent
    /// below (the ==pseudo-text== form is the only 2023-conforming shape); the pre-removal substitution
    /// semantics are preserved either way. The severity (the ONE <see cref="EditionSeverityPolicy"/>, P2.9), the code and the
    /// edition flag are the verdict of registry row <c>copy-replacing-non-pseudo-text-removed-2023</c>
    /// (<see cref="ConstructRegistry.VerdictAt"/>).</summary>
    private void OnNonPseudoTextOperand(MappedText mapped, int pos)
    {
        if (_nonPseudoTextFlagged || _diagnostics is null
            || ConstructRegistry.VerdictAt(EditionInfo.Of(dialectLevel, permissive), Constructs.CopyReplacingNonPseudoTextRemoved2023)
                is not { } verdict) return;
        _nonPseudoTextFlagged = true;
        var loc = mapped.LocateAt(pos);   // the SOURCE position
        int line = loc.Line + 1;
        _diagnostics.Report(verdict, "a non-pseudo-text COPY REPLACING operand (identifier/literal/word) was removed in "
            + "COBOL-2023 (ISO §2023:E.2 item 1 bullet 4) — use ==pseudo-text==; first use at line " + line, loc, default);
    }

    // One report per compilation for the archaic identifier operand (text-1 / text-2, §2002:7.1.2.2 SR9 / §2014:7.2.2.2 SR9).
    private bool _identifierOperandFlagged;

    /// <summary>The archaic identifier operand of COPY REPLACING: "Text-1 and text-2 are archaic features and their use should
    /// be avoided" (§2002:7.1.2.2 SR9; §2002:G.1 item 5 and §2014:F.1 item 5, "Identifier-n (text-n) in a COPY statement"),
    /// told for an operand that is an identifier and not a single word (<see cref="ReplacingOperandReader.ParseReplacingOperands"/>).
    /// The verdict is registry row <c>copy-replacing-identifier-archaic-2002</c>'s: the archaic-element warning COBOL0903 at
    /// 2002 and 2014. From COBOL-2023 the operand is one of the removed non-pseudo-text operands, which
    /// <see cref="OnNonPseudoTextOperand"/> reports, so a removal verdict here is that report's and is not made twice.</summary>
    private void OnIdentifierOperand(MappedText mapped, int pos)
    {
        if (_identifierOperandFlagged || _diagnostics is null
            || ConstructRegistry.VerdictAt(EditionInfo.Of(dialectLevel, permissive), Constructs.CopyReplacingIdentifierArchaic2002)
                is not { Availability: ConstructAvailability.Archaic } verdict) return;
        _identifierOperandFlagged = true;
        var edition = EditionInfo.Of(dialectLevel, permissive);
        var loc = mapped.LocateAt(pos);
        _diagnostics.Report(verdict, "an identifier as a COPY REPLACING operand (text-1 or text-2: qualified, subscripted, "
            + "reference-modified or a function-identifier) is archaic ("
            + edition.CiteFrom2002("§2002:7.1.2.2 SR9; §2002:G.1 item 5", "§2014:7.2.2.2 SR9; §2014:F.1 item 5",
                y2014: "§2014:7.2.2.2 SR9; §2014:F.1 item 5")
            + ") — write it as ==pseudo-text==; first use at line " + (loc.Line + 1), loc, default);
    }

    /// <summary>Maximum COPY nesting depth to prevent infinite recursion.</summary>
    private const int MaxCopyDepth = 20;

    // Diagnostic plumbing (DEVLOG 307). Optional so a unit test can construct a CopyProcessor without a bag; when
    // absent, nothing is reported.
    private readonly DiagnosticBag? _diagnostics = diagnostics;

    /// <summary>The reference-format diagnostics library text is converted with: the compilation's one
    /// instance when the caller passes it, else this processor's own, built from ITS edition — so library text is always
    /// read under the edition the processor claims, never under a conversion without one.</summary>
    private readonly ReferenceFormatDiagnostics _referenceFormatGates =
        referenceFormatGates ?? new ReferenceFormatDiagnostics(dialectLevel, permissive, diagnostics ?? new DiagnosticBag());

    /// <summary>The reference format each text was read in, by file: the compilation group's, which
    /// the caller registers after normalizing it, and each library text's, registered as it is normalized — so a
    /// COPY statement's format is known wherever it is written.</summary>
    private readonly Dictionary<string, ReferenceFormatMap> _referenceFormats = new(StringComparer.Ordinal);

    /// <summary>How many library texts this run has brought in: each inclusion is numbered as it is normalized, in the
    /// order the merged driver reaches its COPY statement, which is text order
    /// (<see cref="CommentEntryPin.Inclusion"/>). The source text is
    /// <see cref="CommentEntryPins.SourceText"/>.</summary>
    private int _inclusions = CommentEntryPins.SourceText;

    /// <summary>The number of the inclusion each library text was last brought in as, by file, beside
    /// <see cref="_referenceFormats"/>; a file it does not name is the source text.</summary>
    private readonly Dictionary<string, int> _inclusionOf = new(StringComparer.Ordinal);

    private readonly SavedFormatFlow.Recorder _savedFormats = new();

    /// <summary>What this run found of the reference formats saved across its COPY statements: the next run's input.</summary>
    public SavedFormatFlow FoundSavedFormats => _savedFormats.Found();

    /// <summary>Record the reference format <paramref name="file"/> was read in — the normalizer's
    /// <see cref="ReferenceFormatMap"/> for the compilation group — so library text copied from it starts in the format
    /// in effect for its COPY statement (§2023:7.3.24.3 GR3)). A text with no registered map (a caller that normalized
    /// without one) has its library text's initial format detected, as the compilation group's is.</summary>
    public void RegisterReferenceFormat(string file, ReferenceFormatMap formats) =>
        _referenceFormats[file] = _inclusionFormats[CommentEntryPins.SourceText] = formats;

    /// <summary>The reference format map of EVERY text read so far — the compilation group's and each library text's —
    /// by file.</summary>
    public IReadOnlyDictionary<string, ReferenceFormatMap> ReferenceFormats => _referenceFormats;

    private readonly Dictionary<int, ReferenceFormatMap> _inclusionFormats = [];

    /// <summary>The reference format map of the source text and of every inclusion of a library text, by inclusion
    /// (<see cref="CommentEntryPin.Inclusion"/>): a text that two COPY statements bring in may be read in fixed form the one time and
    /// in free form the other.</summary>
    public IReadOnlyDictionary<int, ReferenceFormatMap> InclusionFormats => _inclusionFormats;

    private readonly Dictionary<int, IReadOnlyList<Replacement>> _inclusionReplacements = [];

    /// <summary>The operands of the REPLACING phrase each inclusion of a library text was brought in with, by inclusion; one brought
    /// in without the phrase has none.</summary>
    internal IReadOnlyDictionary<int, IReadOnlyList<Replacement>> InclusionReplacements => _inclusionReplacements;

    private readonly List<CopyNameUse> _copyNames = [];

    /// <summary>The text-name and library-name of every COPY statement this processor resolved that wrote one as a COBOL word, in
    /// the order the statements were met (<see cref="CopyNameUse"/>).</summary>
    public IReadOnlyList<CopyNameUse> CopyNames => _copyNames;

    /// <summary>Report at a SOURCE origin — the file and physical line the text at a position came
    /// from, never an ordinal of the text being processed.</summary>
    private void Report(DiagnosticDescriptor descriptor, SourceLocation at, params object[] args)
        => _diagnostics?.Report(descriptor, at, TextSpan.Empty, args);

    private EditionInfo Edition => EditionInfo.Of(dialectLevel, permissive);

    /// <summary>The rule of a COPY statement inside library text in the edition in force. From COBOL-2002 one general rule forbids a statement
    /// that copies itself and asks for the nesting of at least 5 levels; COBOL-85 admits no COPY statement in library text at all.</summary>
    private string LibraryTextCopyRule =>
        Edition.CiteRule("§1985:XII.2.4 GR12", "§2023:7.2.3.4 GR12", y2002: "§2002:7.1.2.3 GR14", y2014: "§2014:7.2.2.3 GR13");

    /// <summary>The disposition of one resolved COPY statement.</summary>
    internal enum CopyOutcome { Found, NotFound, Circular }

    /// <summary>The result of resolving ONE COPY statement (non-recursive): when <see cref="CopyOutcome.Found"/>, the
    /// library text and its path (so the caller removes it from the include set after recursing); otherwise
    /// <see cref="Note"/>, the comment line that stands in the statement's place.</summary>
    /// <param name="LibraryText">The library text in logical free form with its origins (the copybook's path and physical
    /// lines), AS WRITTEN: its replacing action has not run (<see cref="Replace"/>); null for a statement that
    /// brought in none.</param>
    /// <param name="TextName">The text-name or literal the statement names, or null when the statement could not be parsed.</param>
    /// <param name="LibraryName">The library-name or literal of the statement's OF / IN phrase, or null.</param>
    /// <param name="Suppress">The statement writes the SUPPRESS phrase (§2023:7.2.3.4 GR4: its library text is not listed).</param>
    /// <param name="Replacements">The operands of the REPLACING phrase; empty when the statement has none.</param>
    /// <param name="Inclusion">The number of the library text among the run's (<see cref="CommentEntryPin.Inclusion"/>).</param>
    internal readonly record struct OneCopyResult(CopyOutcome Outcome, string Note, string? CopybookPath, MappedText? LibraryText = null,
        string? TextName = null, string? LibraryName = null, bool Suppress = false, IReadOnlyList<Replacement>? Replacements = null,
        int Inclusion = CommentEntryPins.SourceText)
    {
        /// <summary>Whether the statement's replacing action can change the library text.</summary>
        public bool Replaces => Replacements is { Count: > 0 };
    }

    /// <summary>Parse and resolve ONE COPY statement whose keyword is at <paramref name="copyIdx"/> — parse it
    /// (<see cref="ParseCopyStatement"/>, advancing <paramref name="afterCopy"/> past its separator period), find the
    /// copybook, and return its text in logical free form with the statement's REPLACING operands (neither replaced nor
    /// recursively expanded: <see cref="ExpandCopiesOneLevel"/> hands both to the merged CC+COPY driver, which selects the
    /// lines of the text before it has <see cref="Replace"/> applied).</summary>
    internal OneCopyResult ResolveOneCopy(MappedText mapped, int copyIdx, HashSet<string> alreadyIncluded, bool inLibraryText,
        bool? standsInIdentificationDivision, out int afterCopy)
    {
        string text = mapped.Text;
        var at = mapped.LocateAt(copyIdx);   // the COPY statement's SOURCE position; a report about a word of it stands at the word

        // §2023:7.2.3.3 SR2: "A COPY statement shall be preceded by a space except when it is the first statement in a
        // compilation group" — a COPY word directly after a parenthesis, a colon, a literal's closing delimiter or a
        // pseudo-text delimiter. (A COPY glued behind a period, comma or semicolon is not even a text-word of its
        // own — see FindStatementKeyword.)
        if (copyIdx > 0 && !CobolSpace.IsSeparator(text[copyIdx - 1]))
            ReportPlacement(at, $"COPY is not preceded by a space (it follows '{text[copyIdx - 1]}') — " + CopyPrecedingRule);

        var statement = ParseCopyStatement(mapped, copyIdx);
        afterCopy = statement.End;
        if (statement.TextName.Value is not { } libraryName)
            return new OneCopyResult(CopyOutcome.NotFound, TextCarrier.CopyNote.Text + "statement not processed — see its diagnostic", null);
        // §1985:IV.4.2.2.1.1: the names written as words are user-defined words of the program; the binder asks the rule of them.
        var copyOrigin = mapped.PointAt(copyIdx).Origin;
        var atTextName = mapped.LocateAt(statement.TextName.At);
        if (statement.TextName.IsWord) _copyNames.Add(new CopyNameUse(libraryName, IsLibraryName: false, copyOrigin, atTextName));
        string? qualifier = statement.LibraryName?.Value;
        if (statement.LibraryName is { Value: { } qualifyingWord, IsWord: true } written)
            _copyNames.Add(new CopyNameUse(qualifyingWord, IsLibraryName: true, copyOrigin, mapped.LocateAt(written.At)));
        // §2023:7.2.3.4 GR12: "If the REPLACING phrase is not specified, the library text may contain a COPY statement that
        // does not include a REPLACING phrase" — so a COPY met INSIDE library text shall not have one
        // (GR10, the outer-REPLACING arm of the same rule, is checked below once the library text is read).
        // Not at COBOL-85, where no COPY statement may stand in library text at all (§1985:XII.2.4 GR12): the outer statement's
        // edition gate (CopyNestedLibraryText2002, below) is that refusal, and a second one would cite a 2023 rule.
        if (inLibraryText && statement.ReplacingAt is { } nestedReplacing && ConstructRegistry.IsAvailable(EditionInfo.Of(dialectLevel, permissive), Constructs.CopyNestedLibraryText2002))
            _diagnostics?.ReportError(Editions.Diagnostics.DiagnosticCatalog.CopyReplacingNestedCopy.Code,
                $"COPY {libraryName} REPLACING is written inside library text — ISO " + EditionInfo.Of(dialectLevel, permissive).CiteFrom2002("§2002:7.1.2.3 GR14", "§2023:7.2.3.4 GR12", y2014: "§2014:7.2.2.3 GR13") + $": \"If the REPLACING "
                + "phrase is not specified, the library text may contain a COPY statement that does not include a "
                + "REPLACING phrase\". Move the REPLACING phrase to the outermost COPY, or flatten the copybook.",
                mapped.LocateAt(nestedReplacing), default);

        string? copybookPath = _locator.FindCopybook(libraryName, qualifier, out bool libraryAvailable);
        CountLibraries(libraryName, qualifier, libraryAvailable, atTextName);
        if (copybookPath == null)
        {
            // §2023:7.2.3.4 GR1 "Text-name-1 or literal-1 identifies the library text to be processed by the COPY
            // statement" and GR2 "Library-name-1 names a resource that shall be available to the compiler and shall
            // provide access to the library text": text that cannot be located is an error at every edition and on
            // every path — never a silently omitted COPY.
            string named = qualifier is { } lib ? $"{libraryName} OF {lib}" : libraryName;
            Report(DiagnosticDescriptors.COBOL3620, atTextName, named, string.Join("; ", _locator.LibraryPlaces()),
                qualifier is null
                    ? Edition.CiteRule("§1985:XII.2.4 GR2", "§2023:7.2.3.4 GR1", y2002: "§2002:7.1.2.3 GR1", y2014: "§2014:7.2.2.3 GR1")
                    : Edition.CiteRule("§1985:XII.2.4 GR2", "§2023:7.2.3.4 GR2", y2002: "§2002:7.1.2.3 GR2", y2014: "§2014:7.2.2.3 GR2"));
            return new OneCopyResult(CopyOutcome.NotFound, $"{TextCarrier.CopyNote.Text}{named} — library text not found", null, TextName: libraryName, LibraryName: qualifier, Suppress: statement.Suppress);
        }
        if (!alreadyIncluded.Add(copybookPath))
        {
            // ISO §2023:7.2.3.4 GR12: "The library text being copied shall not cause the processing of a COPY statement
            // that directly or indirectly copies itself."
            Report(DiagnosticDescriptors.COBOL3621, atTextName, libraryName, LibraryTextCopyRule);
            return new OneCopyResult(CopyOutcome.Circular, $"{TextCarrier.CopyNote.Text}{libraryName} — circular include skipped", null, TextName: libraryName, LibraryName: qualifier, Suppress: statement.Suppress);
        }

        // Library text goes through the same §2023:6.5 logical conversion as the source text, starting in the format in
        // effect for this COPY statement (§2023:7.3.24.3 GR3) — its own >>SOURCE FORMAT directives switch it from there, and
        // the COPY's text is unaffected after it (5), the revert).
        var copyLine = copyOrigin;   // the file and physical line the COPY word stands on
        bool? copyFixed = _referenceFormats.TryGetValue(copyLine.File, out var copyFormats) ? copyFormats.LibraryTextDefaultAt(copyLine.Line) : null;
        // The library text's bytes become characters in SourceTextDecoder (A.1 items 25 and 26): a marked
        // file not well-formed in its encoding is COBOL5434 (reported there), and the COPY draws no second diagnostic.
        if (_locator.ReadLibraryText(copybookPath, _diagnostics, EditionInfo.Of(dialectLevel, permissive)) is not { } libraryText)
        {
            alreadyIncluded.Remove(copybookPath);   // nothing was included, so a later COPY of it is no circular include
            return new OneCopyResult(CopyOutcome.NotFound, $"{TextCarrier.CopyNote.Text}{libraryName} — library text malformed for its byte-order mark", null, TextName: libraryName, LibraryName: qualifier, Suppress: statement.Suppress);
        }

        var edition = EditionInfo.Of(dialectLevel, permissive);
        var normalizedMapped = NormalizeCopybookMapped(libraryText, copybookPath, copyFixed, standsInIdentificationDivision,
            ParagraphWordAsReplaced(statement.Replacements, edition));
        // What the text saved and restored, for the text after the COPY statement: the stack is the compilation group's.
        var copyEnd = mapped.PointAt(Math.Max(afterCopy - 1, copyIdx)).Origin;
        _savedFormats.Add(_inclusionOf.GetValueOrDefault(copyLine.File, CommentEntryPins.SourceText), copyFormats?.Saved, copyLine.Line,
            copyEnd.File == copyLine.File ? copyEnd.Line : copyLine.Line, _referenceFormats[copybookPath].Saved!);
        _inclusionOf[copybookPath] = _inclusions;
        if (statement.Replacements.Count > 0) _inclusionReplacements[_inclusions] = statement.Replacements;
        string normalized = normalizedMapped.Text;
        // §2023:7.2.3.3 SR9: "The length of a text-word within pseudo-text and within library text shall be from 1 through
        // 65,535 character positions" (§2002:7.1.2.2 SR11: 322) — the library-text half (the pseudo-text half is
        // ScreenOperandPair's).
        for (int scan = 0; TextWordScanner.TryNext(normalized, ref scan, out var libraryWord, edition.HasCompilerDirectives);)
            if (libraryWord.Kind != TextWordKind.DirectiveLine && libraryWord.End - libraryWord.Start > edition.MaxTextWordLength)
            {
                new OperandScreen(CopyOperandRules, _diagnostics, normalizedMapped, edition).TextWordTooLong(libraryWord.Start,
                    libraryWord.End - libraryWord.Start, $"library text {libraryName}");
                break;
            }
        // §2023:7.2.3.4 GR10 (kb/Work R34): "If the REPLACING phrase is specified, the library text shall not
        // contain a COPY statement" — GR12 permits nesting only WITHOUT replacing. Before this check the
        // caller recursed into the spliced text OUTSIDE the replacement scope, so the illegal combination
        // produced arbitrary partial text and a misleading downstream undefined-reference on whatever name
        // failed to materialize (GnuCOBOL's recursive-replacement EXTENSION accepts this shape; ISO does
        // not). Detection uses the SAME FindStatementKeyword the expander splices by, so the report and the
        // recursion can never disagree about what counts as a COPY statement. Expansion continues after the
        // report — the diagnostic is the verdict; the splice keeps the downstream parse coherent.
        bool libraryHoldsCopy = FindStatementKeyword(normalized, 0, "COPY", edition) >= 0;
        // Before 2002 the combination is not the only violation: §1985:XII.2.4 GR12 forbids ANY COPY statement in the
        // text a COPY statement produces, so the edition's own introduction gate speaks for both arms,
        // at the OUTER statement the library text belongs to. It judges the PRODUCED text: the replacing action can join the
        // word COPY to the text beside it (COPY(4)-X with (4) replaced by nothing is the word COPY-X). A COPY statement the
        // action introduces is ApplyReplacements' to report, which leaves it out of this text. The conversion above read the
        // comment-entries of the replaced text (ParagraphWordAsReplaced), whose COPY is part of the comment-entry
        // (§1985:XII.2.3 SR10).
        var resolved = new OneCopyResult(CopyOutcome.Found, "", copybookPath, normalizedMapped, libraryName, qualifier,
            statement.Suppress, statement.Replacements, _inclusions);
        if (libraryHoldsCopy && !ConstructRegistry.IsAvailable(edition, Constructs.CopyNestedLibraryText2002))
        {
            if (_diagnostics is not null
                && FindStatementKeyword(Replace(resolved, normalizedMapped, report: false).Text, 0, "COPY", edition) >= 0)
                ConstructRegistry.Check(edition, new BagSink(_diagnostics, atTextName), Constructs.CopyNestedLibraryText2002,
                    $"COPY {libraryName} — §1985:XII.2.4 GR12: \"The text produced as a result of the complete processing "
                    + "of a COPY statement must not contain a COPY statement\"");
        }
        else if (statement.ReplacingAt is { } replacing && libraryHoldsCopy)
            _diagnostics?.ReportError(Editions.Diagnostics.DiagnosticCatalog.CopyReplacingNestedCopy.Code,
                $"COPY {libraryName} REPLACING: the library text contains a COPY statement — ISO §2023:7.2.3.4 "
                + "GR10 forbids the combination (\"If the REPLACING phrase is specified, the library text "
                + "shall not contain a COPY statement\"); nesting is permitted only without REPLACING "
                + "(" + EditionInfo.Of(dialectLevel, permissive).CiteFrom2002("§2002:7.1.2.3 GR14", "§2023:7.2.3.4 GR12", y2014: "§2014:7.2.2.3 GR13")
                + "). Flatten the copybook, or drop the REPLACING phrase.",
                mapped.LocateAt(replacing), default);
        return resolved;
    }

    /// <summary>The replacing action of the COPY statement that <paramref name="copy"/> resolved (§2023:7.2.3.4 GR9), applied to
    /// <paramref name="libraryText"/>: the statement's library text once conditional compilation has selected its lines. The
    /// merged driver calls it, because it alone knows them (<c>TextManipulationRun.RenderCopybook</c>).
    /// <paramref name="onMatch"/> is told the offset in <paramref name="libraryText"/> of each match (the listing's record).
    /// With <paramref name="report"/> false the action only answers what it does (<see cref="LineMap"/>).</summary>
    internal MappedText Replace(in OneCopyResult copy, MappedText libraryText, bool report, Action<int>? onMatch = null)
        => ApplyReplacements(libraryText, copy.Replacements ?? [], CopyResultRule, EditionInfo.Of(dialectLevel, permissive),
            TextCarrier.DebugLine.IsLine(libraryText.Text), report ? _diagnostics : null, _referenceFormats, onMatch);

    /// <summary>The spelling the REPLACING phrase of a COPY statement gives a word of its library text, for the reader of that text to
    /// ask whether the word, once replaced, heads a comment-entry paragraph
    /// (<see cref="LogicalLineConverter.NormalizeToFreeFormMapped(string, ReferenceFormatDiagnostics, string, bool?, out ReferenceFormatMap, bool, IReadOnlyList{DirectiveStackOp}?, bool?, CommentEntryPins?, int, Func{string, string}?)"/>); the one replacing action of <see cref="ReplacingMatcher.ApplyReplacements"/> run on that word alone, reporting nothing —
    /// the statement's own replacing action reports. Null for a COPY statement with no REPLACING phrase.</summary>
    private static Func<string, string>? ParagraphWordAsReplaced(IReadOnlyList<Replacement> replacements, EditionInfo edition)
        => replacements.Count == 0 ? null
            : word => ApplyReplacements(MappedText.Identity(word, ""), replacements, CopyResultRule, edition, false, null, null).Text;

    /// <summary>The first library other than the default one that a COPY statement of this compilation group named and a
    /// library place holds (null while there is none), and the unqualified COPY statements met before it — each with the
    /// text-name it gives — which §1985:XII.2.3 SR1 refuses once it is known.</summary>
    private string? _namedLibrary;
    private readonly List<(SourceLocation At, string TextName)> _unqualifiedCopies = [];

    /// <summary>⛔ §1985:XII.2.3 SR1: "If more than one COBOL library is available during compilation, text-name-1 must be
    /// qualified by library-name-1" — the rule ISO/IEC 1989:2002 relaxed (Annex F.2 item 38: "text-name need not be
    /// qualified when the library text resides in the default library"; constructs row copy-unqualified-text-name-2002).
    /// Which libraries are available is the implementor's to say (the DOC-A.1-40 determination, docs/CONFORMANCE.md §7):
    /// the default library and each library a COPY statement of the compilation group names with OF or IN that a library
    /// place holds (<see cref="CopyTextLocator.FindCopybook"/>). A subdirectory no COPY statement names is no library the compilation
    /// uses, so it does not make every unqualified COPY of a program wrong. The set is known only as the group is read, so
    /// an unqualified COPY met before the first named library waits for it, and each is refused when it is found, at its
    /// the text-name that lacks its qualifier. <paramref name="libraryAvailable"/> is whether a library place holds the library
    /// <paramref name="libraryName"/> names (<see cref="CopyTextLocator.FindCopybook"/>).</summary>
    private void CountLibraries(string textName, string? libraryName, bool libraryAvailable, SourceLocation at)
    {
        var edition = EditionInfo.Of(dialectLevel, permissive);
        if (_diagnostics is not { } diagnostics || ConstructRegistry.IsAvailable(edition, Constructs.CopyUnqualifiedTextName2002))
            return;
        void Refuse(SourceLocation copy, string name) => ConstructRegistry.Check(edition, new BagSink(diagnostics, copy),
            Constructs.CopyUnqualifiedTextName2002, $"COPY {name} names no library while the library {_namedLibrary} is "
            + "also available — §1985:XII.2.3 SR1: \"If more than one COBOL library is available during compilation, "
            + "text-name-1 must be qualified by library-name-1\"");
        if (libraryName is null)
        {
            if (_namedLibrary is not null) Refuse(at, textName);
            else _unqualifiedCopies.Add((at, textName));
        }
        else if (_namedLibrary is null && libraryAvailable)
        {
            _namedLibrary = libraryName;
            foreach (var (copy, name) in _unqualifiedCopies) Refuse(copy, name);
            _unqualifiedCopies.Clear();
        }
    }

    /// <summary>A name a COPY statement writes: the word, or the value of its literal (null when what is written there names nothing, whose
    /// diagnostic is already reported), whether it is written as a COBOL word, the form that is a user-defined word below COBOL-2002
    /// (<see cref="CopyNameUse"/>), and where it is written.</summary>
    private readonly record struct CopyName(string? Value, bool IsWord, int At);

    /// <summary>A parsed COPY statement: text-name-1 or literal-1 (without a value when the statement names no
    /// usable library text), library-name-1 or literal-2 (null when the statement has no OF/IN), where
    /// the REPLACING phrase is written, null when it is not (§2023:7.2.3.4 GR10 turns on that, not on how many operands parsed), its operands,
    /// and the position just past the statement's separator period.</summary>
    private readonly record struct CopyStatement(CopyName TextName, CopyName? LibraryName, bool Suppress, int? ReplacingAt,
        List<Replacement> Replacements, int End);

    /// <summary>Parse the COPY statement at <paramref name="copyIdx"/> in its §2023:7.2.3.2 general-format order, over
    /// §2023:7.2.2.5 text-words: <c>COPY {text-name-1 | literal-1} [{OF | IN} {library-name-1 | literal-2}]
    /// [SUPPRESS [PRINTING]] [REPLACING operands…] .</c> — the statement ends at its separator period (§2023:7.2.3.4 GR6
    /// "beginning with the reserved word COPY and ending with the separator period, inclusive"), so a period inside
    /// pseudo-text or a literal does not end it. A word out of that order is COBOL2449; SUPPRESS has no effect on
    /// the resultant text (GR4 governs only the listing: the library text is not listed, DESIGN-listing.md section 4.5). The literal forms
    /// of the two names and the SUPPRESS phrase are COBOL-2002 introductions that COBOL-85's COPY lacks, gated by
    /// <see cref="GateCopyPhrase"/>.</summary>
    private CopyStatement ParseCopyStatement(MappedText mapped, int copyIdx)
    {
        var edition = EditionInfo.Of(dialectLevel, permissive);
        var c = new StatementCursor(mapped, copyIdx + "COPY".Length, _diagnostics, "COPY",
            edition.Cite("§1985:XII.2.2", "§2023:7.2.3.2", y2002: "§2002:7.1.2.1", y2014: "§2014:7.2.2.1"), _referenceFormats, edition);

        var textName = ReadCopyName(mapped, c, "text-name-1 or literal-1");
        CopyName? libraryName = null;
        if (c.TryPeek(out var w) && (w.IsWord("OF") || w.IsWord("IN")))
        {
            c.Advance(w);
            var library = ReadCopyName(mapped, c, "library-name-1 or literal-2");
            libraryName = library;
            // A library operand that names no library (refused above, its diagnostic given) leaves the statement no library
            // text to search: the library text is the one library-name-1 provides (§2023:7.2.3.4 GR2), and the default library is
            // used only "When neither library-name-1 nor literal-2 is specified" (GR3), so it is not looked up anywhere else.
            if (library.Value is null) textName = textName with { Value = null };
        }
        bool suppress = false;
        if (c.TryPeek(out w) && w.IsWord("SUPPRESS"))
        {
            GateCopyPhrase(mapped, w.Start, Constructs.CopySuppress2002, "the COPY statement's SUPPRESS phrase");
            suppress = true;
            c.Advance(w);
            if (c.TryPeek(out w) && w.IsWord("PRINTING")) c.Advance(w);
        }

        var replacements = new List<Replacement>();
        int? replacingAt = null;
        if (!c.HasError && c.TryPeek(out w) && w.IsWord("REPLACING"))
        {
            replacingAt = w.Start;
            c.Advance(w);
            // The VCR-row-4 gate rides the operand reads (COPY only — REPLACE is not in the E.2 removal).
            ParseReplacingOperands(c, replacements,
                new OperandScreen(CopyOperandRules, _diagnostics, mapped, EditionInfo.Of(dialectLevel, permissive)),
                nonPseudoText: p => OnNonPseudoTextOperand(mapped, p),
                nestedCopy: p => ReportPlacement(mapped.LocateAt(p), "a COPY statement is written inside the "
                    + "REPLACING phrase of another COPY statement — " + NestedCopyRule),
                identifierOperand: p => OnIdentifierOperand(mapped, p));
        }
        if (!c.HasError && c.TryPeek(out w) && w.IsWord("COPY"))
        {
            ReportPlacement(mapped.LocateAt(w.Start), "a COPY statement begins inside another COPY statement — "
                + NestedCopyRule);
            c.MarkError();
        }
        c.ExpectSeparatorPeriod();
        return new CopyStatement(textName, libraryName, suppress, replacingAt, replacements, c.Pos);
    }

    /// <summary>⛔ THE EDITION GATE OF THE COPY STATEMENT'S OWN PHRASES — the introduction gate (COBOL0900 below the
    /// row's edition, an error under <c>--permissive</c> too) of a phrase of the §2023:7.2.3.2 general format that COBOL-85's
    /// <c>COPY text-name-1 [{OF | IN} library-name-1] [REPLACING …]</c> did not have: the literal forms of
    /// text-name-1 / library-name-1 (<see cref="Constructs.CopyLiteralName2002"/>) and the SUPPRESS phrase
    /// (<see cref="Constructs.CopySuppress2002"/>). The one place the statement's phrases are edition-gated (the REPLACING
    /// phrase's own gates are <see cref="ReplacingOperandReader.OperandScreen.PartialWord"/> and <see cref="OnNonPseudoTextOperand"/>), reporting
    /// at the phrase's SOURCE position.</summary>
    private void GateCopyPhrase(MappedText mapped, int at, string construct, string what)
    {
        if (_diagnostics is null) return;
        ConstructRegistry.Check(EditionInfo.Of(dialectLevel, permissive), new BagSink(_diagnostics, mapped.LocateAt(at)),
            construct, what);
    }

    /// <summary>⛔ TEXT-NAME-1 AND LIBRARY-NAME-1 ARE COBOL WORDS: each is a system-name (§2023:8.3.2.3.1 lists
    /// text-name and library-name) and §2023:8.3.2.1 makes a system-name a COBOL word, so its characters and its length obey
    /// §2023:8.3.2.1 as every other word's do. The lexer never reads the COPY statement, so the token walk that asks the rule
    /// of every other word (<see cref="Parsing.WordCharacterScreen"/>) cannot see these two; they are asked of the SAME
    /// rule here (<see cref="Parsing.WordCharacterScreen.CheckWord"/> and <see cref="CobolWordRule.LengthViolation"/>),
    /// at the word's SOURCE position. A name written as a literal is no word, and its value is the library's business.</summary>
    private void ScreenCopyWord(MappedText mapped, string word, int at)
    {
        if (_diagnostics is null) return;
        var sink = new BagSink(_diagnostics, mapped.LocateAt(at));
        Parsing.WordCharacterScreen.CheckWord(word, EditionInfo.Of(dialectLevel, permissive), sink);
        if (CobolWordRule.LengthViolation(word, dialectLevel) is { } length)
            sink.Report(new EditionDiagnostic(Editions.Diagnostics.DiagnosticCatalog.WordLengthExceeded.Code,
                DiagnosticSeverity.Error, Editions.Diagnostics.DiagnosticCatalog.WordLengthExceeded.Id, length, "",
                EditionInfo.Of(dialectLevel).Cite("§1985:IV.4.2.2.1", "ISO §2023:8.3.2.1",
                    y2002: "ISO §2002:8.3.1.1",
                    y2014: "ISO §2014:8.3.1.1")));
    }

    /// <summary>The reserved words of the COPY statement's own general format — never a text-name or library-name
    /// where they stand (COPY itself is §2023:7.2.3.3 SR1's business).</summary>
    private static bool IsCopyPhraseWord(in TextWord w)
        => w.IsWord("OF") || w.IsWord("IN") || w.IsWord("SUPPRESS") || w.IsWord("PRINTING") || w.IsWord("REPLACING");

    /// <summary>The figurative-constant words (§2023:8.3.3.6.2 formats 1–6; a format-7 symbolic-character is a
    /// user-defined word, which as text-name-1 is simply a text-name), barred as literal-1 / literal-2 by
    /// §2023:7.2.3.3 SR4.</summary>
    private static readonly HashSet<string> FigurativeConstantWords = new(CobolKeywords.Comparer)
    {
        "ZERO", "ZEROS", "ZEROES", "SPACE", "SPACES", "HIGH-VALUE", "HIGH-VALUES", "LOW-VALUE", "LOW-VALUES",
        "QUOTE", "QUOTES", "ALL",
    };

    /// <summary>The 2002-and-later reason a numeric literal is no COPY operand: a character-string of digits is a numeric literal
    /// (<paramref name="literalDefinition"/>), and the COPY statement's SR5 (<paramref name="literalRule"/>) requires an alphanumeric one.</summary>
    private static string NumericLiteralOperand(string literalDefinition, string literalRule)
        => $"\"A fixed-point numeric literal is a character-string whose characters are selected from the digits\" ({literalDefinition}), "
           + $"and \"Literal-1 and literal-2 shall be alphanumeric literals\" ({literalRule})";

    /// <summary>Is <paramref name="word"/> spelled as a numeric literal: digits, with at most one decimal point (a period or a comma) and
    /// an optional leading sign (§2023:8.3.3.3.2)?</summary>
    private static bool IsNumericLiteralSpelling(string word)
    {
        var body = word.AsSpan(word is ['+' or '-', ..] ? 1 : 0);
        int points = 0, digits = 0;
        foreach (char ch in body)
        {
            if (char.IsAsciiDigit(ch)) digits++;
            else if (ch is '.' or ',') points++;
            else return false;
        }
        return digits > 0 && points <= 1;
    }

    /// <summary>Read text-name-1 / literal-1 (or library-name-1 / literal-2) and return the name it gives — a word as
    /// written, or the VALUE of an alphanumeric literal (a doubled quotation symbol collapsed; a hexadecimal literal
    /// decoded). §2023:7.2.3.3 SR4 (no concatenation expression, no figurative constant) and SR5 ("Literal-1 and
    /// literal-2 shall be alphanumeric literals") are checked here, each as COBOL2450; its value is null when no usable name
    /// was written.</summary>
    private CopyName ReadCopyName(MappedText mapped, StatementCursor c, string operand)
    {
        void LiteralForm(int at, string message)
            => _diagnostics?.ReportError(Editions.Diagnostics.DiagnosticCatalog.CopyLiteralForm.Code,
                $"COPY {operand}: {message}", mapped.LocateAt(at), default);

        if (!c.TryPeek(out var w))
        {
            c.Error(c.Pos, $"{operand} is missing");
            return new CopyName(null, IsWord: false, c.Pos);
        }
        if (w.IsWord("COPY"))
        {
            ReportPlacement(mapped.LocateAt(w.Start), "a COPY statement begins inside another COPY statement — "
                + NestedCopyRule);
            c.MarkError();
            return new CopyName(null, IsWord: false, w.Start);
        }
        if (w.Kind is not (TextWordKind.CharacterString or TextWordKind.Literal) || IsCopyPhraseWord(w))
        {
            c.Error(w.Start, $"{operand} is missing — found '{w.Value}'");
            return new CopyName(null, IsWord: false, w.Start);
        }
        c.Advance(w);

        string? name;
        bool isWord = false;
        if (w.Kind == TextWordKind.Literal)
        {
            GateCopyPhrase(mapped, w.Start, Constructs.CopyLiteralName2002,
                $"the COPY operand {operand} written as the literal {w.Value}");
            var literal = TextWordScanner.DecomposeLiteral(w.Value);
            name = !literal.Terminated || !literal.IsAlphanumeric ? null
                : literal.Prefix.Length == 0 ? literal.Content
                : WiseOwl.Cobol.Frontend.Common.CobolLiteral.DecodeHexDigits(literal.Content);
            // An open literal was named as it was consumed (COBOL5563, StatementCursor.Advance): it is no literal of any
            // category, so SR5's category is not its fault.
            if (name is null && literal.Terminated)
                LiteralForm(w.Start, $"{w.Value} is not an alphanumeric literal — §2023:7.2.3.3 SR5: \"Literal-1 and "
                    + "literal-2 shall be alphanumeric literals\"");
        }
        else if (FigurativeConstantWords.Contains(w.Value))
        {
            LiteralForm(w.Start, $"the figurative constant {w.Value.ToUpperInvariant()} names no library text — "
                + EditionInfo.Of(dialectLevel, permissive).Cite(
                    "text-name-1 and library-name-1 are user-defined words (§1985:IV.4.2.2.1.1), and \"Reserved words form "
                    + "disjoint sets with user-defined words, system-names, and function-names\" (§1985:IV.4.2.2.1 SR1a)",
                    "§2023:7.2.3.3 SR4: \"A concatenation expression or figurative constant shall not be specified for "
                    + "literal-1, or literal-2\"",
                    y2002: "§2002:7.1.2.2 SR4: \"A concatenation expression or figurative constant shall not be specified for "
                    + "literal-1, literal-2, literal-3, or literal-4\"",
                    y2014: "§2014:7.2.2.2 SR4: \"A concatenation expression or figurative constant shall not be specified for "
                    + "literal-1, literal-2, literal-3, or literal-4\""));
            if (w.IsWord("ALL") && c.TryPeek(out var allLiteral) && allLiteral.Kind == TextWordKind.Literal)
                c.Advance(allLiteral);
            name = null;
        }
        else if (IsNumericLiteralSpelling(w.Value))
        {
            // ⛔ A NUMERIC LITERAL NAMES NO LIBRARY TEXT, so nothing is searched for (kb/Work PB7385: `COPY 123` was searched
            // for as the text 123). From COBOL-2002 the format admits literal-1 beside text-name-1, so a character-string of
            // digits is that literal (§2023:8.3.3.3.2), which SR5 requires to be alphanumeric; at COBOL-85 text-name-1 and
            // library-name-1 are user-defined words, which hold at least one alphabetic character.
            var edition = EditionInfo.Of(dialectLevel, permissive);
            LiteralForm(w.Start, $"{w.Value} is a numeric literal, which names no library text — " + edition.Cite(
                "text-name-1 and library-name-1 are user-defined words, and \"all user-defined words must contain at least one "
                + "alphabetic character\" (§1985:IV.4.2.2.1.1)",
                NumericLiteralOperand("§2023:8.3.3.3.2", "§2023:7.2.3.3 SR5"),
                y2002: NumericLiteralOperand("§2002:8.3.1.2.2.1", "§2002:7.1.2.2 SR5"),
                y2014: NumericLiteralOperand("§2014:8.3.1.2.2.1", "§2014:7.2.2.2 SR5")));
            name = null;
        }
        else if (EditionInfo.Of(dialectLevel).CopyNamesAreUserDefinedWords && !w.Value.Any(CobolCharacterRepertoire.IsLetter))
        {
            // At COBOL-85 text-name-1 and library-name-1 are user-defined words (§1985:IV.4.2.2.1.1 lists both), so one with no
            // letter is none. From COBOL-2002 both are system-names, COBOL words with no letter rule (§2023:8.3.2.3.1).
            _diagnostics?.ReportError(Editions.Diagnostics.DiagnosticCatalog.UserWordWithoutLetter.Code,
                $"COPY {operand}: '{w.Value}' contains no letter, so it is no text-name or library-name — \"all user-defined words "
                + "must contain at least one alphabetic character\" (§1985:IV.4.2.2.1.1)",
                mapped.LocateAt(w.Start), default);
            name = null;
        }
        else
        {
            name = w.Value;
            isWord = true;
            ScreenCopyWord(mapped, w.Value, w.Start);
        }

        if (c.TryPeek(out var amp) && amp.IsWord("&"))
        {
            LiteralForm(amp.Start, "a concatenation expression names no library text — " + EditionInfo.Of(dialectLevel, permissive).Cite(
                "§1985:XII.2.2: the COPY statement names its library text by text-name-1, a user-defined word",
                "§2023:7.2.3.3 SR4: \"A "
                + "concatenation expression or figurative constant shall not be specified for literal-1, or literal-2\"",
                y2002: "§2002:7.1.2.2 SR4: \"A concatenation expression or figurative constant shall not be specified for "
                + "literal-1, literal-2, literal-3, or literal-4\"",
                y2014: "§2014:7.2.2.2 SR4: \"A concatenation expression or figurative constant shall not be specified for "
                + "literal-1, literal-2, literal-3, or literal-4\""));
            while (c.TryPeek(out amp) && amp.IsWord("&"))
            {
                c.Advance(amp);
                if (c.TryPeek(out var operandWord) && operandWord.Kind is TextWordKind.Literal or TextWordKind.CharacterString
                    && !IsCopyPhraseWord(operandWord))
                    c.Advance(operandWord);
            }
            return new CopyName(null, IsWord: false, w.Start);
        }
        return new CopyName(name, isWord, w.Start);
    }

    /// <summary>The rule that a COPY statement does not stand within a COPY statement, in the edition in force (kb/Work PB4950):
    /// §1985:XII.2.3 SR7 at COBOL-85, §2023:7.2.3.3 SR1 from 2002.</summary>
    private string NestedCopyRule => EditionInfo.Of(dialectLevel, permissive).Cite(
        "§1985:XII.2.3 SR7: \"a COPY statement must not occur within a COPY statement\"",
        "§2023:7.2.3.3 SR1: \"a COPY statement shall not appear within a COPY statement\"",
        y2002: "§2002:7.1.2.2 SR1: \"a COPY statement shall not appear within a COPY statement\"",
        y2014: "§2014:7.2.2.2 SR1: \"a COPY statement shall not appear within a COPY statement\"");

    /// <summary>The rule that a COPY statement is preceded by a space, in the edition in force (kb/Work PB4950):
    /// §1985:XII.2.3 SR2 at COBOL-85, §2023:7.2.3.3 SR2 from 2002.</summary>
    private string CopyPrecedingRule => EditionInfo.Of(dialectLevel, permissive).Cite(
        "§1985:XII.2.3 SR2: \"The COPY statement must be preceded by a space and terminated by the separator period\"",
        "§2023:7.2.3.3 SR2: \"A COPY statement shall be preceded by a space except when it is the first statement in a compilation group\"",
        y2002: "§2002:7.1.2.2 SR2: \"A COPY statement shall be preceded by a space except when it is the first statement in a compilation group\"",
        y2014: "§2014:7.2.2.2 SR2: \"A COPY statement shall be preceded by a space except when it is the first statement in a compilation group\"");

    /// <summary>Report a §2023:7.2.3.3 SR1 / SR2 placement violation (COBOL2451) at a SOURCE position.</summary>
    private void ReportPlacement(SourceLocation at, string message)
        => _diagnostics?.ReportError(Editions.Diagnostics.DiagnosticCatalog.CopyStatementPlacement.Code,
            message, at, default);

    /// <summary>Expand every COPY statement in <paramref name="mapped"/> ONE level (no recursion into the copybook):
    /// for each found copybook, the resolved statement is handed to <paramref name="expandCopybook"/> (the merged
    /// CC+COPY driver, which processes the copybook's own directives, its nested COPY and the statement's REPLACING phrase), and the result is
    /// spliced between two framing newlines. This is the COPY half of the interleaved text-manipulation driver
    /// (ISO §2023:7.2.1) — the CC half drives, calling this only on emitting-branch text so an omitted-branch COPY is
    /// never expanded (design SSOT <c>DESIGN-cc-in-copy.md</c>).
    /// <para>MAPPED: the text before a COPY keeps its origins, the
    /// incorporated copybook's lines carry the copybook's, and the framing newlines belong to the COPY statement's
    /// own line — so a diagnostic or EXCEPTION-LOCATION inside copied text names the copybook file and line, and
    /// one after the COPY names the main source's own line, not the resultant ordinal.</para>
    /// <para><paramref name="expandCopybook"/> receives the resolved statement, its library text's depth, and the 0-based line piece of the
    /// RETURNED text at which the copybook's expansion begins — the one fact the merged driver needs to place a
    /// directive met inside the copybook in the resultant line frame, and the
    /// <see cref="DivisionCursor"/> of the library text, which starts in the division the COPY statement stands in and
    /// is read to the end of that text before this method takes up the text after the COPY.</para>
    /// <para><paramref name="division"/> is the cursor of the TEXT these blocks belong to — the merged driver hands this
    /// method one block per directive boundary, and the division a COPY statement stands in is a fact of the text read up
    /// to it, not of the block. It is read through the end of <paramref name="mapped"/>.</para></summary>
    internal MappedText ExpandCopiesOneLevel(MappedText mapped, HashSet<string> alreadyIncluded, int depth,
        DivisionCursor division, Func<OneCopyResult, int, int, DivisionCursor, MappedText> expandCopybook)
    {
        string text = mapped.Text;
        if (depth > MaxCopyDepth)
        {
            Report(DiagnosticDescriptors.COBOL3622, mapped.LocateAt(0), MaxCopyDepth, LibraryTextCopyRule);
            return mapped;
        }
        // A block of ONE EMPTY LINE (a blank line between two directives) holds no COPY statement, and the writer below,
        // handed no content, would name its only piece by no file at all: hand the piece back as it stands.
        if (text.Length == 0) return mapped;

        var w = new OriginWriter();
        int pos = 0;
        while (pos < text.Length)
        {
            int copyIdx = FindStatementKeyword(text, pos, "COPY", EditionInfo.Of(dialectLevel, permissive), glued => ReportPlacement(mapped.LocateAt(glued),
                "COPY is glued to the character-string before it (no space follows the period, comma or semicolon), "
                + "so it forms no COPY statement — " + CopyPrecedingRule));
            if (copyIdx < 0)
            {
                w.AppendSlice(mapped, pos, text.Length - pos);
                break;
            }
            w.AppendSlice(mapped, pos, copyIdx - pos);
            var copyLine = mapped.PointAt(copyIdx);   // the COPY statement's own position: where an unexpanded one stays

            bool? standsInIdentification = division.InIdentificationDivisionAt(text, copyIdx);
            var one = ResolveOneCopy(mapped, copyIdx, alreadyIncluded, inLibraryText: depth > 0, standsInIdentification, out int afterCopy);
            // The source listing's record of the statement (DESIGN-listing.md section 4.4): the library text, placed by the
            // merged driver as it renders it, lies between Begin and End, so a COPY met inside it is its child. Asked only of a
            // trace that records: the arguments cost a LineOrigin per statement, which a compilation without a listing must not
            // pay (DESIGN-listing.md section 9).
            bool traced = Trace.Records && one.TextName is not null;
            if (traced)
                Trace.BeginInclusion(depth + 1, copyLine.Origin, mapped.PointAt(Math.Max(afterCopy - 1, copyIdx)).Origin, one.TextName!,
                    one.LibraryName, one.CopybookPath, one.Outcome switch
                    {
                        CopyOutcome.Found => TextInclusionOutcome.Found,
                        CopyOutcome.Circular => TextInclusionOutcome.Circular,
                        _ => TextInclusionOutcome.NotFound,
                    }, one.Suppress);
            if (one.Outcome == CopyOutcome.Found)
            {
                w.NewLine(copyLine);
                DivisionCursor LibraryCursor() => new(standsInIdentification, EditionInfo.Of(dialectLevel, permissive).HasCompilerDirectives);   // the library text starts where the COPY stands
                var library = LibraryCursor();
                var processed = expandCopybook(one, depth + 1, w.LineCount, library);   // CC + nested COPY + REPLACING on the copybook
                // The driver read the library text as written; the text after the COPY stands in the division the REPLACED text ends in.
                if (one.Replaces && !library.IsRespelled) (library = LibraryCursor()).Finish(processed.Text);
                division.Adopt(library);                                    // and the text goes on where the library text left it
                // §1985:XII.2.4 GR9: "each text word introduced appears on a debugging line if the COPY statement begins on
                // a debugging line" — the library text is written as debugging lines, so DebuggingLineRewriter's one decision
                // sees it on a debugging line.
                if (TextCarrier.DebugLine.HoldsLineAt(text, copyIdx)) AppendAsDebuggingLines(w, processed, copyLine);
                else w.AppendMapped(processed);
                w.NewLine(copyLine);
                // The text after the statement's period stays on the kind of line the statement ends on: the remainder of a
                // debugging line is still a debugging line.
                if (afterCopy < text.Length && TextCarrier.DebugLine.HoldsLineAt(text, afterCopy) && !RestOfLineBlank(text, afterCopy))
                    w.Append(TextCarrier.DebugLine.Text.AsSpan(), copyLine);
                alreadyIncluded.Remove(one.CopybookPath!);
            }
            else
            {
                w.Append(one.Note.AsSpan(), copyLine);
                w.NewLine(copyLine);
            }
            if (traced) Trace.EndInclusion();
            pos = afterCopy;
            // Nothing follows the statement in this block (a directive line comes next): the empty rest of its line is the
            // statement's own line, not the library text's last.
            if (pos == text.Length) w.AppendSlice(mapped, pos, 0);
        }
        division.Finish(text);
        return w.Finish();
    }

    /// <summary>The COPY statements of <paramref name="mapped"/>, text in the FALSE PATH of an IF or EVALUATE directive, read
    /// for their syntax alone: "COPY statements" are among the elements that "shall be syntactically correct in the initial
    /// source text and library text" (§2002:7.1; §2014:7.2; §2023:7.2.1), and the false path is part of that text, though
    /// its lines "may be omitted from the expanded compilation group". Each statement is parsed in its general format by
    /// <see cref="ParseCopyStatement"/>, the parse of an included one, with every syntax diagnostic it gives; its library text
    /// is never looked up or incorporated, so a false-path COPY of a library text that does not exist is no error.
    /// Returns the span of each statement (its COPY word to just past its separator period), whose text-words the
    /// statement's parse has already judged.</summary>
    internal List<(int Start, int End)> CheckOmittedCopyStatements(MappedText mapped)
    {
        var spans = new List<(int Start, int End)>();
        string text = mapped.Text;
        var edition = EditionInfo.Of(dialectLevel, permissive);
        for (int pos = 0; pos < text.Length;)
        {
            int copyIdx = FindStatementKeyword(text, pos, "COPY", edition, glued => ReportPlacement(mapped.LocateAt(glued),
                "COPY is glued to the character-string before it (no space follows the period, comma or semicolon), "
                + "so it forms no COPY statement — " + CopyPrecedingRule));
            if (copyIdx < 0) break;
            if (copyIdx > 0 && !CobolSpace.IsSeparator(text[copyIdx - 1]))
                ReportPlacement(mapped.LocateAt(copyIdx), $"COPY is not preceded by a space (it follows '{text[copyIdx - 1]}') — "
                    + CopyPrecedingRule);
            int end = Math.Max(ParseCopyStatement(mapped, copyIdx).End, copyIdx + "COPY".Length);
            spans.Add((copyIdx, end));
            pos = end;
        }
        return spans;
    }

    private static bool RestOfLineBlank(string text, int from)
    {
        for (int i = from; i < text.Length && text[i] != '\n'; i++)
            if (!CobolSpace.IsBlank(text.AsSpan(i, 1))) return false;
        return true;
    }

    /// <summary>Write <paramref name="library"/> with every line that holds text a debugging line (§1985:XII.2.4 GR9):
    /// the carrier goes in front of each non-blank line that does not start with one (a debugging line of the library
    /// text is kept as it is, and a blank line has no text word to introduce).</summary>
    private static void AppendAsDebuggingLines(OriginWriter w, MappedText library, LineOrigin at)
    {
        string carrier = TextCarrier.DebugLine.Text;
        for (int piece = 0; piece < library.Lines.Length; piece++)
        {
            int start = library.LineStart(piece);
            bool last = piece + 1 == library.Lines.Length;
            int next = last ? library.Text.Length : library.LineStart(piece + 1);
            int end = last ? next : next - 1;   // the line's text, without its newline
            if (!TextCarrier.DebugLine.IsAt(library.Text, start)
                && !CobolSpace.IsBlank(library.Text.AsSpan(start, end - start)))
                w.Append(carrier.AsSpan(), at);
            w.AppendSlice(library, start, next - start);
        }
    }

    /// <summary>Normalize library text to logical free form through the ONE §2023:6.5 walker the
    /// source text uses — <see cref="LogicalLineConverter.NormalizeToFreeFormMapped(string, ReferenceFormatDiagnostics, string, bool?, out ReferenceFormatMap, bool, IReadOnlyList{DirectiveStackOp}?, bool?, CommentEntryPins?, int)"/>
    /// — starting in <paramref name="copyFixed"/>, the format in effect for the COPY statement (§2023:7.3.24.3 GR3); null
    /// when that is unknown, and then detected as the compilation group's is). The text's own &gt;&gt;SOURCE FORMAT
    /// directives switch it (1), 5)); the resulting map is registered so a COPY inside this library text starts its
    /// library text in the format in effect THERE. Per line: the copybook's path and physical line.</summary>
    private MappedText NormalizeCopybookMapped(string text, string copybookPath, bool? copyFixed, bool? inIdentificationDivision,
        Func<string, string>? paragraphWordAsReplaced)
    {
        // Library text is read by the same §2023:6.5 walker WITH the compilation's reference-format diagnostics (§2023:6.5: the rules
        // of logical conversion apply to lines "of source text and library text"), sited at the copybook's own file and
        // line, so a rule broken in a copybook is reported as it is in the main source.
        var mapped = LogicalLineConverter.NormalizeToFreeFormMapped(text, _referenceFormatGates,
            copybookPath, copyFixed, out var formats, ccvsIndicators,
            implicitOps: implicitFormatOps?.In(_inclusions + 1),   // GR14's implicit ops written IN this inclusion of the text
            savedFormats: savedFormats,
            startsInIdentificationDivision: inIdentificationDivision,
            pins: commentEntryPins,   // a candidate of this library text a previous run proved to be program text
            inclusion: ++_inclusions,   // … in THIS inclusion of it
            recordsDiscarded: Trace.Records,   // the comments and comment-entries it discards, for the listing
            paragraphWordAsReplaced: paragraphWordAsReplaced);
        _referenceFormats[copybookPath] = _inclusionFormats[_inclusions] = formats;
        return mapped;
    }

    /// <summary>Whether the blank line at <paramref name="at"/> is where logical conversion DISCARDED a
    /// <c>&gt;&gt;SOURCE FORMAT</c> line (§2023:6.5 GR1: "the SOURCE FORMAT directive line is logically discarded"). That
    /// stage runs before this one and leaves only the blank, so the merged driver cannot see the directive in the text
    /// it walks; it asks the registered map of the text the line was read from (the directive inside a
    /// COPY or REPLACE statement, §2023:7.3.3 SR8b and inside pseudo-text, §2023:7.2.3.3 SR10 / §2023:7.2.4.3 SR10).</summary>
    internal bool IsDiscardedFormatDirective(SourceOrigin at)
        => _referenceFormats.TryGetValue(at.File, out var map) && map.HoldsDirectiveAt(at.Line);
}
