// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Frontend.Preprocessor;

namespace WiseOwl.Cobol.Frontend.Pipeline;

/// <summary>
/// The one immutable result of a front-end parse (<see cref="FrontendDriver.Parse"/>):
/// the tree and every fact of the pass that made it, returned from every exit, so no exit sets a part of it and
/// leaves the rest at a previous value. It is the one record of the front end's per-parse facts, as <see cref="DirectiveResults"/> is of its
/// directive facts: a new front-end fact is a member here, set once where the pass is built.
/// <para>The facts describe the pass whose diagnostics are the compilation's: the converged pass, or, when no pass parsed, the first pass
/// that did not (the source's own syntax errors).</para>
/// </summary>
/// <param name="Tree">The parse tree, or <see langword="null"/> when a fatal syntax error was reported (diagnostics hold it), or when the
/// source text was never read.</param>
/// <param name="LineMap">The resultant-line → source-origin map: built by the preprocessing chain (fixed-form continuation joins,
/// conditional compilation, COPY, REPLACE, the stages that change line counts), consulted by every user-facing position: the parser's
/// diagnostic locations (<see cref="CobolErrorListener"/>), the binder's diagnostic cursor and <c>FUNCTION EXCEPTION-LOCATION</c>'s line
/// identifier. The directive stages after COPY are line-count preserving, so their resultant lines, the &gt;&gt;TURN / &gt;&gt;FLAG anchors,
/// stay directly comparable to token lines.</param>
/// <param name="Directives">every directive-derived fact the binder consumes, with §2023:14.9.28.4 GR14's implicit PUSH ALL / POP ALL already
/// replayed into every event timeline (the front end places them, because the conditional-compilation driver's state needs them too); the
/// stack ops of a pass that did not parse are none.</param>
/// <param name="Areas">Where each position of the source stands with respect to the areas of a fixed-form line, its resultant-line map composed
/// with the reference-format map of every text it read, the main source and each copybook, for the COBOL-85 area-placement rules
/// (<c>AreaPlacementPass</c>).</param>
/// <param name="CopyNames">The text-name and library-name each COPY statement of the source wrote as a COBOL word: below COBOL-2002 they are
/// user-defined words of the program, which the binder asks the one-type-per-word rule of (<c>UserWordDeclarations.DeclareUserWord</c>;
/// §1985:IV.4.2.2.1.1).</param>
/// <param name="Listed">What the source listing reads of the pass (<see cref="ListedPass"/>).</param>
public sealed record FrontendResult(
    CobolParserCore.CompilationGroupContext? Tree,
    SourceLineMap LineMap,
    DirectiveResults Directives,
    FixedFormAreas Areas,
    IReadOnlyList<CopyNameUse> CopyNames,
    ListedPass Listed)
{
    /// <summary>The other readings of the program's debugging lines that parsed clean (COBOL-85 only; §1985:VI.7.3, "a syntactically correct
    /// program is formed with or without the debugging lines being considered as comment lines"): the compiler binds each check-only, so
    /// the binder's syntax rules judge it as the grammar did.
    /// Empty for a program with no debugging line whose reading changes, and at every later edition.</summary>
    public IReadOnlyList<OtherDebuggingReading> OtherDebuggingReadings { get; init; } = [];

    /// <summary>The <c>&gt;&gt;COBOL-WORDS</c> directives that conditional compilation left out
    /// (<see cref="ConditionalCompilationResult.OmittedCobolWords"/>): no directive state, and the categories of their words are judged
    /// beside those of <see cref="DirectiveResults.CobolWordsMap"/>.</summary>
    public IReadOnlyList<OmittedCobolWords> OmittedCobolWords { get; init; } = [];

    /// <summary>The sources of a compilation of several (<see cref="SourceJoin"/>), in the order their texts stand in the joined one; empty for
    /// a compilation of one.</summary>
    public IReadOnlyList<SourcePart> Sources { get; init; } = [];

    /// <summary>The tree the parser recovered of a source it refused (<see cref="Tree"/> is null), or null. It holds the faults
    /// (<see cref="ParseFaults"/>), so only a screen that passes over them reads it, and it is never bound.</summary>
    public CobolParserCore.CompilationGroupContext? RecoveredTree { get; init; }

    /// <summary>The result of a source whose text was never read: no tree and every fact at its empty value.</summary>
    public static FrontendResult None { get; } = new(null, SourceLineMap.Identity("<source>", 0), DirectiveResults.None, FixedFormAreas.None, [],
        ListedPass.None);
}

/// <summary>One source of a compilation of several: where its text begins in the joined one.</summary>
/// <param name="Path">The file.</param>
/// <param name="Given">Its 0-based place in the list the compilation was given, which says what program is the main one.</param>
/// <param name="FirstLine">The 1-based resultant line its text begins on.</param>
public sealed record SourcePart(string Path, int Given, int FirstLine);

/// <summary>What the source listing reads of one pass of the text stages and its parse, taken from the
/// same pass as the <see cref="FrontendResult.LineMap"/> it sits beside.</summary>
/// <param name="Trace">The text stages' trace of the pass (<see cref="TextStageTrace.None"/> when the compilation records no listing).</param>
/// <param name="ReferenceFormats">The reference-format map of every text the pass read, by file (the source and each library text): their
/// physical text and the kind of each physical line (<see cref="ReferenceFormatMap.KindAt"/>). Empty until a source has been read.</param>
/// <param name="UnitFacts">What the parse says about the source units, or null when no listing is recorded or no
/// text was parsed.</param>
/// <param name="ResultantText">The resultant text of the pass: the text the parser read, whose lines <see cref="FrontendResult.LineMap"/> maps
/// (the source listing prints the line a REPLACE or COPY REPLACING changed as compiled from it).</param>
/// <param name="TextClasses">What the pass's lexer and parse read each stretch of <paramref name="ResultantText"/> as:
/// every token of the final stream and every inline comment, classified at the edition in force (<see cref="SourceTextClassifier"/>), which
/// the HTML listing colours the source by. Null when no listing is recorded or no text was lexed.</param>
public sealed record ListedPass(
    TextStageTrace Trace,
    IReadOnlyDictionary<string, ReferenceFormatMap> ReferenceFormats,
    SourceUnitFacts? UnitFacts,
    string ResultantText,
    IReadOnlyList<SourceTextSpan>? TextClasses)
{
    /// <summary>The listed pass of a source that was never read.</summary>
    public static ListedPass None { get; } = new(TextStageTrace.None, new Dictionary<string, ReferenceFormatMap>(), null, "", null);
}

/// <summary>The other reading of a program's debugging lines (§1985:VI.7.3), whose parse was clean: the debugging lines of a unit in
/// WITH DEBUGGING MODE read as comment lines, or those of a unit without the mode read as source. <paramref name="Tree"/> is the
/// whole group parsed under that reading; <paramref name="Lines"/> are the debugging lines it reads differently, each the first
/// token of its line (the place a COBOL7061 names).</summary>
public sealed record OtherDebuggingReading(CobolParserCore.CompilationGroupContext Tree, IReadOnlyList<Antlr4.Runtime.IToken> Lines);
