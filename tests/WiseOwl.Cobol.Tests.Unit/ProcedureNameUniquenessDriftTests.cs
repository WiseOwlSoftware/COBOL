// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using WiseOwl.Cobol.Backend.CSharp;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The invariant that keeps procedure-name resolution able to ANSWER the question ISO §2023:8.4.2.2.1
/// asks: <b>a procedure-name scope records every declaration of a spelling, so "is this reference unique?" is
/// still decidable at the reference.</b>
///
/// <para>A duplicated unqualified paragraph name is refused (COBOL2121) and a qualified or same-section reference to
/// it is accepted, at every edition.</para>
///
/// <para>The rules being kept true: §2023:8.4.2.2.1 ("uniqueness shall be established through qualification for each
/// user-defined name explicitly referenced" — rule 1 "No other name has the identical spelling", rule 6 the
/// paragraph/section excuse) and §2023:8.4.2.2.3 SR1 and SR7.</para>
/// </summary>
public sealed class ProcedureNameUniquenessDriftTests
{
    // ── The behaviour, end to end ──────────────────────────────────────────────────────────────────────────

    private const string Ambiguous = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. PB466DRIFTA.
        PROCEDURE DIVISION.
        S-REF SECTION.
        P-REF.
            GO TO DUP-P.
        S-ONE SECTION.
        DUP-P.
            DISPLAY "ONE".
            STOP RUN.
        S-TWO SECTION.
        DUP-P.
            DISPLAY "TWO".
            STOP RUN.
        """;

    private const string Excused = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. PB466DRIFTB.
        PROCEDURE DIVISION.
        S-REF SECTION.
        P-REF.
            PERFORM DUP-P IN S-TWO.
            GO TO DUP-P IN S-ONE.
        S-ONE SECTION.
        R6-ONE.
            GO TO DUP-P.
        DUP-P.
            DISPLAY "ONE".
            STOP RUN.
        S-TWO SECTION.
        DUP-P.
            DISPLAY "TWO".
        """;

    /// <summary>⛔ AT EVERY EDITION. §2023:8.4.2.2 is unchanged across 85/2002/2014/2023, so a per-edition arm that
    /// forgot the rule would be a conformance hole the single-edition goldens cannot see.</summary>
    [Theory]
    [InlineData(85)]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void AnUnqualifiedDuplicatedParagraphNameIsRejected(int edition)
    {
        var errors = Compile("ambiguous", Ambiguous, edition);
        Assert.Contains(errors, e => e.Code == "COBOL2121");
    }

    /// <summary>…and the two legal shapes stay legal, at every edition: §2023:8.4.2.2.2 format 4 qualification, and
    /// rule 6's same-section excuse. A "reject anything duplicated" over-correction fails here.</summary>
    [Theory]
    [InlineData(85)]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void AQualifiedOrSameSectionReferenceIsAccepted(int edition)
    {
        var errors = Compile("excused", Excused, edition);
        Assert.Empty(errors);
    }

    /// <summary>kb/Work PB7372 — §2023:8.4.2.2.3 SR7 (§1985:IV.4.3.8.1 SRL2.6): "If explicitly referenced, a paragraph-name shall
    /// not be duplicated within a section". The rule is conditioned on the reference, not on where it stands, so a reference
    /// from ANOTHER section to a name whose every declaration lies in one section breaks SR7 (COBOL2122, "rename"), and no
    /// qualifier repairs it: `IN TOTALS` names the section both declarations share. With one more declaration in another section
    /// the name is the rule-1 case a qualifier resolves (COBOL2121).</summary>
    [Theory]
    [InlineData(85, "", "COBOL2122")]
    [InlineData(2023, "", "COBOL2122")]
    [InlineData(85, "        EXTRAS SECTION.\n        SHOW-TOTALS.\n            DISPLAY \"THIRD\".\n", "COBOL2121")]
    [InlineData(2023, "        EXTRAS SECTION.\n        SHOW-TOTALS.\n            DISPLAY \"THIRD\".\n", "COBOL2121")]
    public void AReferenceFromAnotherSectionToAnInSectionDuplicate_IsTheDuplicateRule(int edition, string more, string code)
    {
        string source = "        IDENTIFICATION DIVISION.\n        PROGRAM-ID. PB7372D.\n        PROCEDURE DIVISION.\n"
            + "        MAIN-LINE SECTION.\n        START-UP.\n            PERFORM SHOW-TOTALS\n            STOP RUN.\n"
            + "        TOTALS SECTION.\n        SHOW-TOTALS.\n            DISPLAY \"FIRST\".\n        SHOW-TOTALS.\n"
            + "            DISPLAY \"SECOND\".\n" + more;
        var errors = Compile("pb7372", source, edition);
        Assert.Equal(code, Assert.Single(errors).Code);
    }

    private static List<Diagnostic> Compile(string tag, string source, int edition)
    {
        string dir = ScratchDirectory.Create("WiseOwlCobol_PB466_");
        try
        {
            string src = Path.Combine(dir, $"{tag}_{edition}.cob");
            File.WriteAllText(src, source);
            var r = CompilerDriver.Compile(new CompilerDriver.Options(src, EditionInfo.Of(edition), CheckOnly: true, SourceFormat: TestSourceFormat.Inline), new RoslynBackend());
            return [.. r.Diagnostics.Errors()];
        }
        finally { ScratchDirectory.Remove(dir); }
    }
}
