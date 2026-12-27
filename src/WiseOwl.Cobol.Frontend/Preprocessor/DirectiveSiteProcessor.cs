// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Diagnostics;

namespace WiseOwl.Cobol.Frontend.Preprocessor;

/// <summary>Where one compiler-directive line was written, in the final line frame, so a rule about a
/// directive's position can be decided against the parser's token lines.</summary>
/// <param name="Line">The 1-based resultant-text line, directly comparable to a token's <c>Start.Line</c>
/// (the <c>&gt;&gt;TURN</c> events are anchored the same way).</param>
/// <param name="Word">The compiler-directive word, upper-cased (§2023:7.3.3 SR6 / §2023:8.12).</param>
/// <param name="AllForm">True for a <c>&gt;&gt;PUSH ALL</c> / <c>&gt;&gt;POP ALL</c>, the form §2023:7.3.22.3 SR3 and
/// §2023:7.3.20.3 SR3 confine to positions between clauses / statements of a compilation unit.</param>
/// <param name="NamedRow">For a <c>&gt;&gt;PUSH</c> / <c>&gt;&gt;POP</c> that names a directive (§2023:7.3.20.2 / §2023:7.3.22.2
/// <c>directive-name</c>): that directive's <c>constructs/</c> row. §2023:7.3.20.3 SR2 / §2023:7.3.22.3 SR2, the PUSH or
/// POP "shall not be specified where directive-name must not be specified", so the named row's placement rule
/// judges the PUSH/POP too. Null for every other directive and for the ALL form.</param>
/// <param name="Column">The 0-based resultant column of the directive's indicator on <paramref name="Line"/>, where a
/// diagnostic about the directive points, mapped to the physical column through the source map.</param>
public readonly record struct DirectiveSite(int Line, string Word, bool AllForm = false, string? NamedRow = null, int Column = 0);

/// <summary>
/// The position-ruled compiler directives (ISO §2023:7.3): the three whose syntax rules are about where the directive
/// is written rather than what it does,
/// <list type="bullet">
/// <item>§2023:7.3.25.3 SR5, "A TURN directive shall not be specified within an exception processing PERFORM statement."</item>
/// <item>§2023:7.3.22.3 SR4, "The PUSH directive shall not be specified within an exception checking PERFORM statement."</item>
/// <item>§2023:7.3.20.3 SR4, "The POP directive shall not be specified within an exception checking PERFORM statement."</item>
/// </list>
/// This stage records each one's <see cref="DirectiveSite"/> on the final text, which is the only frame in which
/// a directive line number and a parser token line number are the same number (COPY expansion is already done;
/// every stage from here on is line-count preserving). The binder's one lexical-containment predicate then
/// decides all three bans, each a flat ban reported as a suppressible conformance warning:
/// <b>one shared predicate for TURN/PUSH/POP</b>.
///
/// <para>It also consumes the two lines no other stage owns. The conditional-compilation driver leaves
/// <c>&gt;&gt;PUSH</c> and <c>&gt;&gt;POP</c> in the text (<c>TextStages.LeftDirectives</c>), because it runs before
/// COPY expansion has settled the line frame and therefore cannot say which resultant line a directive ended on; they
/// are blanked here, at the point where their position is knowable. Before
/// blanking a PUSH/POP it records the line as a <see cref="DirectiveStackOp"/>: the §2023:7.3.20 / §2023:7.3.22 directive
/// state semantics are the <see cref="DirectiveStateStack"/>, which every later stage holding directive state
/// replays over these ops, and the unsuccessful-POP warning of §2023:7.3.20.4 GR2 is issued here, for every
/// directive but SOURCE FORMAT, whose saved states the format stage holds (<see cref="SavedFormatWalk"/>).
/// <c>&gt;&gt;TURN</c>'s line is not blanked here: <see cref="TurnDirectiveProcessor"/> owns that directive's
/// parse, its syntax rules and its blanking, and this stage runs just before it.</para>
/// </summary>
public static class DirectiveSiteProcessor
{
    /// <summary>The directive words whose syntax rules are about the directive's position. One set: a fourth
    /// such rule is one entry here plus one row in the binder's ban table, with no new mechanism.</summary>
    public static readonly IReadOnlySet<string> PositionRuled =
        new HashSet<string>(CobolKeywords.Comparer) { "TURN", "PUSH", "POP" };

    /// <summary>Of those, the ones no dedicated stage owns, so this stage consumes the line (blank, never
    /// delete, line-count preserving).</summary>
    private static readonly IReadOnlySet<string> Consumed =
        new HashSet<string>(CobolKeywords.Comparer) { "PUSH", "POP" };

    /// <summary>The directive words whose row carries a placement rule
    /// (<see cref="ConstructDialectStatus.Placement"/>), derived from the catalog so a directive with a new placement
    /// restriction is one <c>constructs/</c> field. Their sites are recorded too: the post-parse
    /// <c>DirectivePlacementPass</c> judges the rules that need the parse tree.</summary>
    private static readonly IReadOnlySet<string> PlacementRuled =
        CompilerDirectiveCatalog.Words.Where(w => CompilerDirectiveCatalog.Find(w)?.Placement is not null)
            .ToHashSet(CobolKeywords.Comparer);

    /// <summary>The one judge of <see cref="DirectivePlacementRule.BeforeFirstCompilationUnit"/> (§2023:7.3.10.3 SR1,
    /// COBOL2652): a directive whose row carries that rule, and a PUSH or POP that names
    /// it (§2023:7.3.20.3 SR2, §2023:7.3.22.3 SR2: "shall not be specified where directive-name must not be specified"), written
    /// on a line after <paramref name="firstUnitLine"/> is a placement violation. The line is the boundary the
    /// COBOL-WORDS stage reports, because that stage is the one that reads the unit's header as the group's own
    /// <c>&gt;&gt;COBOL-WORDS</c> synonyms spell it; this stage cannot, so it never judges the rule on the raw text.</summary>
    /// <param name="sites">The sites <see cref="Process"/> recorded.</param>
    /// <param name="firstUnitLine">The 1-based line the first compilation unit begins on, or <see cref="int.MaxValue"/>.</param>
    /// <param name="diagnostics">Receives a COBOL2652 for each violation.</param>
    /// <param name="sourcePath">The file a report names where <paramref name="lineMap"/> does not place the line.</param>
    /// <param name="lineMap">The map from a line of the processed text to its file and physical line, or null when the two
    /// are the same.</param>
    public static void JudgeFirstUnitPlacement(IReadOnlyList<DirectiveSite> sites, int firstUnitLine,
        DiagnosticBag diagnostics, string sourcePath = "<source>", SourceLineMap? lineMap = null)
    {
        foreach (var site in sites)
        {
            if (site.Line <= firstUnitLine) continue;
            bool named = site.NamedRow is not null;
            if ((named ? ConstructRegistry.Find(site.NamedRow!) : CompilerDirectiveCatalog.Find(site.Word))
                    is not { Placement: { Rule: DirectivePlacementRule.BeforeFirstCompilationUnit } placement } subject)
                continue;
            diagnostics.ReportError(DiagnosticCatalog.DirectivePlacementViolation.Code,
                named
                    ? $">>{site.Word} {subject.DirectiveWords[0]} is written where {subject.DirectiveWords[0]} must not be specified "
                      + $"(ISO §2023:7.3.20.3 SR2, §2023:7.3.22.3 SR2) — \"{placement.Text}\" ({EditionInfo.Designated(placement.Citation)})"
                    : $">>{site.Word} is written after the first compilation unit began — \"{placement.Text}\" "
                      + $"({EditionInfo.Designated(placement.Citation)}); write it before the first IDENTIFICATION DIVISION of the compilation group",
                lineMap?.Locate(site.Line, site.Column, sourcePath) ?? new SourceLocation(sourcePath, 0, site.Line - 1, site.Column), default);
        }
    }

    /// <summary>Record the position-ruled directive sites on <paramref name="lines"/>, record the PUSH/POP ops the
    /// later stages replay (<see cref="DirectiveStateStack"/>), warn for each unsuccessful named POP (§2023:7.3.20.4
    /// GR2, <c>COBOL2297</c>, here, once, because only this stage sees every PUSH/POP of the final text; a POP SOURCE is judged by
    /// <see cref="SavedFormatWalk.Apply(DirectiveStackOp, int)"/>), and
    /// consume the lines this stage owns (<see cref="DirectiveLines.Consume"/>).</summary>
    public static (IReadOnlyList<DirectiveSite> Sites, IReadOnlyList<DirectiveStackOp> StackOps) Process(
        DirectiveLines lines, EditionInfo edition, DiagnosticBag diagnostics, string sourcePath = "<source>", SourceLineMap? lineMap = null)
    {
        List<DirectiveSite>? sites = null;
        List<DirectiveStackOp>? ops = null;
        DirectiveStateStack? pairing = null;   // carries nothing: it answers GR2's "was it saved?" and no more
        // The one compiler-directive line parse, done once for every stage by DirectiveLines, the
        // indicator's optional space and the trailing inline comment are its rules, not this stage's.
        foreach (var line in lines.All)
        {
            var directive = line.Parsed;
            if (!PositionRuled.Contains(directive.Word) && !PlacementRuled.Contains(directive.Word)) continue;
            bool isOp = DirectiveStackOp.TryParse(directive, line.Line, out var op);
            var site = new DirectiveSite(line.Line, directive.Word, AllForm: isOp && op.Row is null,
                NamedRow: isOp ? op.Row : null, Column: line.Column);
            // Where a directive may stand is a rule of the editions that have it: below them the line is refused as a directive of a
            // later edition (COBOL0900), and its place is not judged.
            if (CompilerDirectiveCatalog.IsInForce(directive.Word, edition)) (sites ??= []).Add(site);
            // §2023:7.3.10.3 SR1 (COBOL-WORDS) is a rule about the text, judged against the first unit's first line (which
            // only the COBOL-WORDS stage can name, because a header may be spelled with that group's own synonym) by
            // JudgeFirstUnitPlacement over the sites recorded here. The rules that need the parse tree are judged by
            // DirectivePlacementPass from the same sites.
            if (!Consumed.Contains(directive.Word)) continue;
            if (isOp)
            {
                (ops ??= []).Add(op);
                // A POP SOURCE is the format stage's to judge: a PUSH in a false path saves for it, and that line is not here.
                if (!(pairing ??= new DirectiveStateStack()).Apply(op) && op.Row is not null and not Constructs.SourceFormatDirective2002
                    && diagnostics is not null)
                    DirectiveStateStack.ReportUnsuccessfulPop(diagnostics, edition, directive.Operand,
                        lineMap?.Locate(line.Line, site.Column, sourcePath) ?? new SourceLocation(sourcePath, 0, line.Index, site.Column));
            }
            lines.Consume(line);
        }
        return (sites ?? (IReadOnlyList<DirectiveSite>)[], ops ?? (IReadOnlyList<DirectiveStackOp>)[]);
    }
}
