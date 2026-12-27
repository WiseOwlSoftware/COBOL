// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Frontend.Diagnostics;
using Xunit;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Tests.Shared;
using WiseOwl.Cobol.Frontend.Pipeline;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The COMPUTED set (DESIGN-data-model §2.1.1): a MOVE gives its receiver the sender's sign at every edition ("the sign of the
/// sending operand", §1985:VI.6.19.4 GR4b.1; "the sign of the numeric value", §2023:14.9.25.4 GR6d.2.a, the value before
/// truncation), so a signed zoned receiver a store can hand a NEGATIVE zero is promoted to its image by
/// <c>StorageFormPass</c>, and every other item keeps its native carrier. Each test binds a whole program through the full
/// pipeline at each edition and reads the storage form the pass computed: an item in the set, items out of it, and the closure.
/// </summary>
public sealed class NegativeZeroPromotionTests
{
    /// <summary>Every edition: the rule is one rule in all four.</summary>
    public static TheoryData<int> Editions => [85, 2002, 2014, 2023];

    private const string Data = """
        01 S3 PIC S999 VALUE -100.
        01 S1 PIC S99 VALUE -1.
        01 L  PIC S99 SIGN LEADING SEPARATE.
        01 M  PIC S99.
        01 M2 PIC S99 SIGN TRAILING SEPARATE.
        01 N  PIC S99.
        01 U  PIC 99.
        01 B  PIC S99 COMP.
        01 K  PIC S9V9 PACKED-DECIMAL.
        01 KN PIC S99 PACKED-DECIMAL.
        01 V0 PIC S99 SIGN LEADING SEPARATE VALUE -0.
        01 L3 PIC S99 SIGN LEADING SEPARATE.
        01 L6 PIC S99 SIGN LEADING SEPARATE.
        """;

    /// <summary>Bind the program at <paramref name="edition"/> and return its items by name.</summary>
    private static Func<string, DataItem> Bind(int edition, string procedure)
    {
        string body = $"""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. NZ{Guid.NewGuid().ToString("N")[..6].ToUpperInvariant()}.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            {Data}
            PROCEDURE DIVISION.
            P0.
            {procedure}
                STOP RUN.
            """;
        // Fixed reference format, so the 1985 front end reads it: every line in area A or B.
        string src = string.Join("\n", body.Split('\n').Select(l => "       " + l.TrimEnd('\r')));
        string path = Path.Combine(Path.GetTempPath(), "cn_nzero_" + Guid.NewGuid().ToString("N")[..8] + ".cob");
        File.WriteAllText(path, src);
        try
        {
            var diags = new DiagnosticBag();
            var frontend = new FrontendDriver(new FrontendOptions { InitialFormat = InitialReferenceFormat.Fixed, Edition = EditionInfo.Of(edition) });
            var parsed = frontend.Parse(path, diags);
            var tree = parsed.Tree;
            Assert.False(diags.HasErrors, string.Join("\n", diags.Diagnostics));
            var bound = new CompilationGroupBinder().Bind(tree!, new EditionContext(EditionInfo.Of(edition, permissive: false)), parsed.Directives);
            var data = bound.Units.Single().Data;
            return name => data.Forest.ItemNamed(name);
        }
        finally { FileHarness.TryDelete(path); }
    }

    private static bool Image(DataItem item) => item.Storage is StorageForm.CharImage { Category: PicCategory.Numeric };

    /// <summary>IN THE SET: -100 into S99 loses its digits (high-order truncation), so the receiver can hold -00 and is
    /// image-carried; the sender itself is only a sender and stays native.</summary>
    [Theory, MemberData(nameof(Editions))]
    public void TruncatingNegativeStore_PromotesItsReceiver(int edition)
    {
        var item = Bind(edition, "    MOVE S3 TO L. MOVE S3 TO M.");
        Assert.True(Image(item("L")));
        Assert.True(Image(item("M")));
        Assert.IsType<StorageForm.NativeInt>(item("S3").Storage);
    }

    /// <summary>OUT OF THE SET: a store that keeps every digit of a native sender (S99 into S99), a non-negative literal, an
    /// unsigned receiver, and a BINARY receiver (two's complement has one zero) stay native.</summary>
    [Theory, MemberData(nameof(Editions))]
    public void StoresThatCannotHandANegativeZero_LeaveTheReceiverNative(int edition)
    {
        var item = Bind(edition, "    MOVE S1 TO N. MOVE 100 TO L. MOVE S3 TO U.\n    MOVE S3 TO B. MOVE S1 TO KN. ADD S3 TO K.");
        foreach (string name in new[] { "N", "L", "U", "B", "KN", "K" })
            Assert.False(Image(item(name)), name);
    }

    /// <summary>A literal is decided on its own non-zero digits: -0.4 loses its digit on the right of S99 (in the set), -1
    /// keeps it (out of the set).</summary>
    [Theory, MemberData(nameof(Editions))]
    public void NegativeLiteral_IsInTheSetOnlyWhenItsDigitsTruncate(int edition)
    {
        var item = Bind(edition, "    MOVE -0.4 TO L3. MOVE -1 TO L6.");
        Assert.True(Image(item("L3")));
        Assert.False(Image(item("L6")));
    }

    /// <summary>THE CLOSURE: S99 into S99 TRAILING SEPARATE keeps every digit, yet when the sender L can itself hold a negative
    /// zero (it receives -100) the receiver is handed one too ("the sign of the sending operand" is negative), so M2 joins
    /// the set; with L only ever receiving -1, nothing promotes L and M2 stays native.</summary>
    [Theory, MemberData(nameof(Editions))]
    public void ANegativeZeroMovedOn_PromotesTheNextReceiver(int edition)
    {
        var closed = Bind(edition, "    MOVE S3 TO L. MOVE L TO M2.");
        Assert.True(Image(closed("L")));
        Assert.True(Image(closed("M2")));

        var open = Bind(edition, "    MOVE S1 TO L. MOVE L TO M2.");
        Assert.False(Image(open("L")));
        Assert.False(Image(open("M2")));
    }

    /// <summary>A PACKED-DECIMAL item has a sign nibble apart from its digits (DOC-A.1-215), so it is in the set like a DISPLAY item, and
    /// it hands the negative zero on.</summary>
    [Theory, MemberData(nameof(Editions))]
    public void APackedReceiver_HoldsTheSendersSign(int edition)
    {
        var item = Bind(edition, "    MOVE S3 TO K. MOVE K TO KN. MOVE KN TO M.");
        foreach (string name in new[] { "K", "KN", "M" })
            Assert.True(Image(item(name)), name);
    }

    /// <summary>A literal written -0 is a signed literal whose sign is minus: "operational signs, which are associated with signed
    /// numeric data items and signed numeric literals" (§1985:IV.4.3.5, §2023:8.5.1.5). A MOVE sends it and a VALUE clause
    /// initializes to it.</summary>
    [Theory, MemberData(nameof(Editions))]
    public void ALiteralNegativeZero_IsANegativeSender(int edition)
    {
        var item = Bind(edition, "    MOVE -0 TO L.");
        Assert.True(Image(item("L")));
        Assert.True(Image(item("V0")));
        Assert.False(Image(item("L3")));
    }
}
