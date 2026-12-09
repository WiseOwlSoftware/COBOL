// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ A METHOD SYMBOL IS BUILT FROM A METHOD-ID IN ONE PLACE (kb/Work PB6238): <c>OoClassTableBuilder.Build</c>'s <c>MethodHeader</c>, for an
/// interface's prototype and a class's instance and factory method alike. The three arms once each derived the roster name of a
/// GET/SET PROPERTY METHOD-ID (§2023:11.7.4 GR1a), its accessor kind, property-name, C# name and AS-literal screen (§2023:11.7.3
/// SR1) by hand, and the copies already differed. IMPLEMENTS conformance and the slot naming pair a prototype accessor with a class
/// accessor by that roster key, so a change made in one copy stopped the pairing. Each other origin of a method symbol (the
/// standard class BASE, an imported assembly, a PROPERTY clause's generated accessor) is built at its own one site, so every
/// compiler file constructs a method symbol at most once.
/// </summary>
[Trait("Sweep", "tree")]
public sealed class MethodHeaderBuilderDriftTests
{
    private static readonly Regex Construction = new(@"new\s+OoMethodSymbol\s*\(", RegexOptions.Compiled);

    private static readonly string Home = Path.Combine("Oo", "OoClassTableBuilder.cs");

    [Fact]
    public void EachMethodSymbolOrigin_IsBuiltAtOneSite()
    {
        var counts = new Dictionary<string, int>();
        foreach (string root in new[] { TestRepo.Src("WiseOwl.Cobol.Compiler"), TestRepo.Src("WiseOwl.Cobol.Lowering"), TestRepo.Src("WiseOwl.Cobol.Backend.CSharp") })
        foreach (string file in Directory.EnumerateFiles(root, "*.cs", SearchOption.AllDirectories))
        {
            string rel = Path.GetRelativePath(root, file);
            if (rel.StartsWith("bin" + Path.DirectorySeparatorChar, StringComparison.Ordinal)
                || rel.StartsWith("obj" + Path.DirectorySeparatorChar, StringComparison.Ordinal)) continue;
            int n = File.ReadAllLines(file).Where(l => !l.TrimStart().StartsWith("//", StringComparison.Ordinal))
                .Sum(l => Construction.Matches(l).Count);
            if (n > 0) counts[rel] = n;
        }
        Assert.True(counts.GetValueOrDefault(Home) == 1,
            $"{Home} builds a method symbol from a METHOD-ID at {counts.GetValueOrDefault(Home)} sites; the one builder is "
            + "OoClassTableBuilder.Build's MethodHeader (kb/Work PB6238)");
        var repeated = counts.Where(kv => kv.Value > 1).Select(kv => $"{kv.Key} ({kv.Value})").ToList();
        Assert.True(repeated.Count == 0,
            "a compiler file constructs a method symbol at more than one site — build each origin's symbol once "
            + "(kb/Work PB6238):\n  " + string.Join("\n  ", repeated));
    }
}
