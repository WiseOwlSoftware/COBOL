// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using Antlr4.Runtime;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// Makes the verb of each vendors' DISPLAY and ACCEPT at a screen position (docs/conformance §3.2) a token of its own, DISPLAY_POSITIONED or ACCEPT_POSITIONED, before the procedure division
/// that holds it is parsed. The statement and the standard's begin alike and differ at the first position or option after any number of operands, so one decision in the grammar would read
/// every DISPLAY to its end twice, and would report a fault inside an ordinary one at its verb. The verb settles it, and the standard's statement is parsed as if the other did not exist.
/// <para>It is asked when the data division has been parsed, because a word the program declares is its own, and a screen-name makes the statement the standard's
/// (<see cref="ScreenStatementPredicates"/>). The token types serve the parse alone: <see cref="Restore"/> gives each verb its own type back.</para>
/// </summary>
internal static class PositionedStatementReading
{
    /// <summary>Marks the statements from the parser's position to the end of the source element's own procedure division.</summary>
    internal static void Mark(CobolParserCoreBase parser)
    {
        var tokens = (BufferedTokenStream)parser.TokenStream;
        int here = tokens.Index;
        for (int i = here; i < tokens.Size; i++)
        {
            if (tokens.Get(i) is not CommonToken { Channel: TokenConstants.DefaultChannel } token) continue;
            if (BeginsASourceElement(token.Type)) break;
            if (OwnType(token.Type) is not { } own) continue;
            token.Type = own;
            tokens.Seek(i);
            if (parser.ScreenStatements.StatementHere()) token.Type = own == CobolLexer.DISPLAY ? CobolParserCore.DISPLAY_POSITIONED : CobolParserCore.ACCEPT_POSITIONED;
        }
        tokens.Seek(here);
    }

    /// <summary>Gives each verb its own token type back, in the stream and so in the tree that holds the token.</summary>
    internal static void Restore(BufferedTokenStream tokens)
    {
        foreach (var token in tokens.GetTokens())
            if (token.Type is CobolParserCore.DISPLAY_POSITIONED or CobolParserCore.ACCEPT_POSITIONED) ((CommonToken)token).Type = OwnType(token.Type)!.Value;
    }

    /// <summary>A contained program, a method or the next unit has declarations of its own, and its own procedure division is marked with them.</summary>
    private static bool BeginsASourceElement(int type) =>
        type is CobolLexer.IDENTIFICATION or CobolLexer.PROGRAM_ID or CobolLexer.FUNCTION_ID or CobolLexer.METHOD_ID or CobolLexer.CLASS_ID or CobolLexer.INTERFACE_ID;

    private static int? OwnType(int type) => type switch
    {
        CobolLexer.DISPLAY or CobolParserCore.DISPLAY_POSITIONED => CobolLexer.DISPLAY,
        CobolLexer.ACCEPT or CobolParserCore.ACCEPT_POSITIONED => CobolLexer.ACCEPT,
        _ => null,
    };
}
