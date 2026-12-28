// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>The end marker of a method, factory or object definition that is missing: the parse, which wants it, stands at the end marker of a definition around it
/// (<c>METHOD-ID. M1. … END FACTORY.</c>). "An end marker shall be present in every source unit that contains, is contained in, or precedes another source unit"
/// (ISO §2023:10.7.3 SR1), and the marker that is written ends the definition it names, so it closes each definition inside that one too: the one fault is the
/// missing marker, and the parse goes on with the marker as its own definition's (<see cref="Written"/>).</summary>
/// <param name="Written">The END of the marker that is written.</param>
/// <param name="Around">The word after it, which names the kind of the definition it ends.</param>
/// <param name="Missing">The markers that are missing before it, innermost first, as the source would write them.</param>
internal sealed record MissingEndMarker(IToken Written, IToken Around, IReadOnlyList<string> Missing)
{
    /// <summary>The missing marker where <paramref name="parser"/> stands, at the word after an END, or null when the word ends no definition around the innermost open one.</summary>
    public static MissingEndMarker? At(Parser parser)
    {
        var stream = (ITokenStream)parser.InputStream;
        if (stream.LT(1) is not { Type: CobolLexer.FACTORY or CobolLexer.OBJECT or CobolLexer.CLASS or CobolLexer.INTERFACE } word
            || TokenSpan.PreviousDefault(stream, word.TokenIndex) is not { Type: CobolLexer.END } end) return null;
        var missing = new List<string>();
        for (RuleContext? open = parser.Context; open is not null; open = open.Parent)
        {
            if (Marker(open) is not (int kind, string marker)) continue;
            if (kind == word.Type) return missing.Count > 0 ? new(end, word, missing) : null;
            missing.Add(marker);
        }
        return null;
    }

    /// <summary>The kind word and the end marker of the definition <paramref name="rule"/> parses, or null when it parses none.</summary>
    private static (int Kind, string Marker)? Marker(RuleContext rule) => rule switch
    {
        CobolParserCore.MethodDefinitionContext method => (CobolLexer.METHOD,
            method.methodPropertySelector() is null && method.methodName() is [var name, ..] ? $"END METHOD {WrittenSource.Of(name)}" : "END METHOD"),
        CobolParserCore.FactoryParagraphContext => (CobolLexer.FACTORY, "END FACTORY"),
        CobolParserCore.ObjectParagraphContext => (CobolLexer.OBJECT, "END OBJECT"),
        CobolParserCore.ClassDefinitionContext => (CobolLexer.CLASS, "END CLASS"),
        CobolParserCore.InterfaceDefinitionContext => (CobolLexer.INTERFACE, "END INTERFACE"),
        _ => null,
    };

    /// <summary>The report of the fault, which stands at <see cref="Written"/>.</summary>
    public ParseError Report(Parser parser) => new(Diagnostics.DiagnosticDescriptors.COBOL2793.Code,
        Diagnostics.DiagnosticDescriptors.COBOL2793.Format(
            $"{string.Join(" and ", Missing)} {(Missing.Count == 1 ? "is" : "are")} missing before END {WrittenSource.Of(Around)}: an end marker shall be present in every "
            + $"source unit that is contained in another one ({FaultTokenFacts.EditionOf(parser).CiteRule("§2002:10.6.2 SR1", "§2023:10.7.3 SR1", "§2002:10.6.2 SR1", "§2014:10.7.2 SR1")})"));
}
