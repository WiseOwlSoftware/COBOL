// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Frontend.Pipeline;

/// <summary>
/// The WiseOwl COBOL front-end: source text → preprocessed free-form text → ANTLR parse tree. The composition only: it holds the
/// compilation's <see cref="FrontendOptions"/> and runs the stages over them, <see cref="TextStages"/> (source to preprocessed text),
/// <see cref="GroupParse"/> (text to tree, with <see cref="DebuggingLineSyntax"/>'s COBOL-85 rules), inside the §2023:14.9.28.4 GR14 loop
/// of <see cref="ImplicitOpFixedPoint"/>, and returns the one immutable <see cref="FrontendResult"/>.
/// </summary>
/// <remarks>
/// This is the WiseOwl COBOL front-end (assembly <c>WiseOwl.Cobol.Frontend</c>): the source preprocessor
/// (reference-format normalization, conditional compilation, COPY expansion, NIST placeholder substitution) and
/// the ANTLR lexer/parser. The parse tree it returns (<see cref="CobolParserCore.CompilationGroupContext"/>) is a
/// pure syntactic artifact, no semantic analysis, storage layout, or emission is involved. It is consumed,
/// unchanged, by the WiseOwl COBOL pipeline.
/// <para>
/// The parsing stages include the SLL→LL two-stage parse and the <c>ZERO</c>→<c>ZERO_ARITH</c> rewrite.
/// </para>
/// </remarks>
public sealed class FrontendDriver(FrontendOptions options)
{
    /// <summary>
    /// Preprocess and parse a COBOL source file. Returns the one immutable <see cref="FrontendResult"/> of the parse, its tree
    /// and every fact of the pass beside it, from every exit: an arm cannot set half of it. The tree is <see langword="null"/> where a
    /// fatal syntax error was reported, and where the source has no text to parse: a file whose byte-order mark names an encoding its
    /// content is not well-formed in (COBOL5434), found before any parse. The reason is in <paramref name="diagnostics"/>, never in
    /// the null.
    /// </summary>
    public FrontendResult Parse(string sourcePath, DiagnosticBag diagnostics)
    {
        // The bytes become characters in SourceTextDecoder (A.1 items 25 and 26): a marked file that is not well-formed in its
        // encoding is COBOL5434 and ends the compilation here, an unmarked non-UTF-8 file is read as ISO/IEC 8859-1 with COBOL5435.
        if (SourceTextFindings.Read(options.Inputs, sourcePath, diagnostics, options.Edition) is not { } raw) return FrontendResult.None;
        return new ImplicitOpFixedPoint(options, new TextStages(options), new GroupParse(options)).Run(raw, sourcePath, diagnostics);
    }

    /// <summary>Preprocess and parse the sources of one compilation. One source is <see cref="Parse(string, DiagnosticBag)"/>; several
    /// are each parsed by it and then joined into one compilation group (<see cref="SourceJoin"/>).</summary>
    public FrontendResult Parse(IReadOnlyList<string> sourcePaths, DiagnosticBag diagnostics)
    {
        if (sourcePaths is [var only]) return Parse(only, diagnostics);
        var parts = new List<SourceJoin.Part>();
        bool unread = false;
        for (int i = 0; i < sourcePaths.Count; i++)
        {
            var parsed = Parse(sourcePaths[i], diagnostics);
            if (ReferenceEquals(parsed, FrontendResult.None)) unread = true;
            else parts.Add(new SourceJoin.Part(sourcePaths[i], i, parsed));
        }
        return parts.Count == 0 ? FrontendResult.None : new SourceJoin(options).Join(parts, unread, diagnostics);
    }
}
