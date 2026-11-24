// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections;
using System.Reflection;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE REPORT WRITER ENGINE IS ONE ENTRY TYPE OVER FOUR OWNED COLLABORATORS, AND EACH STATE HAS ONE OWNER (kb/Work
/// PB2316; docs/rearchitecture/DESIGN-architecture-review.md §8.3, census R0-0021). <see cref="CobolReport"/> was one
/// 1,465-line type holding the control breaks, the page model and the print device, the group presentation and the SUM
/// counters. It now keeps the entries the emitted code calls and the statements' order of events, and owns
/// <see cref="ReportControlBreaks"/>, <see cref="PageAdvance"/>, <see cref="ReportGroupPresentation"/> and
/// <see cref="SumCounters"/>. This suite keeps that boundary true: the engine type holds no collection of its own (every
/// registry and counter list is a collaborator's), the collaborators stay internal (no emitted name changed or was
/// added), only <see cref="PageAdvance"/> reaches the report file's device, and only <see cref="SumCounters"/> holds a
/// counter.
/// </summary>
public sealed class ReportEngineCollaboratorDriftTests
{
    private static readonly Type[] Collaborators =
        [typeof(ReportControlBreaks), typeof(PageAdvance), typeof(ReportGroupPresentation), typeof(SumCounters)];

    private static string Io(string file) => File.ReadAllText(Path.Combine(TestRepo.Src("WiseOwl.Cobol.Runtime"), "IO", file));

    /// <summary>The engine's own instance fields: one per collaborator, and no collection — a list, dictionary or array
    /// on <see cref="CobolReport"/> would be state that belongs to one of the four.</summary>
    [Fact]
    public void TheEngine_OwnsEachCollaboratorOnce_AndNoCollection()
    {
        var fields = typeof(CobolReport).GetFields(BindingFlags.Instance | BindingFlags.NonPublic | BindingFlags.Public);
        Assert.NotEmpty(fields);
        foreach (var collaborator in Collaborators)
            Assert.Single(fields, f => f.FieldType == collaborator);
        var collections = fields.Where(f => f.FieldType != typeof(string) && typeof(IEnumerable).IsAssignableFrom(f.FieldType))
            .Select(f => f.Name).ToList();
        Assert.True(collections.Count == 0,
            $"CobolReport holds collection field(s) {string.Join(", ", collections)} — move the state to its collaborator");
    }

    /// <summary>The collaborators are the runtime's own business: the emitted code reaches the engine only through
    /// <see cref="CobolReport"/>, so none of the four is public.</summary>
    [Fact]
    public void TheCollaborators_AreInternal()
    {
        foreach (var collaborator in Collaborators)
            Assert.False(collaborator.IsPublic, $"{collaborator.Name} is public — the emitted code names only CobolReport");
    }

    /// <summary>The print device is one owner's: every write of the report file and every claim of its held-back line is
    /// in <c>PageAdvance.cs</c>, so the travel and overprint arithmetic (§2023:13.18.35.4 GR3, GR6, GR7) has one home.</summary>
    [Fact]
    public void OnlyThePageAdvance_WritesTheReportFile()
    {
        var device = new Regex(@"CobolFile\.(WriteAdvancing|HoldLine)\(");
        // Population: the owner really does write the file, so the absence below is not a regex that matches nothing.
        Assert.True(device.Matches(Io("PageAdvance.cs")).Count >= 3);
        foreach (string file in new[] { "ReportWriter.cs", "ReportControlBreaks.cs", "ReportGroupPresentation.cs", "SumCounters.cs" })
            Assert.False(device.IsMatch(Io(file)), $"{file} writes the report file — the device is PageAdvance's");
    }

    /// <summary>The SUM counters (§2023:13.18.54.4 GR1 — "an independent sum counter and size error indicator" per entry)
    /// are held in one place: the counter type and its list are declared only in <c>SumCounters.cs</c>.</summary>
    [Fact]
    public void OnlyTheSumCounters_HoldACounter()
    {
        var counter = new Regex(@"\bclass SumEntry\b|List<SumEntry>");
        Assert.Equal(2, counter.Matches(Io("SumCounters.cs")).Count);
        foreach (string file in new[] { "ReportWriter.cs", "ReportControlBreaks.cs", "PageAdvance.cs", "ReportGroupPresentation.cs" })
            Assert.False(counter.IsMatch(Io(file)), $"{file} holds a SUM counter — the counters are SumCounters'");
    }
}
