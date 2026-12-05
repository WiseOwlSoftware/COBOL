// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Compiler.Binding;                 // EditionContext, the At(IToken) cursor
using WiseOwl.Cobol.Editions;                // ConstructRegistry, Constructs
using WiseOwl.Cobol.Frontend.Common;         // SourcePoint
using WiseOwl.Cobol.Frontend.Parsing;      // CobolParserCore
using WiseOwl.Cobol.Frontend.Preprocessor;   // AreaPlacement, FixedFormAreas

namespace WiseOwl.Cobol.Compiler.Validation;

using Core = CobolParserCore;

/// <summary>
/// ⛔ THE ONE SCREEN OF COBOL-85'S AREAS A AND B (kb/Work PB3147). ANSI X3.23-1985 split the program-text area of a
/// fixed-form line at margin B into area A (character positions 8–11) and area B (position 12 to margin R) and placed
/// an AREA-A ITEM by where it STARTS and all other text by where it BEGINS ITS LINE:
/// <list type="bullet">
/// <item>an AREA-A ITEM — a division header, a section header, a paragraph header, a level indicator (FD, SD, RD),
/// level-number 01 or 77, DECLARATIVES, END DECLARATIVES, an end marker — STARTS in area A, positions 8-11, whether or
/// not it begins the line (a section header "must start in area A", §1985:IV.7.3.2; a paragraph header "starts in area
/// A of any line following the first line of a division or a section", §1985:IV.7.3.3), so <c>X. Y.</c> with Y in
/// position 11 is legal. The one exception is DECLARATIVES and END DECLARATIVES, which "must each appear on a line by
/// itself" (§1985:IV.7.5) and so must also begin their line (<see cref="AreaItems.LineAlone"/>) (row
/// <c>fixed-form-area-a-item-outside-area-a-2002</c>, COBOL3734);</item>
/// <item>every other text that begins a line — a sentence, a statement, an entry or clause continued on a later line,
/// a separator period — begins in area B (row <c>fixed-form-text-in-area-a-2002</c>, COBOL3735). A level-number
/// other than 01 and 77 may begin in either area: COBOL-85 lets entries be indented by level.</item>
/// </list>
/// ISO/IEC 1989:2002 removed the areas: the program-text area "begins in character position 8 and terminates with the
/// character position immediately to the left of margin R" (ISO §2023:6.3.1) and an entry is continued "in the
/// program-text area of a subsequent line" (§2023:6.3.5), so both rows are introductions of 2002 and the pass asks
/// nothing from COBOL-2002 on. Free form (§2023:6.4.1) has no areas at any edition.
/// <para>THE CONTINUATION LINE IS THE REFERENCE FORMAT'S (kb/Work PB3168). X3.23-1985 also requires "Area A of a
/// continuation line [to] be blank" (the hyphen in the indicator area): the same text-in-area-A row, but the text of a
/// continued literal's tail is no token's start, so this pass cannot place it. The §2023:6.5 logical conversion, which alone
/// sees the indicator, reports it (<c>ReferenceFormatDiagnostics.OnContinuationTextInAreaA</c>) as a FRONT-END error
/// at every edition this pass screens (the row is not yet introduced there, an error on both axes), so a compilation
/// that holds such a line ends before the bind and this pass never sees its token: the line is reported once.</para>
/// <para>WHY ONE PASS OVER THE TOKENS. The rule has two arms, and each needs the other's knowledge: which tokens head
/// an area-A item is the GRAMMAR's (the parse tree), the area a token begins in is the REFERENCE FORMAT's
/// (<see cref="FixedFormAreas"/>, the record the §2023:6.5 logical conversion keeps of each fixed-form line's areas, read
/// through the source map at the place the token was laid out at, so a token from library text or REPLACE text is placed
/// where the user wrote it), and WHETHER it begins its line is a fact of the RESULTANT program, which is judged only after
/// COPY and REPLACE (§1985:XII.2.4 GR8; kb/Work PB5313): the walk reads it from the token before. The pass collects the
/// heads (<see cref="AreaItems"/>) and then asks every token once, so a token that is not
/// a head is screened by the second arm automatically — a new statement, clause or entry needs no change here. It
/// runs pre-bind, beside <see cref="LevelNumberPass"/>: a pure syntax rule over the raw tree whose diagnostics join
/// the edition gates' instead of pre-empting them.</para>
/// </summary>
internal sealed class AreaPlacementPass(EditionContext edition, FixedFormAreas areas) : IRuleWalkParticipant
{
    private readonly AreaItems _items = new();
    private int _previousLine;   // the resultant line the token before ends on, in text order (the walk's order)

    /// <summary>The screen of every token of the group's raw parse tree against COBOL-85's areas, for the fused pre-bind walk (kb/Work
    /// PB6816), or null when the edition has no areas or admits both placements. The heads of the area-A items are collected by the same
    /// walk BEFORE the token that each head concerns is reached (a head is registered when its node, or the node whose children
    /// hold it, is entered, which precedes every token of that node), so the token screen needs no walk of its own.</summary>
    internal static AreaPlacementPass? For(EditionContext edition)
    {
        if (edition.Areas is not { } areas
            || (ConstructRegistry.IsAvailable(edition.Edition, Constructs.FixedFormAreaAItemOutsideAreaA2002)
                && ConstructRegistry.IsAvailable(edition.Edition, Constructs.FixedFormTextInAreaA2002)))
            return null;
        return new AreaPlacementPass(edition, areas);
    }

    public void Register(ParseTreeWalk.RuleSetBuilder rules)
    {
        rules.On<Core.ConfigurationSectionContext>(_items.OnConfigurationSection);
        rules.On<Core.InputOutputSectionContext>(_items.OnInputOutputSection);
        rules.On<Core.FileSectionContext>(_items.OnFileSection);
        rules.On<Core.WorkingStorageSectionContext>(_items.OnWorkingStorageSection);
        rules.On<Core.LocalStorageSectionContext>(_items.OnLocalStorageSection);
        rules.On<Core.LinkageSectionContext>(_items.OnLinkageSection);
        rules.On<Core.CommunicationSectionContext>(_items.OnCommunicationSection);
        rules.On<Core.ReportSectionContext>(_items.OnReportSection);
        rules.On<Core.ScreenSectionContext>(_items.OnScreenSection);
        rules.On<Core.SectionDefinitionContext>(_items.OnSectionDefinition);
        rules.On<Core.DeclarativeSectionContext>(_items.OnDeclarativeSection);
        rules.On<Core.IdentificationParagraphContext>(_items.OnIdentificationParagraph);
        rules.On<Core.OptionsParagraphContext>(_items.OnOptionsParagraph);
        rules.On<Core.ConfigurationParagraphContext>(_items.OnConfigurationParagraph);
        rules.On<Core.FileControlParagraphContext>(_items.OnFileControlParagraph);
        rules.On<Core.IoControlParagraphContext>(_items.OnIoControlParagraph);
        rules.On<Core.ParagraphDefinitionContext>(_items.OnParagraphDefinition);
        rules.On<Core.DeclarativeParagraphContext>(_items.OnDeclarativeParagraph);
        rules.On<Core.FileDescriptionEntryContext>(_items.OnFileDescriptionEntry);
        rules.On<Core.SortMergeDescriptionEntryContext>(_items.OnSortMergeDescriptionEntry);
        rules.On<Core.ReportDescriptionEntryContext>(_items.OnReportDescriptionEntry);
        rules.On<Core.CommunicationDescriptionEntryContext>(_items.OnCommunicationDescriptionEntry);
        rules.On<Core.DeclarativePartContext>(_items.OnDeclarativePart);
        rules.On<Core.LevelNumberContext>(_items.OnLevelNumber);
        rules.OnEveryRule(_items.OnEveryRule);
        rules.OnTerminal(OnTerminal);
    }

    private void OnTerminal(ITerminalNode terminal)
    {
        var token = terminal.Symbol;
        if (token.Type == TokenConstants.EOF) return;
        // A token begins its line when no token of the program text precedes it on its RESULTANT line (kb/Work
        // PB5313): the program is judged after COPY and REPLACE (§1985:XII.2.4 GR8), so a line a replacement
        // introduces is a line, and text a stage dropped (a REPLACE statement's own) is no text before it.
        bool beginsLine = token.Line != _previousLine;
        _previousLine = FixedFormAreas.LastLineOf(token);   // a token may span lines
        if (terminal is not IErrorNode)
            Screen(token, areas.PlacementAt(token.Line, token.Column, beginsLine, out var written), written, _items, edition);
    }

    private static void Screen(IToken token, AreaPlacement placement, SourcePoint? written, AreaItems items,
        EditionContext edition)
    {
        if (placement == AreaPlacement.None) return;
        using var _ = edition.At(token);
        // A word a replacement placed is judged in the area its pseudo-text-2 writes it in (kb/Work PB5313), which is not
        // where the diagnostic stands, so the message names it.
        string area(string which) => written is { } at
            ? $"begins in area {which}, where pseudo-text-2 writes it (line {at.Origin.Line} of {Path.GetFileName(at.Origin.File)})"
            : $"begins in area {which}";
        if (items.Heads.TryGetValue(token.TokenIndex, out string? item))
        {
            // An area-A item is placed by where it starts, not by whether it begins the line (§1985:IV.7.3.2 "must start in
            // area A"; §1985:IV.7.3.3 "starts in area A of any line").
            // §1985:IV.7.5: DECLARATIVES and END DECLARATIVES "must each appear on a line by itself", so they must begin it.
            bool startsInAreaA = placement == AreaPlacement.BeginsLineInAreaA
                || (placement == AreaPlacement.WithinLineInAreaA && !items.LineAlone.Contains(token.TokenIndex));
            if (!startsInAreaA)
                ConstructRegistry.Check(edition.Edition, edition, Constructs.FixedFormAreaAItemOutsideAreaA2002,
                    $"{item} {(placement == AreaPlacement.WithinLineInAreaB ? "follows other text of its line, in area B"
                        : placement == AreaPlacement.WithinLineInAreaA ? "must begin its line (it follows other text of it)" : area("B"))}");
        }
        else if (placement == AreaPlacement.BeginsLineInAreaA && !items.EitherArea.Contains(token.TokenIndex))
            ConstructRegistry.Check(edition.Edition, edition, Constructs.FixedFormTextInAreaA2002,
                token.Type == Core.DOT ? $"a separator period {area("A")}" : $"'{token.Text}' {area("A")}");
    }

    /// <summary>
    /// The tokens that head an AREA-A ITEM, each with the words that name it in a diagnostic, and the level-numbers
    /// that may begin in either area. A head is a context's first token where the grammar gives the item a rule of
    /// its own (the section headers, the paragraphs, the level indicators, DECLARATIVES, the level-number); the
    /// headers some rules write INLINE — the IDENTIFICATION / ENVIRONMENT / DATA / PROCEDURE DIVISION header, the
    /// METHOD-ID, INTERFACE-ID, FACTORY and OBJECT paragraph headers, the END PROGRAM / FUNCTION / CLASS / FACTORY /
    /// OBJECT / METHOD / INTERFACE markers and END DECLARATIVES — are found by their spelling among a rule's own
    /// children (<see cref="AreaItems.OnEveryRule"/>), so a definition that writes one inline needs no rule of its own here.
    /// </summary>
    private sealed class AreaItems
    {
        /// <summary>Token index → the area-A item the token heads.</summary>
        public Dictionary<int, string> Heads { get; } = [];

        /// <summary>The heads that must begin their line (DECLARATIVES, END DECLARATIVES: §1985:IV.7.5).</summary>
        public HashSet<int> LineAlone { get; } = [];

        /// <summary>The level-numbers other than 01 and 77, which COBOL-85 lets begin in area A or area B.</summary>
        public HashSet<int> EitherArea { get; } = [];

        /// <summary>The paragraph-header keywords a rule writes inline, each followed by its separator period.</summary>
        private static readonly HashSet<int> InlineParagraphHeaders =
            [Core.PROGRAM_ID, Core.FUNCTION_ID, Core.CLASS_ID, Core.INTERFACE_ID, Core.METHOD_ID, Core.FACTORY, Core.OBJECT];

        /// <summary>The words an END marker ends (the METHOD marker's word is the <c>methodKeyword</c> rule).</summary>
        private static readonly HashSet<int> EndMarkerWords =
            [Core.PROGRAM, Core.FUNCTION, Core.CLASS, Core.FACTORY, Core.OBJECT, Core.INTERFACE];

        private void Head(IToken? token, string item)
        {
            if (token is not null) Heads.TryAdd(token.TokenIndex, item);
        }

        private bool Section(ParserRuleContext ctx)
        {
            Head(ctx.Start, $"the section header {ctx.Start.Text} SECTION");
            return true;
        }

        private bool Paragraph(ParserRuleContext ctx)
        {
            Head(ctx.Start, $"the paragraph header {ctx.Start.Text}");
            return true;
        }

        private bool LevelIndicator(ParserRuleContext ctx)
        {
            Head(ctx.Start, $"the level indicator {ctx.Start.Text}");
            return true;
        }

        public bool OnEveryRule(ParserRuleContext node)
        {
            int n = node.ChildCount;
            for (int i = 0; i < n; i++)
            {
                if (node.GetChild(i) is not ITerminalNode { Symbol: var token }) continue;
                var next = i + 1 < n ? node.GetChild(i + 1) : null;
                var nextToken = (next as ITerminalNode)?.Symbol;
                if (token.Type == Core.DIVISION && i > 0 && node.GetChild(i - 1) is ITerminalNode { Symbol: var name })
                    Head(name, $"the division header {name.Text} DIVISION");
                else if (token.Type == Core.END && nextToken?.Type == Core.DECLARATIVES)
                {
                    Head(token, "END DECLARATIVES");
                    LineAlone.Add(token.TokenIndex);
                }
                else if (token.Type == Core.END
                    && ((nextToken is not null && EndMarkerWords.Contains(nextToken.Type)) || next is Core.MethodKeywordContext))
                    Head(token, $"the end marker END {next!.GetText()}");
                else if (InlineParagraphHeaders.Contains(token.Type) && nextToken?.Type == Core.DOT)
                    Head(token, $"the paragraph header {token.Text}");
            }
            return true;
        }

        // ── Section headers ──────────────────────────────────────────────────────────────────────────────────
        public bool OnConfigurationSection(Core.ConfigurationSectionContext ctx) => Section(ctx);
        public bool OnInputOutputSection(Core.InputOutputSectionContext ctx) => Section(ctx);
        public bool OnFileSection(Core.FileSectionContext ctx) => Section(ctx);
        public bool OnWorkingStorageSection(Core.WorkingStorageSectionContext ctx) => Section(ctx);
        public bool OnLocalStorageSection(Core.LocalStorageSectionContext ctx) => Section(ctx);
        public bool OnLinkageSection(Core.LinkageSectionContext ctx) => Section(ctx);
        public bool OnCommunicationSection(Core.CommunicationSectionContext ctx) => Section(ctx);
        public bool OnReportSection(Core.ReportSectionContext ctx) => Section(ctx);
        public bool OnScreenSection(Core.ScreenSectionContext ctx) => Section(ctx);
        public bool OnSectionDefinition(Core.SectionDefinitionContext ctx) => Section(ctx);
        public bool OnDeclarativeSection(Core.DeclarativeSectionContext ctx) => Section(ctx);

        // ── Paragraph headers ────────────────────────────────────────────────────────────────────────────────
        public bool OnIdentificationParagraph(Core.IdentificationParagraphContext ctx) => Paragraph(ctx);
        public bool OnOptionsParagraph(Core.OptionsParagraphContext ctx) => Paragraph(ctx);
        // The grammar's last alternative, `unrecognizedClause DOT`, is no paragraph: ClosedFormatPass refuses it by name
        // (COBOL1971), and it heads no area-A item, so a literal or a number written after SOURCE-COMPUTER draws that one
        // verdict and not a second, area-A one about a header nobody wrote (kb/Work PB5905).
        public bool OnConfigurationParagraph(Core.ConfigurationParagraphContext ctx) =>
            ctx.unrecognizedClause() is null ? Paragraph(ctx) : true;
        public bool OnFileControlParagraph(Core.FileControlParagraphContext ctx) => Paragraph(ctx);
        public bool OnIoControlParagraph(Core.IoControlParagraphContext ctx) => Paragraph(ctx);
        public bool OnParagraphDefinition(Core.ParagraphDefinitionContext ctx) => Paragraph(ctx);
        public bool OnDeclarativeParagraph(Core.DeclarativeParagraphContext ctx) => Paragraph(ctx);

        // ── Level indicators, DECLARATIVES, level-numbers ────────────────────────────────────────────────────
        public bool OnFileDescriptionEntry(Core.FileDescriptionEntryContext ctx) => LevelIndicator(ctx);
        public bool OnSortMergeDescriptionEntry(Core.SortMergeDescriptionEntryContext ctx) => LevelIndicator(ctx);
        public bool OnReportDescriptionEntry(Core.ReportDescriptionEntryContext ctx) => LevelIndicator(ctx);
        public bool OnCommunicationDescriptionEntry(Core.CommunicationDescriptionEntryContext ctx) => LevelIndicator(ctx);

        public bool OnDeclarativePart(Core.DeclarativePartContext ctx)
        {
            Head(ctx.Start, "DECLARATIVES");
            LineAlone.Add(ctx.Start.TokenIndex);
            return true;
        }

        public bool OnLevelNumber(Core.LevelNumberContext ctx)
        {
            // A level-number is a word of one digit or two, so level 1 is spelled 1 or 01 and level 77 only 77.
            if (ctx.Start.Text is "1" or "01" or "77")
                Head(ctx.Start, $"level-number {ctx.Start.Text}");
            else
                EitherArea.Add(ctx.Start.TokenIndex);
            return true;
        }
    }
}
