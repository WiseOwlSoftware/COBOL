// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Frontend.Parsing;

public partial class CobolParserCore
{
    public partial class CompilationUnitContext
    {
        /// <summary>The post-lex token decisions this tree was parsed under (<see cref="Parsing.TokenRetypes"/>:
        /// the <c>&gt;&gt;COBOL-WORDS</c> map and the §2023:8.9 words the token-level gate freed). Every
        /// re-parse of this tree's source text — the binder's subscript and argument fragments — applies the SAME
        /// value, so a fragment reads each word exactly as the tree does. Set by <c>Frontend.LexAndParse</c>.</summary>
        public TokenRetypes TokenRetypes { get; set; } = TokenRetypes.None;

        /// <summary>The source units this tree's text puts in WITH DEBUGGING MODE (<see cref="Parsing.DebuggingModeUnits"/>), as
        /// <see cref="DebuggingLineRewriter"/>, the one decider, read them from the token stream the tree was parsed from. Set by
        /// <c>FrontendDriver.LexAndParse</c>.</summary>
        public DebuggingModeUnits DebuggingModeUnits { get; set; } = DebuggingModeUnits.None;
    }
}
