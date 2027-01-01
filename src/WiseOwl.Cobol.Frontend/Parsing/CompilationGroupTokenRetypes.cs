// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Frontend.Parsing;

public partial class CobolParserCore
{
    public partial class CompilationGroupContext
    {
        /// <summary>The post-lex token decisions this tree was parsed under (<see cref="Parsing.TokenRetypes"/>:
        /// the <c>&gt;&gt;COBOL-WORDS</c> map and the §2023:8.9 words the token-level gate freed). Every
        /// re-parse of this tree's source text (the binder's subscript and argument fragments) applies the same
        /// value, so a fragment reads each word exactly as the tree does. Set by <c>GroupParse.LexAndParse</c>.</summary>
        public TokenRetypes TokenRetypes { get; set; } = TokenRetypes.None;

        /// <summary>The source units this tree's text puts in WITH DEBUGGING MODE (<see cref="Parsing.DebuggingModeUnits"/>), as
        /// <see cref="DebuggingLineRewriter"/>, the one decider, read them from the token stream the tree was parsed from. Set by
        /// <c>GroupParse.LexAndParse</c>.</summary>
        public DebuggingModeUnits DebuggingModeUnits { get; set; } = DebuggingModeUnits.None;

        /// <summary>The listing-control lines of this tree's text (<see cref="ListingControlLines"/>), in order, which the parse did not see. Set by
        /// <c>GroupParse.LexAndParse</c>.</summary>
        public IReadOnlyList<ListingControlLine> ListingControls { get; set; } = [];

        /// <summary>The words TALLY of this tree's text (<see cref="Parsing.TallyWords"/>). Set by <c>GroupParse.LexAndParse</c>.</summary>
        public TallyWords? TallyWords { get; set; }

        /// <summary>The index-names of this tree's text that other compilers read as a clause and that nothing refers to (<see cref="ProgramWords.UnusedIndexNamesLikeClauses"/>). Set by
        /// <c>GroupParse.LexAndParse</c>.</summary>
        public IReadOnlyList<Antlr4.Runtime.IToken> UnusedIndexNamesLikeClauses { get; set; } = [];
    }
}
