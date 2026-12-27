// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Preprocessor;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>The cards of the CCVS that stand for the integer of a MEMORY SIZE clause (§1985:VI.4.4.2: MEMORY SIZE integer WORDS, CHARACTERS or
/// MODULES) are replaced by an integer. The clause admits no word there, so a card that is left as it is makes the program illegal.</summary>
public sealed class NistMemorySizeCardTests
{
    [Theory]
    [InlineData("XXXXX067")]   // OBNC1M
    [InlineData("XXXXX068")]
    public void TheCard_BecomesAnInteger(string card)
    {
        string text = NistPreprocessor.Process(MappedText.Identity(
            $"009200     XXXXX083\n009300      MEMORY SIZE\n009400     {card}\n009500     WORDS.\n", "OBNC1M.cob"), "OBNC1M").Text;
        Assert.DoesNotContain(card, text, StringComparison.Ordinal);
        Assert.Contains(" 65535\n", text.Replace("\r\n", "\n", StringComparison.Ordinal), StringComparison.Ordinal);
    }
}
