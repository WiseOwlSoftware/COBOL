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
/// The implementor system-name table (<see cref="ImplementorNames"/> — ISO §2023:12.3.7.3 SR8, Annex A.1 items
/// 189/190/191) and the SPECIAL-NAMES entry shape, held from both sides.
/// <para>The compile probes pin the COMPLEMENT as well as the refusal: every row is
/// accepted in the arm its kind allows (a closed table that rejected one of its own names would be green on every
/// negative golden), and the legal spellings the old grammar refused (OFF before ON; FOR before IS) now compile.</para>
/// </summary>
public sealed class ImplementorNamesDriftTests
{
    private static (bool Ok, IReadOnlyList<Diagnostic> Errors) Compile(string special, string procedure, int edition)
    {
        string source = $"""
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. INAMES.
                   ENVIRONMENT DIVISION.
                   CONFIGURATION SECTION.
                   SPECIAL-NAMES.
            {special}
                   PROCEDURE DIVISION.
                   MAIN-PARA.
            {procedure}
                       STOP RUN.
            """;
        string dir = ScratchDirectory.Create("WiseOwlCobol_Inm_");
        try
        {
            string src = Path.Combine(dir, "prog.cob");
            File.WriteAllText(src, source);
            var r = CompilerDriver.Compile(new CompilerDriver.Options(
                src, EditionInfo.Of(edition), Path.Combine(dir, "prog.dll"), CheckOnly: true, SourceFormat: TestSourceFormat.Inline), new RoslynBackend());
            return (r.Success, r.Success ? [] : [.. r.Diagnostics.Errors()]);
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>§2023:8.3.2.3.1 — "a given system-name shall not belong to more than one of the following types of
    /// system-names: device-name, feature-name, and switch-name". True by construction (one key per name); pinned so
    /// a second table can never be added beside this one without failing here first.</summary>
    [Fact]
    public void EveryName_BelongsToOneKind_AndCarriesOnlyItsKindsAttributes()
    {
        foreach (var r in ImplementorNames.All.Values)
        {
            Assert.Equal(r.Kind == SystemNameKind.Device, r.Device != DeviceCapability.None);
            Assert.Equal(r.Kind == SystemNameKind.Feature, r.Advance != FeatureAdvance.None);
        }
        Assert.Equal(ImplementorNames.All.Count,
            ImplementorNames.All.Keys.Distinct(StringComparer.OrdinalIgnoreCase).Count());
    }

    /// <summary>The COMPLEMENT: every row is accepted — in the mnemonic form, and for a switch-name in both
    /// status-only orders (§2023:5.2.6.4 choice indicators: any order, each once) — at the first and the last edition.</summary>
    [Theory]
    [InlineData(85)]
    [InlineData(2023)]
    public void EveryTableName_IsAccepted_InTheArmItsKindAllows(int edition)
    {
        int i = 0;
        var lines = new List<string>();
        foreach (var r in ImplementorNames.All.Values.OrderBy(r => r.Name, StringComparer.Ordinal))
        {
            i++;
            lines.Add($"           {r.Name} IS MN-{i}");
            if (r.Kind == SystemNameKind.Switch)
                lines.Add(i % 2 == 0
                    ? $"           {r.Name} OFF STATUS IS C-OFF-{i} ON STATUS IS C-ON-{i}"
                    : $"           {r.Name} ON C-ON-{i}");
        }
        var (ok, errors) = Compile(string.Join("\n", lines) + ".", "           DISPLAY \"OK\".", edition);
        Assert.True(ok, string.Join("\n", errors));
    }

    /// <summary>The REFUSALS, one per arm of the new shape: an unavailable name (SR8), ON STATUS on a device-name,
    /// and a lone word — which is no entry at all (§2023:12.3.7.2: every arm has a required continuation).</summary>
    [Theory]
    [InlineData("           WIBBLE WOBBLE.", "COBOL2241")]
    [InlineData("           CONSOEL IS PRT.", "COBOL2241")]
    [InlineData("           CONSOLE ON STATUS IS C-ON.", "COBOL2241")]
    [InlineData("           CSP OFF C-OFF.", "COBOL2241")]
    [InlineData("           CLASS DIGITS IS \"0\" ZOTZOT.", "COBOL1970")]
    [InlineData("           SWITCH-1 ON C1 ON C2.", "COBOL")]
    public void EntryShapeAndName_Refused(string special, string code)
    {
        var (ok, errors) = Compile(special, "           DISPLAY \"NO\".", 2023);
        Assert.False(ok, $"compiled: {special}");
        Assert.Contains(errors, e => e.Code.StartsWith(code, StringComparison.Ordinal));
    }

    /// <summary>The mnemonic's USE is keyed on its name's KIND (§2023:12.3.7.3 SR5/SR6/SR7, §2023:14.9.51.3 SR16): a
    /// switch's or a feature's mnemonic in DISPLAY and a device's in SET are refused (the WRITE ADVANCING leg, COBOL2243,
    /// is the negative golden pb862-write-advancing-device-mnemonic).</summary>
    [Theory]
    [InlineData("           SWITCH-1 IS SW1.", "           DISPLAY \"X\" UPON SW1.", "COBOL0817")]
    [InlineData("           CSP IS NOSP.", "           DISPLAY \"X\" UPON NOSP.", "COBOL0817")]
    [InlineData("           CONSOLE IS CON.", "           SET CON TO ON.", "COBOL1757")]
    [InlineData("           CSP IS NOSP.", "           SET NOSP TO ON.", "COBOL1757")]
    // An Option-2 switch entry (status phrases, no mnemonic) declares no name SET can take; the
    // switch-NAME is an implementor-name (§2023:8.3.2.3.11), never mnemonic-name-1 (§2023:14.9.39.3 SR5).
    [InlineData("           SWITCH-1 ON STATUS IS SW-ON.", "           SET SWITCH-1 TO ON.", "COBOL1757")]
    public void MnemonicUse_IsKeyedOnTheNamesKind(string special, string procedure, string code)
    {
        var (ok, errors) = Compile(special, procedure, 2023);
        Assert.False(ok, $"compiled: {special} / {procedure}");
        Assert.Contains(errors, e => e.Code.StartsWith(code, StringComparison.Ordinal));
    }

    /// <summary>The CLASS clause's FOR phrase at its PRINTED position (§2023:12.3.7.2, folio 290 — between class-name-1
    /// and IS), with and without the optional FOR, is accepted; the old postfix position is not (COBOL2315). A NATIONAL class's literals are national literals (§2023:12.3.7.3 SR17 c3), so this row writes national ones.</summary>
    [Theory]
    [InlineData("           CLASS HEX FOR ALPHANUMERIC IS \"0\" THRU \"9\" \"A\" THRU \"F\".", true)]
    [InlineData("           CLASS HEX NATIONAL IS N\"0\" THRU N\"9\".", true)]
    [InlineData("           CLASS HEX IS \"0\" THRU \"9\" FOR NATIONAL.", false)]
    public void ClassForPhrase_AtItsPrintedPosition(string special, bool legal)
    {
        var (ok, errors) = Compile(special, "           DISPLAY \"OK\".", 2023);
        Assert.True(ok == legal, $"{special} → {(ok ? "compiled" : string.Join("\n", errors))}");
    }
}
