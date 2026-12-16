// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Listing;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE LINE-ENTRY STAGE IS THE ONLY PLACE A TEXT BECOMES LINES. Before it, six places split or
/// indexed the raw text on their own, so a TAB (DOC-A.1-157), the terminator set (DOC-A.1-156), the 255-position
/// limit (§2023:6.1 SR3a) and the CCVS archive markers each had to be written into every splitter — and were
/// written into none. <c>PhysicalLines</c> reads lines; everything after it sees no tab and no CR LF, so a later
/// stage that spells <c>'\t'</c> or <c>'\r'</c> is dead code that looks like a rule, and a raw-text consumer that
/// splits on its own is the next place a determination is forgotten.
/// <para><b>A column is a character position, never a string index.</b> A supplementary-plane character
/// is two UTF-16 units and one position (DOC-A.1-157), so <c>line[6]</c>, <c>line[7..72]</c> or <c>line.Length &gt; 72</c>
/// puts margin R, the indicator area and the free-form 255 limit early on a line that holds one. Every column read goes
/// through <c>FixedFormLine</c> and <c>CharacterPositions</c>, and the test below holds the listing's positions to the front
/// end's.</para>
/// </summary>
[Trait("Sweep", "tree")]
public sealed class PhysicalLinesDriftTests
{
    [Fact] // ListingPositions answers as CharacterPositions does, on every text of up to four of {X, space, high, low}.
    public void TheListingPositions_AreTheFrontEndsPositions()
    {
        char[] alphabet = ['X', ' ', '\uD801', '\uDC00'];
        var texts = new List<string> { "" };
        for (int length = 1; length <= 4; length++)
            texts.AddRange(texts.Where(t => t.Length == length - 1).SelectMany(t => alphabet.Select(c => t + c)).ToList());
        Assert.Equal(1 + 4 + 16 + 64 + 256, texts.Count);
        foreach (string text in texts)
        {
            Assert.Equal(CharacterPositions.Count(text), ListingPositions.Count(text));
            for (int position = 0; position <= text.Length + 1; position++)
                Assert.Equal(CharacterPositions.IndexAt(text, position), ListingPositions.IndexAt(text, position));
            for (int index = 0; index <= text.Length; index++)
                Assert.Equal(CharacterPositions.PositionAt(text, index), ListingPositions.PositionAt(text, index));
            for (int index = 0; index < text.Length; index++)
                Assert.Equal(CharacterPositions.UnitsAt(text, index), ListingPositions.UnitsAt(text, index));
        }
    }
}
