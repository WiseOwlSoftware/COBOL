// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE LINAGE LOGICAL PAGE HAS ONE HOME, <c>LinageControl</c>, AND IT REACHES THE MEDIUM ONLY THROUGH THE CONNECTOR'S TRAVEL
/// (kb/Work PB2306; docs/rearchitecture/DESIGN-architecture-review.md §8.3, the <c>SequentialConnector</c> row).
/// <para>The extract split <see cref="SequentialConnector"/> along the seam that design section 8.3 names: <c>LinageControl</c> holds the page model
/// of ISO §2023:13.18.34.4 (page body, footing start, margins), the LINAGE-COUNTER register (§2023:8.4.3.14), the end-of-page
/// condition of the current WRITE (§2023:14.9.51.4 GR26/GR27) and the GR6b 2 latch, and decides how a WRITE moves the device on
/// the page; the connector keeps the record I-O, the position and the §2023:9.1.13 I-O status. Three things keep that true:</para>
/// <list type="bullet">
/// <item>the connector declares no field of the page model of its own, so a second LINAGE-COUNTER or page geometry cannot grow
/// back beside the one the page owns;</item>
/// <item>the page holds no stream, writer or connector: it moves the device only through <c>LinageControl.IDevice</c>, the
/// connector's two travel primitives, so a margin line and an ADVANCING line stay the same bytes;</item>
/// <item>the page sets no I-O status: a value-rule violation is the connector's to report (<c>LinageViolationStatus</c>).</item>
/// </list>
/// </summary>
public sealed class LinageControlBoundaryDriftTests
{
    private static readonly Type Page =
        typeof(SequentialConnector).Assembly.GetType("WiseOwl.Cobol.Runtime.IO.LinageControl", throwOnError: true)!;

    private const BindingFlags AllInstance = BindingFlags.Instance | BindingFlags.Public | BindingFlags.NonPublic | BindingFlags.DeclaredOnly;

    /// <summary>A field name that would be part of a LINAGE page model: the geometry, the counter, the condition, the latch.</summary>
    private static readonly Regex PageModelName = new(@"(?i)linage|footing|margin|pagebody|endofpage|_top\b|_bottom\b", RegexOptions.Compiled);

    /// <summary>The connector's fields whose names match <see cref="PageModelName"/> and are not page state, each with its reason.</summary>
    private static readonly Dictionary<string, string> NotPageState = new()
    {
        ["<HasLinageClause>k__BackingField"] = "a fact of the file description (it carries a LINAGE clause), which routes the record's "
            + "form on the medium (IsRecordPrintStream); the page model exists only after an OPEN OUTPUT establishes it",
    };

    [Fact]
    public void TheConnector_DeclaresNoPageModelOfItsOwn()
    {
        var fields = typeof(SequentialConnector).GetFields(AllInstance);
        Assert.True(fields.Length > 10, $"the reflection found only {fields.Length} connector fields: the scan no longer sees the type");
        var offenders = fields
            .Where(f => f.FieldType != Page && PageModelName.IsMatch(f.Name) && !NotPageState.ContainsKey(f.Name))
            .Select(f => $"{f.FieldType.Name} {f.Name}")
            .ToList();
        Assert.True(offenders.Count == 0,
            "SequentialConnector declares LINAGE page state of its own; the logical page is LinageControl's (kb/Work PB2306):\n  "
            + string.Join("\n  ", offenders));
        Assert.Single(fields, f => f.FieldType == Page);
    }

    [Fact]
    public void ThePage_HoldsNoMediumAndNoConnector()
    {
        var fields = Page.GetFields(AllInstance);
        Assert.Contains(fields, f => f.FieldType.Name == "IDevice");
        var offenders = fields
            .Where(f => typeof(Stream).IsAssignableFrom(f.FieldType) || typeof(TextWriter).IsAssignableFrom(f.FieldType)
                || typeof(TextReader).IsAssignableFrom(f.FieldType) || typeof(FileConnector).IsAssignableFrom(f.FieldType))
            .Select(f => $"{f.FieldType.Name} {f.Name}")
            .ToList();
        Assert.True(offenders.Count == 0,
            "LinageControl holds a medium or a connector; it moves the device only through LinageControl.IDevice:\n  "
            + string.Join("\n  ", offenders));
    }

    [Fact]
    public void ThePage_SetsNoIoStatus()
    {
        string text = File.ReadAllText(TestRepo.Src("WiseOwl.Cobol.Runtime", "IO", "LinageControl.cs"));
        Assert.Contains("internal bool PositionOnLogicalPage(int lines, LinagePage page)", text);
        Assert.DoesNotMatch(new Regex(@"\bFileStatusCode\.|\bSetIoCondition\(|\bStatus\s*="), text);
    }
}
