// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Microsoft.CodeAnalysis;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Editions;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Listing;

/// <summary>
/// ⛔ EVERY EDITION FLAG CARRIES ITS FLAG, BY CONSTRUCTION (DESIGN-listing.md section 6.11). The listing's table of
/// flagged constructs by edition reads the flag each diagnostic carries (<see cref="EditionFlag"/>), never its code or message, so the
/// table is complete exactly when every diagnostic that is an edition flag carries one. Two facts hold that:
/// <list type="number">
/// <item>every construct registry row, at every edition and on both axes, reported through the one funnel
/// (<see cref="ConstructRegistry.Check"/> over <see cref="ConstructRegistry.VerdictAt"/>), carries the flag its row's data names:
/// obsolete as of its <c>ObsoleteIn</c>, removed in its <c>RemovedIn</c>, and none when not yet introduced; through the binder's sink
/// (<c>EditionContext</c>) the record keeps it;</item>
/// <item>every accepted, distinguishable nonstandard extension flagged under <c>--flag-extensions</c> carries the extension flag of its
/// row at the edition compiled to, and none is recorded without the option.</item>
/// </list>
/// A row added to either register is checked with no change here. Expected values are the registers' own rows (the inputs).
/// </summary>
public sealed class EditionFlagDriftTests
{
    /// <summary>A sink that keeps what it is given.</summary>
    private sealed class Captured : IDiagnosticSink
    {
        public List<EditionDiagnostic> Reports { get; } = [];

        public void Report(in EditionDiagnostic diagnostic) => Reports.Add(diagnostic);
    }

    [Fact]
    public void EveryRegistryVerdict_CarriesTheFlagItsRowNames()
    {
        int flagged = 0;
        foreach (var row in ConstructRegistry.Entries)
            foreach (int year in EditionInfo.All.ToArray())
                foreach (bool permissive in new[] { false, true })
                {
                    var edition = EditionInfo.Of(year, permissive);
                    var sink = new Captured();
                    ConstructRegistry.Check(edition, sink, row.Id, "here");
                    var availability = row.Window.StatusAt(year);
                    EditionFlag? expected = availability switch
                    {
                        ConstructAvailability.Obsolete => new(EditionFlagKind.Obsolete, row.Id, row.Display, row.ObsoleteIn!.Value),
                        ConstructAvailability.Archaic => new(EditionFlagKind.Archaic, row.Id, row.Display, row.ArchaicIn!.Value),
                        ConstructAvailability.Removed => new(EditionFlagKind.Removed, row.Id, row.Display, row.RemovedIn!.Value),
                        _ => null,
                    };
                    if (availability == ConstructAvailability.Available)
                    {
                        Assert.Empty(sink.Reports);
                        continue;
                    }
                    var report = Assert.Single(sink.Reports);
                    Assert.True(expected == report.Flag, $"{row.Id} at {year}{(permissive ? " permissive" : "")}: flag {report.Flag}, expected {expected}");
                    if (expected is null) continue;
                    flagged++;
                    // The binder's sink records the same flag on the diagnostic it records.
                    var context = new EditionContext(EditionInfo.Of(year, permissive));
                    ConstructRegistry.Check(context.Edition, context, row.Id, "here");
                    Assert.Equal(expected, Assert.Single(context.Records).Flag);
                }
        Assert.True(flagged > 0, "no registry row is obsolete or removed at any edition: the test checked nothing");
    }

    [Fact]
    public void EveryFlaggedExtension_CarriesTheExtensionFlagOfItsRow()
    {
        var flaggable = NonstandardExtensionRegister.Entries.Where(r => r is { Support: ExtensionSupport.Accepted, Distinguishable: true }).ToList();
        Assert.NotEmpty(flaggable);
        foreach (var row in flaggable)
            foreach (int year in EditionInfo.All.ToArray())
            {
                var context = new EditionContext(EditionInfo.Of(year)) { FlagExtensions = true };
                context.Extension(row, "the use");
                // A row an edition's text defines (NonstandardExtension.StandardFrom) is no extension there and draws no flag.
                if (!row.IsExtensionAt(year)) { Assert.Empty(context.Records); continue; }
                var record = Assert.Single(context.Records);
                Assert.Equal(new EditionFlag(EditionFlagKind.Extension, row.Id, row.Display, year), record.Flag);
                var quiet = new EditionContext(EditionInfo.Of(year));
                quiet.Extension(row, "the use");
                Assert.Empty(quiet.Records);
            }
    }
}
