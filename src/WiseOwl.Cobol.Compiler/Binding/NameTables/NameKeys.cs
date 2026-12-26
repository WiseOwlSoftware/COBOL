// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Compiler.Symbols;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

/// <summary>
/// The one maker of a <see cref="CobolName"/> from text (<see cref="Key"/>), and the position of a written word. A caller that
/// holds what the parser wrote uses <see cref="WordOf"/> (a context); a caller that holds a name as a string uses
/// <see cref="Key"/>.
/// </summary>
internal static class NameKeys
{
    /// <summary>The name key of a written word.</summary>
    internal static CobolName Key(string word) => new(word);

    /// <summary>The key of a context that is exactly one token, or null for a context of several (or none): only a single
    /// word is a name. Internal for a pass that reads the parse tree before any element's table exists and keys its own
    /// facts by the written word (<c>VersionConformancePass</c>'s level-01 records): the key is the store's type, so the
    /// comparison is the store's one equality, never a comparer beside it.</summary>
    internal static CobolName? WordOf(ParserRuleContext written) =>
        written.Start is { } first && written.Stop is { } last && first.TokenIndex == last.TokenIndex ? Key(first.Text) : null;

    /// <summary>A position of the source: the ANTLR line (1-based) and column (0-based).</summary>
    internal static SymbolPosition PositionOf(DiagnosticCursor at) => new(at.Line, at.Column);

    /// <summary>The position of a token.</summary>
    internal static SymbolPosition PositionOf(IToken token) => new(token.Line, token.Column);
}
