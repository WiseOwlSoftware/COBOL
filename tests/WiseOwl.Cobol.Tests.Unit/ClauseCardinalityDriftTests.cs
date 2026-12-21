// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using Antlr4.Runtime;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Frontend.Parsing;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

using Core = CobolParserCore;

/// <summary>
/// ⛔ EVERY CLOSED CLAUSE LIST DECIDES "EACH ELEMENT AT MOST ONCE" EXPLICITLY (ISO §2023:5.2.6.2, §2023:5.2.7).
/// A closed general format that prints each clause in its own bracket with no ellipsis allows each clause once; the
/// grammar writes the list as <c>clause*</c> (the order licence) and <c>ClosedFormatPass</c> counts the elements from
/// <see cref="ClauseCardinalities.ByClauseContext"/>. Two obligations keep that table total, both read from the
/// GENERATED parser rather than from a list somebody remembered:
/// <list type="bullet">
/// <item>every closed format of <see cref="ClosedFormats.ByContext"/> is either a clause-cardinality row or on the
/// reviewed exemption list below (a format whose elements mostly repeat, or a paragraph list) — a NEW closed format
/// cannot arrive without someone reading its printed figure for ellipses;</item>
/// <item>every <c>Repeatable</c> alternative a row names is still an alternative of its list — a dead entry would
/// silently stop exempting nothing and, worse, hide that the figure's ellipsis moved.</item>
/// </list></summary>
public sealed class ClauseCardinalityDriftTests : WiseOwlCobolTestBase
{
    /// <summary>The closed formats whose figure was read and does NOT print every element once: I-O-CONTROL
    /// repeats most of its elements; SOURCE-COMPUTER holds a single element. (The configuration section and the
    /// identification division list paragraphs, each bracketed once, and are rows; SPECIAL-NAMES
    /// prints four once-only clauses and, at 85, a fixed sequence, and is a row.)</summary>
    private static readonly IReadOnlySet<Type> ReviewedExemptions = new HashSet<Type>
    {
        typeof(Core.IoControlClauseContext),
        typeof(Core.SourceComputerParagraphContext),
    };

    private static IReadOnlyList<Type> AlternativesOf(Type listContext) =>
        listContext
            .GetMethods(BindingFlags.Public | BindingFlags.Instance | BindingFlags.DeclaredOnly)
            .Where(m => m.GetParameters().Length == 0
                        && typeof(ParserRuleContext).IsAssignableFrom(m.ReturnType)
                        && m.ReturnType != listContext)
            .Select(m => m.ReturnType)
            .Distinct()
            .ToList();

    /// <summary>The elements a figure counts in <paramref name="listContext"/>: its alternatives, a meta-language term whose format prints
    /// its own sub-figure (<see cref="ClauseFigure.MetaTerms"/>) replaced by that term's alternatives.</summary>
    private static IEnumerable<Type> ElementsOf(Type listContext, ClauseFigure figure) =>
        AlternativesOf(listContext).SelectMany(t => figure.MetaTerms.Contains(t) ? AlternativesOf(t) : [t]);

    [Fact]
    public void EveryClosedFormat_IsARowOrAReviewedExemption()
    {
        Assert.NotEmpty(ClosedFormats.ByContext);   // a probe that finds nothing is not a green result
        var undecided = ClosedFormats.ByContext.Keys
            .Where(t => !ClauseCardinalities.ByClauseContext.ContainsKey(t) && !ReviewedExemptions.Contains(t))
            .Select(t => t.Name).ToList();
        Assert.True(undecided.Count == 0,
            "a closed general format has no ClauseCardinalities row and is not a reviewed exemption: "
            + string.Join(", ", undecided) + ". Read its printed figure (scripts/render-spec-page.py): when every "
            + "element is in its own bracket with no ellipsis, add a row; when elements repeat, add it to "
            + "ReviewedExemptions with the reason.");
        var stale = ReviewedExemptions.Where(t => !ClosedFormats.ByContext.ContainsKey(t)).Select(t => t.Name).ToList();
        Assert.True(stale.Count == 0, "ReviewedExemptions names a context that is no longer a closed format: " + string.Join(", ", stale));
        var both = ReviewedExemptions.Where(ClauseCardinalities.ByClauseContext.ContainsKey).Select(t => t.Name).ToList();
        Assert.True(both.Count == 0, "a context is both a ClauseCardinalities row and an exemption: " + string.Join(", ", both));
    }

    [Fact]
    public void EveryRepeatableAlternative_IsStillAnAlternativeOfItsList()
    {
        foreach (var (list, row) in ClauseCardinalities.ByClauseContext)
        {
            var listed = AlternativesOf(list).ToHashSet();
            Assert.NotEmpty(listed);
            foreach (var figure in row.Figures())
            {
                var alternatives = ElementsOf(list, figure).ToHashSet();
                var dead = figure.Repeatable.Concat(figure.NotInFigure).Concat(figure.MetaTerms)
                    .Where(t => !alternatives.Contains(t) && !(figure.MetaTerms.Contains(t) && listed.Contains(t)))
                    .Select(t => t.Name).ToList();
                Assert.True(dead.Count == 0, $"{list.Name}'s {row.Format} Repeatable, NotInFigure or MetaTerms set names "
                    + $"{string.Join(", ", dead)}, which the grammar no longer offers there");
                var both = figure.Repeatable.Intersect(figure.NotInFigure).Select(t => t.Name).ToList();
                Assert.True(both.Count == 0, $"{list.Name}'s {row.Format} classifies {string.Join(", ", both)} both as a "
                    + "repeatable element of the figure and as no element of it");
            }
        }
    }

    /// <summary>⛔ A FIXED SEQUENCE RANKS EXACTLY THE FIGURE'S ELEMENTS (ISO §2023:5.2.1): every
    /// alternative of the list outside <see cref="ClauseFigure.NotInFigure"/>, once-only and repeatable alike. A row
    /// whose figure binds the order (<see cref="ClauseFigure.Sequence"/>) is read by <c>ClosedFormatPass</c> as a rank per
    /// element; an alternative the sequence does not name would be written anywhere unchecked, and one it names that
    /// the grammar does not offer is a dead rank. Both are read from the GENERATED parser, so a clause added to the
    /// OPTIONS paragraph or the CONFIGURATION SECTION cannot arrive unranked.</summary>
    [Fact]
    public void EveryFixedSequence_RanksExactlyTheOnceOnlyAlternatives()
    {
        var ordered = ClauseCardinalities.ByClauseContext
            .SelectMany(r => r.Value.Figures().Select(figure => (List: r.Key, Format: r.Value.Format, Row: figure)))
            .Where(r => r.Row.Sequence is not null).ToList();
        Assert.True(ordered.Count >= 4, "the OPTIONS paragraph, CONFIGURATION SECTION and identification division rows "
            + "(and the identification division's COBOL-85 figure) must carry a Sequence");
        foreach (var (list, format, row) in ordered)
        {
            var elements = AlternativesOf(list).Where(t => !row.NotInFigure.Contains(t)).ToHashSet();
            var ranked = row.Sequence!.ToHashSet();
            Assert.True(ranked.Count == row.Sequence!.Count, $"{list.Name}'s {format} Sequence names an element twice");
            var unranked = elements.Except(ranked).Select(t => t.Name).ToList();
            Assert.True(unranked.Count == 0, $"{list.Name}'s {format} Sequence does not rank {string.Join(", ", unranked)}: read "
                + "the printed figure (scripts/render-spec-page.py) and place it where the figure prints it");
            var dead = ranked.Except(elements).Select(t => t.Name).ToList();
            Assert.True(dead.Count == 0, $"{list.Name}'s {format} Sequence ranks {string.Join(", ", dead)}, which is not an "
                + "element of the figure among the list's alternatives");
        }
    }

    /// <summary>The OPTIONS paragraph's clause list (§2023:11.9.2) has no error production, so the closed-format obligation
    /// cannot see it: pin that it is a row, that nothing in it repeats, and that its sequence is the figure's.</summary>
    [Fact]
    public void TheOptionsClauseRow_RanksTheSevenClausesInTheFiguresSequence()
    {
        Assert.True(ClauseCardinalities.ByClauseContext.TryGetValue(typeof(Core.OptionsClauseContext), out var row));
        Assert.Empty(row!.Figure.Repeatable);
        Assert.Equal(
            [
                typeof(Core.ArithmeticClauseContext), typeof(Core.DefaultRoundedClauseContext),
                typeof(Core.EntryConventionClauseContext), typeof(Core.FloatBinaryClauseContext),
                typeof(Core.FloatDecimalClauseContext), typeof(Core.OptionsInitializeClauseContext),
                typeof(Core.IntermediateRoundingClauseContext),
            ],
            row.Figure.Sequence!);
    }

    /// <summary>⛔ THE IDENTIFICATION DIVISION IS SCREENED AGAINST ITS EDITION'S FIGURE. Below 2002 the
    /// COBOL-85 figure ranks the five comment-entry paragraphs in their printed sequence and leaves the OPTIONS
    /// paragraph (a 2002 introduction) uncounted; from 2002 the ISO §2023:11.2.1 figure ranks OPTIONS alone. Pinned through
    /// <see cref="ClauseList.At"/>, the one method <c>ClosedFormatPass</c> asks, so the edition edge cannot drift.</summary>
    [Fact]
    public void TheIdentificationDivisionRow_ScreensTheCobol85FigureBelow2002()
    {
        Assert.True(ClauseCardinalities.ByClauseContext.TryGetValue(typeof(Core.IdentificationParagraphContext), out var row));
        var cobol85 = row!.At(1985);
        Assert.Equal("§1985:VI.3.2.1", row.Format.CitationIn(EditionInfo.Of(85)));   // the 1985 figure is cited by its own subclause
        Assert.Equal(
            [
                typeof(Core.AuthorParagraphContext), typeof(Core.InstallationParagraphContext),
                typeof(Core.DateWrittenParagraphContext), typeof(Core.DateCompiledParagraphContext),
                typeof(Core.SecurityParagraphContext),
            ],
            cobol85.Sequence!);
        Assert.Contains(typeof(Core.OptionsParagraphContext), cobol85.NotInFigure);
        foreach (int year in new[] { 2002, 2014, 2023 })
        {
            var figure = row.At(year);
            Assert.Same(row.Figure, figure);
            Assert.Equal([typeof(Core.OptionsParagraphContext)], figure.Sequence!);
        }
    }

    /// <summary>⛔ THE OBJECT-COMPUTER PARAGRAPH IS COUNTED BY THE TABLE, NOT BY THE BINDER. From 2002 its
    /// two clauses sit in choice indicators (ISO §2023:12.3.6.2; §2023:5.2.6.4: each at most once, any order) — a free
    /// sequence; below 2002 the COBOL-85 figure ranks MEMORY SIZE, PROGRAM COLLATING SEQUENCE and SEGMENT-LIMIT in that
    /// sequence, each once. Pinned through <see cref="ClauseList.At"/>, the method <c>ClosedFormatPass</c> asks.</summary>
    [Fact]
    public void TheObjectComputerRow_ScreensTheCobol85FigureBelow2002()
    {
        Assert.True(ClauseCardinalities.ByClauseContext.TryGetValue(typeof(Core.ObjectComputerClauseContext), out var row));
        var cobol85 = row!.At(1985);
        Assert.Equal("§1985:VI.4.4.2", row.Format.CitationIn(EditionInfo.Of(85)));
        Assert.Equal(
            [
                typeof(Core.MemorySizeClauseContext), typeof(Core.ProgramCollatingSequenceClauseContext),
                typeof(Core.SegmentLimitClauseContext),
            ],
            cobol85.Sequence!);
        Assert.Contains(typeof(Core.CharacterClassificationClauseContext), cobol85.NotInFigure);
        Assert.False(cobol85.ChoiceIndicators);   // three separate brackets: COBOL2423, not the choice-indicator reader
        foreach (int year in new[] { 2002, 2014, 2023 })
        {
            var figure = row.At(year);
            Assert.Same(row.Figure, figure);
            Assert.Null(figure.Sequence);   // choice indicators: any order
            Assert.True(figure.ChoiceIndicators);   // 5.2.6.4: a repeat is the one choice-indicator reader's COBOL2104
            Assert.DoesNotContain(typeof(Core.ProgramCollatingSequenceClauseContext), figure.Repeatable);
            Assert.DoesNotContain(typeof(Core.CharacterClassificationClauseContext), figure.Repeatable);
            Assert.DoesNotContain(typeof(Core.CharacterClassificationClauseContext), figure.NotInFigure);
        }
    }

    /// <summary>⛔ THE SPECIAL-NAMES PARAGRAPH IS SCREENED AGAINST ITS EDITION'S FIGURE. Below 2002 the
    /// COBOL-85 figure (§1985:VI.4.5.2) ranks every clause in its printed sequence (§1985:IV.2.1), the switch entries,
    /// ALPHABET, SYMBOLIC CHARACTERS and CLASS repeatable and CURRENCY SIGN and DECIMAL-POINT once. From 2002 CRT STATUS,
    /// CURSOR, DECIMAL-POINT and ORDER TABLE are once-only, and each edition's figure fixes its OWN sequence
    /// (§2002:5.1, §2014:5.2, §2023:5.2.1; kb/Work PB7482): §2002:12.2.6.1 prints the switch entry first and CLASS after
    /// LOCALE and ORDER TABLE; §2014:12.3.6.1 and §2023:12.3.7.2 print ALPHABET, CLASS, CRT STATUS, CURRENCY SIGN, CURSOR,
    /// DECIMAL-POINT, dynamic-length-structure, LOCALE, the switch entry, SYMBOLIC CHARACTERS, ORDER TABLE. Pinned through
    /// <see cref="ClauseList.At"/>, the method <c>ClosedFormatPass</c> asks.</summary>
    [Fact]
    public void TheSpecialNamesRow_ScreensEachEditionsOwnFigure()
    {
        Assert.True(ClauseCardinalities.ByClauseContext.TryGetValue(typeof(Core.SpecialNameEntryContext), out var row));
        var cobol85 = row!.At(1985);
        Assert.Equal("§1985:VI.4.5.2", row.Format.CitationIn(EditionInfo.Of(85)));
        Assert.Equal(
            [
                typeof(Core.ImplementorSwitchEntryContext), typeof(Core.AlphabetClauseContext),
                typeof(Core.SymbolicCharactersClauseContext), typeof(Core.ClassDefinitionClauseContext),
                typeof(Core.CurrencySignClauseContext), typeof(Core.DecimalPointClauseContext),
            ],
            cobol85.Sequence!);
        Assert.False(cobol85.Repeats(typeof(Core.CurrencySignClauseContext)));
        Assert.False(cobol85.Repeats(typeof(Core.DecimalPointClauseContext)));
        Assert.True(cobol85.Repeats(typeof(Core.ClassDefinitionClauseContext)));
        Type[] from2014 =
        [
            typeof(Core.AlphabetClauseContext), typeof(Core.ClassDefinitionClauseContext),
            typeof(Core.CrtStatusClauseContext), typeof(Core.CurrencySignClauseContext),
            typeof(Core.CursorClauseContext), typeof(Core.DecimalPointClauseContext),
            typeof(Core.DynamicLengthStructureClauseContext), typeof(Core.LocaleClauseContext),
            typeof(Core.ImplementorSwitchEntryContext), typeof(Core.SymbolicCharactersClauseContext),
            typeof(Core.OrderTableClauseContext),
        ];
        Type[] cobol2002 =
        [
            typeof(Core.ImplementorSwitchEntryContext), typeof(Core.AlphabetClauseContext),
            typeof(Core.SymbolicCharactersClauseContext), typeof(Core.LocaleClauseContext),
            typeof(Core.OrderTableClauseContext), typeof(Core.ClassDefinitionClauseContext),
            typeof(Core.CurrencySignClauseContext), typeof(Core.DecimalPointClauseContext),
            typeof(Core.CursorClauseContext), typeof(Core.CrtStatusClauseContext),
        ];
        foreach (int year in new[] { 2002, 2014, 2023 })
        {
            var figure = row.At(year);
            Assert.Equal(year < 2014 ? cobol2002 : from2014, figure.Sequence!);
            if (year >= 2014) Assert.Same(row.Figure, figure);
            var onceOnly = AlternativesOf(typeof(Core.SpecialNameEntryContext))
                .Where(t => !figure.Repeatable.Contains(t) && !figure.NotInFigure.Contains(t)).ToHashSet();
            Assert.Equal(
                new HashSet<Type>
                {
                    typeof(Core.CrtStatusClauseContext), typeof(Core.CursorClauseContext),
                    typeof(Core.DecimalPointClauseContext), typeof(Core.OrderTableClauseContext),
                },
                onceOnly);
        }
    }

    /// <summary>⛔ A CHOICE-INDICATOR FIGURE IS ORDER-FREE (ISO §2023:5.2.6.4: "The alternatives may be specified in any order").
    /// A figure flagged <see cref="ClauseFigure.ChoiceIndicators"/> is reported through the one choice-indicator reader
    /// (COBOL2104), whose message grants that licence, so it can never also carry a fixed
    /// <see cref="ClauseFigure.Sequence"/>.</summary>
    [Fact]
    public void EveryChoiceIndicatorFigure_IsOrderFree()
    {
        var flagged = ClauseCardinalities.ByClauseContext
            .SelectMany(r => r.Value.Figures().Select(figure => (List: r.Key, Format: r.Value.Format, Row: figure)))
            .Where(r => r.Row.ChoiceIndicators).ToList();
        Assert.NotEmpty(flagged);   // a probe that finds nothing is not a green result
        Assert.All(flagged, r => Assert.True(r.Row.Sequence is null,
            $"{r.List.Name}'s {r.Format} is a choice-indicator figure (5.2.6.4: any order) yet fixes a Sequence"));
    }

    /// <summary>The report group description entry is the one row that is NOT a closed format with an error
    /// production, so the first obligation cannot see it: pin that its list is the table's key and its alternatives
    /// are the ones §2023:13.15.2 prints.</summary>
    [Fact]
    public void TheReportGroupClauseRow_ExistsAndHasNoRepeatableAlternative()
    {
        Assert.True(ClauseCardinalities.ByClauseContext.TryGetValue(typeof(Core.ReportGroupClauseContext), out var row));
        Assert.Empty(row!.Figure.Repeatable);
        Assert.NotEmpty(AlternativesOf(typeof(Core.ReportGroupClauseContext)));
    }
}
