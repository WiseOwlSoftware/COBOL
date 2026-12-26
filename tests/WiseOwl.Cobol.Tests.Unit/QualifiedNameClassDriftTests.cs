// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>ISO §2023:8.4.2.2.3 SR1's uniqueness obligation covers EVERY user-defined name, and it is
/// enforced per name class with no class (index-names included) left undone. <see cref="QualifiedNameClasses"/> names the
/// resolution of each §2023:8.4.2.2.2 qualified-name format; this test holds it to the standard's own format list, in
/// both directions — so a name class added later cannot arrive unrouted.
/// </summary>
[Trait("Sweep", "tree")]
public sealed class QualifiedNameClassDriftTests
{
    private static readonly Regex FormatHeading =
        new(@"^Format \d+ \((qualified-[a-z-]+)\):\s*$", RegexOptions.Compiled);

    /// <summary>The §2023:8.4.2.2.2 formats as the standard prints them.</summary>
    private static List<string> SpecFormats()
    {
        string[] lines = File.ReadAllLines(TestRepo.Specs("ISO_COBOL_2023.md"));
        int start = Array.FindIndex(lines, l => l.StartsWith("###### 8.4.2.2.2 General format", StringComparison.Ordinal));
        Assert.True(start >= 0, "specs/ISO_COBOL_2023.md has no §2023:8.4.2.2.2 heading — the scan measured nothing");
        var formats = new List<string>();
        for (int i = start + 1; i < lines.Length && !lines[i].StartsWith("###### ", StringComparison.Ordinal); i++)
            if (FormatHeading.Match(lines[i]) is { Success: true } m) formats.Add(m.Groups[1].Value);
        Assert.True(formats.Count >= 8, $"§2023:8.4.2.2.2 yielded only {formats.Count} formats — the scan measured nothing");
        return formats;
    }

    [Fact]
    public void EveryPrintedQualifiedNameFormat_HasExactlyOneRow()
    {
        var spec = SpecFormats();
        var rows = QualifiedNameClasses.All.Select(r => r.Format).ToList();
        Assert.True(rows.Distinct(StringComparer.Ordinal).Count() == rows.Count, "a format has two rows");
        var missing = spec.Except(rows, StringComparer.Ordinal).ToList();
        var extra = rows.Except(spec, StringComparer.Ordinal).ToList();
        Assert.True(missing.Count == 0 && extra.Count == 0,
            $"QualifiedNameClasses disagrees with ISO §2023:8.4.2.2.2 — unrouted: [{string.Join(", ", missing)}]; not "
            + $"in the standard: [{string.Join(", ", extra)}]. Route each qualified-name format's references through "
            + "ONE resolution that counts candidates (§2023:8.4.2.2.3 SR1), and name it here (kb/Work PB919).");
    }

    private const BindingFlags Declared =
        BindingFlags.Public | BindingFlags.NonPublic | BindingFlags.Instance | BindingFlags.Static | BindingFlags.DeclaredOnly;

    /// <summary>Each row names the member that owns its format's resolution, and each verdict site the member that counts a name
    /// class's candidates: a row whose owner no longer declares its member (the member moved and the row stayed) routes the
    /// format to nothing. A verdict site's member must also call the one §2023:8.4.2.2.3 SR1 verdict,
    /// <c>ReferenceUniqueness.UniqueOrReportAmbiguous</c>, read from its IL.</summary>
    [Fact]
    public void EveryRowAndVerdictSite_NamesAMemberItsOwnerDeclares_AndEachVerdictSiteCallsTheVerdict()
    {
        var faults = new List<string>();
        foreach (var row in QualifiedNameClasses.All)
        {
            if (row.Owner.GetMember(row.Member, Declared).Length == 0)
                faults.Add($"{row.Format}: {row.Owner.Name} declares no member '{row.Member}'");
            foreach (var site in row.VerdictSites ?? [])
            {
                var methods = site.Owner.GetMethods(Declared).Where(m => m.Name == site.Member).ToList();
                if (methods.Count == 0)
                    faults.Add($"{row.Format} / {site.NameClass}: {site.Owner.Name} declares no method '{site.Member}'");
                else if (!methods.Any(CallsTheVerdict))
                    faults.Add($"{row.Format} / {site.NameClass}: {site.Owner.Name}.{site.Member} does not call "
                        + "ReferenceUniqueness.UniqueOrReportAmbiguous");
            }
        }
        Assert.True(faults.Count == 0, "QualifiedNameClasses names a member that is not there or does not count its candidates "
            + "through the one verdict:\n  " + string.Join("\n  ", faults));
    }

    /// <summary>Does <paramref name="method"/>'s IL hold a <c>call</c> or <c>callvirt</c> of
    /// <c>ReferenceUniqueness.UniqueOrReportAmbiguous</c>? Each opcode byte is followed by a metadata token, resolved in the method's module;
    /// a byte that is no such opcode resolves to no method of that name.</summary>
    private static bool CallsTheVerdict(MethodInfo method)
    {
        byte[] il = method.GetMethodBody()?.GetILAsByteArray() ?? [];
        Type[] typeArgs = method.DeclaringType!.IsGenericType ? method.DeclaringType.GetGenericArguments() : [];
        Type[] methodArgs = method.IsGenericMethod ? method.GetGenericArguments() : [];
        for (int i = 0; i + 4 < il.Length; i++)
        {
            if (il[i] is not (0x28 or 0x6F)) continue;
            int token = BitConverter.ToInt32(il, i + 1);
            MethodBase? callee;
            try { callee = method.Module.ResolveMethod(token, typeArgs, methodArgs); }
            catch (ArgumentException) { continue; }
            if (callee is { Name: "UniqueOrReportAmbiguous" } && callee.DeclaringType == typeof(ReferenceUniqueness)) return true;
        }
        return false;
    }
}
