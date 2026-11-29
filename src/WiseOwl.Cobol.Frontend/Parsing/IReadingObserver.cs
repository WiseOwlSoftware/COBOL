// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Tree;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// THE OBSERVER OF EVERY READING OF COBOL TEXT, the test seam of the token-stream and parse-tree differential (kb/Work
/// PB2350; docs/rearchitecture/DESIGN-architecture-review.md §4.2, §4 item 3). A grammar or lexer wave is proven neutral by
/// showing that every lexer and parser input the suites use still lexes to the same tokens and parses to the same tree
/// shape, so for one compile the observer hears the token stream each reading PREPARED (<see cref="CobolTokenStream.Prepare"/>:
/// the last lex of the reading and the rewriters after it), the errors that lexer reported, and every tree each parser
/// built. Every reading gets its lexer, its stream and its parser from <see cref="CobolTokenStream"/>
/// (<c>TokenStreamPreparationDriftTests</c>), so the three calls there reach every reading a compile makes.
/// <para>The observer is an <see cref="AsyncLocal{T}"/> (<see cref="Current"/>), so only the observing compile reports to
/// it: the oracle captures many cases in parallel, and a process-global hook would hear every other case's readings. A
/// product compile has none, and pays one read of <see cref="Current"/> per lexer, stream and parser.</para>
/// </summary>
internal interface IReadingObserver
{
    /// <summary>The observer of the compile running on this execution context, or null (every product compile).</summary>
    internal static readonly AsyncLocal<IReadingObserver?> Current = new();

    /// <summary>A listener for the errors of <paramref name="lexer"/>, attached beside the reading's own; the lexer is
    /// named again in <see cref="Prepared"/> when it is the reading's last.</summary>
    IAntlrErrorListener<int> LexerErrors(CobolLexer lexer);

    /// <summary>The filled, normalized stream a reading prepared, and the last lexer of the reading, which produced it.
    /// Called before the reading uses the stream: a token a later step retypes in place is observed as prepared.</summary>
    void Prepared(CommonTokenStream tokens, CobolLexer lexer);

    /// <summary>A listener attached to <paramref name="parser"/>, which hears each parse it runs (an outermost rule's
    /// exit is a finished tree).</summary>
    IParseTreeListener ParseListener(CobolParserCore parser);

    /// <summary>Run <paramref name="reading"/> unobserved: a reading whose answer the process memoizes is a function of
    /// its own input alone, never of the compile that first asked it (<c>CobolKeywordTokens.LexProbe</c>), and observing
    /// it would make a compile's observation depend on which compile asked first.</summary>
    internal static T Unobserved<T>(Func<T> reading)
    {
        var observer = Current.Value;
        if (observer is null) return reading();
        Current.Value = null;
        try
        {
            return reading();
        }
        finally { Current.Value = observer; }
    }
}
