// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Oo;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Runtime;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ TWO CONFORMING METHODS OF ONE NAME HAVE DIFFERENT SIGNATURES ONLY WHERE <c>ActivationDescriptions.KindOf</c> SAYS THEY CAN. A class can present two
/// methods of one name when they conform to each other (§2023:11.7.3 SR9) and their method resolution signatures differ (SR4 a)); the member they share then takes the
/// invocation that selects one, and it is <c>KindOf</c> that puts the parameter there. So for every two descriptions a parameter or a returning item can have: when the
/// conformance between interfaces (§2023:9.3.8.2.3 rules 3, 6 and 7) admits the pair and the two signatures (§2023:9.3.5.3 6)) differ, one is an alphanumeric group and the other the
/// elementary item it is equivalent to, and no other pair is. The items differ from each other in each clause the signature consists of.
/// </summary>
public sealed class MethodSignatureKindSweepTests
{
    private const string Source = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. P7817S.
               ENVIRONMENT DIVISION.
               CONFIGURATION SECTION.
               SPECIAL-NAMES.
                   LOCALE LOC-WORD IS fr_FR
                   LOCALE LOC-LITERAL IS "fr_FR"
                   LOCALE LOC-UPPER IS "FR_FR".
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 WEAK-T TYPEDEF.
                  05 W1 PIC X(4).
               01 STRONG-T TYPEDEF STRONG.
                  05 S1 PIC X(4).
               01 POINTER-T TYPEDEF USAGE POINTER TO WEAK-T.
               01 STRONG-P TYPEDEF STRONG.
                  05 S2 USAGE POINTER.
               01 E-X4 PIC X(4).
               01 E-XXXX PIC XXXX.
               01 E-X5 PIC X(5).
               01 E-X4-JUST PIC X(4) JUSTIFIED RIGHT.
               01 E-A4 PIC A(4).
               01 E-A2X2 PIC A(2)X(2).
               01 E-EDITED PIC XBXX.
               01 E-N4 PIC N(4).
               01 E-9 PIC 9(4).
               01 E-9-BLANK PIC 9(4) BLANK WHEN ZERO.
               01 E-S9 PIC S9(4).
               01 E-S9-SEP PIC S9(4) SIGN TRAILING SEPARATE.
               01 E-S9-LEAD PIC S9(4) SIGN LEADING.
               01 E-V99 PIC 99V99.
               01 E-BINARY PIC 9(4) BINARY.
               01 E-PACKED PIC 9(4) PACKED-DECIMAL.
               01 E-ZZZ9 PIC ZZZ9.
               01 E-LOC-WORD PIC +$ZZ9.99 LOCALE IS LOC-WORD SIZE IS 12.
               01 E-LOC-LITERAL PIC +$ZZ9.99 LOCALE IS LOC-LITERAL SIZE IS 12.
               01 E-LOC-UPPER PIC +$ZZ9.99 LOCALE IS LOC-UPPER SIZE IS 12.
               01 E-LOC-NONE PIC +$ZZ9.99 LOCALE SIZE IS 12.
               01 E-BOOL PIC 1(4).
               01 E-BIT PIC 1(4) USAGE BIT.
               01 E-BIT-ALIGNED PIC 1(4) USAGE BIT ALIGNED.
               01 E-INDEX USAGE INDEX.
               01 E-POINTER USAGE POINTER.
               01 E-POINTER-TO TYPE POINTER-T.
               01 E-FLOAT USAGE FLOAT-LONG.
               01 E-DYNAMIC PIC X DYNAMIC LENGTH LIMIT IS 4.
               01 G-X4.
                  05 GA PIC X(4).
               01 G-X2-9-2.
                  05 GB PIC X(2).
                  05 GC PIC 9(2).
               01 G-X5.
                  05 GD PIC X(5).
               01 G-NATIONAL GROUP-USAGE NATIONAL.
                  05 GE PIC N(4).
               01 G-BIT GROUP-USAGE BIT.
                  05 GF PIC 1(4).
               01 G-WEAK TYPE WEAK-T.
               01 G-STRONG TYPE STRONG-T.
               01 G-VARIABLE.
                  05 GG PIC X DYNAMIC LENGTH LIMIT IS 4.
               01 G-STRONG-POINTER TYPE STRONG-P.
               PROCEDURE DIVISION.
                   GOBACK.
               END PROGRAM P7817S.
        """;

    [Theory]   // The editions that resolve a method by its signature; COBOL-2002 binds by the name (§2002:9.3.5).
    [InlineData(2014)]
    [InlineData(2023)]
    public void AConformingPairOfOtherSignatures_IsAGroupAndItsElementaryItem(int year)
    {
        var edition = EditionInfo.Of(year);
        var items = Items(year);
        Assert.True(items.Count >= 38, $"{items.Count} items bound");
        int admitted = 0;
        var wrong = new List<string>();
        foreach (var a in items)
            foreach (var b in items)
            {
                bool conform = OoConformance.InterfaceConformanceDifference(a, b, "first", "second", edition) is null;
                bool otherSignature = ActivationDescriptions.SignatureOf(a, edition) != ActivationDescriptions.SignatureOf(b, edition);
                bool kindsSay = (ActivationDescriptions.KindOf(a), ActivationDescriptions.KindOf(b)) is (MethodInvocation.GroupKind, MethodInvocation.ElementaryKind)
                    or (MethodInvocation.ElementaryKind, MethodInvocation.GroupKind);
                if (conform && otherSignature != kindsSay)
                    wrong.Add($"{a.CobolName} / {b.CobolName}: conform; signatures {(otherSignature ? "differ" : "are the same")}, KindOf {ActivationDescriptions.KindOf(a)}{ActivationDescriptions.KindOf(b)}");
                if (conform && otherSignature) admitted++;
            }
        Assert.True(wrong.Count == 0, string.Join("\n", wrong));
        // E-X4 and E-XXXX opposite the three groups of four character positions, and E-X5 opposite its own, in both orders.
        Assert.Equal(2 * (2 * 3 + 1), admitted);
    }

    /// <summary>The level-01 data items of <see cref="Source"/> that are no type declaration, bound at <paramref name="year"/>.</summary>
    private static List<DataItem> Items(int year) =>
        [.. RepositoryCodecTests.Bind(Source, year).Units.Single().Data.Forest.WorkingStorageRoots
            .Where(r => r.CobolName is { } n && (n.StartsWith("E-", StringComparison.Ordinal) || n.StartsWith("G-", StringComparison.Ordinal)))];
}
