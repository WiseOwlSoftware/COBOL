// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ A TRAILING <c>IN word</c> AFTER AN OPERAND THAT CAN BE AN IDENTIFIER IS DECIDED BY SYMBOL, AND THE
/// WORD IN IS OPTIONAL WHEREVER THE FORMAT PRINTS IT.
/// <para><c>IN</c> is also the qualification connective (<c>qualification : (OF | IN) cobolWord</c>), and the
/// parser's greedy <c>dataReferenceSuffix*</c> loop takes the word as a qualifier before any enclosing rule's
/// optional <c>(IN cobolWord)?</c> is tried. So over an identifier the enclosing phrase is NEVER parsed as such:
/// §2023:14.9.13.2's range-expression <c>WHEN WS-LO THRU WS-HI IN AL</c> was COBOL1639 on 'WS-HI IN AL' for as long
/// as the phrase existed. ISO §2023:8.3.2.2 makes the word's TYPE decide it ("a given user-defined word may be used as
/// only one type of user-defined word"), so the binder that owns the rule must re-read the last qualifier by
/// symbol — <c>WhenPhraseBinder.BindRangeHigh</c> + <c>ReferenceResolver.WithoutTrailingSuffix</c>.</para>
/// </summary>
[Trait("Sweep", "tree")]
public sealed class TrailingInPhraseDriftTests
{
    /// <summary>⛔ `IN` IS AN OPTIONAL WORD IN ALL THREE FORMATS THAT PRINT `[ IN alphabet-name-1 ]` — §2023:14.9.13.2's
    /// range-expression and §2023:13.18.63.2 formats 3 and 5 (none underlines it; §2023:5.2.3) — and this pins the two
    /// places that honour it together: the EVALUATE rule admits the word with IN omitted, where
    /// position alone decides it, and the VALUE clause's binder peels an IN-less LAST operand that names an
    /// alphabet, because there only the symbol can. Either half regressing re-opens the rejection of legal
    /// source on one of the two clauses §2023:14.7.8 governs in one sentence.</summary>
    [Fact]
    public void RangeAlphabetPhrase_InIsOptional_InEveryFormatThatPrintsIt()
    {
        string grammar = Regex.Replace(GrammarSource.Read(TestRepo.Src(Path.Combine("WiseOwl.Cobol.Frontend", "Grammar",
            "Core", "CobolExpressions.g4"))), @"//[^\r\n]*", "");
        Assert.Matches(new Regex(@"\bvalueRange\s*:[^;]*\(\s*IN\?\s+cobolWord\s*\)\?"), grammar);
        string binder = File.ReadAllText(TestRepo.Src(Path.Combine("WiseOwl.Cobol.Compiler", "Binding", "DataBinder.cs")));
        int at = binder.IndexOf("RangeAlphabetPhraseOf(Core.ValueClauseContext", StringComparison.Ordinal);
        Assert.True(at >= 0, "DataBinder.RangeAlphabetPhraseOf — the VALUE clause's IN-omitted peel — is gone");
        string body = binder.Substring(at, Math.Min(2500, binder.Length - at));
        Assert.Contains("IsAlphabetName(", body);
        Assert.Contains("value.IN() is not null", body);
    }
}
