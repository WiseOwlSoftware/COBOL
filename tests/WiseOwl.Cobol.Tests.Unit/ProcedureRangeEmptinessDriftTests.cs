// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Tree;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ "IS THIS PROCEDURE RANGE EMPTY?" IS NOT A QUESTION THE NUMBERS CAN ANSWER, AND NO CONSUMER MAY ANSWER IT
/// WITH THE NUMBERS.
/// <para>A section with ZERO paragraphs is legal COBOL — ISO §2023:14.4.2, "A section consists of a section header
/// followed by zero, one, or more successive paragraphs" — and it resolves to the pc pair <c>(s, s−1)</c>. So
/// does a legal INVERTED THRU range whose two procedures are ADJACENT, which §2023:14.9.28.4 GR6 explicitly permits
/// ("There is no necessary relationship between procedure-name-1 and procedure-name-2") and NIST NC102A
/// PFM-TEST-F1-10 exercises. One must execute NOTHING; the other must execute from <c>s</c> until control
/// reaches <c>s−1</c>. A hand-written <c>start &gt; end</c> / <c>Start &lt;= End</c> test therefore
/// answers the wrong question, with wrong-answer results: the binder deletes a PERFORM's whole control phrase, and the
/// SORT emitter drops an entire INPUT PROCEDURE.</para>
/// <para>The bit is CARRIED by <see cref="PcRange.IsEmpty"/> and the dispatch call is built in exactly one
/// place, which refuses an empty range. These tests pin the carried bit and the refusal.</para>
/// <para>⛔ THE SAME ONE-SITE PROPERTY HOLDS FOR THE USE DECLARATIVE'S <c>__RunUse</c> CALL
/// Six selection paths — <c>__IoCheck</c>, <c>__IoCheckEc</c>, <c>__EcDispatch</c>,
/// <c>__EcObjDispatch</c>, <c>__RunGlobalUse</c> and the report engine's BEFORE REPORTING hook — would each spell the
/// declarative's pc pair out themselves, so ONE wrong handler end (derived from paragraph SHAPE rather than from
/// ISO §2023:14.9.49.3 SR1's "remainder of the section") would truncate the selected declarative on every USE format at
/// once and no single place could be corrected. It is
/// <see cref="DispatchState.RunUseNode"/>, which refuses an empty range too.</para>
/// </summary>
public sealed class ProcedureRangeEmptinessDriftTests
{
    // ── The property the arithmetic cannot have ──────────────────────────────────────────────────────────────

    [Fact]
    public void EmptinessIsNotDerivableFromTheNumbers()
    {
        // The zero-paragraph section at pc 5 and the ADJACENT inverted THRU range `PERFORM P5 THRU P4` are the
        // same pair. Only the carried bit tells them apart (ISO §2023:14.4.2 vs §2023:14.9.28.4 GR6).
        PcRange empty = PcRange.EmptyAt(5);
        PcRange invertedAdjacent = PcRange.Of(5, 4);

        Assert.Equal(invertedAdjacent.Start, empty.Start);
        Assert.Equal(invertedAdjacent.End, empty.End);
        Assert.True(empty.IsEmpty);
        Assert.False(invertedAdjacent.IsEmpty);
        Assert.NotEqual(empty, invertedAdjacent);
    }

    [Fact]
    public void AParagraphAndANonEmptySectionAreNeverEmpty()
    {
        Assert.False(PcRange.At(3).IsEmpty);
        Assert.False(PcRange.Of(3, 7).IsEmpty);
        // Whether a NAME is a paragraph's is not a fact of its range: a section of one paragraph is PcRange.At(n) as a
        // paragraph is, so ALTER asks ResolvedProcedure.IsSection and PcRange carries no IsParagraph.
        Assert.Null(typeof(PcRange).GetProperty("IsParagraph"));
    }

    // ── §2023:14.9.28.4 GR4/GR5b composition ──────────────────────────────────────────────────────────────────────

    [Fact]
    public void ThroughComposesTheSpecifiedSet()
    {
        (string Name, PcRange First, PcRange Thru, int Start, int End, bool IsEmpty)[] cases =
        [
            // name                            proc-1              proc-2             Start End IsEmpty
            ("paragraph THRU paragraph",       PcRange.At(2),      PcRange.At(6),       2,   6, false),
            ("same section twice",             PcRange.Of(2, 6),   PcRange.Of(2, 6),    2,   6, false),
            // GR6 — the exit procedure physically precedes the first; the return mechanism is still after ITS end.
            ("inverted, non-adjacent",         PcRange.At(9),      PcRange.At(3),       9,   3, false),
            ("inverted, adjacent",             PcRange.At(5),      PcRange.At(4),       5,   4, false),
            // An EMPTY procedure-name-1: execution begins where it continues past the empty section, and the set
            // is whatever procedure-name-2 ends — non-empty.
            ("empty THRU following section",   PcRange.EmptyAt(4), PcRange.Of(4, 7),    4,   7, false),
            // An EMPTY procedure-name-2 that ends where procedure-name-1's statements end: still non-empty.
            ("section THRU following empty",   PcRange.Of(2, 5),   PcRange.EmptyAt(6),  2,   5, false),
            // BOTH empty with nothing in between (the same section, or two adjacent empty sections) — the ONLY
            // composition the standard makes empty.
            ("empty THRU itself",              PcRange.EmptyAt(5), PcRange.EmptyAt(5),  5,   4, true),
            // Two empty sections with statements between them: the set is those statements.
            ("empty THRU a LATER empty",       PcRange.EmptyAt(3), PcRange.EmptyAt(8),  3,   7, false),
        ];

        foreach (var c in cases)
        {
            PcRange composed = c.First.Through(c.Thru);
            Assert.Equal((c.Name, c.Start, c.End, c.IsEmpty),
                (c.Name, composed.Start, composed.End, composed.IsEmpty));
        }
    }

    // ── The lexical span of a composed THRU keeps BOTH operands' extents ─────────────────────

    [Fact]
    public void ThroughSpansEveryParagraphOfBothOperandsInWhicheverOrder()
    {
        // §2023:14.9.40.3 SR3 reads the procedure lexically; §2023:14.9.28.4 GR6 lets procedure-name-2 stand BEFORE
        // procedure-name-1. S-A = pcs 2..3 physically before S-B = pcs 4..6, and `S-B THRU S-A` is the pair (4, 3).
        PcRange sectionA = PcRange.Of(2, 3);
        PcRange sectionB = PcRange.Of(4, 6);
        (string Name, PcRange First, PcRange Thru, int[] Spanned)[] cases =
        [
            ("sections, forward",                sectionA,           sectionB,           [2, 3, 4, 5, 6]),
            ("sections, INVERTED (PB3254)",      sectionB,           sectionA,           [2, 3, 4, 5, 6]),
            ("paragraphs, inverted",             PcRange.At(9),      PcRange.At(3),      [3, 4, 5, 6, 7, 8, 9]),
            ("section THRU earlier paragraph",   sectionB,           PcRange.At(1),      [1, 2, 3, 4, 5, 6]),
            ("empty THRU following section",     PcRange.EmptyAt(4), sectionB,           [4, 5, 6]),
            ("earlier section THRU empty",       sectionA,           PcRange.EmptyAt(4), [2, 3]),
            ("later empty THRU earlier section", PcRange.EmptyAt(4), sectionA,           [2, 3]),
            ("paragraph THRU earlier empty",     PcRange.At(6),      PcRange.EmptyAt(4), [4, 5, 6]),
            ("empty THRU a LATER empty",         PcRange.EmptyAt(3), PcRange.EmptyAt(8), [3, 4, 5, 6, 7]),
            ("empty THRU itself",                PcRange.EmptyAt(5), PcRange.EmptyAt(5), []),
        ];

        foreach (var c in cases)
        {
            PcRange composed = c.First.Through(c.Thru);
            Assert.True(c.Spanned.SequenceEqual(composed.SpannedPcs()),
                $"{c.Name}: spanned [{string.Join(", ", composed.SpannedPcs())}]");
            for (int pc = 0; pc <= 10; pc++)
                Assert.Equal((c.Name, pc, c.Spanned.Contains(pc)), (c.Name, pc, composed.Spans(pc)));
            // The span and the carried emptiness are one fact: a range that spans no paragraph is the empty set.
            Assert.Equal((c.Name, c.Spanned.Length == 0), (c.Name, composed.IsEmpty));
        }
    }

    // ── The dispatcher is never asked to run an empty range ──────────────────────────────────────────────────

    [Fact]
    public void DispatchCallRefusesAnEmptyRange()
    {
        var state = new DispatchState();
        var b = new EmitBuilder();
        using var family = b.Family(EmitFamily.PerformAndGoTo);
        var @int = new PrimitiveType(Primitive.Int32);
        state.BeginTransferScope("__xfer", b, b.NewLocal("__pc", @int), b.NewLocal("__atExit", new PrimitiveType(Primitive.Boolean)), b.NewLocalFunction("__MDispatch", @int));

        // A non-empty range is the bounded call and its return test — inverted included.
        Assert.IsType<If>(Assert.Single(state.DispatchCallNodes(ElementEmissionScope.None, null, PcRange.Of(2, 6))));
        Assert.IsType<If>(Assert.Single(state.DispatchCallNodes(ElementEmissionScope.None, null, PcRange.Of(5, 4))));

        // An empty one is an emitter bug: the generated dispatcher's return test (__atExit && __pc == __exitPc+1)
        // cannot fire on it, so the program would run to the end of the pc space. Fail at COMPILE time instead.
        var ex = Assert.Throws<InvalidOperationException>(() => state.DispatchCallNodes(ElementEmissionScope.None, null, PcRange.EmptyAt(5)));
        Assert.Contains("EMPTY procedure range", ex.Message);
    }

    // ── The USE declarative's bounded call has ONE construction site too ─────────────────────

    [Fact]
    public void RunUseCallRefusesAnEmptyRange()
    {
        var state = new DispatchState();
        var b = new EmitBuilder();
        using var family = b.Family(EmitFamily.ProgramShell);
        var self = new ModuleType("P");
        object?[] Arguments(int id, PcRange range) =>
            [.. ((Call)state.RunUseNode(b, self, id, range, returnsAction: true)).Args.Select(a => ((Constant)a).Value)];

        // A declarative's range renders the bounded invoker. The pair is the SECTION's range and nothing
        // narrows it: ISO §2023:14.9.49.3 SR1 makes the use procedure "the remainder of the section", and
        // §2023:14.9.14.4 GR7's NOTE puts the USE return mechanism after that section's LAST paragraph.
        Assert.Equal([0, 2, 6], Arguments(0, PcRange.Of(2, 6)));
        Assert.Equal([3, 9, 9], Arguments(3, PcRange.At(9)));

        // An empty one cannot arise — the binder gives a zero-paragraph declarative section one no-op pc so the
        // SELECTOR can still stop at it (§2023:14.9.49.4 GR3: no other declarative may then run). Asking for the call
        // anyway is an emitter bug, not something to render.
        var ex = Assert.Throws<InvalidOperationException>(() => Arguments(0, PcRange.EmptyAt(5)));
        Assert.Contains("EMPTY declarative range", ex.Message);
    }
}
