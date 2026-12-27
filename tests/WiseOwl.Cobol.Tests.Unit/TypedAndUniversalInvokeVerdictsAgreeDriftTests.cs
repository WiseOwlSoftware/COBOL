// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Oo;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;
using WiseOwl.Cobol.Backend.CSharp;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ A BY REFERENCE INVOKE ARGUMENT GETS ONE VERDICT ON THE TYPED AND THE UNIVERSAL LANE (decision
/// OO_DESIGN D6 item 6). ISO §2023:14.9.23.4 GR7b locates the method for EVERY INVOKE by §2023:9.3.6's match,
/// and §2023:14.9.23.3 SR5c with §2023:14.8.1 asks a typed receiver's §2023:14.8.2 conformance at compile time: one relation, read
/// at two times. The universal switch asks <see cref="ActivationMatch.Matches"/> and
/// <see cref="ArgumentConformance.ParameterViolation"/> at run time; the typed binder
/// (<c>InvocationArgumentVerdicts.ByReferenceArgumentVerdict</c>) asks <see cref="ActivationMatch.MatchViolation"/> and the same
/// <c>ParameterViolation</c> over the SAME descriptions (<see cref="ActivationDescriptions"/>), so the typed lane RUNS the
/// method exactly when the universal lane does. What it REFUSES is SR5c's conformance alone: a conforming argument that
/// does not match compiles and raises EC-OO-METHOD, the universal lane's answer (kb/Work PB7491). A typed
/// lane with its own comparator — a hand-written reference-modification arm and <c>OoConformance.DescriptionMismatch</c>
/// — would give the two lanes opposite verdicts: a slice into an equal-length <c>PIC X(5)</c> would run on one and raise
/// EC-OO-METHOD on the other, a slice into a smaller group formal the reverse.
/// <para>Over every elementary pair the comparator's own drift test enumerates, plus reference-modified and
/// ANY LENGTH sides, the binder's verdict is the relation's; and the rows for reference-modified arguments compile to the verdicts the table
/// derives from the standard (the universal lane's twin is the golden
/// <c>conformance:cases/_unassigned/pb2077_refmod_argument_both_lanes</c>).</para>
/// </summary>
public sealed class TypedAndUniversalInvokeVerdictsAgreeDriftTests
{
    private static DataItem Item(string picture, Usage usage = Usage.Display, bool anyLength = false)
    {
        var pic = PictureAnalyzer.Analyze(picture, usage, new EditionContext(EditionInfo.Of(2023)), "data item 'P'");
        Assert.False(pic.IsRecovery, $"PIC {picture} did not analyze");
        return new DataItem
        {
            Level = 1, CobolName = "P", ClrName = "P", Pic = pic, PictureText = picture, IsAnyLength = anyLength,
        };
    }

    private static Place Whole(DataItem item) => new MemberPlace(new AccessPath([]), item);

    private static Place Slice(DataItem item, int start, int? length) =>
        new RefModPlace(Whole(item), new PositionConstant(start), length is { } n ? new PositionConstant(n) : null);

    [Fact]
    public void TheBindersVerdict_IsTheRelation_OverEveryElementaryPair()
    {
        var items = new List<DataItem>
        {
            Item("X(5)"), Item("XXXXX"), Item("A(5)"), Item("X(4)"), Item("XBX"), Item("X9X"),
            Item("9(4)"), Item("S9(4)"), Item("9(2)V99"), Item("9(4)", Usage.Binary),
            Item("N(3)", Usage.National), Item("N(4)", Usage.National), Item("1(4)"), Item("1(4)", Usage.Bit),
            Item("ZZ9.99"), Item("X", anyLength: true), Item("N", Usage.National, anyLength: true),
        };
        var arguments = items.Where(i => !i.IsAnyLength).Select(Whole)
            .Concat(items.Where(i => !i.IsAnyLength).SelectMany(i => new[] { Slice(i, 1, 4), Slice(i, 2, null) }))
            .ToList();
        int pairs = 0, matched = 0, slices = 0;
        foreach (var formal in items)
            foreach (var argument in arguments)
            {
                var oof = new OoFormal(formal, 0, "p");
                var da = ActivationDescriptions.OfPlace(argument, classes: null)!;
                var df = ActivationDescriptions.OfFormal(oof, classes: null)!;
                bool relation = ActivationMatch.Matches(da, null, df, null!)
                    && ArgumentConformance.ParameterViolation(da, df) is null;
                var verdict = InvocationArgumentVerdicts.ByReferenceArgumentVerdict(argument, oof, null, ObjectRefDescriptor.Universal,
                    ObjectReferenceSet.Rules2023, EditionInfo.Latest, ConformanceClauses.Iso2023);
                bool binder = verdict.Refusal is null && verdict.NoMatch is null;
                pairs++;
                if (binder) matched++;
                Assert.True(binder == relation,
                    $"formal PIC {formal.PictureText}{(formal.IsAnyLength ? " ANY LENGTH" : "")} vs argument "
                    + $"{(argument is RefModPlace ? "slice of " : "")}PIC {argument.Item.PictureText}: the typed binder says "
                    + $"{(binder ? "runs the method" : "does not")}, the universal relation {(relation ? "conforms" : "refused")}");
                // §2023:14.8.2.1: two elementary items take the elementary rules, which are the match's identities, so an
                // elementary pair that does not match is refused, never compiled to EC-OO-METHOD.
                Assert.True(binder || verdict.Refusal is not null,
                    $"formal PIC {formal.PictureText} vs argument PIC {argument.Item.PictureText}: an elementary pair that does not "
                    + "match was not refused");
                // docs/conformance D-RM1: a slice is described as a whole item of its category, usage and length is.
                if (argument is RefModPlace && argument.Item.Pic is { Usage: not Usage.Binary } pic)
                {
                    var twin = Item($"{SliceSymbol(argument.Item.PictureText!)}({da.Positions})", pic.Usage);
                    bool whole = InvocationArgumentVerdicts.ByReferenceArgumentVerdict(Whole(twin), oof, null, ObjectRefDescriptor.Universal,
                        ObjectReferenceSet.Rules2023, EditionInfo.Latest, ConformanceClauses.Iso2023) is { Refusal: null, NoMatch: null };
                    Assert.True(binder == whole, $"formal PIC {formal.PictureText}: a slice of PIC {argument.Item.PictureText} "
                        + $"{(binder ? "matches" : "does not match")}, and a whole item PIC {twin.PictureText} {(whole ? "does" : "does not")}");
                    slices++;
                }
            }
        Assert.True(pairs > 600, $"only {pairs} pairs — the population no longer exercises the invariant");
        Assert.True(slices > 300, $"only {slices} slices");
        Assert.True(matched > 15, $"only {matched} matching pairs — the population no longer reaches a match");
    }

    /// <summary>⛔ AT COBOL-2002 THE TWO LANES AGREE TOO, ON §2002:14.7 CONFORMANCE ALONE: §2002:9.3.5 binds a method
    /// by its name, so neither lane asks a MATCH — the typed binder's verdict is <see cref="ArgumentConformance.NameBoundParameterViolation"/>,
    /// the relation the universal switch's by-name arm asks at run time, over the pairs the 2023 fact above enumerates.</summary>
    [Fact]
    public void AtCobol2002_TheTypedVerdict_IsTheNameBoundRelation()
    {
        var items = new List<DataItem>
        {
            Item("X(5)"), Item("XXXXX"), Item("X(4)"), Item("X(8)"), Item("9(4)"), Item("S9(4)"), Item("9(4)", Usage.Binary),
            Item("N(3)", Usage.National), Item("N(4)", Usage.National), Item("ZZ9.99"), Item("X", anyLength: true),
        };
        var arguments = items.Where(i => !i.IsAnyLength).Select(Whole).ToList();
        int pairs = 0;
        foreach (var formal in items)
            foreach (var argument in arguments)
            {
                var oof = new OoFormal(formal, 0, "p");
                var da = ActivationDescriptions.OfPlace(argument, classes: null)!;
                var df = ActivationDescriptions.OfFormal(oof, classes: null)!;
                bool relation = ArgumentConformance.NameBoundParameterViolation(da, df) is null;
                bool binder = InvocationArgumentVerdicts.ByReferenceArgumentVerdict(argument, oof, null, ObjectRefDescriptor.Universal,
                    "§2002:14.8.35.2", EditionInfo.Of(2002), ConformanceClauses.Iso2002).Refusal is null;
                pairs++;
                Assert.True(binder == relation,
                    $"formal PIC {formal.PictureText} vs argument PIC {argument.Item.PictureText} at 2002: the typed binder says "
                    + $"{(binder ? "conforms" : "refused")}, the name-bound relation {(relation ? "conforms" : "refused")}");
            }
        Assert.True(pairs > 90, $"only {pairs} pairs");
    }

    /// <summary>The symbol of a slice's category (§2023:8.4.3.3.4 GR6): alphabetic, national and boolean items keep theirs, every other is
    /// alphanumeric.</summary>
    private static char SliceSymbol(string picture) => picture[0] is 'A' or 'N' or '1' ? picture[0] : 'X';

    private static bool TypedLaneAccepts(string formal, string argument) => TypedLaneErrors(formal, argument).Count == 0;

    private static IReadOnlyList<Diagnostic> TypedLaneErrors(string formal, string argument) => TypedLaneCompile(formal, argument).Diagnostics.Errors();

    private static CompilerDriver.Result TypedLaneCompile(string formal, string argument)
    {
        string source = string.Join("\n",
            "       IDENTIFICATION DIVISION.",
            "       PROGRAM-ID. PB2077DT.",
            "       ENVIRONMENT DIVISION.",
            "       CONFIGURATION SECTION.",
            "       REPOSITORY.",
            "           CLASS C2077DT.",
            "       DATA DIVISION.",
            "       WORKING-STORAGE SECTION.",
            "       01 T  USAGE OBJECT REFERENCE C2077DT.",
            "       01 X  PIC X(10).",
            "       01 Y  PIC X(4).",
            "       01 N  PIC 9(2).",
            "       01 G.",
            "          05 G1 PIC X(5).",
            "          05 G2 PIC X(5).",
            "       01 J  PIC X(4) JUSTIFIED RIGHT.",
            "       PROCEDURE DIVISION.",
            "           INVOKE C2077DT \"NEW\" RETURNING T",
            $"           INVOKE T \"M\" USING {argument}",
            "           STOP RUN.",
            "       END PROGRAM PB2077DT.",
            "       IDENTIFICATION DIVISION.",
            "       CLASS-ID. C2077DT INHERITS FROM BASE.",
            "       ENVIRONMENT DIVISION.",
            "       CONFIGURATION SECTION.",
            "       REPOSITORY.",
            "           CLASS BASE",
            "           CLASS C2077DT.",
            "       IDENTIFICATION DIVISION.",
            "       OBJECT.",
            "       PROCEDURE DIVISION.",
            "       METHOD-ID. M.",
            "       DATA DIVISION.",
            "       LINKAGE SECTION.",
            formal,
            "       PROCEDURE DIVISION USING LF.",
            "           CONTINUE.",
            "       END METHOD M.",
            "       END OBJECT.",
            "       END CLASS C2077DT.",
            "");
        string dir = ScratchDirectory.Create("WiseOwlCobol_PB2077_");
        try
        {
            string src = Path.Combine(dir, "pb2077.cob");
            File.WriteAllText(src, source);
            var r = CompilerDriver.Compile(new CompilerDriver.Options(src, EditionInfo.Of(2023), Path.Combine(dir, "pb2077.dll"), CheckOnly: true, SourceFormat: TestSourceFormat.Inline), new RoslynBackend());
            Assert.True(r.Diagnostics.Errors().All(e => e.Code == "COBOL0828"),
                "the probe program drew an error other than the verdict under test:\n" + string.Join("\n", r.Diagnostics.Errors()));
            return r;
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    private const string Group4 = "       01 LF.\n          05 LF1 PIC X(4).";

    /// <summary>The verdicts for a reference-modified argument, typed column (ISO §2023:9.3.6 3 c) / 3 e), §2023:14.8.2.2 SR1, §2023:9.3.6 4 d),
    /// §2023:14.8.2.3.2 "Additionally" d); docs/CONFORMANCE.md D-RM1).</summary>
    [Theory]
    [InlineData("       01 LF PIC X(5).", "X(1:5)", true)]            // 3 e): the slice is described as PIC X(5) is (D-RM1)
    [InlineData("       01 LF PIC X(5).", "X(6:)", true)]             // to the end: a constant length, 5
    [InlineData("       01 LF PIC X(5).", "X(1:4)", false)]           // 3 e): 4 positions are not 5
    [InlineData("       01 LF PIC X(5).", "X(1:N)", false)]           // the length is known only when the program runs
    [InlineData("       01 LF PIC X ANY LENGTH.", "X(1:5)", true)]    // d): the length is considered to match
    [InlineData("       01 LF PIC X ANY LENGTH.", "X(1:N)", true)]
    [InlineData("       01 LF PIC N ANY LENGTH.", "X(1:5)", false)]   // another class
    [InlineData(Group4, "X(1:6)", true)]                               // a group of 4 <= 6 bytes
    [InlineData(Group4, "X(1:3)", false)]                              // rule 1: 4 > 3
    [InlineData(Group4, "X(1:N)", true)]                               // rule 1 on the maximum extent, 10
    [InlineData(Group4, "X(7:N)", true)]                               // maximum extent 4 = 4
    [InlineData(Group4, "X(8:N)", false)]                              // maximum extent 3 < 4
    [InlineData(Group4, "X", true)]                                    // 3 e) no match, but SR1 conforms: legal, EC-OO-METHOD (PB7491)
    [InlineData("       01 LF PIC X(5).", "BY CONTENT X(1:5)", true)] // 4 d): a valid MOVE
    [InlineData(Group4, "BY CONTENT X(2:6)", true)]                    // 4 d): a MOVE into a group
    [InlineData("       01 LF PIC X ANY LENGTH.", "Y", true)]          // d): the length is considered to match
    // A slice of a GROUP: identifier-1's length is static (ten characters) though the group has no PICTURE, so rule 1
    // reads the same extents a slice of PIC X(10) gives (they are not measured as zero).
    [InlineData(Group4, "G(1:N)", true)]                               // maximum extent 10 >= 4
    [InlineData(Group4, "G(3:)", true)]                                // to the end: 8 >= 4
    [InlineData(Group4, "G(7:N)", true)]                               // maximum extent 4 = 4
    [InlineData(Group4, "G(8:)", false)]                               // to the end: 3 < 4
    [InlineData(Group4, "G(1:3)", false)]                              // rule 1: 4 > 3
    public void AReferenceModifiedArgument_CompilesToItsVerdict(string formal, string argument, bool accepted) =>
        Assert.Equal(accepted, TypedLaneAccepts(formal, argument));

    /// <summary>⛔ A CONFORMING ARGUMENT THAT DOES NOT MATCH IS LEGAL AND ADVISED (kb/Work PB7491): §2023:14.8.2.1 sends a pair with a group
    /// on either side to §2023:14.8.2.2, whose rule 1 admits an alphanumeric group opposite an elementary alphanumeric item of no fewer
    /// bytes (SR5c holds), while §2023:9.3.6 match rule 3 e)'s clause identity never matches them, so the statement raises
    /// EC-OO-METHOD each time it runs. The compile succeeds with COBOL9508, which names the clause 3 e) finds different; a pair
    /// that matches draws no advisory.</summary>
    [Theory]
    [InlineData("       01 LF PIC X(10).", "G", true)]    // a 10-byte group into PIC X(10)
    [InlineData("       01 LF PIC X ANY LENGTH.", "G", true)]
    [InlineData(Group4, "Y", true)]                       // PIC X(4) into a 4-byte group
    [InlineData(Group4, "X(1:6)", true)]                  // a slice into a 4-byte group: elementary into a group
    [InlineData(Group4, "G(1:N)", true)]                  // a slice of a group is no group
    [InlineData(Group4, "G", false)]                      // two groups match
    [InlineData("       01 LF PIC X(5).", "X(1:5)", false)]
    public void AConformingArgumentThatDoesNotMatch_CompilesWithItsAdvisory(string formal, string argument, bool advised)
    {
        var r = TypedLaneCompile(formal, argument);
        Assert.Empty(r.Diagnostics.Errors());
        var advisories = r.Diagnostics.Warnings().Where(w => w.Code == "COBOL9508").ToArray();
        if (!advised)
        {
            Assert.Empty(advisories);
            return;
        }
        var advisory = Assert.Single(advisories);
        Assert.Contains("EC-OO-METHOD", advisory.Message);
        Assert.Contains("§2023:9.3.6 GRL3.3e)", advisory.Message);
        Assert.Contains(formal == Group4
            ? "'LF' is a group: describe it as the elementary item the argument is or with the ANY LENGTH clause, or pass the argument BY CONTENT"
            : "describe the argument and the formal parameter alike, or pass the argument BY CONTENT", advisory.ToString());
    }

    /// <summary>The refusal names the clause that differs, never the length §2023:14.8.2.3.2 "Additionally" d) relaxes
    /// — opposite an ANY LENGTH formal, a JUSTIFIED argument is refused for JUSTIFIED.</summary>
    [Fact]
    public void AnAnyLengthFormalsRefusal_NamesTheClauseThatDiffers_NotTheLength()
    {
        var error = Assert.Single(TypedLaneErrors("       01 LF PIC X ANY LENGTH.", "J"));
        string difference = error.Message[error.Message.IndexOf("§2023:9.3.6 GRL3.3e):", StringComparison.Ordinal)..];
        Assert.Contains("the argument is described with JUSTIFIED and the formal parameter is not", difference);
        Assert.DoesNotContain("PICTURE", difference);
    }

    /// <summary>⛔ A REFUSAL SPELLS ITS DESCRIPTIONS AS THEIR ENTRIES DO, NEVER AS AN IDENTITY KEY.
    /// The typed lane quotes the relation's text, which renders each description
    /// (<see cref="ActivationDescription.ToString"/>) and the clause the pair differs in from
    /// <see cref="ActivationDescription.ClausePhrases"/>; the <see cref="ActivationDescription.Clauses"/> key — a
    /// restricted pointer's type layout with its leaves' analyzed profiles, a PICTURE identity's packed fields — is an
    /// identity, and printing it put <c>PicInfo { … }</c> dumps into COBOL0828. Each row is a negative program whose
    /// refusal names the difference §2023:9.3.6 match rule 3 e) / §2023:14.8.2.3.2 rule 4 found, and contains no key separator.</summary>
    [Theory]
    [InlineData("pb480-typed-restricted-pointer-type.cob",
        "(an elementary data-pointer item described with USAGE POINTER TO T-REC)",
        "the two are restricted to type declarations that are not equivalent")]
    [InlineData("w61b-pb1166-invoke-currency-dpc.cob",
        "(an elementary numeric-edited item described with PICTURE Z9.99 USAGE DISPLAY)",
        "the formal parameter is described with DECIMAL-POINT IS COMMA and the argument is not")]
    [InlineData("oo-interface-arg-mismatch.cob",
        "(an elementary numeric item described with PICTURE 9(6) USAGE DISPLAY)",
        "the argument is described with PICTURE 9(6) where the formal parameter is described with PICTURE 9(4)")]
    public void ARefusal_SpellsItsClauses_NeverAnIdentityKey(string negative, string argument, string difference)
    {
        var r = CompilerDriver.Compile(new CompilerDriver.Options(SuiteSource.PathOf(SuiteManifest.Manifest.Refusals[Path.GetFileNameWithoutExtension(negative)]), EditionInfo.Of(2023),
            Path.Combine(Path.GetTempPath(), "WiseOwlCobol_PB2077_" + Guid.NewGuid().ToString("N")[..8] + ".dll"), CheckOnly: true, SourceFormat: TestSourceFormat.Inline), new RoslynBackend());
        var refusals = r.Diagnostics.Errors().Where(e => e.Code == "COBOL0828"
            && e.Message.Contains("BY REFERENCE", StringComparison.Ordinal)).ToArray();
        Assert.Contains(refusals, e => e.ToString().Contains(argument, StringComparison.Ordinal)
            && e.ToString().Contains(difference, StringComparison.Ordinal));
        Assert.All(refusals, e =>
        {
            Assert.DoesNotContain("|", e.Message);
            Assert.DoesNotContain("PicInfo", e.Message);
        });
    }
}
