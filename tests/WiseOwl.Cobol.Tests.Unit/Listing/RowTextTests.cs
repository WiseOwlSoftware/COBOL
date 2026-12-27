// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Listing;
using WiseOwl.Cobol.Listing.Text;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Listing;

/// <summary>An instruction's row of the object code (<see cref="RowText"/>): its layout, its length, which decides whether it is cut, and that it is written without a string of its
/// own (the listing's allocation budget, DESIGN-listing.md section 9).</summary>
public sealed class RowTextTests
{
    [Theory]
    [InlineData(0, "nop", null, "  IL_0000  nop")]
    [InlineData(0x2A, "ldarg.0", "x", "  IL_002A  ldarg.0      x")]
    [InlineData(0xFFFF, "constrained.", "T", "  IL_FFFF  constrained. T")]
    [InlineData(0x10000, "unaligned.long", "1", "  IL_10000  unaligned.long 1")]
    public void AnInstructionsRow_IsItsOffsetNameAndOperand_AndItsLengthIsWhatItPrints(int offset, string opCode, string? operand, string printed)
    {
        var row = new RowText(new ListingInstruction(offset, opCode, operand), 2);
        Assert.Equal(printed, row.ToString());
        Assert.Equal(printed.Length, row.Length);
    }

    [Fact]
    public void WritingAnInstructionsRow_AllocatesNothing()
    {
        var row = new RowText(new ListingInstruction(0x1234, "callvirt", "Some.Type::Method"), 13);
        using var writer = new StreamWriter(Stream.Null);
        for (int i = 0; i < 100; i++) row.WriteTo(writer);
        long before = GC.GetAllocatedBytesForCurrentThread();
        for (int i = 0; i < 1000; i++) row.WriteTo(writer);
        Assert.Equal(0, GC.GetAllocatedBytesForCurrentThread() - before);
    }
}
