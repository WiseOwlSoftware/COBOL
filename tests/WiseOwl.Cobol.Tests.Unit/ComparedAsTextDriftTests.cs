// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// Whether an operand is compared as text is one decision (<c>PicCategoryRules.IsComparedAsText</c>): every
/// <see cref="PicCategory"/> states its answer here, so a new category cannot take one by default.
/// </summary>
public sealed class ComparedAsTextDriftTests
{
    // ISO §2023:8.5.2.1: the categories of classes alphanumeric, national and boolean compare as text (§2023:8.8.4.2.7, .8, .9);
    // numeric compares algebraically (§2023:8.8.4.2.4); the address, object and message-tag categories hold no characters;
    // a group is asked by IsGroup, never by category.
    private static readonly Dictionary<PicCategory, bool> Expected = new()
    {
        [PicCategory.Group] = false,
        [PicCategory.Alphanumeric] = true,
        [PicCategory.Numeric] = false,
        [PicCategory.NumericEdited] = true,
        [PicCategory.National] = true,
        [PicCategory.Boolean] = true,
        [PicCategory.ObjectReference] = false,
        [PicCategory.Pointer] = false,
        [PicCategory.ProgramPointer] = false,
        [PicCategory.FunctionPointer] = false,
        [PicCategory.MessageTag] = false,
    };

    [Fact]
    public void EveryCategoryStatesItsAnswer()
    {
        Assert.Equal(Enum.GetValues<PicCategory>().Order(), Expected.Keys.Order());
        Assert.All(Expected, row => Assert.True(row.Value == row.Key.IsComparedAsText(), row.Key.ToString()));
    }
}
