// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Intrinsics;
using WiseOwl.Cobol.Runtime.Values.Text;
using WiseOwl.Cobol.Runtime.Verbs;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>A sending operand is examined where its characters stand: what a statement costs is the characters it refers to (ISO §2023:8.4.3.3.4 GR5), and what it answers is what it
/// answers of a string of them. The characters copied and the comparison cycles are counted, never the time.</summary>
public sealed class ExaminedTextTests
{
    private const int Length = 100_000;

    /// <summary>The same characters as a string, as positions of an area and as national byte pairs.</summary>
    private static ExaminedText[] Forms(string text) =>
    [
        text,
        new CharacterArea("<" + text + ">").WindowText(2, text.Length),
        new CharacterArea("<" + NationalImage.Bytes(text) + ">").NationalWindowText(1, text.Length),
    ];

    private static long Copied(Action examine)
    {
        long before = ExaminedText.CharactersCopied;
        examine();
        return ExaminedText.CharactersCopied - before;
    }

    [Fact]
    public void AStatementCopies_TheCharactersItRefersTo()
    {
        foreach (var text in Forms(string.Concat(Enumerable.Repeat("ab,", Length / 3))))
        {
            Assert.Equal(0, Copied(() => TextFunctions.LengthText(text)));
            AtMostABlock(() => Assert.Equal("ab,", CobolString.StoreText(text, 3)));
            AtMostABlock(() => Assert.Equal(-1, CobolString.CompareText(text, "b", ' ')));
            AtMostABlock(() => Assert.False(CobolClass.IsNumericText(text)));
            AtMostABlock(() => Assert.Equal([2L], CobolInspect.Tally(text, [CobolInspect.TallyCharacters], [null], [","], [null])));
            AtMostABlock(() =>
            {
                long pointer = 1;
                Assert.Equal(2, UnstringExamination.Extract(text, [","], 0, ref pointer, out string field, out _, out _, initiating: true));
                Assert.Equal(("ab", 4L), (field, pointer));
            });
        }

        static void AtMostABlock(Action examine) => Assert.InRange(Copied(examine), 0, 200);
    }

    /// <summary>An operand past its BEFORE delimiter and a LEADING one after its run match no more (§2023:14.9.22.4 GR9b, GR12b), so the comparison cycles end there.</summary>
    [Theory]
    [InlineData(CobolInspect.TallyCharacters, null, ";", 3, 3)]
    [InlineData(CobolInspect.TallyAll, "a", ";", 1, 3)]
    [InlineData(CobolInspect.TallyLeading, "a", null, 1, 2)]
    [InlineData(CobolInspect.TallyLeading, "z", null, 0, 1)]
    [InlineData(CobolInspect.TallyAll, "", null, 0, 0)]
    public void InspectCycles_EndWhenNoOperandCanMatch(int kind, string? pattern, string? before, long count, long cycles)
    {
        string text = "abc;" + new string('a', Length);
        long ran = CobolInspect.CyclesRun;
        Assert.Equal([count], CobolInspect.Tally(text, [kind], [pattern], [before], [null]));
        Assert.Equal(cycles, CobolInspect.CyclesRun - ran);
    }

    /// <summary>A statement that changes the text ends as soon, and gives back the positions it changed and no others, so what it copies and what is stored is what it examined.</summary>
    [Fact]
    public void AnInspectThatReplaces_CopiesThePartItChanges()
    {
        string pattern = "ab,", whole = string.Concat(Enumerable.Repeat(pattern, Length / 3));
        foreach (var text in Forms(whole))
        {
            Assert.Equal(("z", 1, 1), Replaced(text, CobolInspect.ReplaceFirst, "a", "z"));
            Assert.Equal(("z", 3, 3), Replaced(text, CobolInspect.ReplaceFirst, ",", "z"));
            Assert.Equal(("z", whole.Length - 2, 3), Replaced(text, CobolInspect.ReplaceFirst, "a", "z", backward: true));
            Assert.Equal(("zz", 1, 2), Replaced(text, CobolInspect.ReplaceLeading, "ab", "zz"));
            Assert.Equal(("", 0, 1), Replaced(text, CobolInspect.ReplaceLeading, "b", "z"));
            Assert.Equal(("**", 1, 2), Replaced(text, CobolInspect.ReplaceCharacters, null, "*", before: ","));
            Assert.InRange(Copied(() =>
            {
                Assert.Equal("y", CobolInspect.ConvertedPart(text, "bc", "yz", ",", null, false, false, false, out int leftmost));
                Assert.Equal(2, leftmost);
            }), 0, 200);
        }

        // a text no position of which changes is examined to its end, and is the same text afterwards
        Assert.Equal(0, Copied(() => Assert.Equal("", CobolInspect.ReplacedPart(Forms(whole)[1], [CobolInspect.ReplaceAll], ["q"], ["r"], [null], [null], false, null, false, out _))));
        Assert.Same(whole, CobolInspect.Replace(whole, [CobolInspect.ReplaceAll], ["q"], ["r"], [null], [null]));
        Assert.Same(whole, CobolInspect.Convert(whole, "q", "r", null, null));

        static (string Part, int Leftmost, long Cycles) Replaced(ExaminedText text, int kind, string? pattern, string replacement, string? before = null, bool backward = false)
        {
            long ran = CobolInspect.CyclesRun;
            string part = "";
            int leftmost = 0;
            Assert.InRange(Copied(() => part = CobolInspect.ReplacedPart(text, [kind], [pattern], [replacement], [before], [null], backward, null, false, out leftmost)), 0, 200);
            return (part, leftmost, CobolInspect.CyclesRun - ran);
        }
    }

    /// <summary>What the changed part leaves of the text is what the rules say of every position: the occurrences are taken from the first position of the scan on, each after the one before it
    /// (§2023:14.9.22.4 GR8c; with BACKWARD from the position left of its leftmost character, NOTE 2), and CONVERTING is the REPLACING of each of its characters (GR20).</summary>
    [Fact]
    public void TheChangedPart_IsWhatReplacingEachOccurrenceLeaves()
    {
        var random = new Random(20231);
        string Characters(int least, int most) => string.Concat(Enumerable.Range(0, random.Next(least, most + 1)).Select(_ => "abcd"[random.Next(random.Next(1, 5))]));
        for (int n = 0; n < 4_000; n++)
        {
            string text = Characters(0, 300), pattern = Characters(1, 3), replacement = new string("xyz".AsSpan(0, pattern.Length)), from = Characters(1, 3), to = new string("xyz".AsSpan(0, from.Length));
            bool backward = random.Next(2) == 0, all = random.Next(2) == 0;
            string expected = OccurrenceAfterOccurrence(text, pattern, replacement, backward, all);
            int kind = all ? CobolInspect.ReplaceAll : CobolInspect.ReplaceFirst;
            Assert.Equal(expected, CobolInspect.Replace(text, [kind], [pattern], [replacement], [null], [null], backward));
            string converted = CobolInspect.Replace(text, [.. from.Select(static _ => CobolInspect.ReplaceAll)], [.. from.Select(static c => c.ToString())], [.. to.Select(static c => c.ToString())],
                new string?[from.Length], new string?[from.Length], backward);
            foreach (var form in Forms(text))
            {
                string part = CobolInspect.ReplacedPart(form, [kind], [pattern], [replacement], [null], [null], backward, null, false, out int leftmost);
                Assert.Equal(expected, With(text, part, leftmost));
                part = CobolInspect.ConvertedPart(form, from, to, null, null, backward, false, false, out leftmost);
                Assert.Equal(converted, With(text, part, leftmost));
            }
        }

        static string With(string text, string part, int leftmost)
        {
            Assert.Equal(part.Length == 0, leftmost == 0);
            return part.Length == 0 ? text : text.Remove(leftmost - 1, part.Length).Insert(leftmost - 1, part);
        }

        static string OccurrenceAfterOccurrence(string text, string pattern, string replacement, bool backward, bool all)
        {
            var after = text.ToCharArray();
            for (int at = backward ? text.Length - 1 : 0; at >= 0 && at < text.Length;)
            {
                bool found = string.CompareOrdinal(text, at, pattern, 0, pattern.Length) == 0;
                if (found) replacement.CopyTo(0, after, at, replacement.Length);
                if (found && !all) break;
                at += backward ? -1 : found ? pattern.Length : 1;
            }
            return new string(after);
        }
    }

    [Fact]
    public void AComparison_AnswersAsOnePositionAfterAnother()
    {
        var random = new Random(4711);
        string Characters(int most) => string.Concat(Enumerable.Range(0, random.Next(most + 1)).Select(_ => random.Next(12) == 0 ? "a#z"[random.Next(3)] : ' '));
        for (int n = 0; n < 4_000; n++)
        {
            string left = Characters(150), right = random.Next(3) == 0 ? Characters(3) : random.Next(2) == 0 ? left + Characters(80) : Characters(150);
            int expected = OnePositionAfterAnother(left, right);
            foreach (var a in Forms(left))
                foreach (var b in Forms(right))
                    Assert.Equal(expected, CobolString.CompareText(a, b, ' '));

            // a figurative constant or ALL literal is repeated to the other operand's size (§2023:8.3.3.6.4 GR2)
            string seed = "a #z"[..random.Next(1, 5)], repeated = string.Concat(Enumerable.Repeat(seed, 151))[..Math.Max(1, left.Length)];
            foreach (var a in Forms(left)) Assert.Equal(OnePositionAfterAnother(left, repeated), CobolString.CompareFigText(a, seed, figIsLeft: false, ' '));
        }

        static int OnePositionAfterAnother(string left, string right)
        {
            for (int i = 0; i < Math.Max(left.Length, right.Length); i++)
            {
                int difference = (i < left.Length ? left[i] : ' ') - (i < right.Length ? right[i] : ' ');
                if (difference != 0) return Math.Sign(difference);
            }
            return 0;
        }
    }

    /// <summary>Each member that examines a text in place takes the arguments of the member it stands for, a text in the place of a string, and gives the same result, or a text for
    /// a string.</summary>
    [Fact]
    public void EveryTwin_TakesTheOperandsOfItsMember()
    {
        foreach (var (of, twin) in InPlaceText.Reads.Concat(InPlaceText.Checks).Concat(InPlaceText.Kernels))
        {
            Assert.Equal(of.Name + "Text", twin.Name);
            Assert.True(EmitTypeText.Same(of.DeclaringType, twin.DeclaringType) && of.ParameterTypes.Length == twin.ParameterTypes.Length, of.Name);
            Assert.All(of.ParameterTypes.Zip(twin.ParameterTypes), pair => Assert.True(Stands(pair.First, pair.Second), $"{of.Name}: {pair}"));
            Assert.True(Stands(of.ReturnType, twin.ReturnType), $"{of.Name}: {of.ReturnType} / {twin.ReturnType}");
        }

        static bool Stands(EmitType of, EmitType twin) => EmitTypeText.Same(of, twin) || EmitTypeText.Is(of, Primitive.String) && EmitTypeText.Same(twin, InPlaceText.Examined);
    }
}
