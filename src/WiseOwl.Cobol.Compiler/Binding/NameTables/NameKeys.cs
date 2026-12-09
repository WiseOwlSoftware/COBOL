// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Compiler.Symbols;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

/// <summary>
/// THE ONE MAKER OF A <see cref="CobolName"/> FROM TEXT, and the position of a written word, for every type of the store's
/// namespace (docs/rearchitecture/DESIGN-architecture-review.md section 8.3 (10), "The keys"; kb/Work PB6291, PB6476). C# has
/// no namespace-private access, so <c>NameTableOwnershipDriftTests</c> rule (2)'s key half keeps <see cref="Key"/> and every
/// other call that takes a <c>string</c> and gives a <c>CobolName</c> inside <c>WiseOwl.Cobol.Compiler.Binding.NameTables</c>:
/// code outside it names a word only through what the parser wrote (<see cref="WordOf"/>, a context).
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
