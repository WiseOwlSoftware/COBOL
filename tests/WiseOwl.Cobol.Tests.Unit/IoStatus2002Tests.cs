// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ A COBOL-2002 OR COBOL-2014 PROGRAM IS TOLD ONLY THE I-O STATUS VALUES ITS EDITION LISTS, OR A 9x THIS IMPLEMENTATION
/// DOCUMENTS (kb/Work PB5900; docs/FILES_DESIGN.md D33; the conformance statement's section 3.13). §2002:9.1.12 lists the
/// values, and a condition the implementor adds is a 9x that "shall not duplicate any condition specified by the I-O status
/// values 00 through 61" (§2002:9.1.12.9 item 1); §2014:9.1.12 lists the same values.
/// <para>The guard re-reads both lists from <c>specs/ISO_COBOL_2002.md</c> and <c>specs/ISO_COBOL_2014.md</c> on every
/// run; requires EVERY <see cref="FileStatusCode"/> constant, found by reflection, to be listed there, a 9x, or one of
/// <see cref="IoStatus2002.AddedIn2023"/> (so a status a later change adds fails here until it has its answer, and cannot
/// leak); and requires every projection to be a listed value or a documented 9x that keeps the value's class and its
/// criticality.</para>
/// </summary>
public sealed class IoStatus2002Tests
{
    /// <summary>Every <see cref="FileStatusCode"/> constant: the runtime's whole status vocabulary.</summary>
    private static IEnumerable<string> RuntimeValues() =>
        typeof(FileStatusCode).GetFields(BindingFlags.Public | BindingFlags.Static)
            .Where(f => f.IsLiteral && f.FieldType == typeof(string))
            .Select(f => (string)f.GetRawConstantValue()!);

    /// <summary>The two-digit values the edition's subclause 9.1.12 lists, read from its transcription (the path
    /// <paramref name="specification"/>): the items
    /// "I-O status = NN." from the heading "9.1.12 I-O status" to the heading of 9.1.13.</summary>
    private static HashSet<string> ListedBy(string specification)
    {
        var lines = File.ReadAllLines(specification);
        int at = Array.FindIndex(lines, l => Regex.IsMatch(l, @"^#+ 9\.1\.12 I-O status\s*$"));
        Assert.True(at >= 0, $"{specification} has no heading '9.1.12 I-O status'");
        var values = new HashSet<string>(StringComparer.Ordinal);
        for (int i = at + 1; i < lines.Length && !Regex.IsMatch(lines[i], @"^#+ 9\.1\.13 "); i++)
            if (Regex.Match(lines[i], @"^\d+\\?\) I-O [Ss]tatus = (?<v>\d\d)\.") is { Success: true } m)
                values.Add(m.Groups["v"].Value);
        Assert.NotEmpty(values);
        return values;
    }

    private static HashSet<string> Listed2002 => ListedBy(TestRepo.Specs("ISO_COBOL_2002.md"));

    [Fact]
    public void The2014List_IsThe2002List()
    {
        // The projection's window is COBOL-2002 through COBOL-2014 (DialectBehavior.IoStatusValuesOutside2002List, from 2023):
        // it is right for 2014 only while §2014:9.1.12 lists what §2002:9.1.12 lists.
        Assert.Equal(Listed2002.Order(), ListedBy(TestRepo.Specs("ISO_COBOL_2014.md")).Order());
    }

    [Fact]
    public void EveryRuntimeStatus_IsListedBy2002_IsA9x_OrIsAddedIn2023()
    {
        var listed = Listed2002;
        foreach (string value in RuntimeValues())
            Assert.True(listed.Contains(value) || value[0] == '9' || IoStatus2002.AddedIn2023.Contains(value),
                $"I-O status '{value}' is in no 2002 list and is no 9x: add it to IoStatus2002.AddedIn2023 with its value (kb/Work PB5900)");
        foreach (string added in IoStatus2002.AddedIn2023)
            Assert.False(listed.Contains(added), $"'{added}' is listed by §2002:9.1.12 and needs no projection");
    }

    [Fact]
    public void EveryProjection_IsA2002Value_OfTheSameClassAndCriticality()
    {
        var listed = Listed2002;
        static char Class(string s) => s[0] is '0' or '1' or '2' ? s[0] : 'u';   // successful · at end · invalid key · other
        foreach (string value in RuntimeValues())
        {
            string reported = IoStatus2002.Report(value);
            Assert.True(listed.Contains(reported) || IoStatus1985.Defined9x.ContainsKey(reported),
                $"'{value}' is reported '{reported}', which §2002:9.1.12 does not list and no 9x of this implementation is");
            Assert.Equal(Class(value), Class(reported));
            Assert.Equal(ExceptionCatalog.IsFatalIoStatus(value), ExceptionCatalog.IsFatalIoStatus(reported));
            if (!IoStatus2002.AddedIn2023.Contains(value)) Assert.Equal(value, reported);
        }
    }

    [Theory]
    [InlineData("71", "99")]   // a line-framed WRITE or REWRITE of a character outside the line set: its own 9x
    [InlineData("62", "98")]   // a DELETE FILE's sharing conflict: its own 9x
    [InlineData("06", "04")]   // the record length conflict of §2002:9.1.12.1 item 3
    [InlineData("09", "00")]
    [InlineData("61", "61")]
    [InlineData("51", "51")]
    [InlineData("45", "45")]
    public void TheProgramStatus_At2002And2014_IsThe2002Value_AndFrom2023_TheCondition(string condition, string at2002)
    {
        Assert.Equal(at2002, IoStatus2002.Report(condition));
        Assert.False(DialectBehaviors.IsActive(DialectBehavior.IoStatusValuesOutside2002List, 2002));
        Assert.False(DialectBehaviors.IsActive(DialectBehavior.IoStatusValuesOutside2002List, 2014));
        Assert.True(DialectBehaviors.IsActive(DialectBehavior.IoStatusValuesOutside2002List, 2023));
    }
}
