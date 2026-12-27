// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// The Tier-C mixed-usage-group image boundary (rearchitecture PHASE-11 Step C) — the loud-failure lock. A GROUP
/// with a non-image-capable leaf has no whole-group image, so the verbs that need one stage LOUD by name
/// (DESIGN §1.4, §4.2). The ~12 emit guards go through the ONE
/// <c>ImagelessGroup.Reason</c> source, and these facts are "a lock to flip against". Every leaf kind with a whole-group
/// image is a working pin: the COMP-5/BINARY-CHAR..DOUBLE arms, the floats, and the INDEX leaf (the 8-byte
/// occurrence-number image; <c>DisplayIndexGroup_RendersVerbatimBytes</c> pins THAT working behavior below). The
/// island's remaining boundaries are the VARIABLE-LENGTH group (the primary lock fixture) and a POINTER/OBJECT-CLASS
/// leaf (every NUMERIC kind is in; the pointer/object categories have the ONE-WAY transfer image, and
/// <c>DisplayPointerGroup_RendersPlaceholderPositions</c>/<c>MovePointerGroup_SendsPlaceholderPositions</c> pin it
/// WORKING). DISPLAY of a COMPOSABLE variable-length group is NOT here: it renders the documented A.1 item-57
/// format (<c>conformance:cases/14.9.11-DISPLAY/pb164_vlg_display</c>, including tables of variable-length elements, struct-resident or
/// cell-backed). A file or sort RECORD holding an OCCURS DEPENDING table of them is written and read back too
/// (<c>conformance:cases/_unassigned/pb2497_vlg_record_odo_element_tables</c>), and a DYNAMIC-CAPACITY table of them moves and compares;
/// the variable-length loud that remains is a fixed-length group opposite such a dynamic-capacity
/// table across an activation boundary. ACCEPT/STRING receivers and INSPECT's identifier-1
/// are BIND-screened by their own syntax rules (§2023:14.9.1.3 SR6 / §2023:14.9.43.3 SR11 / §2023:14.9.22.3 SR1) and pinned as such.
/// </summary>
public sealed class TierCRejectionTests
{
    private static string Program(string proc) => $"""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. TIERCREJ.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 WS-G.
           05 WS-G-A PIC X(3).
           05 WS-G-D PIC X DYNAMIC LENGTH.
        01 WS-SRC  PIC X(7) VALUE "HELLOXX".
        01 WS-DEST PIC X(7).
        01 WS-CNT  PIC 9(2).
        PROCEDURE DIVISION.
        MAIN.
        {proc}
            STOP RUN.
        """;

    /// <summary>An operand its own SYNTAX RULE bars (§2023:14.9.1.3 SR6 ACCEPT / §2023:14.9.43.3 SR11 STRING /
    /// §2023:14.9.25.3 SR9 MOVE) fails at BIND with the rule's diagnostic — earlier and more precise than the
    /// runtime island.</summary>
    private static void AssertBindRejected(string proc)
    {
        var (ok, _, detail) = new WiseOwlCobolCompiler(2023).CompileAndRun(Program(proc));
        Assert.False(ok, "a variable-length-group operand its syntax rule bars shall fail at bind");
        Assert.Contains("variable-length", detail);
    }

    /// <summary>⛔ BOTH MOVE LEGS ARE BIND REJECTIONS, NOT RUNTIME LOUDS, AND THE STANDARD IS WHY.
    /// They are not <c>AssertLoudTierC</c>: a runtime loud is the wrong posture, not a stricter one, because
    /// MOVE's §2023:8.5.1.12 screen exists and §2023:14.9.25.3 SR9 is a SYNTAX RULE ("If identifier-1 or
    /// identifier-2 references a variable-length group then these groups shall be compatible groups as
    /// specified in 8.5.1.12"), and §2023:8.5.1.12.1 states it over the OTHER operand — such a group "may not
    /// undergo ... a move operation, in either direction ... unless the other operand is a compatible group".
    /// <c>WS-SRC</c> and <c>WS-DEST</c> are ELEMENTARY, so neither leg can ever be that other operand, and
    /// §2023:4.2.2 ¶2 requires a compile-time mechanism for a violated syntax rule. A COMPATIBLE pair moves
    /// rather than aborting (<c>conformance:cases/14.9.25-MOVE/pb393_move_varlen_group</c>), so the Tier-C island does not
    /// own MOVE at all — its remaining MOVE-adjacent lock is the pointer/object-class arm below.
    /// ⛔ Do NOT "restore" these to a runtime loud; a runtime loud is wrong here.</summary>
    [Fact] public void MoveIntoGroup_BindRejected() => AssertBindRejected("    MOVE WS-SRC TO WS-G.");

    /// <inheritdoc cref="MoveIntoGroup_BindRejected"/>
    [Fact] public void MoveGroupToElementary_BindRejected() => AssertBindRejected("    MOVE WS-G TO WS-DEST.");

    /// <summary>INSPECT joins the MOVE legs for the same reason: ISO §2023:14.9.22.3 SR1 admits as
    /// identifier-1 only "an alphanumeric or national group item or an elementary item described implicitly or
    /// explicitly as usage display or national", and a variable-length group is neither of the two group kinds
    /// it names (§2023:3.11 excludes it from "alphanumeric group item" by name). A SYNTAX rule, so a bind rejection
    /// (COBOL1626) — a runtime Tier-C loud here would mean the binder admitted ANY group.</summary>
    [Fact] public void InspectGroup_BindRejected() => AssertBindRejected("    INSPECT WS-G REPLACING ALL \"A\" BY \"B\".");
    [Fact] public void StringIntoGroup_BindRejected() => AssertBindRejected("    STRING WS-SRC DELIMITED BY SIZE INTO WS-G.");
    [Fact] public void AcceptIntoGroup_BindRejected() => AssertBindRejected("    ACCEPT WS-G.");

    /// <summary>The POINTER/OBJECT-CLASS leg, pinned WORKING. A strongly-typed group with a class
    /// pointer leaf is a legal DISPLAY identifier-1 (ISO §2023:14.9.11.3 SR1 bars only an item OF class message-tag,
    /// object or pointer; a strongly-typed group's class is its type-name, §2023:8.5.2.1) and a legal MOVE sender
    /// (§2023:14.9.25.3 SR2 constrains only a strongly-typed RECEIVER). Both compile and run, and transfer the group's ONE-WAY storage image:
    /// the pointer leaf contributes its 8 positions holding the pointer's storage image (the predefined address
    /// NULL is eight X"00" positions), exactly what the same group
    /// shows from a BASED storage cell (D-SLOT; CONFORMANCE.md A.1 items 56 and 216).
    /// <para>⛔ THE GROUP IS A STRONG TYPEDEF, AND THAT IS FORCED BY THE STANDARD: §2023:13.18.60.3 SR14 admits a
    /// POINTER usage only at level 1 or subordinate to a type declaration that includes the STRONG phrase
    /// (COBOL1724 rejects the ordinary-group spelling). Do NOT relax that screen to simplify a fixture.</para>
    /// <para>What stays refused is NOT this: comparison and every read-back ask the two-way capability, because
    /// the image is neither injective (an object leaf's placeholder) nor invertible (a pointer's token decodes to
    /// no reference) (<c>DataItem.TransferImageCapable</c>).</para></summary>
    private static string PointerGroupRun(string proc)
    {
        var (ok, stdout, detail) = new WiseOwlCobolCompiler(2023).CompileAndRun($$"""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. TIERCRE5.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 GPT IS TYPEDEF STRONG.
               05 WS-GP-A PIC X(3).
               05 WS-GP-P USAGE POINTER.
            01 WS-GP TYPE GPT.
            01 WS-DST PIC X(13).
            PROCEDURE DIVISION.
            MAIN.
                MOVE "abc" TO WS-GP-A OF WS-GP.
            {{proc}}
                STOP RUN.
            """);
        Assert.True(ok, $"a pointer-leafed strong group is a legal transfer operand (kb/Work PB244): {detail}");
        return stdout.TrimEnd('\r', '\n');
    }

    /// <summary>A NULL pointer's storage image: eight zero positions (DOC-A.1-216), built rather than written as
    /// escapes so this file holds no NUL byte (<c>NulByteDriftTests</c>).</summary>
    private static readonly string NullImage = new((char)0, 8);

    // The two names below say "placeholder positions", the old name of the pointer leaf's 8 positions. They are
    // witnesses of traceability-inventory rows, which merge and never lose a witness (record_verdicts.py), so the names
    // stay and the assertions say what the positions hold.
    [Fact] public void DisplayPointerGroup_RendersPlaceholderPositions() =>
        Assert.Equal("[abc" + NullImage + "]", PointerGroupRun("    DISPLAY \"[\" WS-GP \"]\"."));

    [Fact] public void MovePointerGroup_SendsPlaceholderPositions() =>
        Assert.Equal("[abc" + NullImage + "  ]", PointerGroupRun("    MOVE WS-GP TO WS-DST. DISPLAY \"[\" WS-DST \"]\"."));

    /// <summary>A strongly-typed key group with a pointer leaf has no order (§2023:8.8.4.2.3 SR4: it "may be compared only for equality or
    /// inequality"), and SORT compares keys by the rules of a relation condition (§2023:14.9.40.4 GR19): refused at each edition with strong types.</summary>
    [Theory, InlineData(2002), InlineData(2014), InlineData(2023)]
    public void SortKeyGroupWithPointerLeaf_BindRejected(int edition)
    {
        var (ok, _, detail) = new WiseOwlCobolCompiler(edition).CompileAndRun("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. TIERCRE6.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 TT IS TYPEDEF STRONG.
               05 TB OCCURS 2.
                  10 TK.
                     15 TA PIC X.
                     15 TP USAGE POINTER.
                  10 TV PIC 9.
            01 G TYPE TT.
            PROCEDURE DIVISION.
            MAIN-P.
                SORT TB ON ASCENDING KEY TK.
                SORT TB ON ASCENDING KEY TV.
                STOP RUN.
            """);
        Assert.False(ok);
        Assert.Single(System.Text.RegularExpressions.Regex.Matches(detail, "compared only for equality or inequality"));
        Assert.Contains("SORT key 'TK'", detail);
    }

    /// <summary>The R40 leg, pinned WORKING: an INDEX-leaf group displays its verbatim content — the leaf's
    /// occurrence number as 8 big-endian two's-complement bytes (the R40 pin; A.1 items 56 + 211). SET (one
    /// of the references §2023:13.18.60.3 SR10 permits) seeds the value.</summary>
    [Fact]
    public void DisplayIndexGroup_RendersVerbatimBytes()
    {
        var (ok, stdout, _) = new WiseOwlCobolCompiler(2023).CompileAndRun("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. TIERCRE4.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 WS-T.
               05 WS-E PIC X OCCURS 5 INDEXED BY IX.
            01 WS-GI.
               05 WS-GI-A PIC X(3) VALUE "ABC".
               05 WS-GI-N USAGE INDEX.
            PROCEDURE DIVISION.
            MAIN.
                SET IX TO 3.
                SET WS-GI-N TO IX.
                DISPLAY WS-GI.
                STOP RUN.
            """);
        Assert.True(ok, "an INDEX-leaf group DISPLAYs its verbatim content (the R40 pin)");
        Assert.StartsWith("ABC", stdout);
        for (int i = 3; i < 10; i++) Assert.Equal('\0', stdout[i]);   // occurrence number 3, 8 bytes big-endian
        Assert.Equal((char)3, stdout[10]);
    }

    /// <summary>DISPLAY of a group with a COMP-5 leaf: the group has a whole
    /// image, and DISPLAY transfers a group's character content VERBATIM (the A.1 item-56 determination —
    /// a group with no GROUP-USAGE clause that is not strongly typed is an alphanumeric group item, ISO §2023:13.18.29.4
    /// GR3, so of class alphanumeric, §2023:8.5.2.1), so the COMP-5 leaf's two's-complement
    /// bytes appear raw in the output,
    /// exactly as GnuCOBOL renders such a group (the split-latitude tiebreaker). Every leaf-kind
    /// display leg (COMP-5, floats, INDEX) is a WORKING pin.</summary>
    [Fact]
    public void DisplayComp5Group_RendersVerbatimBytes()
    {
        var (ok, stdout, _) = new WiseOwlCobolCompiler(2023).CompileAndRun("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. TIERCRE2.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 WS-G5.
               05 WS-G5-A PIC X(3) VALUE "ABC".
               05 WS-G5-N USAGE COMP-5 PIC 9(4) VALUE 7.
            PROCEDURE DIVISION.
            MAIN.
                DISPLAY WS-G5.
                STOP RUN.
            """);
        Assert.True(ok, "an image-capable group DISPLAYs its verbatim content (kb/Work PB164 wave 1)");
        Assert.StartsWith("ABC", stdout);
        Assert.Equal('\0', stdout[3]);   // 0x0007 big-endian, verbatim
        Assert.Equal('\a', stdout[4]);
    }

    /// <summary>A group whose OCCURS DEPENDING table holds a dynamic-length ELEMENT member has a one-way
    /// current-extent IMAGE (the ODO sender path must not emit <c>.AsImage()</c> on a struct without one;
    /// CS1061 otherwise) (<c>DataItem.CurrentExtentImageCapable</c>, ISO §2023:14.9.11.4 GR7 / A.1 item 57): each of the first
    /// <c>WS-GO-N</c> occurrences, at its own current extent (§2023:13.18.38.4 GR8). Here <c>WS-GO-D</c> is
    /// ("ab", "c") and <c>WS-GO-F</c> ("123", "456") for the two occurrences in use: <c>2ab123c456</c>.</summary>
    [Fact]
    public void DisplayOdoTableOfDynamicElements_RendersEachOccurrenceAtItsCurrentExtent()
    {
        var (ok, stdout, detail) = new WiseOwlCobolCompiler(2023).CompileAndRun("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. TIERCRE3.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 WS-GO.
               05 WS-GO-N PIC 9(1) VALUE 2.
               05 WS-GO-T OCCURS 1 TO 5 DEPENDING ON WS-GO-N.
                  10 WS-GO-D PIC X DYNAMIC LENGTH.
                  10 WS-GO-F PIC X(3).
            PROCEDURE DIVISION.
            MAIN.
                MOVE "ab" TO WS-GO-D(1).
                MOVE "123" TO WS-GO-F(1).
                MOVE "c" TO WS-GO-D(2).
                MOVE "456" TO WS-GO-F(2).
                DISPLAY WS-GO.
                STOP RUN.
            """);
        Assert.True(ok, detail);
        Assert.Equal("2ab123c456", stdout.TrimEnd('\r', '\n'));
    }

    /// <summary>The cell-backed twin of
    /// <c>DisplayOdoTableOfDynamicElements_RendersEachOccurrenceAtItsCurrentExtent</c>: an EXTERNAL (cell-backed)
    /// group whose OCCURS DEPENDING table has variable-length ELEMENTS composes the same image, because one storage
    /// has one rendering whatever area holds it (ISO §2023:14.9.11.4 GR7, A.1 item 57; the table at its CURRENT count,
    /// §2023:13.18.38.4 GR8). The group is the table alone, so with the count 1 only the first occurrence ("ab", "123")
    /// shows, and with 2 both do.</summary>
    [Fact]
    public void DisplayCellBackedTableOfDynamicElements_RendersEachOccurrenceAtItsCurrentExtent()
    {
        var (ok, stdout, detail) = new WiseOwlCobolCompiler(2023).CompileAndRun("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. TIERCRE5.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 WS-GN PIC 9(1) EXTERNAL.
            01 WS-GX EXTERNAL.
               05 WS-GX-T OCCURS 1 TO 5 DEPENDING ON WS-GN.
                  10 WS-GX-D PIC X DYNAMIC LENGTH.
                  10 WS-GX-F PIC X(3).
            PROCEDURE DIVISION.
            MAIN.
                MOVE 2 TO WS-GN.
                MOVE "ab" TO WS-GX-D(1).
                MOVE "123" TO WS-GX-F(1).
                MOVE "c" TO WS-GX-D(2).
                MOVE "456" TO WS-GX-F(2).
                MOVE 1 TO WS-GN.
                DISPLAY WS-GX.
                MOVE 2 TO WS-GN.
                DISPLAY WS-GX.
                STOP RUN.
            """);
        Assert.True(ok, detail);
        Assert.Equal(["ab123", "ab123c456"], stdout.Split(['\r', '\n'], StringSplitOptions.RemoveEmptyEntries));
    }

    /// <summary>ISO §2023:14.9.11.4 GR7 (A.1 item 57): a group with BOTH an OCCURS DEPENDING
    /// table and a dynamic member composes — the dynamic item at its current content, the table at its CURRENT
    /// count (§2023:13.18.38.4 GR8, here 2 of 5 occurrences of three characters), not a Tier-C loud.</summary>
    [Fact]
    public void DisplayOdoGroupWithDynamicMember_RendersCurrentExtent()
    {
        var (ok, stdout, detail) = new WiseOwlCobolCompiler(2023).CompileAndRun("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. TIERCRE4.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 WS-GO.
               05 WS-GO-N PIC 9(1) VALUE 2.
               05 WS-GO-D PIC X DYNAMIC LENGTH.
               05 WS-GO-T PIC X(3) OCCURS 1 TO 5 DEPENDING ON WS-GO-N.
            PROCEDURE DIVISION.
            MAIN.
                MOVE "ab" TO WS-GO-D.
                MOVE "xyz" TO WS-GO-T(1).
                MOVE "uvw" TO WS-GO-T(2).
                DISPLAY WS-GO.
                STOP RUN.
            """);
        Assert.True(ok, detail);
        Assert.Equal("2abxyzuvw", stdout.TrimEnd('\r', '\n'));
    }
}
