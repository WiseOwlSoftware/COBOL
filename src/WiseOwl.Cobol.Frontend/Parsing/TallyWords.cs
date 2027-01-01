// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// The words TALLY of a text: the special register of other compilers (<c>ExtensionIds.Tally</c>), each where the program names nothing with the word (<see cref="ProgramWords"/>). A reference
/// uses the register, wherever it stands; only a declaration takes it away.
/// </summary>
public sealed class TallyWords
{
    private readonly ProgramWords _words;

    /// <summary>In the order of the text.</summary>
    private readonly List<IToken> _references = [];

    internal TallyWords(ITokenStream stream, ProgramWords words)
    {
        _words = words;
        foreach (var token in TokenSpan.DefaultChannelTokens(stream))
            if (token.Type == CobolLexer.IDENTIFIER && CobolKeywords.Same(token.Text, NonstandardExtensionRegister.TallyRegister) && !words.AreTheProgramsOwn(token)) _references.Add(token);
    }

    /// <summary>The references to the register in <paramref name="program"/>, an outermost source unit, and the programs it contains. The register is a record of the outermost program, so there
    /// is none where that program names something else with the word.</summary>
    public static IReadOnlyList<IToken> ReferencesIn(ParserRuleContext program)
    {
        RuleContext root = program;
        while (root.Parent is { } parent) root = parent;
        return root is CobolParserCore.CompilationGroupContext { TallyWords: { _references.Count: > 0 } tally } && program.Stop is not null
            && !tally._words.Declares(program.Start.StartIndex, NonstandardExtensionRegister.TallyRegister)
            ? tally._references[tally.FirstFrom(program.Start.TokenIndex)..tally.FirstFrom(program.Stop.TokenIndex + 1)] : [];
    }

    /// <summary>How many of the references stand before the token <paramref name="index"/>.</summary>
    private int FirstFrom(int index)
    {
        int low = 0, high = _references.Count;
        while (low < high)
        {
            int middle = (low + high) / 2;
            if (_references[middle].TokenIndex < index) low = middle + 1;
            else high = middle;
        }
        return low;
    }
}
