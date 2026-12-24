// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The arithmetic of <see cref="ResultLength"/> (kb/Work PB9174): the occurrences the activating element's table has in use, from what the activated element said of its own
/// (ISO §2023:14.6.5, §2023:13.18.38.4 GR7 and GR8 a). The asking table has 1 to 5 occurrences of 8 bits unless a case says otherwise.
/// </summary>
public sealed class ResultLengthTests
{
    private static ResultLength Answered(long count, int minimum, int maximum, int elementBits)
    {
        var length = new ResultLength();
        length.Answer(count, minimum, maximum, elementBits);
        return length;
    }

    [Fact]   // §2023:14.6.5: an item that is no occurs-depending group has one length, so its whole content is the result
    public void AResultNobodyAnsweredForIsUsedWhole() => Assert.Equal(5, new ResultLength().Occurrences(1, 5, 8));

    [Theory]
    [InlineData(3, 1, 5, 8, 3)]     // the same table: the count itself
    [InlineData(5, 1, 7, 8, 3)]     // seven occurrences, which begin two characters earlier: two are unused, and so are two of this table's
    [InlineData(2, 1, 3, 16, 3)]    // occurrences of two characters: two characters are unused
    [InlineData(3, 1, 3, 16, 5)]
    public void TheUnusedPartIsTheSameOnBothSides(long count, int minimum, int maximum, int elementBits, long expected) =>
        Assert.Equal(expected, Answered(count, minimum, maximum, elementBits).Occurrences(1, 5, 8));

    [Theory]
    [InlineData(4, 2)]   // one character unused: the second occurrence of two characters holds a part of the result
    [InlineData(3, 1)]   // two characters unused: the second occurrence holds none
    public void AnOccurrenceTheResultHoldsAPartOfIsInUse(long count, long expected) =>
        Assert.Equal(expected, Answered(count, 1, 5, 8).Occurrences(0, 2, 16));

    [Theory]
    [InlineData(9)]
    [InlineData(0)]
    [InlineData(-1)]
    [InlineData(long.MaxValue)]
    [InlineData(long.MinValue)]   // §2023:13.18.38.4 GR7: the count is out of the activated table's bounds, and the reference to the result finds it so
    public void ACountOutOfBoundsStaysOutOfBounds(long count) => Assert.NotInRange(Answered(count, 1, 5, 8).Occurrences(1, 5, 8), 1, 5);

    [Theory]
    [InlineData(0, 0, 5, 8, 1)]    // zero occurrences are within the activated table's bounds, so this table's bounds hold too
    [InlineData(1, 1, 5, 8, 1)]
    public void ACountWithinBoundsIsWithinTheAskingTablesBounds(long count, int minimum, int maximum, int elementBits, long expected) =>
        Assert.Equal(expected, Answered(count, minimum, maximum, elementBits).Occurrences(1, 5, 8));

    [Theory]
    [InlineData(3, 3)]
    [InlineData(0, 1)]
    [InlineData(9, 5)]   // §2023:8.5.1.12.3: the capacity is the count; no more occurrences than the table has
    public void ACapacityIsTheCount(long capacity, long expected)
    {
        var length = new ResultLength();
        length.AnswerCapacity(capacity);
        Assert.Equal(expected, length.Occurrences(1, 5, 8));
    }

    [Fact]   // elements of no fixed length (§2023:8.5.1.12): the occurrences themselves are compared
    public void ElementsOfNoFixedLengthAreCounted() => Assert.Equal(2, Answered(2, 1, 5, 0).Occurrences(1, 5, 0));
}
