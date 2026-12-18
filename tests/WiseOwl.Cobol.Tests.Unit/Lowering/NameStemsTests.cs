// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Roslyn;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Lowering;

/// <summary>
/// The one allocator of the names the lowering numbers (<see cref="NameAllocator"/>, <see cref="NameStems"/>; DESIGN-emit-tree.md §4, "Generated names"). Two stems that
/// can spell one name are two numberings that can meet in one function: a PERFORM TIMES count and a table SORT's count were both <c>__n</c>, a CALL's caught exception and a
/// table SORT's copy both <c>__cp</c>, a VALIDATE's stage-five kinds and its VARYING counter both <c>__vk</c>, and each pair met at one number (CS0128, CS0136).
/// </summary>
public sealed class NameStemsTests
{
    /// <summary>Every name a stem can spell, for numbers and indices up to bounds past any digit boundary a shorter stem's number could cross (<c>__x</c> 12 is <c>__x1</c> 2).</summary>
    private static IEnumerable<string> Spellings(NameStem stem)
    {
        for (int ordinal = 0; ordinal < 200; ordinal++)
            switch (stem.Indices)
            {
                case 0: yield return stem.At(ordinal); break;
                case 1: for (int i = 0; i < 12; i++) yield return stem.At(ordinal, i); break;
                default: for (int i = 0; i < 12; i++) for (int j = 0; j < 12; j++) yield return stem.At(ordinal, i, j); break;
            }
    }

    [Fact]
    public void NoTwoStems_CanSpellOneName()
    {
        var owner = new Dictionary<string, string>(StringComparer.Ordinal);
        var clashes = new List<string>();
        foreach (var (field, stem) in NameStems.All)
            foreach (var name in Spellings(stem))
                if (!owner.TryAdd(name, field) && owner[name] != field) clashes.Add($"{name}: {owner[name]} and {field}");
        Assert.True(clashes.Count == 0, "stems that spell one name:\n  " + string.Join("\n  ", clashes.Distinct().Take(20)));
    }

    [Fact]
    public void EveryStem_IsInTheGeneratedSpace_AndEverySequenceAnAllocatorNumbers_HasAStem()
    {
        Assert.All(NameStems.All, s => Assert.StartsWith("__", s.Stem.Text, StringComparison.Ordinal));
        var drawn = NameStems.All.Select(s => s.Stem.Sequence).ToHashSet();
        Assert.All(Enum.GetValues<NameSequence>(), sequence => Assert.Contains(sequence, drawn));
    }

    /// <summary>A sequence keeps its own numbering, whatever stem draws from it, so the names keep the numbers they have always had; a sequence of another lifetime, or one the
    /// bound tree numbers, is refused.</summary>
    [Fact]
    public void TheAllocator_NumbersEachSequence_AndRefusesASequenceItDoesNotNumber()
    {
        var names = new NameAllocator(NameLifetime.RunUnit);
        Assert.Equal("__ie0", names.Next(NameStems.IntermediateEntry));
        Assert.Equal("__sv1", names.Next(NameStems.StoredValue));
        Assert.Equal("__sizeErr0", names.Next(NameStems.SizeErrorFlag));
        int keyed = names.Ordinal(NameSequence.Keyed);
        Assert.Equal(("__kst0", "__kim0"), (NameStems.KeyedStatus.At(keyed), NameStems.KeyedImage.At(keyed)));
        Assert.Equal("__unsPtr0__0", NameStems.UnstringPointerAtStart.At(0));
        Assert.Throws<InvalidOperationException>(() => names.Ordinal(NameSequence.Bound));
        Assert.Throws<InvalidOperationException>(() => names.Next(NameStems.TableAllArguments));
        Assert.Throws<InvalidOperationException>(() => new NameAllocator(NameLifetime.Unit).Next(NameStems.TimesCount));
        Assert.Throws<InvalidOperationException>(() => NameStems.InspectOperand.At(0));
    }

    /// <summary>Every role of a statement local the bound tree numbers has its stem.</summary>
    [Fact]
    public void EveryStatementLocalRole_HasAStem()
    {
        foreach (var role in Enum.GetValues<StatementLocalRole>())
            Assert.StartsWith("__", LocalNames.Of(new StatementLocal(role, 3)), StringComparison.Ordinal);
    }
}
