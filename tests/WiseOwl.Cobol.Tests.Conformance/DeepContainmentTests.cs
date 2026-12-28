// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using System.Text;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// Programs contained one in the other, hundreds deep. The format of a program definition (§2023:10.6.1) holds program definitions, to any depth, and §2023:8.4.6.3 gives the name of a contained program its scope at every depth: a program
/// may call a program it directly contains, and one with the COMMON attribute that is directly contained in any of its containers.
/// </summary>
public sealed class DeepContainmentTests
{
    /// <summary>Deep enough that a text for each program which names all its containers, of names of the greatest length, would be more than one assembly holds.</summary>
    private const int Depth = 900;

    private static string Name(int level) => "A-LONG-PROGRAM-NAME-NUMBER-" + level.ToString("D4", CultureInfo.InvariantCulture);

    private static string Program()
    {
        var source = new StringBuilder("IDENTIFICATION DIVISION.\nPROGRAM-ID. DEEPNEST.\nPROCEDURE DIVISION.\nMAIN-P.\n");
        source.Append(CultureInfo.InvariantCulture, $"    CALL \"{Name(0)}\"\n    DISPLAY \"BACK\"\n    STOP RUN.\n");
        for (int level = 0; level < Depth; level++)
            source.Append(CultureInfo.InvariantCulture, $"IDENTIFICATION DIVISION.\nPROGRAM-ID. {Name(level)}.\nPROCEDURE DIVISION.\nCALL-P.\n    ")
                .Append(level < Depth - 1 ? $"CALL \"{Name(level + 1)}\"" : "DISPLAY \"INNERMOST\" CALL \"FOR-ALL\"").Append("\n    EXIT PROGRAM.\n");
        for (int level = Depth - 1; level >= 0; level--) source.Append(CultureInfo.InvariantCulture, $"END PROGRAM {Name(level)}.\n");
        return source.Append("IDENTIFICATION DIVISION.\nPROGRAM-ID. FOR-ALL COMMON.\nPROCEDURE DIVISION.\nCOMMON-P.\n    DISPLAY \"COMMON\"\n    EXIT PROGRAM.\nEND PROGRAM FOR-ALL.\nEND PROGRAM DEEPNEST.\n").ToString();
    }

    [Fact]
    public void ProgramsNestedHundredsDeep_CompileAndCallOneAnother()
    {
        string directory = ScratchDirectory.Create("deepnest");
        try
        {
            NonCobolElement.CompileCobol(directory, "DEEPNEST", Program());
            var (exit, stdout, stderr) = CutRunner.RunExit(Path.Combine(directory, "DEEPNEST.dll"), directory);
            Assert.Equal((0, "INNERMOST\nCOMMON\nBACK", ""), (exit, CutRunner.Normalize(stdout), stderr));
        }
        finally { ScratchDirectory.Remove(directory); }
    }
}
