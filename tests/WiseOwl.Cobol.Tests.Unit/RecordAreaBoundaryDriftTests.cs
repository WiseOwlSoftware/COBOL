// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE RECORD AREA HAS ONE HOME, <see cref="RecordArea"/> (kb/Work PB2335; docs/rearchitecture/DESIGN-architecture-review.md
/// §8.3, the <c>FileConnector</c> row).
/// <para>The extract moved the record area out of <see cref="FileConnector"/>: the record description's measures (the width, the
/// RECORD IS VARYING bounds of ISO §2023:13.18.43.4 GR9/GR10, the maximum size), its category (§2023:14.9.30.4 GR15), the current
/// record a READ made available (§2023:13.18.43.4 GR15/GR16) and the one fit, trim and stored image of a record. Two things keep
/// that true:</para>
/// <list type="bullet">
/// <item>no connector type declares a record-area field of its own, so a second width or current record cannot grow back;</item>
/// <item>the area holds no medium and no connector and sets no I-O status: a record it refuses is the connector's to report.</item>
/// </list>
/// </summary>
public sealed class RecordAreaBoundaryDriftTests
{
    private const BindingFlags AllInstance = BindingFlags.Instance | BindingFlags.Public | BindingFlags.NonPublic | BindingFlags.DeclaredOnly;

    private static readonly Type[] Connectors =
        [typeof(FileConnector), typeof(KeyedConnector), typeof(SequentialConnector), typeof(RelativeConnector), typeof(IndexedConnector)];

    /// <summary>A field name that would be record-area state: the measures, the category, the current record.</summary>
    private static readonly Regex AreaName =
        new(@"(?i)recordwidth|varymin|varymax|recordmax|currentrecord|lastreadlength|nationalrecordarea|lengthfromdepending", RegexOptions.Compiled);

    [Fact]
    public void NoConnector_DeclaresARecordAreaOfItsOwn()
    {
        var fields = Connectors.SelectMany(t => t.GetFields(AllInstance).Select(f => (Type: t, Field: f))).ToList();
        Assert.True(fields.Count > 40, $"the reflection found only {fields.Count} connector fields: the scan no longer sees the types");
        var offenders = fields.Where(x => AreaName.IsMatch(x.Field.Name)).Select(x => $"{x.Type.Name}.{x.Field.Name}").ToList();
        Assert.True(offenders.Count == 0,
            "a connector declares record-area state of its own; the record area is RecordArea's (kb/Work PB2335):\n  "
            + string.Join("\n  ", offenders));
        Assert.Single(typeof(FileConnector).GetFields(AllInstance), f => f.FieldType == typeof(RecordArea));
    }

    [Fact]
    public void TheArea_HoldsNoMediumNoConnectorAndSetsNoIoStatus()
    {
        var fields = typeof(RecordArea).GetFields(AllInstance);
        Assert.NotEmpty(fields);
        var offenders = fields
            .Where(f => typeof(Stream).IsAssignableFrom(f.FieldType) || typeof(TextWriter).IsAssignableFrom(f.FieldType)
                || typeof(TextReader).IsAssignableFrom(f.FieldType) || typeof(FileConnector).IsAssignableFrom(f.FieldType))
            .Select(f => $"{f.FieldType.Name} {f.Name}")
            .ToList();
        Assert.True(offenders.Count == 0, "RecordArea holds a medium or a connector:\n  " + string.Join("\n  ", offenders));
        string text = string.Join("\n", File.ReadLines(TestRepo.Src("WiseOwl.Cobol.Runtime", "IO", "RecordArea.cs"))
            .Where(l => !l.TrimStart().StartsWith("//", StringComparison.Ordinal)));
        Assert.Contains("public string? Stored(string image, int length)", text);
        Assert.DoesNotMatch(new Regex(@"\bFileStatusCode\.|\bSetIoCondition\(|\bStatus\s*=[^=>]"), text);
    }

    /// <summary>The current record and its length are one write (§2023:13.18.43.4 GR15/GR16): a varying record longer than the
    /// RECORD IS VARYING maximum reports the maximum as its length (§1985:VIII.4.5.4 GR16), and the record itself whole.</summary>
    [Fact]
    public void TheCurrentRecord_AndItsLength_AreOneWrite()
    {
        var area = new RecordArea(10, 2, 6);
        area.NoteRecordRead("ABCDEFGH", null);
        Assert.Equal("ABCDEFGH", area.CurrentRecord);
        Assert.Equal(6, area.LastReadLength);
        Assert.True(area.RecordLengthConflicts(8));
        Assert.False(area.RecordLengthConflicts(6));
        Assert.Null(area.Stored("ABCDEFGH", 8));            // '44' is the connector's: §2023:13.18.43.4 GR14
        Assert.Equal("ABC", area.Stored("ABCDEFGH", 3));
        Assert.Equal("AB        ", new RecordArea(10, -1, -1).Fit("AB"));
    }
}
